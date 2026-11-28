-- Compatibility for the LÖVE 0.9.2 runtime used by the Windows XP bundle.
-- 0.9.x takes 0-255 color components and clears with the background color;
-- 11.x takes 0-1 components and accepts color arguments to clear(). The game
-- is written against 11.x, so adapt only those calls on the legacy runtime.
local Compat = { legacy = false }

local major = 0
if love.getVersion then major = love.getVersion() end

if major < 10 then
	Compat.legacy = true
	local graphics = love.graphics
	local setColor = graphics.setColor
	local setBackgroundColor = graphics.setBackgroundColor
	local clear = graphics.clear

	local function scaled(...)
		if select("#", ...) == 0 then return end
		if select("#", ...) == 1 and type((...)) == "table" then
			local c = (...)
			return { c[1] * 255, c[2] * 255, c[3] * 255, (c[4] or 1) * 255 }
		end
		local r, g, b, a = ...
		return r * 255, g * 255, b * 255, (a or 1) * 255
	end

	function graphics.setColor(...)
		return setColor(scaled(...))
	end

	function graphics.setBackgroundColor(...)
		return setBackgroundColor(scaled(...))
	end

	function graphics.clear(...)
		if select("#", ...) > 0 then
			if select("#", ...) == 1 and type((...)) == "table" then
				local c = (...)
				setBackgroundColor(c[1] * 255, c[2] * 255, c[3] * 255,
					(c[4] or 1) * 255)
			else
				local r, green, b, a = ...
				setBackgroundColor(r * 255, green * 255, b * 255, (a or 1) * 255)
			end
		end
		return clear()
	end
end

return Compat
