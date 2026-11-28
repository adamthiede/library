local Librarian = {}
Librarian.__index = Librarian

local function isFree(level, x, y, player)
    return level:isWalkable(x, y)
        and not (x == level.goal.x and y == level.goal.y)
        and not (x == player.x and y == player.y)
        and not level:sceneryAt(x, y)
end

function Librarian.new(x, y, rng)
    return setmetatable({
        x = x,
        y = y,
        glyph = "L",
        color = { 0.05, 0.28, 0.3 },
        rng = rng,
    }, Librarian)
end

function Librarian:wander(level, player)
    local options = {}
    for _, spot in ipairs(level.grid:neighbors(self.x, self.y)) do
        if isFree(level, spot.x, spot.y, player) then
            table.insert(options, spot)
        end
    end
    if #options == 0 then return false end

    local nextSpot = self.rng:pick(options)
    self.x, self.y = nextSpot.x, nextSpot.y
    return true
end

return Librarian
