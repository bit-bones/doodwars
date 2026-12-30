return function (map)
    local props = {}
    local propLayer = map.layers["depth-objects"]
    if propLayer then
        for _, prop in ipairs(propLayer.objects) do
            if prop.type == "trees" then
                local x = propLayer.x + prop.x
                local y = propLayer.y + prop.y

                table.insert(props, {
                    x = x,
                    y = y,
                    tileX = math.floor(x / map.tilewidth) + 1,
                    tileY = math.floor(y / map.tileheight) + 1,
                })
            else
                print("prop is not a tree")
            end
        end
    end

    return props
end