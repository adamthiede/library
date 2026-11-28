local Centered = {}

local INK = { 0.16, 0.14, 0.13 }

function Centered.draw(text, font, y, color)
	love.graphics.setFont(font)
	love.graphics.setColor(color or INK)
	love.graphics.printf(text, 0, y, love.graphics.getWidth(), "center")
end

return Centered
