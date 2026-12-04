local config = require("/config")
local info = require("InitialInfo").getInitialInfo()

local M = {}
local homeTank = config.homeTank
local CAPASITI = 4000000

local FluidTanks = info.fluidTanks

local function updateHomeTanks()
    for _, tank in ipairs(FluidTanks.home) do
        local fluids = tank.object.tanks()

        for _, fluid in ipairs(fluids) do
            if fluid.name then
                tank.fluidsId = fluid.name
                tank.fluids = fluid.name:match(":(.+)$")
                tank.amount = fluid.amount
                tank.empty = false
            else
                tank.fluidsId = nil
                tank.fluids = "Пустой"
                tank.amount = 0
                tank.empty = true
            end
            break
        end
    end
end

local function updateStorageTanks()
    for _, tank in ipairs(FluidTanks.storage) do
        local fluids = tank.object.tanks()

        for _, fluid in ipairs(fluids) do
            if fluid.name then
                tank.fluidsId = fluid.name
                tank.fluids = fluid.name:match(":(.+)$")
                tank.amount = fluid.amount
                tank.empty = false
            else
                tank.fluidsId = nil
                tank.fluids = "Пустой"
                tank.amount = 0
                tank.empty = true
            end
            break
        end
    end
end

function M.getInfoStorage()
    updateStorageTanks()
    for i, tank in ipairs(FluidTanks.storage) do
        if tank.empty then
            print(i .. ". Пустой")
        else
            print(i .. ". Жидкость: " .. tank.fluids .. " " .. tank.amount)
        end
    end
end

function M.checkFluidsForRecipe(recipeFluids)
    updateStorageTanks()
    
    for _, requiredFluid in ipairs(recipeFluids) do
        local found = false

        for _, storageTank in ipairs(FluidTanks.storage) do
            if requiredFluid.name == storageTank.fluidsId then
                if requiredFluid.count > storageTank.amount then 
                    return requiredFluid.name, requiredFluid.count - storageTank.amount
                end
                found = true
                break
            end
        end
        if found == false then return requiredFluid.name, requiredFluid.count end
    end

    return nil
end

function M.checkItemForRecipe(recipeItems)
    updateStorageTanks()

    for _, itemName in pairs(recipeItems) do          
        if countItem(itemName.name) < itemName.count then
            return itemName.name
        end
    end
    return nil;
end

function M.getInfoHomeStorage()
    updateHomeTanks()
    local fluids = {}

    for i, tank in ipairs(FluidTanks.home) do
        if not tank.empty then
            table.insert(fluids, {name = tank.fluids, tag = tank.fluidsId, storage = tank.object})
        end       
    end

    return fluids
end

function M.pullFluidInMachine(recipeFluids, machineName) 
    updateStorageTanks()

    for _, fluids in pairs(recipeFluids) do
        for _, storageTank in ipairs(FluidTanks.storage) do
            if fluids.count > 0 and fluids.name == storageTank.fluidsId then
                local moved = storageTank.object.pushFluid(machineName, fluids.count)
                fluids.count = fluids.count - moved
                updateStorageTanks()
            end
            if fluids.count <= 0 then break end
        end
    end

    return recipeFluids
end

function M.pushFluidFromMachine(machineName)
    updateStorageTanks()

    local targetTank = nil
    local tanks = machineName.tanks()
        
    for _, tank in pairs(tanks) do
        
        -- Ищем хранилище с такой же жидкостью
        for _, storageTank in ipairs(FluidTanks.storage) do
            if not storageTank.empty and tank.name == storageTank.fluidsId then
                targetTank = storageTank
                break
            end
        end
                
        --Если нет нужного хранилища
        if not targetTank then
            for _, storageTank in ipairs(FluidTanks.storage) do
                if storageTank.empty then
                    targetTank = storageTank
                    break
                end
            end
        end
            
        --Отправка
        if targetTank then
            machineName.pushFluid(targetTank.name)
            print("Перекачка жидкости " .. tank.name .. " в " .. targetTank.name)
        else
            print("Нет свободного танка для " .. tank.name)
        end
    end                   
    
    updateStorageTanks()
end

local function pullFluidInHome() 
    updateHomeTanks()
    updateStorageTanks()

    print("Введите название житкости")
    local fluid = io.read()

    for _, storageTank in ipairs(FluidTanks.storage) do

        if fluid == storageTank.fluids then

            for _, homeTank in ipairs(FluidTanks.home) do
                if homeTank.empty then
                    storageTank.object.pushFluid(homeTank.name)
                    updateHomeTanks()
                    updateStorageTanks()
                    return
                end
            end
            
            print("Нет свободного домашнего танка")
            return
        end
    end

    print("Нет такой жидкости")
end

function M.pushFluidInStorage()
    updateHomeTanks()
    updateStorageTanks()

    for _, homeTank in ipairs(FluidTanks.home) do
        if not homeTank.empty then 
            local targetTank = nil

            -- Ищем хранилище с такой же жидкостью
            for _, storageTank in ipairs(FluidTanks.storage) do
                if not storageTank.empty and homeTank.fluidsId == storageTank.fluidsId then
                    targetTank = storageTank
                    break
                end
            end
            
            --Если нет нужного хранилища
            if not targetTank then
                for _, storageTank in ipairs(FluidTanks.storage) do
                    if storageTank.empty then
                        targetTank = storageTank
                        break
                    end
                end
            end
        
            --Отправка
            if targetTank then
                homeTank.object.pushFluid(targetTank.name)
                print("Перекачка жидкости " .. homeTank.fluids .. " в " .. targetTank.name)
            else
                print("Нет свободного танка для " .. homeTank.fluids)
            end
                    
            updateHomeTanks()
            updateStorageTanks()

        end
    end
end

return M