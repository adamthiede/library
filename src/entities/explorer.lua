local Explorer = {}
Explorer.__index = Explorer

function Explorer.new(x, y)
    return setmetatable({
        x = x,
        y = y,
        glyph = "@",
        color = { 0.24, 0.08, 0.42 },
        sight = 8,
    }, Explorer)
end

function Explorer:move(dx, dy)
    self.x, self.y = self.x + dx, self.y + dy
end

return Explorer
