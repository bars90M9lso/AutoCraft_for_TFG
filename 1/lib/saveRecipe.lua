local M = {}
local recipeDir = "/data"
local recipeFile = fs.combine(recipeDir, "recipes")

function M.saveRecipe(section, name, tag, tagCount, machineName, items, circuitMachine)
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
            count = tagCount,
            recipe = items
        }
    else
        recipes[section][name] = {
            name = tag,
            count = tagCount,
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

function M.findRecipeByResult(itemName)
    local recipes = M.loadRecipes()
    local foundRecipes = {}

    for sectionName, sectionRecipes in pairs(recipes) do
        for recipeName, recipeData in pairs(sectionRecipes) do

            if recipeData.name == itemName then
                table.insert(foundRecipes, {
                    section = sectionName,
                    name = recipeName,
                    data = recipeData
                })
            end

        end
    end

    return foundRecipes
end

return M