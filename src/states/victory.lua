local Victory = {}
local centered = require("src.ui.centered").draw
local Theme = require("src.ui.theme")

function Victory:draw(ctx)
	love.graphics.clear(Theme.color("victoryBackground"))
	centered("You found", ctx.fontTitle, 120, Theme.color("victoryTitle"))
	centered(ctx.book.title .. " by " .. ctx.book.author, ctx.font, 210)
	centered("Found on floor " .. ctx.floor .. ".", ctx.fontSmall, 290)
	centered("Seed: " .. ctx.seed, ctx.fontSmall, 320)
	centered("restart game: r  |  menu: Esc", ctx.font, 390, Theme.color("success"))
	love.graphics.setColor(Theme.color("white"))
end

function Victory:keypressed(ctx, states, key)
	if key == "r" or key == "return" then
		ctx:newRun(nil)
		states:switch("game", ctx)
	elseif key == "escape" then
		states:switch("menu", ctx)
	end
end

return Victory
