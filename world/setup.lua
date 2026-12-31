local sti = require "libs/sti"
local pathfun = require "libs/pathfun"
local shrineLoader = require "world/shrines"
local props = require "world/props"
local boundary = require "world/boundary"

local M = {}

function M.load(settings)
    local map = sti("maps/"..settings.chosenMap.."/"..settings.chosenMap.."-tilemap.lua", {"box2d"})
    local world = love.physics.newWorld(0, 0, true)
    local navmesh =  require ("maps."..settings.chosenMap.."."..settings.chosenMap.."-navmesh")
    map:box2d_init(world)
    local shrine_data = shrineLoader.load(map, world)

    return {
        map = map,
        world = world,
        navmesh = navmesh,
        navigation = pathfun.Navigation(navmesh),
        boundary = boundary(map, world),
        props = props(map),
        shrines = shrine_data.shrines,
        bases = shrine_data.bases,
    }
end

return M