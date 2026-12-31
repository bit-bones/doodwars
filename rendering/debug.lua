local graphics = require "graphics"

local M = {}

function M.drawShrineInfo(game_data)
    local altToggle = game_data.input.altToggle
    if altToggle == 3 or altToggle == 2 then
        love.graphics.setFont(graphics.fonts.debugWorld)
        for i, s in ipairs(game_data.shrines) do
            love.graphics.rectangle("line", s.box.x, s.box.y, s.box.w, s.box.h)
            -- love.graphics.circle("line", s.x, s.y, s.shape:getRadius())
            love.graphics.print("index: "..i..
                                "\nx: "..s.x..
                                "\ny: "..s.y..
                                "\nstate: "..s.state..
                                "\nteam: "..s.team
                                ,s.x + 10, s.y)
        end
    end
end

function M.drawCollisionShapes(game_data, tx, ty)
    local altToggle = game_data.input.altToggle
    if altToggle == 5 then
        game_data.map:box2d_draw(tx, ty, game_data.camera.scale)
    end
end

function M.drawHudPanel(game_data)
    local altToggle = game_data.input.altToggle
    local controlledDood = game_data.controlledDood
    local controlledDoodIndex = controlledDood and controlledDood.index or "none"
    local hoveredDood = game_data.input.hoveredDood
    local hoveredDoodIndex = hoveredDood and hoveredDood.index or "none"
    love.graphics.setFont(graphics.fonts.debugHud)
    love.graphics.print("\nmouseX: "..math.floor(game_data.input.mouseWorldX)..
                        "\nmouseY: "..math.floor(game_data.input.mouseWorldY)..
                        "\nzoom scale: "..game_data.camera.scale..
                        "\ncontrolling dood: "..(controlledDoodIndex or "none")..
                        "\nalt toggle: "..altToggle..
                        "\nhovering info bar: "..(tostring(game_data.input.hoveringInfoBar) or "none")..
                        "\nhovering doods cotainer: "..(tostring(game_data.input.hoveringDoodsContainer) or "none")..
                        "\nhovering squads container: "..(tostring(game_data.input.hoveringSquadsContainer) or "none")..
                        "\nhovered dood: "..(hoveredDoodIndex or "none")..
                        "\nhovering any:"..(tostring(game_data.input.hoveringAny))
                        ,10, 30)
end

function M.drawNavmesh(game_data)
    local altToggle = game_data.input.altToggle
    if altToggle >= 4 then
        local pc = graphics.getColor()
        for _, polyMap in ipairs(game_data.navmesh) do
            for _, polygon in ipairs(polyMap) do
                local vertices = {}

                for _, point in ipairs(polygon) do
                    vertices[#vertices + 1] = point[1]
                    vertices[#vertices + 1] = point[2]
                end

                if #vertices >= 6 then
                    graphics.setColor(0.1, 0.9, 0.7, 0.2)
                    love.graphics.polygon("fill", vertices)
                    -- graphics.setColor(1, 0.8, 0.1, 0.9)
                    -- love.graphics.polygon("line", vertices)
                end
            end
        end
        graphics.setColor(pc)
    end
end

function M.drawDoodInfo(d, game_data)
    local altToggle = game_data.input.altToggle
    local box = d.box

    if altToggle == 5 then
        love.graphics.circle("line", d.bodyX, d.bodyY, d.shape:getRadius())
        return
    end

    if altToggle == 3 or altToggle == 2 and d.selected then
        if d.moveTargetX and d.moveTargetY then
            local pc = graphics.getColor()
            graphics.setColor(d.boxColor)
            love.graphics.circle("fill", d.moveTargetX, d.moveTargetY, 3)
            graphics.setColor(pc)
        end

        local rescueTarget = d.rescueTarget and d.rescueTarget.index
        local attackTarget = d.attackTarget and d.attackTarget.index
        local puller = d.puller and d.puller.index
        local hasJoint = (d.joint ~= nil)

        local attackerCount = 0
        if d.attackers then
            for _, _ in pairs(d.attackers) do
                attackerCount = attackerCount + 1
            end
        end

        love.graphics.setFont(graphics.fonts.debugWorld)
        love.graphics.print("\nindex: "..d.index..
                            "\nhealth: "..math.floor(d.hp)..
                            "\nx: "..math.floor(d.bodyX)..
                            "\ny: "..math.floor(d.bodyY)..
                            "\ncommand: "..(d.command or "none")..
                            "\nstate: "..d.state..
                            "\ndir: "..d.dir..
                            "\ncolor: "..d.team..
                            "\nselected: "..tostring(d.selected)..
                            "\ncontrolled: "..tostring(d.playerControlled)..
                            "\nattackers: "..(attackerCount or "none")..
                            "\nattack target: "..(attackTarget or "none")..
                            "\nrescue target: "..(rescueTarget or "none")..
                            "\npuller: "..(puller or "none")..
                            "\nhas joint: "..tostring(hasJoint)..
                            "\nwander timer: "..string.format("%.1f", tostring(d.wanderTimer))..
                            "\nscan timer: "..string.format("%.1f", tostring(d.scanTimer))..
                            "\nhurt timer: "..string.format("%.1f", tostring(d.hurtTimer))..
                            "\nattack timer: "..string.format("%.1f", tostring(d.attackTimer))
                            ,box.x + box.w, box.y + box.h)
    end
end

return M