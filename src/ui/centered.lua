local Centered = {}
local Theme = require("src.ui.theme")

function Centered.draw(text, font, y, color)
	love.graphics.setFont(font)
	love.graphics.setColor(color or Theme.color("ink"))
	love.graphics.printf(text, 0, y, love.graphics.getWidth(), "center")
end

return Centered
