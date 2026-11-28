local Actions = {}
local Tiles = require("src.world.tiles")

local function compass(dx, dy)
    if dx == 0 then return dy < 0 and "north" or "south" end
    if dy == 0 then return dx < 0 and "west" or "east" end
    local vertical = dy < 0 and "north" or "south"
    local horizontal = dx < 0 and "west" or "east"
    return vertical .. horizontal
end

local function adjacentDirection(dx, dy)
    local sx = dx == 0 and 0 or (dx > 0 and 1 or -1)
    local sy = dy == 0 and 0 or (dy > 0 and 1 or -1)
    local ax, ay = math.abs(dx), math.abs(dy)
    if ax > ay * 2 then sy = 0 elseif ay > ax * 2 then sx = 0 end
    return sx, sy
end

local function describe(object)
    local def = object.def
    return (def.article and def.article ~= "" and def.article .. " " or "")
        .. def.name .. ". " .. (object.note or def.note)
end

local function clearHint(ctx)
    ctx.hintSteps = 0
    ctx.hintDx, ctx.hintDy = nil, nil
end

function Actions.tryStep(ctx, dx, dy)
    local player, level = ctx.player, ctx.level
    local nx, ny = player.x + dx, player.y + dy

    if not level:isWalkable(nx, ny) then return false end

    local librarian = level.librarian
    if librarian and librarian.x == nx and librarian.y == ny then
        ctx.log:add('Librarian: "Ssh!"', { 0.3, 0.1, 0.5 })
        return false
    end

    player:move(dx, dy)
    if librarian then
        librarian:notice(player, ctx)
        librarian:wander(level, player)
    end
    level:updateFOV(player.x, player.y, player.sight)

    if ctx.hintSteps and ctx.hintSteps > 0 then
        ctx.hintSteps = ctx.hintSteps - 1
        if ctx.hintSteps <= 0 then clearHint(ctx) end
    end

    local object = level:sceneryAt(player.x, player.y)
    if object then ctx.log:add(describe(object), { 0.35, 0.3, 0.5 }) end

    local tile = level.grid:get(player.x, player.y)
    if tile == Tiles.STAIRS then
        clearHint(ctx)
        ctx.floor = ctx.floor + 1
        ctx.needsFloor = true
        ctx.log:add("Down to floor " .. ctx.floor .. ".", { 0.25, 0.45, 0.65 })
    elseif tile == Tiles.BOOK then
        clearHint(ctx)
        ctx.won = true
        ctx.log:add("There it is: " .. ctx.book.title .. "!", { 0.9, 0.35, 0.65 })
    end

    return true
end

function Actions.hint(ctx)
    local goal = ctx.level.goal
    local dx, dy = goal.x - ctx.player.x, goal.y - ctx.player.y
    ctx.hintDx, ctx.hintDy = adjacentDirection(dx, dy)
    ctx.hintSteps = 5

    if ctx.hintDx == 0 and ctx.hintDy == 0 then
        ctx.log:add("You are standing right on it!", { 0.85, 0.12, 0.1 })
        return true
    end

    if ctx.level.goalTile == Tiles.BOOK then
        ctx.log:add("The book seems to be to the " .. compass(dx, dy) .. ".",
            { 0.85, 0.12, 0.1 })
    else
        ctx.log:add("A cool draft comes from the " .. compass(dx, dy) .. ".",
            { 0.25, 0.45, 0.65 })
    end
    return true
end

return Actions
