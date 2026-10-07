local M = {}
local recipeDir = "/data"
local recipeFile = fs.combine(recipeDir, "recipes")

function M.saveRecipe(section, name, tag, machineName, items, circuitMachine)
    local recipes = {}

    if fs.exists(recipeFile) then
        local file = fs.open(recipeFile, "r")
        recipes = textutils.unserialize(file.readAll()) or {}
        file.close()
    end

    if not recipes[section] then
        recipes[section] = {}
    end

    if section == "Для черепашки" then
        recipes[section][name] = {
            name = tag,
            recipe = items
        }
    else
        recipes[section][name] = {
            name = tag,
            machine = machineName,
            recipe = items,
            circuitMachine = circuitMachine
        }
    end

    local file = fs.open(recipeFile, "w")
    file.write(textutils.serialize(recipes))
    file.close()
end

function M.loadRecipes()
    if not fs.exists(recipeFile) then
        return {}
    end

    local file = fs.open(recipeFile, "r")
    local recipes = textutils.unserialize(file.readAll())
    file.close()

    return recipes or {}
end

return M