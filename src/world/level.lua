local Level = {}
Level.__index = Level

local Dungeon = require("src.world.dungeon")
local Tiles = require("src.world.tiles")
local FOV = require("src.core.fov")
local RNG = require("src.core.rng")
local Scenery = require("src.data.scenery")
local Librarian = require("src.entities.librarian")

function Level.new(width, height, rng, options)
    options = options or {}
    local generated = Dungeon.generate(width, height, rng, options)
    local level = setmetatable({
        grid = generated.grid,
        rooms = generated.rooms,
        entry = generated.entry,
        goal = generated.goal,
        goalTile = generated.goalTile,
        final = generated.final,
        rng = rng,
        scenery = {},
        librarian = nil,
        visible = {},
        explored = {},
    }, Level)
    for i = 1, width * height do level.explored[i] = false end
    level:placeScenery(options.scenery or 14)
    level:placeLibrarian()
    return level
end

function Level:isWalkable(x, y)
    local tile = self.grid:get(x, y)
    return tile ~= nil and not Tiles.solid(tile)
end

function Level:sceneryAt(x, y)
    for _, object in ipairs(self.scenery) do
        if object.x == x and object.y == y then return object end
    end
    return nil
end

function Level:placeScenery(count)
    for _ = 1, count do
        local room = self.rng:pick(self.rooms)
        for _ = 1, 30 do
            local x = self.rng:int(room.x + 1, room.x + room.w - 2)
            local y = self.rng:int(room.y + 1, room.y + room.h - 2)
            if self:isWalkable(x, y)
                and self.grid:get(x, y) ~= Tiles.BOOK
                and self.grid:get(x, y) ~= Tiles.STAIRS
                and not (x == self.entry.x and y == self.entry.y)
                and not self:sceneryAt(x, y) then
                local def = Scenery.pick(self.rng)
                local note = def.notes and self.rng:pick(def.notes) or def.note
                table.insert(self.scenery, { def = def, note = note, x = x, y = y })
                break
            end
        end
    end
end

function Level:placeLibrarian()
    local rng = RNG.new(self.rng:int(1, 2147483646))
    for _ = 1, 200 do
        local room = self.rng:pick(self.rooms)
        local x = self.rng:int(room.x + 1, room.x + room.w - 2)
        local y = self.rng:int(room.y + 1, room.y + room.h - 2)
        if self:isWalkable(x, y)
            and not (x == self.entry.x and y == self.entry.y)
            and not (x == self.goal.x and y == self.goal.y)
            and not self:sceneryAt(x, y) then
            self.librarian = Librarian.new(x, y, rng, room)
            return
        end
    end
    for _, spot in ipairs(self.grid:neighbors(self.entry.x, self.entry.y)) do
        if self:isWalkable(spot.x, spot.y)
            and not (spot.x == self.goal.x and spot.y == self.goal.y)
            and not self:sceneryAt(spot.x, spot.y) then
            self.librarian = Librarian.new(spot.x, spot.y, rng, self.rooms[1])
            return
        end
    end
end

function Level:updateFOV(x, y, radius)
    FOV.compute(self.grid, x, y, radius, self.visible)
    for index in pairs(self.visible) do self.explored[index] = true end
end

function Level:isVisible(x, y)
    if not self.grid:inBounds(x, y) then return false end
    return self.visible[self.grid:index(x, y)] == true
end

return Level
