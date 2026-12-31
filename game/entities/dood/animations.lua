local anim8 = require("libs/anim8")

local animationConfigs = {
    colors = {"Blue", "Red", "Green", "Yellow", "Neutral"},

    states = {
        idle = {
            columns = 2,
            rows = 3,
            duration = 0.1,
        },
        walk = {
            columns = 4,
            rows = 3,
            duration = 0.05,
        },
        hurt = {
            columns = 2,
            rows = 3,
            duration = 0.03,
        },
        death = {
            columns = 3,
            rows = 3,
            duration = 0.04,
        },
    },
}

local doodAnimations = {Blue = {}, Red = {}, Green = {}, Yellow = {}, Neutral = {}}

local function pauseDeathAtEnd(animation)
    animation:pauseAtEnd()
end

local function buildAnimationSet(color, state)
    local columns, rows = animationConfigs.states[state].columns, animationConfigs.states[state].rows
    local imageString = "assets/doods/"..color.."/"..state..".png"
    local image = love.graphics.newImage(imageString)
    local pw, ph = image:getPixelDimensions()
    local tpw = pw / columns
    local tph = ph / rows
    local iw, ih = image:getDimensions()
    local g = anim8.newGrid(tpw, tph, iw, ih)
    local onLoop = state == "death" and pauseDeathAtEnd or nil
    doodAnimations[color][state] = {}
    doodAnimations[color][state].image = image
    doodAnimations[color][state].down = anim8.newAnimation(g("1-"..animationConfigs.states[state].columns, "1-1"), animationConfigs.states[state].duration, onLoop) -- ("1-columns", "1-rows")
    doodAnimations[color][state].right = anim8.newAnimation(g("1-"..animationConfigs.states[state].columns, "2-2"), animationConfigs.states[state].duration, onLoop)
    doodAnimations[color][state].left = anim8.newAnimation(g("1-"..animationConfigs.states[state].columns, "2-2"), animationConfigs.states[state].duration, onLoop):flipH()
    doodAnimations[color][state].up = anim8.newAnimation(g("1-"..animationConfigs.states[state].columns, "3-3"), animationConfigs.states[state].duration, onLoop)
end

love.graphics.setDefaultFilter("nearest", "nearest")

for _, color in pairs(animationConfigs.colors) do
    for state, _ in pairs(animationConfigs.states) do
        buildAnimationSet(color, state)
    end
end


return doodAnimations