local DoodAnimations = require "game.entities.dood.animations"
local DoodGeometry = require "game.entities.dood.geometry"

local COLLISION_RADIUS_RATIO = 0.1

local DEFAULTS = {
    DAMAGE = 10,
    HP = 100,
    MOVE_SPEED = 75,
    RESCUE_RATE = 5,
}

local function cloneAnimationSet(source)
    local copy = {image = source.image}
    for dir, animation in pairs(source) do
        if dir ~= "image" then
            copy[dir] = animation:clone()
        end
    end
    return copy
end

local M = {}

function M.new(x, y, color, g, ownerId, squadId)
    local animations = {
        idle = cloneAnimationSet(DoodAnimations[color].idle),
        walk = cloneAnimationSet(DoodAnimations[color].walk),
        hurt = cloneAnimationSet(DoodAnimations[color].hurt),
        death = cloneAnimationSet(DoodAnimations[color].death),
    }

    local scale = 2
    local spriteW, spriteH = animations.idle.down:getDimensions()
    local spriteX, spriteY = x - spriteW / 2 * scale, y - spriteH / 2 * scale

    local collisionRadius = spriteW * scale * COLLISION_RADIUS_RATIO
    local collisionW = collisionRadius * 2
    local collisionH = spriteH * scale * 0.2
    local collisionPadding = 18
    local collisionOffsetY = (spriteH * scale / 2 - collisionRadius) - collisionPadding

    local bodyX, bodyY = spriteX + spriteW * scale / 2, spriteY + spriteH * scale / 2 + collisionOffsetY
    local body = love.physics.newBody(g.world, bodyX, bodyY, "dynamic")
    local shape = love.physics.newCircleShape(0, 0, collisionRadius)
    local fixture = love.physics.newFixture(body, shape, 1)

    body:setFixedRotation(true)
    body:setLinearDamping(2)
    fixture:setFriction(0)

    local dood = {
        ownerId = ownerId,
        squadId = squadId,
        hp = DEFAULTS.HP,
        maxHp = DEFAULTS.HP,
        priority = "Default",
        state = "idle",
        dir = "down",
        x = bodyX - spriteW * scale / 2,
        y = bodyY - spriteH * scale / 2 - collisionOffsetY,
        playerControlled = false,
        selected = false,
        command = nil,
        puller = nil,
        animations = animations,
        animation = animations.idle,
        wanderTimer = love.math.random(4,8),
        attackTimer = 0,
        hurtTimer = 0,
        scanTimer = love.math.random(0, 0.5),
        team = color,
        index = #g.doods + 1,
        body = body,
        bodyX = bodyX,
        bodyY = bodyY,
        scale = scale,
        spriteW = spriteW,
        spriteH = spriteH,
        collisionW = collisionW,
        collisionH = collisionH,
        collisionRadius = collisionRadius,
        collisionOffsetY = collisionOffsetY,
        shape = shape,
        fixture = fixture,
        stats = {
            damage = DEFAULTS.DAMAGE,
            move_speed = DEFAULTS.MOVE_SPEED,
        },
    }
    dood.name = "Dood "..tostring(dood.index)
    DoodGeometry.getBox(dood)
    table.insert(g.doods, dood)
    table.insert(g.players[dood.ownerId].squads[dood.squadId].doodIds, dood.index)

    return dood.index
end

return M