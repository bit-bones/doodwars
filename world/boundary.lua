return function (map, world)
    local rightX = 0 + map.width * map.tilewidth
    local bottomY = 0 + map.height * map.tileheight
    local body = love.physics.newBody(world, 0, 0, "static")
    body:setAwake(false)
    local boundary = {
        rightX = rightX,
        bottomY = bottomY,
        top = love.physics.newFixture(body, love.physics.newEdgeShape(0, 0, rightX, 0)),
        bottom = love.physics.newFixture(body, love.physics.newEdgeShape(0, bottomY, rightX, bottomY)),
        left = love.physics.newFixture(body, love.physics.newEdgeShape(0, 0, 0, bottomY)),
        right = love.physics.newFixture(body, love.physics.newEdgeShape(rightX, 0, rightX, bottomY)),
    }

    return boundary
end