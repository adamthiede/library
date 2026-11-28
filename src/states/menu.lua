local Menu = {}
local centered = require("src.ui.centered").draw
local Theme = require("src.ui.theme")

function Menu:enter(ctx)
	ctx.seedInput = ""
	ctx.levelSize = ctx.levelSize or "small"
end

function Menu:draw(ctx)
	love.graphics.clear(Theme.color("background"))
	centered("The Mysterious Library", ctx.fontTitle, 120, Theme.color("title"))
	centered("Search for a lost book.", ctx.fontSmall, 190)
	centered("The book is 5 - 10 staircases down.", ctx.fontSmall, 216)
	centered("Level size: " .. ctx.levelSize .. "  (s = small, l = large)",
		ctx.fontSmall, 248, Theme.color("info"))
	centered("Press Enter to begin!", ctx.font, 290, Theme.color("success"))
	love.graphics.setFont(ctx.fontSmall)
	love.graphics.setColor(Theme.color("seed"))
	love.graphics.print("Seed: " .. (ctx.seedInput ~= "" and ctx.seedInput or "random"),
		16, love.graphics.getHeight() - 26)
	love.graphics.setColor(Theme.color("white"))
end

function Menu:keypressed(ctx, states, key)
	if key == "escape" then
		love.event.quit()
	elseif key == "return" or key == "kpenter" then
		ctx:newRun(tonumber(ctx.seedInput))
		states:switch("game", ctx)
	elseif key == "s" or key == "left" then
		ctx.levelSize = "small"
	elseif key == "l" or key == "right" then
		ctx.levelSize = "large"
	elseif key == "backspace" then
		ctx.seedInput = ctx.seedInput:sub(1, -2)
	elseif key:match("^%d$") and #ctx.seedInput < 10 then
		ctx.seedInput = ctx.seedInput .. key
	end
end

return Menu
