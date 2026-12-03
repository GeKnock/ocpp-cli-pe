local CS = {}

local RAW_CODE = {
    PE01 = "PE01"
}

CS[RAW_CODE.PE01] = {

    id = "PE_001",
    vendor = "EkatChargeSystems",
    model = "ECS-AC22-Dual",
    serialNumber = "SN20261127001",
    firmwareVersion = "1.4.2-lua",
    iccid = "8970101234567890123",
    imsi = "250011234567890",

    connection = {
        url = "ws://://93.93.139.39:9099",
        status = "Accepted",
        isConnected = true,
        lastHeartbeat = function ()
            return tostring( "cPE:" .. os.time() .. ":33241" )
        end
    },

    status = "Available",
    errorCode = "NoError",

    configuration = {
        HeartbeatInterval = {
            value = "60",
            readonly = false
        },
        MeterValueSampleInterval = {
            value = "30",
            readonly = false
        },
        NumberOfConnectors = {
            value = "2",
            readonly = true
        },
        AuthorizeRemoteTxRequests = {
            value = "true",
            readonly = false
        },
        LocalPreAuthorize = {
            value = "false",
            readonly = false
        },
        MeterValuesSampledData = {
            value = "Energy.Active.Import.Register,Power.Active.Import,Current.Import,Voltage",
            readonly = false
        }
    },

    connectors = {
        [1] = {
            id = 1,
            type = "Type2",
            maxPowerKw = 22.0,
            status = "Charging",
            errorCode = "NoError",
            transaction = {
                transactionId = 10485,
                idTag = "RFID_A1B2C3D4",
                startTime = "2026-11-27T11:30:00Z",
                meterStart = 154200,
                meterCurrent = 161500,
            },
            meterValues = {
                voltage = 235.6,
                current = 16.0,
                power = 11040,
                soc = 68
            }
        },
        [2] = {
            id = 2,
            type = "CCS2",
            maxPowerKw = 60.0,
            status = "Available",
            errorCode = "NoError",
            transaction = nil,
            meterValues = {
                voltage = 0.0,
                current = 0.0,
                power = 0,
                soc = nil
            }
        }
    },

    localAuthList = {
        ["RFID_A1B2C3D4"] = {
            status = "Accepted",
            expiryDate = "2027-01-01T00:00:00Z"
        },
    }
}

return CS
