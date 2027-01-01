local game = {}

local Gamestate = require "libs.hump.gamestate"
local cam = require "libs.hump.camera"

local worldSetup = require "world.setup"
local world = require "rendering/world"
local depth = require "rendering/depth"
local debug = require "rendering/debug"
local dood_entity = require "game.entities.dood"
local dood = require "dood"
local keyboard = require "keyboard"
local mouse = require "mouse"
local ui = require "ui"
local graphics = require "graphics"
local colors = graphics.colors
local getColor = graphics.getColor
local setColor = graphics.setColor
local fonts = graphics.fonts
local rectangle = graphics.rectangle

function game:enter(previous, settings)
    love.physics.setMeter(32)
    local world_data = worldSetup.load(settings)

    self.data = {
        players = settings.players,
        gamemode = settings.chosenGamemode,
        map = world_data.map,
        world = world_data.world,
        navmesh = world_data.navmesh,
        navigation = world_data.navigation,
        boundary = world_data.boundary,
        props = world_data.props,
        shrines = world_data.shrines,
        bases = world_data.bases,
        camera = cam.new(0, 0, 2),
        controlledDood = nil,
        cameraLocked = false,
        doods = {},
        input = {
            zoomSpeed = 0.15,
            keyPanSpeed = 150,
            mouseWorldX = 0,
            mouseWorldY = 0,
            altToggle = 0,
            selectionBox = {},
        },
    }

    depth.attach(self.data)

    self.data.input.mouseWorldX, self.data.input.mouseWorldY = self.data.camera:worldCoords(love.mouse.getPosition())

    -- player setup and spawning
    local spawnCoords = {
        {x = 220, y = 220},
        {x = 1540, y = 220},
        {x = 220, y = 1540},
        {x = 1540, y = 1540}
    }

    local map = self.data.map
    local spawn = {x = map.width * map.tilewidth / 2, y = map.height * map.tileheight / 2}

    if self.data.gamemode == "Sandbox" then
        self.data.localPlayer = self.data.players[1]
        self.data.camera.x = spawn.x
        self.data.camera.y = spawn.y
    else
        for i, player in ipairs(self.data.players) do
            if player.type ~= "Empty" then
                player.id = i
                player.ownedShrineIds = {}
                player.controlledDoodId = nil

                local index = love.math.random(1, #spawnCoords)
                spawn = table.remove(spawnCoords, index)
                player.squads = {
                    {
                        label = "Squad 1",
                        doodIds = {},
                        selected = true,
                    },
                    {
                        label = "+",
                    },
                }
                dood_entity.new(spawn.x, spawn.y, player.team, self.data, player.id, 1)

                if player.type == "You" then
                    self.data.localPlayer = player
                    self.data.camera.x = spawn.x
                    self.data.camera.y = spawn.y
                end
            end
        end
    end

    graphics.getinfoBarLayout(self.data)
end

function game:update(dt)
    self.data.world:update(dt)
    self.data.map:update(dt)
    dood.update(dt, self.data)
    keyboard.update(dt, self.data)

    local controlledDood = self.data.controlledDood
    if self.data.cameraLocked and controlledDood then
        local box = controlledDood.box
        self.data.camera:lockPosition(box.centerX, box.centerY)
    end
end

function game:draw()
    local camera = self.data.camera
    local altToggle = self.data.input.altToggle

    world.drawMap(self.data)
    camera:attach()
    debug.drawNavmesh(self.data)

    -- shrines
    if self.data.input.hoveredShrineId then
        local shrine = self.data.shrines[self.data.input.hoveredShrineId]
        if shrine.box then
            rectangle("line", shrine.box.x, shrine.box.y, shrine.box.w, shrine.box.h)
        end
    end

    debug.drawShrineInfo(self.data)

    -- doods
    for _, d in pairs(self.data.doods) do
        local attackerSelected = false
        d.boxColor = colors.neutral

        -- set box color
        if d.playerControlled then d.boxColor = {0, 0.9, 1}  -- blue
        elseif d.selected then d.boxColor = {0.1, 1, 0.1}    -- green
        elseif d.attackers then
            for _, attacker in pairs(d.attackers) do
                if attacker.selected then
                    attackerSelected = true
                    d.boxColor = {1, 0.3, 0.3}               -- red
                end
            end
        end

        -- arrow
        if d.selected or attackerSelected or d.playerControlled then
            local pc = graphics.getColor()
            graphics.setColor(d.boxColor)
            love.graphics.polygon("fill", d.arrow)
            graphics.setColor(pc)
        end

        debug.drawDoodInfo(d, self.data)
    end

    if self.data.input.hoveredDood then
        local d = self.data.input.hoveredDood
        local pc = graphics.getColor()
        graphics.setColor(d.boxColor)
        love.graphics.rectangle("line", d.box.x, d.box.y, d.box.w, d.box.h)

        love.graphics.setFont(fonts.slabsWorld)
        ui.drawHealthBar(d.hp, d.maxHp, d.box.x - 5, d.box.y - 12, d.box.w + 10, 2)
        if altToggle > 0 then
            local textW = fonts.slabsWorld:getWidth(d.name)
            love.graphics.printf(d.name, d.box.centerX - textW / 2, d.box.y - 22, textW, "center")
        end
        -- love.graphics.printf(d.state, d.box.x, d.box.y + d.box.h - graphics.fontHeights.slabsInfoBar - 5, d.box.w, "center")
        graphics.setColor(pc)
    end

    -- selection box
    local box = self.data.input.selectionBox
    if self.data.input.leftClickDown and box.w and box.h then
        local previousLineWidth = love.graphics.getLineWidth()
        local previousColor = getColor()

        love.graphics.setLineWidth(1 / camera.scale)
        setColor(colors.selectionBoxFill)
        love.graphics.rectangle("fill", box.x, box.y, box.w, box.h)
        setColor(colors.selectionBoxOutline)
        love.graphics.rectangle("line", box.x, box.y, box.w, box.h)

        love.graphics.setLineWidth(previousLineWidth)
        setColor(previousColor)
    end

    camera:detach()
    ui.drawInfoBar(self.data)
    ui.drawDraggingBox(self.data)
    debug.drawHudPanel(self.data)
end

function game:resize()
    graphics.getinfoBarLayout(self.data)
end

-- input controls
function game:keypressed(key)
    keyboard.keypressed(key, self.data)
end

function game:keyreleased(key)
    keyboard.keyreleased(key, self.data)
end

function game:mousepressed(x, y, button)
    mouse.mousepressed(x, y, button, self.data)
end

function game:mousereleased(x, y, button)
    mouse.mousereleased(x, y, button, self.data)
end

function game:mousemoved(x, y, dx, dy)
    mouse.mousemoved(x, y, dx, dy, self.data)
end

function game:wheelmoved(x, y)
    if self.data.input.hoveringDoodsContainer then
        local maxScissorOffset = math.max(0, #graphics.infoBarDoods * 126 - (graphics.infoBarContainer.w - graphics.squadsContainer.w))
        if y > 0 then
            graphics.infoBarScissorOffset = graphics.infoBarScissorOffset + 20
        elseif y < 0 then
            graphics.infoBarScissorOffset = graphics.infoBarScissorOffset - 20
        end
        graphics.infoBarScissorOffset = math.max(0, math.min(maxScissorOffset, graphics.infoBarScissorOffset))
        graphics.getinfoBarLayout(self.data)
        return
    end
    if self.data.input.hoveringSquadsContainer then
        local buttonH = graphics.fontHeights.squadButtons + 10
        local maxScissorOffset = math.max(0, (#self.data.localPlayer.squads + 1) * buttonH - graphics.squadsContainer.w)
        if y > 0 then
            graphics.squadsContainerScissorOffset = graphics.squadsContainerScissorOffset - 20
        elseif y < 0 then
            graphics.squadsContainerScissorOffset = graphics.squadsContainerScissorOffset + 20
        end
        graphics.squadsContainerScissorOffset = math.max(0, math.min(maxScissorOffset, graphics.squadsContainerScissorOffset))
        graphics.getinfoBarLayout(self.data)
        return
    end
    if y > 0 then
        self.data.camera:zoom(1 + self.data.input.zoomSpeed)
    elseif y < 0 then
        self.data.camera:zoom(1 - self.data.input.zoomSpeed)
    end
end

return game