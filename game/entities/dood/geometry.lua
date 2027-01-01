local M = {}

function M.getBox(d)
    local fw, fh = d.animation[d.dir]:getDimensions() -- get animation frame dimensions
    local sw =  fw * d.scale -- multiply by dood scale to get current sprite dimensions
    local sh = fh * d.scale
    local bw = sw * 0.4      -- multiply by shrink factor to get box dimensions
    local bh = sh * 0.5
    local bx = d.x + (sw - bw) / 2
    local by = d.y + (sh - bh) / 2
    d.box = {
        x = bx,
        y = by,
        w = bw,
        h = bh,
        centerX = bx + bw / 2,
        centerY = by + bh / 2,
    }
    d.arrow = {
        d.box.centerX, d.box.y - 2,
        d.box.centerX + d.box.w / 6, d.box.y - 8,
        d.box.centerX - d.box.w / 6, d.box.y - 8
    }
end

-- function M.getNavigationClearance(color, scale)
--     local spriteW = doodAnimations[color].idle.down:getDimensions()
--     return spriteW * (scale or DEFAULT_SCALE) * COLLISION_RADIUS_RATIO + NAVIGATION_MARGIN
-- end

return M