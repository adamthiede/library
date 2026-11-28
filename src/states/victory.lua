local Victory = {}

local function centered(text, font, y, color)
	love.graphics.setFont(font)
	love.graphics.setColor(color or { 0.16, 0.14, 0.13 })
	love.graphics.printf(text, 0, y, love.graphics.getWidth(), "center")
end

function Victory:draw(ctx)
	love.graphics.clear(1, 0.98, 0.88)
	centered("You found", ctx.fontTitle, 120, { 0.58, 0.16, 0.36 })
	centered(ctx.book.title .. " by " .. ctx.book.author, ctx.font, 210)
	centered("Found on floor " .. ctx.floor .. ".", ctx.fontSmall, 290)
	centered("Seed: " .. ctx.seed, ctx.fontSmall, 320)
	centered("restart game: r  |  menu: Esc", ctx.font, 390, { 0.08, 0.35, 0.14 })
	love.graphics.setColor(1, 1, 1)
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
