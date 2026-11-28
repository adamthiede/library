local Menu = {}

local function centered(text, font, y, color)
	love.graphics.setFont(font)
	love.graphics.setColor(color or { 0.16, 0.14, 0.13 })
	love.graphics.printf(text, 0, y, love.graphics.getWidth(), "center")
end

function Menu:enter(ctx)
	ctx.seedInput = ""
	ctx.levelSize = ctx.levelSize or "small"
end

function Menu:draw(ctx)
	love.graphics.clear(1, 0.99, 0.96)
	centered("The Mysterious Library", ctx.fontTitle, 120, { 0.26, 0.1, 0.34 })
	centered("Search for a lost book.", ctx.fontSmall, 190)
	centered("The book is 5 - 10 staircases down.", ctx.fontSmall, 216)
	centered("Level size: " .. ctx.levelSize .. "  (s = small, l = large)",
		ctx.fontSmall, 248, { 0.1, 0.28, 0.5 })
	centered("Press Enter to begin!", ctx.font, 290, { 0.08, 0.35, 0.14 })
	love.graphics.setFont(ctx.fontSmall)
	love.graphics.setColor(0.28, 0.12, 0.5)
	love.graphics.print("Seed: " .. (ctx.seedInput ~= "" and ctx.seedInput or "random"),
		16, love.graphics.getHeight() - 26)
	love.graphics.setColor(1, 1, 1)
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
