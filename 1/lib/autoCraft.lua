--local gui = require("gui")
local config = require("/config")
local saveRecipe = require("saveRecipe")
local FluidPump = require("fluidPump")
local ItemConveyor = require("ItemConveyor")
local info = require("InitialInfo").getInitialInfo()

local M = {}

local monitor = config.monitor

local buferS = config.buferS
local storage = config.storage
local buferSlots = config.buferSlots
local turtleP = config.turtleP
local idTurtl = config.idTurtl


local function preliminarySavingRecipe(section)
    local craftSlotsTurtle = config.craftSlotsTurtle
    local recipe = {}

    if section == "Для машинок" then
        recipe = {items = {}, fluids = {}}
    end

    print("Введите предметы исключеия")
    for j, slot in ipairs(buferSlots) do
        local items = buferS.getItemDetail(slot)
        if items then
            print(j .. " - " .. items.name)
        end
    end

    local choice = tonumber(read())

    for i, storageSlot in ipairs(buferSlots) do
        local item = buferS.getItemDetail(storageSlot)
        
        if item then
            if section == "Для черепашки" then
                recipe[craftSlotsTurtle[i]] = {name = item.name,  count = item.count}
            else
                if choice ~= i then
                    recipe.items[i] = {name = item.name,  count = item.count, excep = false}
                else
                    recipe.items[i] = {name = item.name,  count = item.count, excep = true}
                end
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

   -- gui.status("Процесс добавление. Зайдите в консоль пк")

    term.redirect(term.native())
    print("Положите рецепт и назовите рецепта: ")
    local recipeName = read()

    if recipeName == "" then
        print("Название не введено")
        return false
    end

    print("Какую использовать интегральную схему? по умлочанию = 0 ")
    local circuitMachine = tonumber(read())
    if circuitMachine == nil then circuitMachine = 0 
    elseif circuitMachine > 30 or circuitMachine < 0 or circuitMachine % 1 ~= 0 then
        print("Введите неверное число число")
        return false
    end

    print("В крафте используется житкость? y/n: ")
    local fluidFlag = read()
    local fluidCount = 0
    local fluidStorage = {}
    local fluidRecipe = {}
    local countResFluids = 1000 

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
    local machine = peripheral.wrap(machineName)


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
    while machine.getProgress() > 0 do
        local progress = machine.getProgress()
        local maxProgress = machine.getMaxProgress()

        print("Прогресс: " .. progress .. "/" .. maxProgress)
        sleep(0.1)
    end
    sleep(0.1)

    ItemConveyor.pullItemInBufer(section, machineName)
    ItemConveyor.pullItemInStorage(section, machineName)

    print("Сохранить рецепт? (y/n)")
    local isSave = read()
    term.redirect(monitor)
    
    local resItems = {} 
    local resFluids = {}
    
    if fluidFlag == "y" then
        local tanksMachine = machine.tanks()
        for i, tank in pairs(tanksMachine) do
            table.insert(resFluids, {name = tank.name, count = tank.amount})
        end
        FluidPump.pushFluidFromMachine(machine)
    end
    
    for i, storageSlot in ipairs(buferSlots) do
        local item = buferS.getItemDetail(storageSlot)
        
        if item then
            resItems[i] = {name = item.name,  count = item.count}
        else
            break
        end
    end
    
    local result = {items = resItems, fluids = resFluids}

    if isSave == "y" then
        saveRecipe.saveRecipe(section, recipeName, result, machineName, recipe, circuitMachine)
        print("Рецепт сохранён: " .. recipeName)
    else
        return false
    end
end

function M.addCraftV()
    local section = "Для черепашки"

   -- gui.status("Процесс добавление. Зайдите в консоль пк")

    term.redirect(term.native())
    print("Положите рецепт и назовите рецепта: ")
    local recipeName = read()
    term.redirect(monitor)

    if recipeName == "" then
        print("Название не введено")
        return false
    end

    local recipe = preliminarySavingRecipe(section)
    ItemConveyor.pushItemFromBufer(section, turtleP)

    rednet.send(idTurtl, "craft")
    local senderID, command = rednet.receive()
    
    if command == "Done" then

        ItemConveyor.pullItemInStorage(section, turtleP)
        ItemConveyor.pullItemInBufer(section, turtleP)

        local res = buferS.getItemDetail(14)
        
        local resItems = {name = resItems.name,  count = resItems.count}
        local resFluids = {}
        local result = {items = resItems, fluids = resFluids}

        print("Сохранить рецепт? (y/n)")
        term.redirect(term.native())
        local isSave = read()
        term.redirect(monitor)

        if isSave == "y" then
            saveRecipe.saveRecipe(section, recipeName, result, nil, recipe, nil)
            print("Рецепт сохранён: " .. recipeName)
        else
            return false
        end
    end
end

local function hasRemainingItems(recipeItems, recipeFluids)
    for _, item in ipairs(recipeItems) do
        if not item.excep and item.count > 0 then
            return true
        end
    end

    for _, fluid in ipairs(recipeFluids) do
        if fluid.count > 0 then
            return true
        end
    end

    return false
end

function M.CraftRes(recipe, countItems, type)
    -- Информация о рецепте
    local section = recipe.section
    local machineName = recipe.data.machine
    local objectMachine = peripheral.wrap(machineName)
    local circuitMachine = recipe.data.circuitMachine
    local tanksMachine = objectMachine.tanks()

    local recipeItems = {}
    local recipeFluids = {}
    local resItems = recipe.data.result.items
    local resCountItems = 0
    local resFluids = recipe.data.result.fluids
    local resCountFluids = 0
    local craftCount = 0 

    if #resItems > 0 then resCountItems = recipe.data.result.items[1].count end
    if #resFluids > 0 then resCountFluids = recipe.data.result.fluids[1].count end
        
    if resCountItems > 0 then craftCount = math.ceil(countItems / resCountItems) 
    else craftCount = countItems end

    -- Копирование количества интегрентов
    for i, item in ipairs(recipe.data.recipe.items) do
        recipeItems[i] = {
            name = item.name,
            count = item.count,
            excep = item.excep
        }
    end
    
    for i, fluid in ipairs(recipe.data.recipe.fluids) do
        recipeFluids[i] = {
            name = fluid.name,
            count = fluid.count
        }
    end

    -- Изменение количесва предметов в зависимости от запроса 
    if countItems ~= 1 then
        -- Изменение базового количества интегриентов 
        for _, itemName in pairs(recipeItems) do
            if not itemName.excep then
                itemName.count = itemName.count * craftCount    
            end
        end

        for _, fluidName in ipairs(recipeFluids) do
            fluidName.count = fluidName.count * craftCount
        end
    end
    
    -- Проверка на наличие предметов в хранилище
    local isItems, missingCountItems = ItemConveyor.checkItemForRecipe(recipeItems)
    while isItems ~= nil do
        local missingRecipe = saveRecipe.findRecipeByResult(isItems)

        if #missingRecipe == 0 then 
            print("Рецепта ".. isItems .. " не существует")
            return false
        end

        local missingData = missingRecipe[1].data
        local missingCountRes

        if #missingData.result.items > 0 then
            missingCountRes = missingData.result.items[1].count
        else
            missingCountRes = missingData.result.fluids[1].count
        end

        if M.CraftRes(missingRecipe[1], missingCountItems, "notRes") == false then return false end
        isItems, missingCountItems = ItemConveyor.checkItemForRecipe(recipeItems)
    end
 
    -- Проверка на наличие житкости в хранилище
    local isFluids, missingCountItems = FluidPump.checkFluidsForRecipe(recipeFluids)
    while isFluids ~= nil do
        local missingRecipe = saveRecipe.findRecipeByResult(isFluids)

        if #missingRecipe == 0 then 
            print("Рецепта ".. isFluids .. " не существует")
            return false
        end

        local missingData = missingRecipe[1].data
        local missingCountRes

        if #missingData.result.items > 0 then
            missingCountRes = missingData.result.items[1].count
        else
            missingCountRes = missingData.result.fluids[1].count
        end

        local craftCount = math.ceil(missingCountItems / missingCountRes)

        if M.CraftRes(missingRecipe[1], craftCount, "notRes") == false then return false end
        isFluids, missingCountItems = FluidPump.checkFluidsForRecipe(recipeFluids)
    end
    
    -- Процесс крафта для черепшки
    if section == "Для черепашки" then
        -- Перемещение всех предметов в черепашку
        ItemConveyor.pushItemFromStorage(turtleP, recipeItems)

        -- Отправка команды крафта
        rednet.send(idTurtl, "craft")
        -- Получение ответа после крафта
        local senderID, command = rednet.receive()
        
        -- Если крафт успешный и конечный результат,
        -- То отправляем предмет в буфер, иначе в хранилище
        if command == "Done" then
            if type == "Res" then
                ItemConveyor.pullItemInBufer(section, turtleP)
            end
            ItemConveyor.pullItemInStorage(section, turtleP)
        end

    -- Процесс крафта для машинок
    elseif section == "Для машинок" then
    
        while hasRemainingItems(recipeItems, recipeFluids) do
            -- Перемещение элементов крафтов
            recipeItems = ItemConveyor.pushItemFromStorage(machineName, recipeItems)
            objectMachine.gtceuSetCircuit(circuitMachine)
            if #recipeFluids > 0 then
                recipeFluids = FluidPump.pullFluidInMachine(recipeFluids, machineName)
            end
            
            -- Процесс крафта
            while objectMachine.getProgress() == 0 do
                sleep(0.05)
            end

            for i = 1, craftCount do
                print("Крафт: " .. i .. "/" .. craftCount)
                while true do
                    local progress = objectMachine.getProgress()
                    local maxProgress = objectMachine.getMaxProgress()

                    print("Прогресс: " .. progress .. "/" .. maxProgress)
                    sleep(0.05)

                    if progress == 0 then
                        break
                    end
                end
            end
            
            -- Если крафт успешный и конечный результат,
            -- То отправляем предмет в буфер, иначе в хранилище
            -- Житкость всегда перемещяется в хранилище 
            if type == "Res" then
                ItemConveyor.pullItemInBufer(section, machineName)
            end
            ItemConveyor.pullItemInStorage(section, machineName)
            FluidPump.pushFluidFromMachine(objectMachine)

        end    
    end

    return true
end

return M