local monitorObj = peripheral.wrap("left")
local turtleName = "turtle_0"
local turtleObj = peripheral.wrap(turtleName)
local bufferObj = peripheral.wrap("gtceu:wood_crate_0")

return 
{
    monitor = monitorObj,
    turtleP = turtleName,
    turtle = turtleObj,
    idTurtl = 2,
    buferS = bufferObj,
    
    storage = {
        "create:item_vault_0",
        "create:item_vault_1",
        "create:item_vault_2"
    },
     
    homeTank = { 
        "gtceu:lv_super_tank_25",
        "gtceu:lv_super_tank_13",
        "gtceu:lv_super_tank_26",
        "gtceu:lv_super_tank_27"
    },

    buferSlots = {
        4,  5,   6,
        13, 14, 15, 
        22, 23, 24
    },
    
    craftSlotsTurtle = {
        2, 3, 4,
        6, 7, 8,
        10, 11, 12
    },
    
    craftSlotsMachine = {
        1, 2, 3,
        4, 5, 6,
        7, 8, 9
    }
}
