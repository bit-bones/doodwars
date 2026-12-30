local drawTileRegion = require "rendering/tile-region"
local graphics = require "graphics"

local bodyColors = {
    neutral = {1, 1, 1, 1},
    blue = {0.5, 0.7, 1},
    red = {1, 0.6, 0.55},
    green = {0.55, 1, 0.4},
    yellow = {1, 0.9, 0},
}

local symbolColors = {
    neutral = {1, 1, 1, 0},
    blue = {0.5, 0.8, 1},
    red = {1, 0.1, 0.1},
    green = {0.2, 1, 0.3},
    yellow = {1, 0.8, 0.3},
}

local M = {}

function M.drawShrine(shrine, g)
    local bodyLayers = {
        broken = g.map.layers["shrines.broken"],
        normal = g.map.layers["shrines.normal"],
        upgraded = g.map.layers["shrines.upgraded"],
    }

    local symbolLayers = {
        broken = g.map.layers["shrines.broken-symbols"],
        normal = g.map.layers["shrines.normal-symbols"],
        upgraded = g.map.layers["shrines.upgraded-symbols"],
    }

    local bodyLayer = bodyLayers[shrine.state] or bodyLayers.normal
    local symbolLayer = symbolLayers[shrine.state] or symbolLayers.normal
    local bodyTint = bodyColors[shrine.team] or graphics.colors.neutral
    local symbolTint = symbolColors[shrine.team] or graphics.colors.neutral

    drawTileRegion({-3, 2}, {-2, 2}, bodyLayer, shrine, g.map, bodyColors.neutral)
    drawTileRegion({-3, 2}, {-2, 2}, symbolLayer, shrine, g.map, symbolTint)
end

function M.drawBase(base, g)
    local baseLayer = g.map.layers["bases"]
    local bodyTint = bodyColors[g.shrines[base.index].team]

    drawTileRegion({-3, 2}, {-2, 2}, baseLayer, base, g.map, bodyTint)
end

return M