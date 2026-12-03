const net = require('net');
const WebSocket = require('ws');

const ws = new WebSocket('wss://90.90.90.90.9090');

const tcpServer = net.createServer((luaSocket) => {

    ws.on('message', (data) => {
        luaSocket.write(data.toString() + '\n');
    });

    luaSocket.on('data', (data) => {
        if (ws.readyState === WebSocket.OPEN) {
            ws.send(data.toString().trim());
        }
    });
});

tcpServer.listen(9000, '127.0.0.1');
