-- rendering/tile-region.lua

local graphics = require "graphics"

return function (rows, columns, layer, object, map, tint)
    if not layer then return end
    if tint then graphics.setColor(tint) end

    for row = math.max(1, object.tileY + rows[1]),
            math.min(layer.height, object.tileY + rows[2]) do
        for column = math.max(1, object.tileX + columns[1]),
                    math.min(layer.width, object.tileX + columns[2]) do
            local tile = layer.data[row] and layer.data[row][column]
            if tile then
                local x, y = map:getLayerTilePosition(layer, tile, column, row)
                local image = map.tilesets[tile.tileset].image
                love.graphics.draw(
                    image,
                    tile.quad,
                    x + layer.x,
                    y + layer.y
                )
            end
        end
    end
end