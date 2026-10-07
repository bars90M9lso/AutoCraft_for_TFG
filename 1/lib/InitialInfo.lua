local config = require("/config")

local function getInitialInfo()
    --
    local storageInfo = { }
    --local blockM = { }
    local lvM = { }
    local mvM = { }
    local hvM = { }

    for _, name in ipairs(config.storage) do
        local p = peripheral.wrap(name)
        table.insert(storageInfo, { name = name, object = p }) 
    end

    for _, name in ipairs(peripheral.getNames()) do
        local p = peripheral.wrap(name)

        if p and string.match(peripheral.getType(name), "^gtceu:lv_") and peripheral.getType(name) ~= "gtceu:lv_super_tank" then
            table.insert(lvM, { name = name, object = p })
        end

        if p and string.match(peripheral.getType(name), "^gtceu:mv_") and peripheral.getType(name) ~= "gtceu:mv_super_tank" then
            table.insert(mvM, { name = name, object = p })
        end

        if p and string.match(peripheral.getType(name), "^gtceu:hv_") and peripheral.getType(name) ~= "gtceu:hv_super_tank" then
            table.insert(hvM, { name = name, object = p })
        end
    end

    --
    local fluidTanks = { home = {}, storage = {} }
    local homeNames = {}

    for _, name in ipairs(config.homeTank) do
        local p = peripheral.wrap(name)
        table.insert(fluidTanks.home, 
        {
            name = name, 
            object = p,
            fluidsId = nil,  
            fluids = " ", 
            amount = 0, 
            empty = true 
        }) 
    end

    for _, tank in ipairs(fluidTanks.home) do
        homeNames[tank.name] = true
    end

    for _, name in ipairs(peripheral.getNames()) do
        local p = peripheral.wrap(name)

        if p and peripheral.getType(name) == "gtceu:lv_super_tank" and not homeNames[name] then
            table.insert(fluidTanks.storage, 
            { 
                name = name, 
                object = p,
                fluidsId = nil, 
                fluids = " ", 
                amount = 0, 
                empty = true  
            })
        end
    end

    return 
    {
        storageInfo = storageInfo,
        lvM = lvM,
        mvM = mvM,
        hvM = hvM,
        fluidTanks = fluidTanks,
    }
end

return { getInitialInfo = getInitialInfo }