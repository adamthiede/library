local Librarian = {}
Librarian.__index = Librarian

local function inRoom(room, x, y)
	return room == nil
		or (x >= room.x and x <= room.x + room.w - 1
			and y >= room.y and y <= room.y + room.h - 1)
end

local function isFree(level, x, y, player, room)
	return inRoom(room, x, y)
		and level:isWalkable(x, y)
		and not (x == level.goal.x and y == level.goal.y)
		and not (x == player.x and y == player.y)
		and not level:sceneryAt(x, y)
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

-- Call out once when the player comes into her room; reset when they leave.
function Librarian:notice(player, ctx)
	if not self:sees(player) then
		self.contacted = false
		return false
	end
	if self.contacted then return false end

	self.contacted = true
	ctx.log:add('Librarian: "Over here!"', { 0.3, 0.1, 0.5 })
	return true
end

function Librarian:wander(level, player)
	local options = {}
	for _, spot in ipairs(level.grid:neighbors(self.x, self.y)) do
		if isFree(level, spot.x, spot.y, player, self.room) then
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
	self.x, self.y = nextSpot.x, nextSpot.y
	return true
end

return Librarian
