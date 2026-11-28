-- Room-and-aisle library generator. The exit (stairs or the missing book)
-- is placed in the room farthest from the entrance by walking distance.
local Dungeon = {}
local Grid = require("src.core.grid")
local Tiles = require("src.world.tiles")

local function carveRoom(grid, room)
    for y = room.y, room.y + room.h - 1 do
        for x = room.x, room.x + room.w - 1 do
            grid:set(x, y, Tiles.AISLE)
        end
    end
end

local function carveH(grid, x1, x2, y)
    local from, to = math.min(x1, x2), math.max(x1, x2)
    for x = from, to do grid:set(x, y, Tiles.AISLE) end
end

local function carveV(grid, y1, y2, x)
    local from, to = math.min(y1, y2), math.max(y1, y2)
    for y = from, to do grid:set(x, y, Tiles.AISLE) end
end

local function overlaps(a, b, padding)
    return a.x - padding <= b.x + b.w - 1
        and a.x + a.w - 1 + padding >= b.x
        and a.y - padding <= b.y + b.h - 1
        and a.y + a.h - 1 + padding >= b.y
end

local function connect(grid, a, b, rng)
    if rng:chance(0.5) then
        carveH(grid, a.cx, b.cx, a.cy)
        carveV(grid, a.cy, b.cy, b.cx)
    else
        carveV(grid, a.cy, b.cy, a.cx)
        carveH(grid, a.cx, b.cx, b.cy)
    end
end

local function farthestRoom(grid, rooms, entry)
    local distance = {}
    local queue = { { x = entry.x, y = entry.y, d = 0 } }
    distance[grid:index(entry.x, entry.y)] = 0
    local head = 1

    while head <= #queue do
        local node = queue[head]
        head = head + 1
        for _, neighbor in ipairs(grid:neighbors(node.x, node.y)) do
            local index = grid:index(neighbor.x, neighbor.y)
            if grid:get(neighbor.x, neighbor.y) == Tiles.AISLE and distance[index] == nil then
                distance[index] = node.d + 1
                table.insert(queue, { x = neighbor.x, y = neighbor.y, d = node.d + 1 })
            end
        end
    end

    local bestRoom, bestDistance = rooms[1], -1
    for _, room in ipairs(rooms) do
        local d = distance[grid:index(room.cx, room.cy)] or -1
        if d > bestDistance then bestRoom, bestDistance = room, d end
    end
    return bestRoom, bestDistance
end

function Dungeon.generate(width, height, rng, options)
    options = options or {}
    local final = options.final == true
    local maxRooms = options.maxRooms or 22
    local grid = Grid.new(width, height, Tiles.SHELF)
    local rooms = {}
    local attempts = 0

    while #rooms < maxRooms and attempts < maxRooms * 10 do
        attempts = attempts + 1
        local w = rng:int(5, 11)
        local h = rng:int(4, 8)
        if width - w - 2 >= 2 and height - h - 2 >= 2 then
            local room = {
                x = rng:int(2, width - w - 2),
                y = rng:int(2, height - h - 2),
                w = w, h = h,
            }
            room.cx = math.floor(room.x + w / 2)
            room.cy = math.floor(room.y + h / 2)

            local clear = true
            for _, other in ipairs(rooms) do
                if overlaps(room, other, 1) then clear = false; break end
            end
            if clear then
                carveRoom(grid, room)
                table.insert(rooms, room)
            end
        end
    end

    for i = 2, #rooms do connect(grid, rooms[i - 1], rooms[i], rng) end

    for _ = 1, math.floor(#rooms * 0.3) do
        local a, b = rng:pick(rooms), rng:pick(rooms)
        if a ~= b then connect(grid, a, b, rng) end
    end

    local entry = { x = rooms[1].cx, y = rooms[1].cy }
    local goalRoom, goalDistance = farthestRoom(grid, rooms, entry)
    local goal = { x = goalRoom.cx, y = goalRoom.cy }
    local goalTile = final and Tiles.BOOK or Tiles.STAIRS
    grid:set(goal.x, goal.y, goalTile)

    return {
        grid = grid,
        rooms = rooms,
        entry = entry,
        goal = goal,
        goalTile = goalTile,
        goalDistance = goalDistance,
        final = final,
    }
end

return Dungeon
