local config = require("/config")
local info = require("InitialInfo").getInitialInfo()

local M = {}

local storageInfo = info.storageInfo

local buferS = config.buferS
local storage = config.storage

local turtleP = config.turtleP
local idTurtl = config.idTurtl
local turtle = config.turtle
rednet.open("back")

local buferSlots = config.buferSlots
local craftSlotsTurtle = config.craftSlotsTurtle
local craftSlotsMachine = config.craftSlotsMachine

local function sizeStorage()
    for _, size in ipairs(storageInfo) do
        
    end
end

function M.checkItemForRecipe(recipeItems)
    local isfound = true    
    for i, itemName in pairs(recipeItems) do 
        local found = false           
        for _, storage in ipairs(storageInfo) do
            local items = storage.object.list()
                
            for storageSlot, item in pairs(items) do
                if item.name == itemName.name then
                    local count = itemName.count
                    if count > 0 then found = true break end
                end
            end
            if found then break end
        end
        if not found then print("Не найден предмет: " .. itemName.name) isfound = false end
    end
    return isfound
end

function M.pushItemFromStorage(machineName, recipeItems)
    for i, itemName in pairs(recipeItems) do 
        local found = false           
        for _, storage in ipairs(storageInfo) do
            local items = storage.object.list()
                
            for storageSlot, item in pairs(items) do
                if item.name == itemName.name then
                    local count = itemName.count
                    local moved = storage.object.pushItems(machineName, storageSlot, count, i)
                    if moved > 0 then found = true break end
                end
            end
            if found then break end
        end
        if not found then print("Не найден предмет: " .. itemName.name) return end
    end
end

function M.pullItemInStorage(section, machineName)
    if section == "Для черепашки" then

        for _, storage in ipairs(storageInfo) do
            local moved = storage.object.pullItems(machineName, 1, nil)
            if moved > 0 then break end 
        end

        for _, slot in ipairs(craftSlotsTurtle) do
            for _, storage in ipairs(storageInfo) do
                local moved = storage.object.pullItems(machineName, slot, nil)
                if moved > 0 then break end
            end    
        end

    else
        local object = peripheral.wrap(machineName)
        for slot = 1, object.size() do
            local item = object.getItemDetail(slot)

            if item then
                for _, storage in ipairs(storageInfo) do
                    --local moved = object.pushItems(storage.name, slot, nil)
                    local moved = object.gtceuTransfer(slot, nil, storage.name)
                    if moved > 0 then break end
                end
            end
        end
    end
end

function M.pushItemFromBufer(section, machineName)
    
    for i, storageSlot in ipairs(buferSlots) do
        local item = buferS.getItemDetail(storageSlot)
        
        if item then
            if section == "Для черепашки" then
                buferS.pushItems(machineName, storageSlot, nil, craftSlotsTurtle[i])
            else
                buferS.pushItems(machineName, storageSlot, nil, i)
            end
        end
    end
end

function M.pullItemInBufer(section, machineName)
    if section == "Для черепашки" then
        buferS.pullItems(machineName, 1, nil, 14) 
        return
    else
        local object = peripheral.wrap(machineName)
        local items = object.list()
        for slot, item in pairs(items) do
            buferS.pullItems(machineName, slot, nil, 14) 
        end
        return
    end
end

return M
