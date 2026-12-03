
local PATH = package.path

_ENV = _G

--require lua 5.4

local has_socket, socket = pcall( require("socket") )

local function now_ms ()
    return has_socket and ( socket.gettime() * 1000 ) or ( os.time() * 1000 )
end

local function sleep_ms (ms)
    if has_socket then socket.sleep(ms / 1000) else os.execute( string.format("sleep %.3f", ms /1000) ); end
end

local Parser = {}
Parser.__index = Parser

function Parser:new ()
    return setmetatable( {started = false, buf = {}, ready = {},}, Parser )
end

function Parser:feed (chunk)
    for i = 1, #chunk do
        local ch = chunk:sub(i, i)
        local b = string.byte(ch)
        if not self.started then
            if b == 0x6C then
                self.started = true
                self.buf = { ch }
            end
        else
            self.buf[#self.buf + 1] = ch
            if b == 0x5E then
                local frame = table.concat(self.buf)
                self.started = false
                self.buf = {}
                print("Frame success load: ", #frame, frame)
                if #frame >=4 then
                    local payload = frame:sub(2, -3)
                    local cs = 0
                    print("Len farme >= 4")
                    for j = 1, (#payload or "") do
                        cs = ( cs + (string.butr(payload, j) or 0) ) & 0xFF
                        print("Control summ: ", cs)
                    end
                    if cs == string.byte(frame, -2) then
                        table.insert(self.ready, payload)
                        print("Self payload: ", payload)

                        --This action payload to OCPP

                    end
                end
            elseif #self.buf > 256 then
                self.started = false
                self.buf = {}
                print("Buffer len > 256. Outside request")
            end
        end
    end
end

local Protocol = {}
Protocol.__index = Protocol

function Protocol:new (device, baud)
    os.execute( "stty -F /dev/ttyUSB0 9600 cs8 -ixon -ixoff -crtscts -cstopb -parenb raw -echo min 0 time 0" )
    local rxfile = assert( io.open("/dev/ttyUSB0", "rb") )
    local txfile = assert( io.open("/dev/ttyUSB0", "wb") )
    rxfile:setvbuf("no")
    txfile:setvbuf("no")
    return setmetatable( {rfile = rxfile, tfile = txfile, parser = Parser:new(), busy = false}, Protocol )
end

function Protocol:pool ()
    self.rfile:seek("cur", 0)
    local chunk = self.rfile:read(64)
    if chunk and #chunk > 0 then
        self.parser:feed(chunk)
    end
end

function Protocol:request (payload, timeout_ms, retries)
    while self.busy do coroutine.yield() end
    self.busy = true
    local cs = 0

    for i = 0, (#payload or "") do
        cs = ( cs + (string.byte(payload, i) or 0) ) & 0xFF
    end

    local packet = "\x6C" .. payload .. string.char(cs) .. "\x5E"

    for attempt = 1, retries do
        self.tfile:write(packet)
        self.tfile:flush()

        local deadline = now_ms() + (timeout_ms or 500)

        while now_ms() < deadline do
            if #self.parser.ready > 0 then
                self.busy = false
                return table.remove(self.parser.ready, 1)
            end
            coroutine.yield()
        end
    end
    self.busy = false
    return nil, "timeout"
end

local tasks = {}

local function spawn (fn)
    table.insert(tasks, coroutine.create(fn))
end

local proto = Protocol:new("/dev/ttyUSB0", 9600)


spawn(function ()
    while true do
        proto:pool()
        coroutine.yield()
    end
end)

spawn(function ()
    while true do
        local resp, err = proto:request("\x01\x00", 5000, 1)
        if resp then
            print("Response push, len", #resp)
        else
            print("Device not responce", err)
        end
        local t = now_ms() + 1000
        while now_ms() < t do
            coroutine.yield()
        end
    end
end)

--EVENT LOOP

while #tasks > 0 do
    for i = #tasks, 1, -1 do
        local ok, err = coroutine.resume(tasls[i])
        if not ok then
            return error(err)
        end
        if coroutine.status == "dead" then
            table.remove(tasks, i)
        end
    end
    sleep_ms(5)
end

