local M = {}

function M.setDirection(difX, difY, d)
    if difY > 0 and difY > difX then
        d.dir = "down"
    elseif difY < 0 and difY < difX then
        d.dir = "up"
    end
    if difX > 0 and difX > difY then
        d.dir = "right"
    elseif difX < 0 and difX < difY then
        d.dir = "left"
    end
end

function M.stopMove(d)
    d.body:setLinearVelocity(0, 0)
    d.route = nil
    d.moveTargetX = nil
    d.moveTargetY = nil
    d.animation = d.animations.idle
    d.scanTimer = 0
    d.state = "idle"
end

function M.moveTo(d, g, dt)
    d.repathTimer = math.max(0, (d.repathTimer or 0) - dt)

    if d.state ~= "pulling" then
        d.state = "walk"
    end

    d.animation = d.animations.walk

    if not d.route or #d.route == 0 then
        local tx, ty = d.moveTargetX, d.moveTargetY
        if d.repathTimer > 0 then
            d.body:setLinearVelocity(0, 0)
            return
        end
        d.route = g.navigation:shortest_path(d.bodyX, d.bodyY, tx, ty)
        if not d.route or #d.route == 0 then
            d.repathTimer = 0.2
            d.body:setLinearVelocity(0, 0)
            return
        end
        d.repathTimer = 0
        d.routeIndex = 1
        d.routeTargetX, d.routeTargetY = tx, ty
    end

    local waypoint = d.route[d.routeIndex]
    if not waypoint then
        d.body:setLinearVelocity(0, 0)
        d.route = nil
        return
    end

    if d.targetRescueShrine and d.state == "pulling" then
        local shrineRadius = d.targetRescueShrine.shape:getRadius()
        local rescueShrineDis = love.physics.getDistance(d.fixture, d.targetRescueShrine.fixture)

        if rescueShrineDis <= shrineRadius then
            if d.rescueTarget.joint and d.rescueTarget.puller == d then
                d.rescueTarget.joint:destroy()
                d.rescueTarget.joint = nil
                d.rescueTarget.puller = nil
            end
            M.stopMove(d)
            return
        end
    end

    local difX = waypoint[1] - d.bodyX
    local difY = waypoint[2] - d.bodyY
    local distance = math.sqrt(difX * difX + difY * difY)

    if distance < 8 then
        d.routeIndex = d.routeIndex + 1
        if d.routeIndex > #d.route then
            M.stopMove(d)
            if d.command == "move" then
                d.command = nil
            end
        end
        return
    end

    d.body:setLinearVelocity(difX / distance * d.stats.move_speed, difY / distance * d.stats.move_speed)

    M.setDirection(difX, difY, d)
end

return M