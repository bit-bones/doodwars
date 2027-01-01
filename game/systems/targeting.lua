local M = {}

function M.getSmallestValueIndex(distances)
    local minDistance, minIndex
    for i, dis in pairs(distances) do
        if minDistance == nil or dis < minDistance then
            minDistance = dis
            minIndex = i
        end
    end
    return minIndex, minDistance
end

function M.clearTargets(d)
    d.scanCache = nil
    d.command = nil
    d.moveTargetX, d.moveTargetY = nil, nil
    d.route, d.routeIndex = nil, nil

    if d.attackTarget then
        if d.attackTarget.attackers then
            d.attackTarget.attackers[d.index] = nil
        end
        d.attackTarget = nil
    end

    if d.rescueTarget then
        if d.rescueTarget.puller == d then
            d.rescueTarget.puller = nil
            if d.rescueTarget.joint then
                d.rescueTarget.joint:destroy()
                d.rescueTarget.joint = nil
            end
        end
        d.rescueTarget = nil
    end
end

function M.setConvertTarget(d, g, targetIndex, type)
    M.clearTargets(d)
    if type == "shrine" then
        d.convertTarget = g.shrines[targetIndex]
    else
        d.convertTarget = g.doods[targetIndex]
    end
end

function M.setAttackTarget(d, g, targetIndex, type)
    M.clearTargets(d)
    if type == "shrine" then
        d.attackTarget = g.shrines[targetIndex]
    else
        d.attackTarget = g.doods[targetIndex]
    end
    if d.attackTarget then
        d.attackTarget.attackers = d.attackTarget.attackers or {}
        d.attackTarget.attackers[d.index] = d
    end
end

function M.shrineScan(d, g)
    local friendlyShrineDistances = {}
    local neutralShrineDistances = {}
    local enemyShrineDistances = {}

    for i, s in ipairs(g.shrines) do
        local dis = love.physics.getDistance(d.fixture, s.fixture)

        if s.team == d.team then
            friendlyShrineDistances[i] = dis
        elseif s.team == "neutral" then
            neutralShrineDistances[i] = dis
        else
            enemyShrineDistances[i] = dis
        end
    end

    local closestFriendlyShrineIndex, closestFriendlyShrineDis = M.getSmallestValueIndex(friendlyShrineDistances)
    local closestFriendlyShrineX, closestFriendlyShrineY
    local closestNeutralShrineIndex, closestNeutralShrineDis = M.getSmallestValueIndex(neutralShrineDistances)
    local closestNeutralShrineX, closestNeutralShrineY
    local closestEnemyShrineIndex, closestEnemyShrineDis = M.getSmallestValueIndex(enemyShrineDistances)
    local closestEnemyShrineX, closestEnemyShrineY

    if closestFriendlyShrineIndex then
        closestFriendlyShrineX, closestFriendlyShrineY = g.shrines[closestFriendlyShrineIndex].body:getPosition()
    end
    if closestNeutralShrineIndex then
        closestNeutralShrineX, closestNeutralShrineY = g.shrines[closestNeutralShrineIndex].body:getPosition()
    end
    if closestEnemyShrineIndex then
        closestEnemyShrineX, closestEnemyShrineY = g.shrines[closestEnemyShrineIndex].body:getPosition()
    end

    return {
        closestFriendlyShrine = {
            index = closestFriendlyShrineIndex,
            dis = closestFriendlyShrineDis,
            x = closestFriendlyShrineX,
            y = closestFriendlyShrineY,
        },

        closestNeutralShrine = {
            index = closestNeutralShrineIndex,
            dis = closestNeutralShrineDis,
            x = closestNeutralShrineX,
            y = closestNeutralShrineY,
        },

        closestEnemyShrine = {
            index = closestEnemyShrineIndex,
            dis = closestEnemyShrineDis,
            x = closestEnemyShrineX,
            y = closestEnemyShrineY,
        },
    }
end

function M.doodScan(d, g)
    local closestEnemyX, closestEnemyY
    local enemyDistances = {}
    local downFriendlyDistances = {}

    for ii, dd in ipairs(g.doods) do
        -- local attackerCount = 0
        -- if dd.attackers then
        --     for _, _ in pairs(dd.attackers) do
        --         attackerCount = attackerCount + 1
        --     end
        -- end

        if dd ~= d and dd.team ~= d.team and dd.hp > 0 and dd.state ~= "downed" then
            local dis = love.physics.getDistance(d.fixture, dd.fixture)
            if dis <= M.DEFAULTS.SCAN_RADIUS then
                enemyDistances[ii] = dis
            end
        end

        if dd ~= d and dd.team == d.team and dd.state == "downed" and dd.puller == nil then
            local dis = love.physics.getDistance(d.fixture, dd.fixture)
            if dis <= M.DEFAULTS.SCAN_RADIUS then
                downFriendlyDistances[ii] = dis
            end
        end
    end

    local closestEnemyIndex, closestEnemyDis = M.getSmallestValueIndex(enemyDistances)
    if closestEnemyIndex then
        closestEnemyX, closestEnemyY = g.doods[closestEnemyIndex].body:getPosition()
    end
    local closestDownFriendlyIndex, closestDownFriendlyDis = M.getSmallestValueIndex(downFriendlyDistances)

    return {
        closestEnemy = {
            dis = closestEnemyDis,
            index = closestEnemyIndex,
            x = closestEnemyX,
            y = closestEnemyY,
        },

        closestDownFriendly = {
            dis = closestDownFriendlyDis,
            index = closestDownFriendlyIndex,
        },
    }
end

return M