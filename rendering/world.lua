local debug = require "rendering/debug"
local graphics = require "graphics"

local M = {}

function M.drawMap(game_data)
    local camera = game_data.camera
    local map = game_data.map

    local tx = graphics.screen.w / (2 * camera.scale) - camera.x
    local ty = graphics.screen.h / (2 * camera.scale) - camera.y
    local requiredW = math.ceil(graphics.screen.w / camera.scale)
    local requiredH = math.ceil(graphics.screen.h / camera.scale)
    local canvasW, canvasH = map.canvas:getDimensions()
    if requiredW > canvasW or requiredH > canvasH then
        map:resize(
            math.max(requiredW, canvasW),
            math.max(requiredH, canvasH)
        )
    elseif requiredW < canvasW or requiredH < canvasH then
        map:resize(
            math.min(requiredW, canvasW),
            math.min(requiredH, canvasH)
        )
    end

    map:draw(tx, ty, camera.scale)
    debug.drawCollisionShapes(game_data, tx, ty)
end

return M