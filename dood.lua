local DoodGeometry = require "game.entities.dood.geometry"
local Targeting = require "game.systems.targeting"
local Combat = require "game.systems.combat"
local Movement = require "game.systems.movement"
local stopMove = Movement.stopMove
local setDirection = Movement.setDirection

local M = {}

M.DEFAULTS = {
    SCALE = 2,
    ATTACK_TIME = 2.0,
    HURT_TIME = 0.3,
    SCAN_RADIUS = 600,
    SCAN_TIME = 2.0,
    DAMAGE = 10,
    HP = 100,
    MOVE_SPEED = 75,
    RESCUE_RATE = 5,
    SAFE_RESCUE_DISTANCE = 500,
}

-- function M.getSmallestValueIndex(distances)
--     local minDistance, minIndex
--     for i, dis in pairs(distances) do
--         if minDistance == nil or dis < minDistance then
--             minDistance = dis
--             minIndex = i
--         end
--     end
--     return minIndex, minDistance
-- end

-- function M.clearTargets(d)
--     d.scanCache = nil
--     d.command = nil
--     d.moveTargetX, d.moveTargetY = nil, nil
--     d.route, d.routeIndex = nil, nil

--     if d.attackTarget then
--         if d.attackTarget.attackers then
--             d.attackTarget.attackers[d.index] = nil
--         end
--         d.attackTarget = nil
--     end

--     if d.rescueTarget then
--         if d.rescueTarget.puller == d then
--             d.rescueTarget.puller = nil
--             if d.rescueTarget.joint then
--                 d.rescueTarget.joint:destroy()
--                 d.rescueTarget.joint = nil
--             end
--         end
--         d.rescueTarget = nil
--     end
-- end

-- function M.setConvertTarget(d, g, targetIndex, type)
--     M.clearTargets(d)
--     if type == "shrine" then
--         d.convertTarget = g.shrines[targetIndex]
--     else
--         d.convertTarget = g.doods[targetIndex]
--     end
-- end

-- function M.setAttackTarget(d, g, targetIndex, type)
--     M.clearTargets(d)
--     if type == "shrine" then
--         d.attackTarget = g.shrines[targetIndex]
--     else
--         d.attackTarget = g.doods[targetIndex]
--     end
--     if d.attackTarget then
--         d.attackTarget.attackers = d.attackTarget.attackers or {}
--         d.attackTarget.attackers[d.index] = d
--     end
-- end

function M.healTarget(d, dt, target)
    d.state = "heal"
    local rescueRate = d.rescueRate or M.DEFAULTS.RESCUE_RATE
    target.hp = target.hp + rescueRate * dt

    if target.hp >= target.maxHp then
        target.hp = target.maxHp
        target.state = "idle"
        target.animation = target.animations.idle
        target.scanTimer = 0

        if target.puller == d then
            target.joint:destroy()
            target.joint = nil
            target.puller = nil
        end
        if d.targetRescueShrine then
            d.targetRescueShrine = nil
        end

        d.rescueTarget = nil
        d.state = "idle"
        d.animation = d.animations.idle
        d.scanTimer = 0
    end
end

local function convert(d, dt, target)
    d.state = "convert"
    local conversionRate = d.conversionRate or M.DEFAULTS.CONVERSION_RATE

    if (target.team or target.color) ~= d.team then

    end
    target.fp = target.fp - conversionRate * dt
end

-- function M.shrineScan(d, g)
--     local friendlyShrineDistances = {}
--     local neutralShrineDistances = {}
--     local enemyShrineDistances = {}

--     for i, s in ipairs(g.shrines) do
--         local dis = love.physics.getDistance(d.fixture, s.fixture)

--         if s.team == d.team then
--             friendlyShrineDistances[i] = dis
--         elseif s.team == "neutral" then
--             neutralShrineDistances[i] = dis
--         else
--             enemyShrineDistances[i] = dis
--         end
--     end

--     local closestFriendlyShrineIndex, closestFriendlyShrineDis = M.getSmallestValueIndex(friendlyShrineDistances)
--     local closestFriendlyShrineX, closestFriendlyShrineY
--     local closestNeutralShrineIndex, closestNeutralShrineDis = M.getSmallestValueIndex(neutralShrineDistances)
--     local closestNeutralShrineX, closestNeutralShrineY
--     local closestEnemyShrineIndex, closestEnemyShrineDis = M.getSmallestValueIndex(enemyShrineDistances)
--     local closestEnemyShrineX, closestEnemyShrineY

--     if closestFriendlyShrineIndex then
--         closestFriendlyShrineX, closestFriendlyShrineY = g.shrines[closestFriendlyShrineIndex].body:getPosition()
--     end
--     if closestNeutralShrineIndex then
--         closestNeutralShrineX, closestNeutralShrineY = g.shrines[closestNeutralShrineIndex].body:getPosition()
--     end
--     if closestEnemyShrineIndex then
--         closestEnemyShrineX, closestEnemyShrineY = g.shrines[closestEnemyShrineIndex].body:getPosition()
--     end

--     return {
--         closestFriendlyShrine = {
--             index = closestFriendlyShrineIndex,
--             dis = closestFriendlyShrineDis,
--             x = closestFriendlyShrineX,
--             y = closestFriendlyShrineY,
--         },

--         closestNeutralShrine = {
--             index = closestNeutralShrineIndex,
--             dis = closestNeutralShrineDis,
--             x = closestNeutralShrineX,
--             y = closestNeutralShrineY,
--         },

--         closestEnemyShrine = {
--             index = closestEnemyShrineIndex,
--             dis = closestEnemyShrineDis,
--             x = closestEnemyShrineX,
--             y = closestEnemyShrineY,
--         },
--     }
-- end

-- function M.doodScan(d, g)
--     local closestEnemyX, closestEnemyY
--     local enemyDistances = {}
--     local downFriendlyDistances = {}

--     for ii, dd in ipairs(g.doods) do
--         -- local attackerCount = 0
--         -- if dd.attackers then
--         --     for _, _ in pairs(dd.attackers) do
--         --         attackerCount = attackerCount + 1
--         --     end
--         -- end

--         if dd ~= d and dd.team ~= d.team and dd.hp > 0 and dd.state ~= "downed" then
--             local dis = love.physics.getDistance(d.fixture, dd.fixture)
--             if dis <= M.DEFAULTS.SCAN_RADIUS then
--                 enemyDistances[ii] = dis
--             end
--         end

--         if dd ~= d and dd.team == d.team and dd.state == "downed" and dd.puller == nil then
--             local dis = love.physics.getDistance(d.fixture, dd.fixture)
--             if dis <= M.DEFAULTS.SCAN_RADIUS then
--                 downFriendlyDistances[ii] = dis
--             end
--         end
--     end

--     local closestEnemyIndex, closestEnemyDis = M.getSmallestValueIndex(enemyDistances)
--     if closestEnemyIndex then
--         closestEnemyX, closestEnemyY = g.doods[closestEnemyIndex].body:getPosition()
--     end
--     local closestDownFriendlyIndex, closestDownFriendlyDis = M.getSmallestValueIndex(downFriendlyDistances)

--     return {
--         closestEnemy = {
--             dis = closestEnemyDis,
--             index = closestEnemyIndex,
--             x = closestEnemyX,
--             y = closestEnemyY,
--         },

--         closestDownFriendly = {
--             dis = closestDownFriendlyDis,
--             index = closestDownFriendlyIndex,
--         },
--     }
-- end

function M.update(dt, g)
    for i, d in ipairs(g.doods) do
        -- hurt timer
        if d.hurtTimer and d.hurtTimer > 0 and d.state ~= "downed"  then
            d.body:setLinearVelocity(0, 0)
            d.hurtTimer = d.hurtTimer - dt

            if d.hurtTimer <= 0 then
                d.hurtTimer = 0

                if d.hp > 0 then
                    d.animation = d.animations.idle
                elseif d.hp <= 0 then
                    d.hp = 0
                    if d.attackers then
                        for _, attacker in pairs(d.attackers) do

                            if attacker.state ~= "downed" then
                                Targeting.clearTargets(attacker)
                                Movement.stopMove(attacker)
                            end
                        end
                        d.attackers = {}
                    end
                    Targeting.clearTargets(d)
                    d.body:setLinearDamping(30)
                    d.state = "downed"
                    d.animation = d.animations.death
                end
            end
        end

        if not d.playerControlled and d.hurtTimer <= 0 and d.state ~= "downed" then
            if d.attackTarget then
                if d.attackTarget.state == "downed" or d.attackTarget.hp <= 0 then
                    Targeting.clearTargets(d)
                    Movement.stopMove(d)
                end
            end

            -- convert
            if d.convertTarget then
                local distance = love.physics.getDistance(d.fixture, d.convertTarget.fixture)

                if distance <= d.collisionRadius * 3 then
                    Movement.stopMove(d)
                    local difX = (d.convertTarget.bodyX or d.convertTarget.x) - d.bodyX
                    local difY = (d.convertTarget.bodyY or d.convertTarget.y) - d.bodyY
                    Movement.setDirection(difX, difY, d)
                    convert(d, g, d.convertTarget)

                end
            end

            -- attack
            if d.attackTarget then
                local distance = love.physics.getDistance(d.fixture, d.attackTarget.fixture)

                if distance <= d.collisionRadius * 2 then
                    Movement.stopMove(d)
                    d.state = "fight"
                    if d.attackTimer <= 0 and d.state == "fight" then
                        local difX = (d.attackTarget.bodyX or d.attackTarget.x) - d.bodyX
                        local difY = (d.attackTarget.bodyY or d.attackTarget.y) - d.bodyY

                        Movement.setDirection(difX, difY, d)
                        d.attackTimer = M.DEFAULTS.ATTACK_TIME
                        d.attackTarget.hp = d.attackTarget.hp - d.stats.damage

                        -- dood target
                        d.attackTarget.animation = d.attackTarget.animations.hurt
                        d.attackTarget.hurtTimer = M.DEFAULTS.HURT_TIME
                        if d.attackTarget.command == nil and d.attackTarget.state ~= "fight" then
                            Targeting.setAttackTarget(d.attackTarget, g, i)
                        end
                    end
                    d.attackTimer = d.attackTimer - dt
                else
                    d.moveTargetX, d.moveTargetY = d.attackTarget.bodyX, d.attackTarget.bodyY

                    -- reset route if the target has moved from their original location
                    if d.route and d.routeTargetX and d.routeTargetY then
                        local difX = d.attackTarget.bodyX - d.routeTargetX
                        local difY = d.attackTarget.bodyY - d.routeTargetY
                        local repathTolerance = 50
                        if difX * difX + difY * difY >= repathTolerance * repathTolerance then
                            d.route, d.routeIndex = nil, nil
                        end
                    end
                end

            -- rescue
            elseif d.rescueTarget and d.state ~= "pulling" then
                local distance = love.physics.getDistance(d.fixture, d.rescueTarget.fixture)

                -- arrived at rescue target
                if distance <= d.collisionRadius * 2 then
                    d.animation = d.animations.idle
                    d.body:setLinearVelocity(0, 0)

                    -- scan for nearby enemies and nearest friendly shrine
                    if not d.scanCache or d.scanCache.target ~= d.rescueTarget then
                        d.scanCache = {
                            target = d.rescueTarget,
                            shrineScan = M.shrineScan(d, g),
                            doodScan = M.doodScan(d.rescueTarget, g),
                        }
                    end

                    local closestFriendlyShrine = d.scanCache.shrineScan.closestFriendlyShrine
                    local closestEnemy = d.scanCache.doodScan.closestEnemy

                    if d.priority == "Default" then
                        if closestEnemy.index then
                            M.setAttackTarget(d, g, closestEnemy.index)
                            if d.rescueTarget then d.rescueTarget = nil end
                        else
                            M.healTarget(d, dt, d.rescueTarget)
                        end
                    elseif d.priority == "Medic" then
                        M.healTarget(d, dt, d.rescueTarget)
                        -- local closestFriendlyShrineDis = closestFriendlyShrine.dis
                        -- local closestFriendlyShrineRadius = g.shrines[closestFriendlyShrine.index].shape:getRadius()

                        -- if not closestEnemy.index or closestEnemy.dis > M.DEFAULTS.SAFE_RESCUE_DISTANCE or closestFriendlyShrineDis <= closestFriendlyShrineRadius then
                        --     M.healTarget(d, dt, d.rescueTarget)

                        -- elseif not d.rescueTarget.joint and not d.rescueTarget.puller then
                        --     d.rescueTarget.joint = love.physics.newDistanceJoint(d.body, d.rescueTarget.body, d.bodyX, d.bodyY, d.rescueTarget.bodyX, d.rescueTarget.bodyY, false)
                        --     d.rescueTarget.puller = d

                        --     if d.rescueTarget.joint and d.rescueTarget.puller == d then
                        --         d.state = "pulling"
                        --         if closestFriendlyShrine then
                        --             d.moveTargetX, d.moveTargetY = closestFriendlyShrine.x, closestFriendlyShrine.y
                        --             d.targetRescueShrine = g.shrines[closestFriendlyShrine.index]
                        --         end
                        --     end
                        -- end

                    elseif d.priority == "Nearest" then
                        M.healTarget(d, dt, d.rescueTarget)
                    end
                else
                    d.scanCache = nil
                    d.moveTargetX, d.moveTargetY = d.rescueTarget.bodyX, d.rescueTarget.bodyY
                end
            end

            -- move
            if d.moveTargetX and d.moveTargetY then
                -- clamp move target inside map boundaries
                if d.moveTargetX < 0 or d.moveTargetX > g.boundary.rightX or d.moveTargetY < 0 or d.moveTargetY > g.boundary.bottomY then
                    if d.moveTargetX > g.boundary.rightX then
                        d.moveTargetX = g.boundary.rightX - d.collisionRadius * 2
                    elseif d.moveTargetX < 0 then
                        d.moveTargetX = 0 + d.collisionRadius * 2
                    end
                    if d.moveTargetY > g.boundary.bottomY then
                        d.moveTargetY = g.boundary.bottomY - d.collisionRadius * 2
                    elseif d.moveTargetY < 0 then
                        d.moveTargetY = 0 + d.collisionRadius * 2
                    end
                end
                Movement.moveTo(d, g, dt)
            end

            -- idle scanning
            if d.command == nil and (d.state == "idle" or d.state == "walk") then
            -- if d.command == nil and d.state == "idle" then
                if d.state == "idle" then
                    M.clearTargets(d)
                end

                d.scanTimer = d.scanTimer - dt
                if d.scanTimer <= 0 then
                    d.scanTimer = M.DEFAULTS.SCAN_TIME

                    local scan = M.doodScan(d, g)
                    local closestEnemy = {
                        dis = scan.closestEnemy and scan.closestEnemy.dis,
                        index = scan.closestEnemy and scan.closestEnemy.index,
                        dood = g.doods[scan.closestEnemy.index],
                    }

                    local closestDownFriendly = {
                        dis = scan.closestDownFriendly and scan.closestDownFriendly.dis,
                        index = scan.closestDownFriendly and scan.closestDownFriendly.index,
                        dood = g.doods[scan.closestDownFriendly.index],
                    }

                    local shrineScan = M.shrineScan(d, g)
                    local closestNeutralShrineDis = shrineScan and shrineScan.closestNeutralShrine.dis
                    local closestNeutralShrineIndex = shrineScan and shrineScan.closestNeutralShrine.index
                    local closestNeutralShrine = g.shrines[closestNeutralShrineIndex]

                    local closestEnemyShrineDis = shrineScan and shrineScan.closestEnemyShrine.dis
                    local closestEnemyShrineIndex = shrineScan and shrineScan.closestEnemyShrine.index
                    local closestEnemyShrine = g.shrines[closestEnemyShrineIndex]

                    if d.priority == "Default" then
                        if closestEnemy.index then
                            M.setAttackTarget(d, g, closestEnemy.index)
                        elseif closestDownFriendly.index then
                            d.rescueTarget = g.doods[closestDownFriendly.index]
                        end
                    elseif d.priority == "Medic" then
                        if closestDownFriendly.index then
                            d.rescueTarget = g.doods[closestDownFriendly.index]
                        elseif closestEnemy.index then
                            M.setAttackTarget(d, g, closestEnemy.index)
                        end
                    elseif d.priority == "Nearest" then
                        if closestEnemy.index and closestDownFriendly.index then
                            if closestEnemy.dis <= closestDownFriendly.dis then
                                M.setAttackTarget(d, g, closestEnemy.index)
                            else
                                d.rescueTarget = g.doods[closestDownFriendly.index]
                            end
                        elseif closestEnemy.index then
                            M.setAttackTarget(d, g, closestEnemy.index)
                        elseif closestDownFriendly.index then
                            d.rescueTarget = g.doods[closestDownFriendly.index]
                        end
                    end
                end

                -- wander
                if d.wanderTimer > 0 and d.state ~= "downed" then
                    d.wanderTimer = d.wanderTimer - dt
                    if d.wanderTimer <= 0 then
                        local rx = love.math.random(d.bodyX - 30, d.bodyX + 30)
                        local ry = love.math.random(d.bodyY - 30, d.bodyY + 30)
                        d.moveTargetX = rx
                        d.moveTargetY = ry
                        d.wanderTimer = love.math.random(4,8)
                    end
                end
            end
        end

        -- animations
        local animateSpeed = 0.2
        d.animation[d.dir]:update(animateSpeed * dt)

        d.bodyX, d.bodyY = d.body:getPosition()
        d.x = d.bodyX - d.spriteW * d.scale / 2
        d.y = d.bodyY - d.spriteH * d.scale / 2 - d.collisionOffsetY

        DoodGeometry.getBox(d)
    end
end

return M