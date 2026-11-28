local Log = {}
Log.__index = Log

function Log.new(capacity)
    return setmetatable({ entries = {}, capacity = capacity or 7 }, Log)
end

function Log:add(text, color)
    table.insert(self.entries, { text = text, color = color or { 0.18, 0.16, 0.15 } })
    while #self.entries > self.capacity do table.remove(self.entries, 1) end
end

function Log:clear()
    self.entries = {}
end

return Log
