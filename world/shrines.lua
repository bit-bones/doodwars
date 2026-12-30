-- world/shrines.lua

local M = {}

function M.load(map, world)
    local result = {shrines = {}, bases = {}}
    local markerLayer = map.layers["objective-markers"]
    if markerLayer then
        for i, object in ipairs(markerLayer.objects) do
            if object.type == "shrine" then
                local x = markerLayer.x + object.x
                local y = markerLayer.y + object.y

                local body = love.physics.newBody(world, x, y, "static")
                body:setAwake(false)
                body:setActive(false)
                local shape = love.physics.newCircleShape(0, 0, 50)
                local fixture = love.physics.newFixture(body, shape, 0)

                -- calculate hover box dimensions
                local bh = map.tileheight * 2
                if object.properties.state == "upgraded" then
                    bh = map.tileheight * 2.75
                end
                local by = y - bh + map.tileheight * 0.75
                local bw = map.tilewidth * 2
                local bx = x - bw / 2

                table.insert(result.shrines, {
                    x = x,
                    y = y,
                    index = i,
                    tileX = math.floor(x / map.tilewidth) + 1,
                    tileY = math.floor(y / map.tileheight) + 1,
                    state = object.properties.state or "normal",
                    team = object.properties.color or "neutral",
                    body = body,
                    shape = shape,
                    fixture = fixture,
                    box = {
                        x = bx,
                        y = by,
                        w = bw,
                        h = bh,
                    }
                })

                table.insert(result.bases, {
                    x = x,
                    y = y,
                    index = i,
                    tileX = math.floor(x / map.tilewidth) + 1,
                    tileY = math.floor(y / map.tileheight) + 1,
                })
            end
        end
    end

    return result
end

return M