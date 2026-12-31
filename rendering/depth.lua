local drawTileRegion = require "rendering/tile-region"
local shrineRegistry = require "shrine"
local graphics = require "graphics"

local M = {}

function M.attach(game_data)
    local map = game_data.map
    local depthLayer = map:addCustomLayer("depth-render")

    function depthLayer:draw()
        local items = {}

        for _, prop in ipairs(game_data.props) do
            local currentProp = prop
            items[#items + 1] = {
                sortY = currentProp.y + 20,
                draw = function()
                    graphics.setColor(graphics.colors.neutral)
                    drawTileRegion({-4, 2}, {-2, 2}, map.layers["trees"], currentProp, map)
                end,
            }
        end

        for _, shrine in ipairs(game_data.shrines) do
            local currentShrine = shrine
            local sortY = currentShrine.y + 30
            items[#items + 1] = {
                sortY = sortY,
                draw = function()
                    graphics.setColor(graphics.colors.neutral)
                    shrineRegistry.drawShrine(currentShrine, game_data)
                end,
            }
        end

        for _, base in ipairs(game_data.bases) do
            local currentBase = base
            local sortY = currentBase.y - 20
            items[#items + 1] = {
                sortY = sortY,
                draw = function()
                    graphics.setColor(graphics.colors.neutral)
                    shrineRegistry.drawBase(currentBase, game_data)
                end,
            }
        end

        for _, dood in ipairs(game_data.doods) do
            local currentDood = dood
            local spriteHeight = currentDood.animation[currentDood.dir]:getDimensions()
            currentDood.sortY = currentDood.y + spriteHeight * currentDood.scale

            items[#items + 1] = {
                sortY = currentDood.sortY,
                draw = function()
                    if currentDood.insideSelectionBox then
                        graphics.setColor(graphics.colors.dimNeutral)
                    else
                        graphics.setColor(graphics.colors.neutral)
                    end
                    currentDood.animation[currentDood.dir]:draw(
                        currentDood.animation.image,
                        currentDood.x,
                        currentDood.y,
                        0,
                        currentDood.scale,
                        currentDood.scale
                    )
                end,
            }
        end

        table.sort(items, function(a, b)
            return a.sortY < b.sortY
        end)
        for _, item in ipairs(items) do
            item.draw()
        end

        graphics.setColor(graphics.colors.neutral)
    end

    return depthLayer
end

return M