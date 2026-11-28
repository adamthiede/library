-- Bresenham line-of-sight field of view.
local FOV = {}
local Tiles = require("src.world.tiles")

local function lineOfSight(grid, x0, y0, x1, y1)
    local dx, dy = math.abs(x1 - x0), math.abs(y1 - y0)
    local sx = x0 < x1 and 1 or -1
    local sy = y0 < y1 and 1 or -1
    local err = dx - dy
    local x, y = x0, y0

    while true do
        if x == x1 and y == y1 then return true end
        if not (x == x0 and y == y0) then
            if not grid:inBounds(x, y) or Tiles.blocksSight(grid:get(x, y)) then
                return false
            end
        end
        local e2 = 2 * err
        if e2 > -dy then err = err - dy; x = x + sx end
        if e2 < dx then err = err + dx; y = y + sy end
    end
end

FOV.lineOfSight = lineOfSight

function FOV.compute(grid, ox, oy, radius, visible)
    visible = visible or {}
    for key in pairs(visible) do visible[key] = nil end

    for y = oy - radius, oy + radius do
        for x = ox - radius, ox + radius do
            local dx, dy = x - ox, y - oy
            if dx * dx + dy * dy <= radius * radius and grid:inBounds(x, y) then
                if lineOfSight(grid, ox, oy, x, y) then
                    visible[grid:index(x, y)] = true
                end
            end
        end
    end
    return visible
end

return FOV
