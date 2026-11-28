local Hud = {}
local Theme = require("src.ui.theme")

local function wrap(text, maxWidth, font)
	local lines, current = {}, ""

	local function pushChunk(chunk)
		if font:getWidth(chunk) <= maxWidth then
			current = chunk
			return
		end
		local part = ""
		for char in chunk:gmatch(".") do
			if font:getWidth(part .. char) <= maxWidth then
				part = part .. char
			else
				if part ~= "" then table.insert(lines, part) end
				part = char
			end
		end
		current = part
	end

	for word in text:gmatch("%S+") do
		local candidate = current == "" and word or current .. " " .. word
		if font:getWidth(candidate) <= maxWidth then
			current = candidate
		else
			if current ~= "" then table.insert(lines, current) end
			pushChunk(word)
		end
	end
	if current ~= "" then table.insert(lines, current) end
	return lines
end

function Hud.draw(ctx)
	local width, height = love.graphics.getDimensions()
	local x = width - Theme.hudWidth
	local margin = Theme.margin
	local maxWidth = Theme.hudWidth - margin * 2
	local lineHeight = 20
	local helpY = height - 62

	love.graphics.setColor(0.995, 0.985, 0.95)
	love.graphics.rectangle("fill", x, 0, Theme.hudWidth, height)
	love.graphics.setColor(0.35, 0.28, 0.2)
	love.graphics.line(x, 0, x, height)
	love.graphics.setColor(1, 1, 1)

	love.graphics.setFont(ctx.fontSmall)
	local line = margin
	local ink = { 0.14, 0.12, 0.11 }
	local purple = { 0.3, 0.1, 0.5 }
	local teal = { 0.1, 0.28, 0.5 }
	local full = false

	local function label(text, color)
		if full then return end
		for _, part in ipairs(wrap(text, maxWidth, ctx.fontSmall)) do
			if line + lineHeight > helpY - 8 then
				full = true
				return
			end
			love.graphics.setColor(color or ink)
			love.graphics.print(part, x + margin, line)
			line = line + lineHeight
		end
	end

	label("The Mysterious Library", purple)
	label("Floor " .. ctx.floor, teal)
	label("Book:", purple)
	label(ctx.book.title, purple)
	label("Seed " .. ctx.seed)

	line = line + 8
	label("-- WHISPERS --")
	for _, entry in ipairs(ctx.log.entries) do label(entry.text, entry.color) end

	love.graphics.setColor(0.2, 0.17, 0.15)
	love.graphics.print("move: WASD/arrows/numpad", x + margin, helpY)
	love.graphics.print("menu: esc", x + margin, helpY + 16)
	love.graphics.print("next floor: S | hint: ?", x + margin, helpY + 32)
	love.graphics.setColor(1, 1, 1)
end

return Hud
