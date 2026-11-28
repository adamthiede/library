-- Two-dimensional grid with 1-based coordinates.
local Grid = {}
Grid.__index = Grid

function Grid.new(width, height, fill)
    local cells = {}
    for i = 1, width * height do cells[i] = fill end
    return setmetatable({ w = width, h = height, cells = cells }, Grid)
end

function Grid:index(x, y)
    return (y - 1) * self.w + x
end

function Grid:inBounds(x, y)
    return x >= 1 and x <= self.w and y >= 1 and y <= self.h
end

function Grid:get(x, y)
    if not self:inBounds(x, y) then return nil end
    return self.cells[self:index(x, y)]
end

function Grid:set(x, y, value)
    if not self:inBounds(x, y) then return false end
    self.cells[self:index(x, y)] = value
    return true
end

local DIRECTIONS = {
    { x = 0, y = -1 }, { x = 1, y = 0 },
    { x = 0, y = 1 }, { x = -1, y = 0 },
}

function Grid:neighbors(x, y, diagonal)
    local result = {}
    for _, dir in ipairs(DIRECTIONS) do
        local nx, ny = x + dir.x, y + dir.y
        if self:inBounds(nx, ny) then
            table.insert(result, { x = nx, y = ny })
        end
    end
    if diagonal then
        for _, dx in ipairs({ -1, 1 }) do
            for _, dy in ipairs({ -1, 1 }) do
                local nx, ny = x + dx, y + dy
                if self:inBounds(nx, ny) then
                    table.insert(result, { x = nx, y = ny })
                end
            end
        end
    end
    return result
end

return Grid
