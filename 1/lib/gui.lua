local config = require("/config")
local saveRecipe = require("saveRecipe")
local autoCraft = require("autoCraft")
local fluidPump = require("fluidPump")

local monitor = config.monitor
assert(monitor, "Монитор не найден!")

monitor.setTextScale(0.5)

local w, h = monitor.getSize()

-- =========================================================
-- НАСТРОЙКИ
-- =========================================================

local RIGHT_WIDTH = 15
local LOG_HEIGHT = 8

local RIGHT_X = w - RIGHT_WIDTH + 1
local MAIN_X1 = 1
local MAIN_X2 = RIGHT_X - 1

local LOG_Y1 = h - LOG_HEIGHT + 1
local CONTENT_Y1 = 3
local CONTENT_Y2 = LOG_Y1 - 1


-- =========================================================
-- ЦВЕТА
-- =========================================================

local COLOR = {
    background = colors.black,
    panel = colors.gray,
    panelDark = colors.lightGray,

    title = colors.blue,

    button = colors.blue,
    buttonActive = colors.lightBlue,

    success = colors.lime,
    error = colors.red,
    warning = colors.yellow,

    text = colors.white,
    textDark = colors.black
}


-- =========================================================
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- =========================================================

local function clearLine(y, x1, x2)
    monitor.setBackgroundColor(COLOR.background)
    monitor.setCursorPos(x1, y)

    monitor.write(string.rep(" ", x2 - x1 + 1))
end


local function fill(x1, y1, x2, y2, color)
    monitor.setBackgroundColor(color)

    local line = string.rep(" ", x2 - x1 + 1)

    for y = y1, y2 do
        monitor.setCursorPos(x1, y)
        monitor.write(line)
    end
end


local function text(x, y, value, color, bg)
    monitor.setCursorPos(x, y)

    if bg then
        monitor.setBackgroundColor(bg)
    end

    monitor.setTextColor(color or COLOR.text)
    monitor.write(tostring(value))
end


local function centeredText(x1, x2, y, value, color)
    value = tostring(value)

    if #value > x2 - x1 + 1 then
        value = value:sub(1, x2 - x1 + 1)
    end

    local x = x1 + math.floor((x2 - x1 + 1 - #value) / 2)

    text(x, y, value, color)
end


local function button(x1, y1, x2, y2, label, bg, fg)
    fill(x1, y1, x2, y2, bg)

    local height = y2 - y1 + 1
    local centerY = y1 + math.floor(height / 2)

    centeredText(
        x1,
        x2,
        centerY,
        label,
        fg or COLOR.text
    )
end


-- =========================================================
-- ЛОГ
-- =========================================================

local logs = {}


local function addLog(message, color)
    table.insert(logs, {
        text = tostring(message),
        color = color or COLOR.text
    })

    -- Ограничиваем количество сообщений
    while #logs > LOG_HEIGHT - 2 do
        table.remove(logs, 1)
    end
end


function status(message)
    addLog(message, COLOR.text)
end


function success(message)
    addLog(message, COLOR.success)
end


function warning(message)
    addLog(message, COLOR.warning)
end


function error(message)
    addLog(message, COLOR.error)
end


local function drawLog()
    -- Заголовок
    fill(
        1,
        LOG_Y1,
        w,
        LOG_Y1,
        COLOR.panel
    )

    text(
        2,
        LOG_Y1,
        " STATUS / LOG",
        COLOR.text
    )

    -- Фон
    fill(
        1,
        LOG_Y1 + 1,
        w,
        h,
        COLOR.background
    )

    -- Сообщения
    local y = LOG_Y1 + 1

    for _, log in ipairs(logs) do
        if y > h then
            break
        end

        local message = log.text

        -- Обрезаем слишком длинные сообщения
        if #message > w - 4 then
            message = message:sub(1, w - 4)
        end

        text(
            2,
            y,
            "> " .. message,
            log.color
        )

        y = y + 1
    end
end


-- =========================================================
-- ПРАВАЯ ПАНЕЛЬ
-- =========================================================

local menuButtons = {
    {
        id = "autocraft",
        text = "AutoCraft",
        color = colors.blue
    },

    {
        id = "addcraftm",
        text = "AddCraftM",
        color = colors.orange
    },

    {
        id = "addcraftv",
        text = "AddCraftV",
        color = colors.green
    },

    {
        id = "pump",
        text = "Pump",
        color = colors.blue
    }
}


local function drawMenu()
    -- Панель
    fill(
        RIGHT_X,
        1,
        w,
        LOG_Y1 - 1,
        COLOR.panel
    )

    -- Заголовок
    fill(
        RIGHT_X,
        1,
        w,
        3,
        COLOR.title
    )

    centeredText(
        RIGHT_X,
        w,
        2,
        "MENU",
        colors.white
    )

    -- Кнопки
    local buttonHeight = 5
    local gap = 1

    local y = 5

    for _, menu in ipairs(menuButtons) do

        button(
            RIGHT_X + 1,
            y,
            w - 1,
            y + buttonHeight - 1,
            menu.text,
            menu.color,
            colors.white
        )

        menu.y1 = y
        menu.y2 = y + buttonHeight - 1

        y = y + buttonHeight + gap
    end
end


-- =========================================================
-- ЗАГОЛОВОК
-- =========================================================

local currentPage = "AutoCraft"


local function drawHeader()
    fill(
        MAIN_X1,
        1,
        MAIN_X2,
        2,
        COLOR.title
    )

    text(
        2,
        1,
        "GTCEu CONTROL",
        colors.white
    )

    text(
        2,
        2,
        currentPage,
        colors.white
    )
end


-- =========================================================
-- ОСНОВНАЯ ОБЛАСТЬ
-- =========================================================

local recipes = saveRecipe.loadRecipes()


local function drawRecipes()
    -- Очистить рабочую область
    fill(MAIN_X1, CONTENT_Y1, MAIN_X2, CONTENT_Y2, COLOR.background)
    local areaWidth = MAIN_X2 - MAIN_X1 + 1

    local columns = 2
    local gap = 2

    local buttonWidth = math.floor(
        (areaWidth - gap) / columns
    )

    local buttonHeight = 4

    local startX = MAIN_X1 + 2
    local startY = CONTENT_Y1 + 2

    local flatRecipes = {}
    for sectionName, sectionRecipes in pairs(recipes) do
        for recipeName, recipeData in pairs(sectionRecipes) do
            -- Сохраняем имя рецепта, чтобы функция button могла его отобразить
            table.insert(flatRecipes, recipeName) 
        end
    end

    local areaWidth = MAIN_X2 - MAIN_X1 + 1
    local columns = 2
    local gap = 2

    local buttonWidth = math.floor(
        (areaWidth - gap) / columns
    )
    local buttonHeight = 4

    local startX = MAIN_X1 + 2
    local startY = CONTENT_Y1 + 2

    -- 2. ТЕПЕРЬ ОБХОДИМ НАШ НОВЫЙ СПИСОК ЧЕРЕЗ IPAIRS
    for i, recipe in ipairs(flatRecipes) do

        local column = (i - 1) % columns
        local row = math.floor((i - 1) / columns)

        local x1 = startX + column * (buttonWidth + gap)
        local y1 = startY + row * (buttonHeight + 1)

        local x2 = x1 + buttonWidth - 1
        local y2 = y1 + buttonHeight - 1

        -- Не выходим за рабочую область
        if y2 <= CONTENT_Y2 then
            -- Ограничиваем длину текста, чтобы не вылезал за границы кнопки
            local displayName = recipe
            if #displayName > (buttonWidth - 2) then
                displayName = displayName:sub(1, buttonWidth - 2)
            end

            button(
                x1,
                y1,
                x2,
                y2,
                displayName, -- Передаем строку-название рецепта
                COLOR.button,
                colors.white
            )
        end
    end
end


-- =========================================================
-- ПОЛНАЯ ОТРИСОВКА
-- =========================================================

local function draw()
    monitor.setBackgroundColor(COLOR.background)
    monitor.clear()

    drawRecipes()
    drawMenu()
    drawLog()
end


-- =========================================================
-- ПРОВЕРКА ПОПАДАНИЯ В КНОПКУ
-- =========================================================

local function isInside(x, y, x1, y1, x2, y2)
    return (
        x >= x1 and
        x <= x2 and
        y >= y1 and
        y <= y2
    )
end


-- =========================================================
-- ОБРАБОТКА МЕНЮ
-- =========================================================

local function handleMenu(x, y)
    local sucseful
    for _, menu in ipairs(menuButtons) do

        if isInside(x, y, RIGHT_X + 1, menu.y1, w - 1, menu.y2
        ) then

            currentPage = menu.text

            if currentPage == "AddCraftM" then
                sucseful = autoCraft.addCraftM()
            end
            if currentPage == "AddCraftV" then
                sucseful = autoCraft.addCraftV()

            end
            if currentPage == "Pump" then
                sucseful = fluidPump.pushFluidInStorage()

            end
            
            if sucseful == true then
                status("Открыта страница: " .. menu.text)
            end
            draw()

            return menu.id
        end
    end

    return nil
end


-- =========================================================
-- ОБРАБОТКА РЕЦЕПТОВ
-- =========================================================

local function handleRecipe(x, y)

    local flatRecipes = {}
    for sectionName, sectionRecipes in pairs(recipes) do
        for recipeName, recipeData in pairs(sectionRecipes) do
            table.insert(flatRecipes, {
                section = sectionName,
                name = recipeName,
                data = recipeData
            })
        end
    end

    local areaWidth = MAIN_X2 - MAIN_X1 + 1

    local columns = 2
    local gap = 2

    local buttonWidth = math.floor(
        (areaWidth - gap) / columns
    )

    local buttonHeight = 4

    local startX = MAIN_X1 + 2
    local startY = CONTENT_Y1 + 2

    for i, recipeObj in ipairs(flatRecipes) do

        local column = (i - 1) % columns
        local row = math.floor((i - 1) / columns)

        local x1 = startX + column * (buttonWidth + gap)
        local y1 = startY + row * (buttonHeight + 1)

        local x2 = x1 + buttonWidth - 1
        local y2 = y1 + buttonHeight - 1

        if y2 <= CONTENT_Y2 then

            if isInside(x, y, x1, y1, x2, y2
            ) then

                status("Запуск рецепта: " .. tostring(recipeObj.name))

                autoCraft.CraftRes(recipeObj, "Res")
                draw()

                return recipeObj
            end
        end
    end

    return nil
end


-- =========================================================
-- ЗАПУСК
-- =========================================================

draw()

status("Система готова")
draw()


-- =========================================================
-- EVENT LOOP
-- =========================================================

while true do

    local event, side, x, y = os.pullEvent()

    if event == "monitor_touch" then

        -- Сначала проверяем правое меню
        local menu = handleMenu(x, y)

        -- Если это не меню — проверяем рецепты
        if not menu then
            handleRecipe(x, y)
        end

        draw()
    end
end


--[[
local function drawMenu()
    monitor.clear()

    local recipes = saveRecipe.loadRecipes()
    local recipeButtons = {}

    local y = 1

    for sectionName, sectionRecipes in pairs(recipes) do

        -- Заголовок раздела
        monitor.setCursorPos(1, y)
        monitor.write("[" .. sectionName .. "]")

        y = y + 1

        -- Рецепты внутри раздела
        for recipeName, recipeData in pairs(sectionRecipes) do

            monitor.setCursorPos(3, y)

            local displayName = recipeName

            if #displayName > 35 then
                displayName = displayName:sub(1, 35)
            end

            monitor.write(displayName)

            -- Запоминаем рецепт
            recipeButtons[y] = {
                section = sectionName,
                name = recipeName,
                data = recipeData
            }

            y = y + 1

            if y > 50 then
                break
            end
        end

        -- Пустая строка между разделами
        y = y + 1

        if y > 50 then
            break
        end
    end

    -- Кнопки справа
    monitor.setCursorPos(40, 1)
    monitor.write("[ addCraftV ]")

    monitor.setCursorPos(40, 10)
    monitor.write("[ craftM ]")

    return recipeButtons
end

term.redirect(monitor)
local recipeButtons = drawMenu()

while true do
    local event, side, x, y = os.pullEvent("monitor_touch")

    -- Нажатие на рецепт слева
    if recipeButtons[y] and x < 40 then

        local selectedRecipe = recipeButtons[y]

        monitor.clear()

        monitor.setCursorPos(1, 1)
        monitor.write("Крафт: " .. selectedRecipe.name)

        CraftRes(selectedRecipe)

        sleep(1)

        recipeButtons = drawMenu()
    end

    -- addCraftV
    if x >= 40 and x <= 52 and y >= 1 and y <= 3 then
        monitor.clear()
        rednet.open("back")
        addCraftV()

        print("Готово!")

        sleep(1)

        drawMenu()
    end

    -- craftM
    if x >= 40 and x <= 52 and y >= 10 and y <= 12 then

        monitor.clear()
        addCraftM()
        print("Готово!")
        sleep(1)
        drawMenu()

    end
end

]]