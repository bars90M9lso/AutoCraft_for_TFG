local config = require("/config")
local saveRecipe = require("saveRecipe")
local FluidPump = require("fluidPump")
local ItemConveyor = require("ItemConveyor")
local info = require("InitialInfo").getInitialInfo()

local M = {}

local monitor = config.monitor

local buferS = config.buferS
local storage = config.storage

local turtleP = config.turtleP
local idTurtl = config.idTurtl


local function preliminarySavingRecipe(section)
    local buferSlots = config.buferSlots
    local craftSlotsTurtle = config.craftSlotsTurtle
    local recipe = {}

    if section == "Для машинок" then
        recipe = {items = {}, fluids = {}}
    end

    for i, storageSlot in ipairs(buferSlots) do
        local item = buferS.getItemDetail(storageSlot)
        
        if item then
            if section == "Для черепашки" then
                recipe[craftSlotsTurtle[i]] = {name = item.name,  count = item.count}
            else
                recipe.items[i] = {name = item.name,  count = item.count}
            end
        end
    end
    return recipe
end

local function preliminarySavingRecipeMashine()
    local lvM = info.lvM
    local mvM = info.mvM
    local hvM = info.hvM
    local machineName = nil

    print("Выбери тип машинки:")
    print("1 - LV")
    print("2 - MV")
    print("3 - HV")

    local choice = tonumber(read())

    if choice == 1 then
        for i, machine  in ipairs(lvM) do
            print(i, " ", machine.name)
        end
        
        local machineChoice = tonumber(read())
        if lvM[machineChoice] then
            machineName = lvM[machineChoice].name
        else
            print("Неверный номер машины")
        end

    elseif choice == 2 then
        for i, machine  in ipairs(mvM) do
            print(i, " ", machine.name)
        end

        local machineChoice = tonumber(read())
        if mvM[machineChoice] then
            machineName = mvM[machineChoice].name
        else
            print("Неверный номер машины")
        end

    elseif choice == 3 then
        for i, machine  in ipairs(hvM) do
            print(i, " ", machine.name)
        end
        
        local machineChoice = tonumber(read())
        if hvM[machineChoice] then
            machineName = hvM[machineChoice].name
        else
            print("Неверный номер машины")
        end

    end
    
    return machineName
end

function M.addCraftM()
    local tag = nil
    local machineName = nil
    local section = "Для машинок"

    print("Положите рецепт и назовите рецепта: ")
    term.redirect(term.native())
    local recipeName = read()
    
    if recipeName == "" then
        print("Название не введено")
        return
    end

    print("Какую использовать интегральную схему?: ")
    local circuitMachine = tonumber(read())

    print("В крафте используется житкость? y/n: ")
    local fluidFlag = read()
    local fluidCount = 0
    local fluidStorage = {}
    local fluidRecipe = {}

    if fluidFlag == "y" then
        local fluids = FluidPump.getInfoHomeStorage()
        for i, fluid in ipairs(fluids) do
            print(fluid.name)
            print("Количесво житкости? ")
            fluidCount = tonumber(read())
            fluidStorage[i] = fluid.storage
            fluidRecipe[i] = {name = fluid.tag, count = fluidCount}
        end
    end
    
    machineName = preliminarySavingRecipeMashine()
    local machine = peripheral.wrap("gtceu:lv_chemical_reactor_0")
    term.redirect(monitor)

    local recipe = preliminarySavingRecipe(section)
    print(machineName)
    ItemConveyor.pushItemFromBufer(section, machineName)
    machine.gtceuSetCircuit(circuitMachine)
    if fluidFlag == "y" then
        for i, fluids in ipairs(fluidRecipe) do
            recipe.fluids[i] = {name = fluids.name,  count = fluids.count}
            fluidStorage[i].pushFluid(machineName, fluids.count)
        end
    end

    sleep(0.1)
    local Object = peripheral.wrap(machineName)
    while Object.getProgress() > 0 do
        local progress = Object.getProgress()
        local maxProgress = Object.getMaxProgress()

        print("Прогресс: " .. progress .. "/" .. maxProgress)
        sleep(0.1)
    end
    sleep(0.1)

    ItemConveyor.pullItemInBufer(section, machineName)
    ItemConveyor.pullItemInStorage(section, machineName)
    if fluidFlag == "y" then
        local tanks = Object.tanks()

        for i, tank in pairs(tanks) do
            print(tank.name) 
            FluidPump.pushFluidFromMachine(tank.name, Object)
        end
    end

    local res = buferS.getItemDetail(14)
    if res then res = res.name end
    
    print("Сохранить рецепт? (y/n)")
    term.redirect(term.native())
    local isSave = read()
    term.redirect(monitor)

    if isSave == "y" then
        saveRecipe.saveRecipe(section, recipeName, res, machineName, recipe, circuitMachine)
        print("Рецепт сохранён: " .. recipeName)
    else
        return
    end
end

function M.addCraftV()
    local section = "Для черепашки"

    print("Положите рецепт и назовите рецепта: ")
    term.redirect(term.native())
    local recipeName = read()
    term.redirect(monitor)

    if recipeName == "" then
        print("Название не введено")
        return
    end

    local recipe = preliminarySavingRecipe(section)
    ItemConveyor.pushItemFromBufer(section, turtleP)

    rednet.send(idTurtl, "craft")
    local senderID, command = rednet.receive()
    
    if command == "Done" then

        ItemConveyor.pullItemInStorage(section, turtleP)
        ItemConveyor.pullItemInBufer(section, turtleP)

        local res = buferS.getItemDetail(14)
        if res then res = res.name end

        write("Сохранить рецепт? (y/n)")
        term.redirect(term.native())
        local isSave = read()
        term.redirect(monitor)

        if isSave == "y" then
            saveRecipe.saveRecipe(section, recipeName, res, nil, recipe, nil)
            print("Рецепт сохранён: " .. recipeName)
        else
            return
        end
    end
end

function M.CraftRes(recipe, type)
    -- Информация о рецепте
    local section = recipe.section
    local machineName = recipe.data.machine
    local objectMachine = peripheral.wrap(machineName)
    local tanksMachine = objectMachine.tanks()
    local recipeItems = recipe.data.recipe.items
    local circuitMachine = recipe.data.circuitMachine
    local recipeFluids = recipe.data.recipe.fluids
    local isFoundItems = false
    local isFoundFluids = false

    if section == "Для черепашки" then

        isFoundItems = ItemConveyor.checkItemForRecipe(recipeItems)
        if isFoundItems then
            ItemConveyor.pushItemFromStorage(turtleP, recipeItems)
        else
            return
        end

        rednet.send(idTurtl, "craft")
        local senderID, command = rednet.receive()
        
        if command == "Done" then
            if type == "Res" then
                ItemConveyor.pullItemInBufer(section, turtleP)
            end
            ItemConveyor.pullItemInStorage(section, turtleP)
        end

    elseif section == "Для машинок" then

        -- Проверяем наличие всех предметов для крафта
        isFoundItems = ItemConveyor.checkItemForRecipe(recipeItems)
        -- Проверяем наличие всех жидкостей для крафта
        isFoundFluids = FluidPump.checkFluidsForRecipe(recipeFluids)

        if isFoundItems and isFoundFluids then
            ItemConveyor.pushItemFromStorage(machineName, recipeItems)
            for _, fluids in pairs(recipeFluids) do
                FluidPump.pullFluidInMachine(fluids.name, fluids.count, machineName)
            end
            objectMachine.gtceuSetCircuit(circuitMachine)
        else
            return
        end

        -- Процесс крафта
        while objectMachine.getProgress() == 0 do
            sleep(0.1)
        end

        while objectMachine.getProgress() > 0 do
            local progress = objectMachine.getProgress()
            local maxProgress = objectMachine.getMaxProgress()

            print("Прогресс: " .. progress .. "/" .. maxProgress)
            sleep(0.1)
        end

        -- Результат крафта. Если крафт конечен, результат будет в буфере, если нет, то в хранилище
        -- Житкость всегда перемещяется в хранилище 
        if type == "Res" then
            if isFoundItems then
                ItemConveyor.pullItemInBufer(section, machineName)
            end
        end

        ItemConveyor.pullItemInStorage(section, machineName)

        local Object = peripheral.wrap(machineName)
        local tanks = Object.tanks()
        for i, tank in pairs(tanks) do
            print(tank.name) 
            FluidPump.pushFluidFromMachine(tank.name, Object)
        end
    end
end

return M