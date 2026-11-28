local Librarian = {}
Librarian.__index = Librarian

local function inRoom(room, x, y)
	return room == nil
		or (x >= room.x and x <= room.x + room.w - 1
			and y >= room.y and y <= room.y + room.h - 1)
end

local function isFree(level, x, y, room)
	return inRoom(room, x, y)
		and level:isWalkable(x, y)
		and not (x == level.goal.x and y == level.goal.y)
		and not level:sceneryAt(x, y)
end

local SUSH_TEXT = 'Librarian: "Ssh!"'
local SUSH_COLOR = { 0.3, 0.1, 0.5 }

function Librarian:shush(ctx)
	ctx.log:add(SUSH_TEXT, SUSH_COLOR)
end

function Librarian.new(x, y, rng, room)
	return setmetatable({
		x = x,
		y = y,
		glyph = "L",
		color = { 0.05, 0.28, 0.3 },
		rng = rng,
		room = room,
		contacted = false,
	}, Librarian)
end

function Librarian:sees(player)
	return self.room ~= nil and inRoom(self.room, player.x, player.y)
end

-- Track whether the player is in her room; no callout.
function Librarian:notice(player)
	if not self:sees(player) then
		self.contacted = false
		return false
	end
	if self.contacted then return false end

	self.contacted = true
	return true
end

function Librarian:wander(level, player, ctx)
	local options = {}
	for _, spot in ipairs(level.grid:neighbors(self.x, self.y)) do
		local isPlayer = spot.x == player.x and spot.y == player.y
		if isFree(level, spot.x, spot.y, self.room)
			and (not isPlayer or self:sees(player)) then
			table.insert(options, spot)
		end
	end
	if #options == 0 then return false end

	local nextSpot = nil
	if self:sees(player) then
		local current = math.abs(player.x - self.x) + math.abs(player.y - self.y)
		local best = current
		local closest = {}
		for _, spot in ipairs(options) do
			local distance = math.abs(player.x - spot.x) + math.abs(player.y - spot.y)
			if distance < best then
				best = distance
				closest = { spot }
			elseif distance == best then
				table.insert(closest, spot)
			end
		end
		if #closest > 0 then nextSpot = self.rng:pick(closest) end
	end

	nextSpot = nextSpot or self.rng:pick(options)
	if nextSpot.x == player.x and nextSpot.y == player.y then
		if ctx then self:shush(ctx) end
		return false
	end

	self.x, self.y = nextSpot.x, nextSpot.y
	return true
end

return Librarian
