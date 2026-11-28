local Game = {}
local Actions = require("src.systems.actions")
local Renderer = require("src.ui.renderer")
local Hud = require("src.ui.hud")
local Theme = require("src.ui.theme")

function Game:enter(ctx)
    if not ctx.level then ctx:buildFloor() end
end

function Game:draw(ctx)
    love.graphics.clear(Theme.color("background"))
    Renderer.drawWorld(ctx)
    Hud.draw(ctx)
end

local MOVES = {
    up = { 0, -1 }, w = { 0, -1 }, kp8 = { 0, -1 },
    down = { 0, 1 }, s = { 0, 1 }, kp2 = { 0, 1 },
    left = { -1, 0 }, a = { -1, 0 }, kp4 = { -1, 0 },
    right = { 1, 0 }, d = { 1, 0 }, kp6 = { 1, 0 },
    kp7 = { -1, -1 }, kp9 = { 1, -1 },
    kp1 = { -1, 1 }, kp3 = { 1, 1 },
}

function Game:allowsRepeat(ctx, states, key)
    return MOVES[key] ~= nil
end

function Game:keypressed(ctx, states, key)
    if key == "escape" then
        states:switch("menu", ctx)
        return
    end

    local move = MOVES[key]
    if move then
        Actions.tryStep(ctx, move[1], move[2])
    elseif key == "?" or key == "/" then
        Actions.hint(ctx)
    end

    if ctx.needsFloor then
        ctx.needsFloor = false
        ctx:buildFloor()
    end
    if ctx.won then states:switch("victory", ctx) end
end

return Game
