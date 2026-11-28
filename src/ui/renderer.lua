local Renderer = {}
local Tiles = require("src.world.tiles")
local Theme = require("src.ui.theme")

local function faded(color)
    local c = Theme.adapt(color)
    local background = Theme.color("background")
    return {
        c[1] * 0.45 + background[1] * 0.55,
        c[2] * 0.45 + background[2] * 0.55,
        c[3] * 0.45 + background[3] * 0.55,
    }
end

local function drawHintArrow(cx, cy, angle)
    local fx, fy = math.cos(angle), math.sin(angle)
    local px, py = -fy, fx
    local tipX, tipY = cx + fx * 7, cy + fy * 7
    local baseX, baseY = cx - fx * 2, cy - fy * 2
    local leftX, leftY = baseX + px * 4, baseY + py * 4
    local rightX, rightY = baseX - px * 4, baseY - py * 4

    love.graphics.setColor(Theme.color("hint"))
    love.graphics.polygon("fill", tipX, tipY, leftX, leftY, rightX, rightY)
    love.graphics.setLineWidth(2)
    love.graphics.line(baseX, baseY, cx - fx * 8, cy - fy * 8)
    love.graphics.setLineWidth(1)
end

function Renderer.drawWorld(ctx)
    local grid = ctx.level.grid
    local viewWidth = love.graphics.getWidth() - Theme.hudWidth
    local viewHeight = love.graphics.getHeight()
    local cols = math.max(1, math.floor(viewWidth / Theme.tile))
    local rows = math.max(1, math.floor(viewHeight / Theme.tile))

    local maxCamX = math.max(1, grid.w - cols + 1)
    local maxCamY = math.max(1, grid.h - rows + 1)
    local camX = math.max(1, math.min(maxCamX, ctx.player.x - math.floor(cols / 2)))
    local camY = math.max(1, math.min(maxCamY, ctx.player.y - math.floor(rows / 2)))

    love.graphics.setFont(ctx.font)
    love.graphics.push()
    love.graphics.translate(-(camX - 1) * Theme.tile, -(camY - 1) * Theme.tile)

    for y = camY, math.min(grid.h, camY + rows - 1) do
        for x = camX, math.min(grid.w, camX + cols - 1) do
            local index = grid:index(x, y)
            if ctx.level.explored[index] then
                local def = Tiles.get(grid:get(x, y))
                local color = ctx.level.visible[index] and Theme.adapt(def.color)
                    or faded(def.color)
                love.graphics.setColor(color)
                love.graphics.print(def.glyph, (x - 1) * Theme.tile + 5, (y - 1) * Theme.tile + 1)
            end
        end
    end

    for _, object in ipairs(ctx.level.scenery) do
        if ctx.level:isVisible(object.x, object.y) then
            love.graphics.setColor(Theme.adapt(object.def.color))
            love.graphics.print(object.def.glyph,
                (object.x - 1) * Theme.tile + 5, (object.y - 1) * Theme.tile + 1)
        end
    end

    local goal = ctx.level.goal
    if ctx.level:isVisible(goal.x, goal.y) then
        love.graphics.setColor(Theme.color("goal"))
        love.graphics.print("*", (goal.x - 1) * Theme.tile + 17, (goal.y - 1) * Theme.tile - 2)
    end

    local librarian = ctx.level.librarian
    if librarian and ctx.level:isVisible(librarian.x, librarian.y) then
        love.graphics.setColor(Theme.adapt(librarian.color))
        love.graphics.print(librarian.glyph,
            (librarian.x - 1) * Theme.tile + 5, (librarian.y - 1) * Theme.tile + 1)
    end

    love.graphics.setColor(Theme.adapt(ctx.player.color))
    love.graphics.print(ctx.player.glyph,
        (ctx.player.x - 1) * Theme.tile + 5, (ctx.player.y - 1) * Theme.tile + 1)

    if ctx.hintSteps and ctx.hintSteps > 0 and ctx.hintDx and ctx.hintDy then
        local hx, hy = ctx.player.x + ctx.hintDx, ctx.player.y + ctx.hintDy
        if grid:inBounds(hx, hy) then
            local px = (ctx.player.x - 1) * Theme.tile + Theme.tile / 2
            local py = (ctx.player.y - 1) * Theme.tile + Theme.tile / 2
            local mx = px + ctx.hintDx * Theme.tile / 2
            local my = py + ctx.hintDy * Theme.tile / 2
            drawHintArrow(mx, my, math.atan2(ctx.hintDy, ctx.hintDx))
        end
    end

    love.graphics.pop()
    love.graphics.setColor(Theme.color("white"))
end

return Renderer
