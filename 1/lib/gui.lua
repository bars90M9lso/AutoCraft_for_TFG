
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
    fill(1, LOG_Y1, w, LOG_Y1, COLOR.panel)

    text(2, LOG_Y1, " STATUS / LOG", COLOR.text)

    fill(1, LOG_Y1 + 1, w, h, COLOR.background)

    local y = LOG_Y1 + 1

    for _, log in ipairs(logs) do
        if y > h then
            break
        end

        local message = log.text

        if #message > w - 4 then
            message = message:sub(1, w - 4)
        end

        text(2, y, "> " .. message, log.color)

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
    fill(RIGHT_X, 1, w, LOG_Y1 - 1, COLOR.panel)

    fill(RIGHT_X, 1, w, 3, COLOR.title)

    centeredText(
        RIGHT_X,
        w,
        2,
        "MENU",
        colors.white
    )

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
    fill(MAIN_X1, 1, MAIN_X2, 2, COLOR.title)

    text(2, 1, "GTCEu CONTROL", colors.white)
    text(2, 2, currentPage, colors.white)
end

-- =========================================================
-- РЕЦЕПТЫ
-- =========================================================

local recipes = saveRecipe.loadRecipes()

local selectedRecipe = nil
local quantityButtons = {}

local quantityOptions = {1, 2, 5, 10}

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

table.sort(flatRecipes, function(a, b)
    return a.name < b.name
end)

-- =========================================================
-- ОТРИСОВКА СПИСКА РЕЦЕПТОВ
-- =========================================================

local function drawRecipes()
    fill(
        MAIN_X1,
        CONTENT_Y1,
        MAIN_X2,
        CONTENT_Y2,
        COLOR.background
    )

    local startY = CONTENT_Y1 + 1
    local rowHeight = 1
    local rowSpacing = 1

    for i, recipe in ipairs(flatRecipes) do
        local y1 = startY + (i - 1) * (rowHeight + rowSpacing)
        local y2 = y1 + rowHeight - 1

        if y2 <= CONTENT_Y2 then
            button(
                MAIN_X1 + 1,
                y1,
                MAIN_X2 - 1,
                y2,
                recipe.name,
                COLOR.button,
                colors.white
            )
        end
    end
end

-- =========================================================
-- МЕНЮ ВЫБОРА КОЛИЧЕСТВА
-- =========================================================

local function drawQuantityMenu()
    fill(
        MAIN_X1,
        CONTENT_Y1,
        MAIN_X2,
        CONTENT_Y2,
        COLOR.background
    )

    quantityButtons = {}

    centeredText(
        MAIN_X1,
        MAIN_X2,
        CONTENT_Y1 + 1,
        selectedRecipe.name,
        COLOR.warning
    )

    centeredText(
        MAIN_X1,
        MAIN_X2,
        CONTENT_Y1 + 2,
        "Количество крафта:",
        COLOR.text
    )

    local areaWidth = MAIN_X2 - MAIN_X1 + 1

    local buttonWidth = math.floor((areaWidth - 5) / 2)
    local buttonHeight = 3

    local startX = MAIN_X1 + 2
    local startY = CONTENT_Y1 + 4

    for i, count in ipairs(quantityOptions) do
        local column = (i - 1) % 2
        local row = math.floor((i - 1) / 2)

        local x1 = startX + column * (buttonWidth + 1)
        local y1 = startY + row * (buttonHeight + 1)

        local x2 = x1 + buttonWidth - 1
        local y2 = y1 + buttonHeight - 1

        button(
            x1,
            y1,
            x2,
            y2,
            count .. "x",
            COLOR.button,
            colors.white
        )

        quantityButtons[i] = {
            count = count,
            x1 = x1,
            y1 = y1,
            x2 = x2,
            y2 = y2
        }
    end

    local backY = startY + 2 * (buttonHeight + 1)

    button(
        MAIN_X1 + 2,
        backY,
        MAIN_X2 - 2,
        backY + 2,
        "Назад",
        COLOR.error,
        colors.white
    )
end

-- =========================================================
-- ПОЛНАЯ ОТРИСОВКА
-- =========================================================

local function draw()
    monitor.setBackgroundColor(COLOR.background)
    monitor.setTextColor(COLOR.text)
    monitor.clear()

    drawHeader()

    if selectedRecipe then
        drawQuantityMenu()
    else
        drawRecipes()
    end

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
    for _, menu in ipairs(menuButtons) do
        if isInside(
            x,
            y,
            RIGHT_X + 1,
            menu.y1,
            w - 1,
            menu.y2
        ) then

            currentPage = menu.text

            local sucseful = false

            if currentPage == "AddCraftM" then
                sucseful = autoCraft.addCraftM()
            elseif currentPage == "AddCraftV" then
                sucseful = autoCraft.addCraftV()
            elseif currentPage == "Pump" then
                sucseful = fluidPump.pushFluidInStorage()
            elseif currentPage == "AutoCraft" then
                sucseful = true
            end

            if sucseful then
                status("Открыта страница: " .. menu.text)
            end

            draw()

            return menu.id
        end
    end

    return nil
end

-- =========================================================
-- ОБРАБОТКА ВЫБОРА РЕЦЕПТА
-- =========================================================

local function handleRecipe(x, y)
    local startY = CONTENT_Y1 + 1
    local rowHeight = 2

    for i, recipe in ipairs(flatRecipes) do
        local y1 = startY + (i - 1) * rowHeight
        local y2 = y1 + rowHeight - 1

        if y2 <= CONTENT_Y2 then
            if isInside(
                x,
                y,
                MAIN_X1 + 1,
                y1,
                MAIN_X2 - 1,
                y2
            ) then

                selectedRecipe = recipe

                status("Выбран рецепт: " .. recipe.name)

                return
            end
        end
    end
end

-- =========================================================
-- ОБРАБОТКА ВЫБОРА КОЛИЧЕСТВА
-- =========================================================

local function handleQuantityMenu(x, y)
    
    if not selectedRecipe then
        return
    end

    for _, btn in ipairs(quantityButtons) do
        if isInside(
            x,
            y,
            btn.x1,
            btn.y1,
            btn.x2,
            btn.y2
        ) then

            local countItems = btn.count

            status(
                "Крафт " .. selectedRecipe.name ..
                " x" .. countItems
            )

            local result = autoCraft.CraftRes(
                selectedRecipe,
                countItems,
                "Res"
            )

            if result then
                success("Крафт завершён")
            else
                error("Ошибка крафта")
            end

            selectedRecipe = nil

            return
        end
    end

    -- Кнопка Назад

    local buttonHeight = 3
    local startY = CONTENT_Y1 + 4

    local backY = startY + 2 * (buttonHeight + 1)

    if isInside(
        x, y,
        MAIN_X1 + 2,
        backY,
        MAIN_X2 - 2,
        backY + 2
    ) then
        status("Нажата кнопка Назад")
        selectedRecipe = nil
    end
end

-- =========================================================
-- ЗАПУСК
-- =========================================================

status("Система готова")
draw()

-- =========================================================
-- EVENT LOOP
-- =========================================================

while true do
    local event, side, x, y = os.pullEvent()

    if event == "monitor_touch" then

        local menu = handleMenu(x, y)

        if not menu then
            if selectedRecipe then
                handleQuantityMenu(x, y)
            else
                handleRecipe(x, y)
            end
        end

        draw()
    end
end
