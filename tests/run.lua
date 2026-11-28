-- Headless tests: luajit tests/run.lua
package.path = "./?.lua;" .. package.path
local unpack = table.unpack or unpack

local failures, count = 0, 0

local function test(name, fn)
	count = count + 1
	local ok, err = pcall(fn)
	if not ok then
		failures = failures + 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

local function ok(value, message)
	if not value then error(message or "expected a truthy value", 2) end
end

local function eq(actual, expected, message)
	if actual ~= expected then
		error((message or "values differ") .. ": "
			.. tostring(actual) .. " ~= " .. tostring(expected), 2)
	end
end

local function makeGraphics(width, height)
	width = width or 960
	height = height or 640
	local calls = {}
	local font = { getWidth = function(_, text) return #tostring(text) * 8 end }
	local g = { calls = calls, font = font }

	local function record(name)
		return function(...)
			calls[#calls + 1] = { name, ... }
		end
	end

	g.setColor = record("setColor")
	g.setBackgroundColor = record("setBackgroundColor")
	g.clear = record("clear")
	g.setFont = record("setFont")
	g.print = record("print")
	g.printf = record("printf")
	g.rectangle = record("rectangle")
	g.line = record("line")
	g.polygon = record("polygon")
	g.setLineWidth = record("setLineWidth")
	g.push = record("push")
	g.pop = record("pop")
	g.translate = record("translate")
	g.newFont = function() return font end
	g.getWidth = function() return width end
	g.getHeight = function() return height end
	g.getDimensions = function() return width, height end
	return g
end

local function makeLove(version, width, height)
	local graphics = makeGraphics(width, height)
	local stub = {
		getVersion = function() return unpack(version) end,
		graphics = graphics,
		keyboard = {
			setKeyRepeat = function() end,
			isDown = function() return false end,
		},
		event = { quit = function() end },
	}
	return stub, graphics
end

local function withLove(version, fn, width, height)
	local stub, graphics = makeLove(version, width, height)
	local saved = love
	love = stub
	package.loaded["src.core.compat"] = nil
	local okCall, err = pcall(fn, stub, graphics)
	package.loaded["src.core.compat"] = nil
	love = saved
	if not okCall then error(err, 0) end
end

local RNG = require("src.core.rng")
local Log = require("src.core.log")
local Grid = require("src.core.grid")
local FOV = require("src.core.fov")
local Tiles = require("src.world.tiles")
local Dungeon = require("src.world.dungeon")
local Level = require("src.world.level")
local Actions = require("src.systems.actions")
local Explorer = require("src.entities.explorer")

local function reachable(grid, from, to)
	local seen, queue = {}, { from }
	seen[grid:index(from.x, from.y)] = true
	local head = 1
	while head <= #queue do
		local node = queue[head]
		head = head + 1
		for _, spot in ipairs(grid:neighbors(node.x, node.y)) do
			local index = grid:index(spot.x, spot.y)
			if not seen[index] and not Tiles.solid(grid:get(spot.x, spot.y)) then
				seen[index] = true
				table.insert(queue, spot)
			end
		end
	end
	return seen[grid:index(to.x, to.y)] == true
end

local function inRoom(room, x, y)
	return x >= room.x and x <= room.x + room.w - 1
		and y >= room.y and y <= room.y + room.h - 1
end

local function freeNeighbor(level, x, y)
	for _, spot in ipairs(level.grid:neighbors(x, y)) do
		if level:isWalkable(spot.x, spot.y)
			and not (spot.x == level.goal.x and spot.y == level.goal.y)
			and not level:sceneryAt(spot.x, spot.y)
			and not (level.librarian and level.librarian.x == spot.x
				and level.librarian.y == spot.y) then
			return spot
		end
	end
	return nil
end

local function makeCtx(level)
	local ctx = {
		level = level,
		player = Explorer.new(level.entry.x, level.entry.y),
		log = Log.new(10),
		book = { title = "Test Book", author = "Test Author" },
		floor = 1,
		needsFloor = false,
		won = false,
		hintSteps = 0,
	}
	function ctx:clearHint()
		self.hintSteps = 0
		self.hintDx, self.hintDy = nil, nil
	end
	return ctx
end

test("rng is deterministic and bounded", function()
	local a, b = RNG.new(1234), RNG.new(1234)
	for _ = 1, 32 do eq(a:next(), b:next()) end
	local r = RNG.new(99)
	for _ = 1, 100 do
		local value = r:int(3, 9)
		ok(value >= 3 and value <= 9, "int outside range")
	end
	eq(RNG.shuffle, nil, "unused shuffle should stay removed")
end)

test("log keeps the newest entries", function()
	local log = Log.new(3)
	for i = 1, 6 do log:add("entry " .. i) end
	eq(#log.entries, 3)
	eq(log.entries[1].text, "entry 4")
	eq(log.entries[3].text, "entry 6")
	eq(Log.clear, nil, "unused clear should stay removed")
end)

test("grid indexes and neighbors correctly", function()
	local grid = Grid.new(3, 2, 0)
	eq(grid:index(2, 2), 5)
	eq(grid:inBounds(4, 1), false)
	eq(grid:set(2, 2, 7), true)
	eq(grid:get(2, 2), 7)
	eq(#grid:neighbors(2, 1), 3)
	eq(#grid:neighbors(2, 1, true), 5)
end)

test("fov respects opaque tiles", function()
	local grid = Grid.new(7, 7, Tiles.AISLE)
	grid:set(2, 2, Tiles.SHELF)
	local visible = FOV.compute(grid, 1, 1, 6, {})
	eq(visible[grid:index(2, 2)], true)
	eq(visible[grid:index(3, 3)] or false, false)
	eq(FOV.lineOfSight, nil, "unused export should stay removed")
end)

test("dungeon places a reachable goal and no dead fields", function()
	local dungeon = Dungeon.generate(48, 30, RNG.new(4242),
		{ final = false, maxRooms = 14 })
	eq(dungeon.goalTile, Tiles.STAIRS)
	eq(dungeon.final, nil)
	eq(dungeon.goalDistance, nil)
	ok(reachable(dungeon.grid, dungeon.entry, dungeon.goal), "goal is unreachable")

	local final = Dungeon.generate(48, 30, RNG.new(4243),
		{ final = true, maxRooms = 14 })
	eq(final.goalTile, Tiles.BOOK)
end)

test("librarian stays in her room and bumps into the player", function()
	local level = Level.new(48, 30, RNG.new(777),
		{ final = false, maxRooms = 14, scenery = 5 })
	local librarian = level.librarian
	ok(librarian ~= nil, "no librarian generated")
	local room = librarian.room
	ok(room ~= nil, "librarian has no room")
	ok(inRoom(room, librarian.x, librarian.y), "librarian starts outside her room")

	local spot = nil
	for y = room.y + 1, room.y + room.h - 2 do
		for x = room.x + 1, room.x + room.w - 2 do
			if level:isWalkable(x, y) and not level:sceneryAt(x, y)
				and not (x == level.goal.x and y == level.goal.y) then
				spot = { x = x, y = y }
				break
			end
		end
		if spot then break end
	end
	ok(spot ~= nil, "no walkable spot in librarian room")

	local player = { x = spot.x, y = spot.y }
	local log = Log.new(5)
	local ctx = { log = log }
	librarian:notice(player, ctx)
	eq(#log.entries, 0, "librarian called out")

	local beside = nil
	for _, neighbor in ipairs(level.grid:neighbors(spot.x, spot.y)) do
		if inRoom(room, neighbor.x, neighbor.y)
			and level:isWalkable(neighbor.x, neighbor.y)
			and not level:sceneryAt(neighbor.x, neighbor.y)
			and not (neighbor.x == level.goal.x and neighbor.y == level.goal.y) then
			beside = neighbor
			break
		end
	end
	ok(beside ~= nil, "no free neighbor beside player")

	librarian.x, librarian.y = beside.x, beside.y
	eq(librarian:wander(level, player, ctx), false, "librarian did not bump")
	eq(librarian.x, beside.x, "librarian moved onto player")
	eq(librarian.y, beside.y, "librarian moved onto player")
	eq(#log.entries, 1, "missing bump message")
	ok(log.entries[1].text:find("Ssh", 1, true), "missing bump message")

	player.x, player.y = 1000, 1000
	librarian:notice(player, ctx)
	eq(librarian.contacted, false, "contact did not reset after leaving")
	for _ = 1, 50 do
		librarian:wander(level, player)
		ok(inRoom(room, librarian.x, librarian.y), "librarian left her room")
	end
end)

test("actions handle walls, stairs, book, hint, and librarian", function()
	local level = Level.new(48, 30, RNG.new(31337),
		{ final = false, maxRooms = 14, scenery = 5 })
	local ctx = makeCtx(level)

	ctx.player.x, ctx.player.y = 1, 1
	eq(Actions.tryStep(ctx, -1, 0), false)
	eq(ctx.player.x, 1)
	eq(ctx.player.y, 1)

	ok(Actions.hint(ctx), "hint failed")
	eq(ctx.hintSteps, 5)
	ok(ctx.hintDx ~= 0 or ctx.hintDy ~= 0, "hint has no direction")

	local before = freeNeighbor(level, level.goal.x, level.goal.y)
	ok(before ~= nil, "no free neighbor beside stairs")
	ctx.player.x, ctx.player.y = before.x, before.y
	ctx.hintSteps = 3
	eq(Actions.tryStep(ctx, level.goal.x - before.x, level.goal.y - before.y), true)
	eq(ctx.floor, 2)
	eq(ctx.needsFloor, true)
	eq(ctx.hintSteps, 0, "hint not cleared on stairs")

	local finalLevel = Level.new(48, 30, RNG.new(31338),
		{ final = true, maxRooms = 14, scenery = 5 })
	local winCtx = makeCtx(finalLevel)
	local winFrom = freeNeighbor(finalLevel, finalLevel.goal.x, finalLevel.goal.y)
	ok(winFrom ~= nil, "no free neighbor beside book")
	winCtx.player.x, winCtx.player.y = winFrom.x, winFrom.y
	eq(Actions.tryStep(winCtx, finalLevel.goal.x - winFrom.x,
		finalLevel.goal.y - winFrom.y), true)
	eq(winCtx.won, true)

	local bumpCtx = makeCtx(level)
	local librarian = level.librarian
	local beside = freeNeighbor(level, librarian.x, librarian.y)
	ok(beside ~= nil, "no free neighbor beside librarian")
	bumpCtx.player.x, bumpCtx.player.y = beside.x, beside.y
	local x, y = bumpCtx.player.x, bumpCtx.player.y
	eq(Actions.tryStep(bumpCtx, librarian.x - x, librarian.y - y), false)
	eq(bumpCtx.player.x, x)
	eq(bumpCtx.player.y, y)
	ok(bumpCtx.log.entries[#bumpCtx.log.entries].text:find("Ssh", 1, true),
		"missing bump message")
end)

test("compat adapts legacy colors and leaves modern colors alone", function()
	withLove({ 0, 9, 2, "Baby Inspector" }, function()
		local stub = love
		require("src.core.compat")
		love.graphics.setColor(1, 0.5, 0, 0.25)
		love.graphics.setBackgroundColor(1, 0.99, 0.96)
		love.graphics.clear(1, 0.98, 0.88)
		love.graphics.clear()
		local calls = stub.graphics.calls
		eq(calls[1][1], "setColor")
		eq(calls[1][2], 255)
		eq(math.floor(calls[1][3] + 0.5), 128)
		eq(calls[2][1], "setBackgroundColor")
		eq(math.floor(calls[2][3] + 0.5), 252)
		eq(calls[3][1], "setBackgroundColor")
		eq(calls[4][1], "clear")
		eq(#calls[4], 1, "clear should take no color args on 0.9")
	end)

	withLove({ 11, 5, 0, "Mysterious" }, function()
		local stub = love
		local original = stub.graphics.setColor
		require("src.core.compat")
		eq(stub.graphics.setColor, original, "modern setColor was wrapped")
		love.graphics.setColor(1, 0.5, 0, 1)
		eq(stub.graphics.calls[1][2], 1)
	end)
end)

test("centered text helper uses shared defaults", function()
	withLove({ 11, 5, 0, "Mysterious" }, function()
		local graphics = love.graphics
		local centered = require("src.ui.centered").draw
		local color = { 0.2, 0.3, 0.4 }
		centered("hello", graphics.font, 42, color)
		eq(graphics.calls[1][1], "setFont")
		eq(graphics.calls[1][2], graphics.font)
		eq(graphics.calls[2][1], "setColor")
		eq(graphics.calls[2][2], color)
		eq(graphics.calls[3][1], "printf")
		eq(graphics.calls[3][2], "hello")
		eq(graphics.calls[3][4], 42)
		eq(graphics.calls[3][6], "center")
	end)
end)

test("theme starts light and t toggles the palette", function()
	local Theme = require("src.ui.theme")
	withLove({ 11, 5, 0, "Mysterious" }, function(stub, graphics)
		Theme.set("light")
		dofile("main.lua")
		love.load()
		eq(Theme.current, "light")
		local lightBackground = Theme.color("background")
		local before = #graphics.calls
		love.draw()
		eq(graphics.calls[before + 1][1], "clear")
		eq(graphics.calls[before + 1][2], lightBackground)

		love.keypressed("t")
		eq(Theme.current, "dark")
		ok(Theme.color("background")[1] < 0.2, "dark background is not dark")
		before = #graphics.calls
		love.draw()
		eq(graphics.calls[before + 1][2], Theme.color("background"))

		love.keypressed("return")
		love.keypressed("t")
		eq(Theme.current, "light")
		eq(Theme.color("background"), lightBackground)
	end)
	Theme.set("light")
end)

test("theme adapts authored colors without mutating them", function()
	local Theme = require("src.ui.theme")
	Theme.set("light")
	local tile = { 0.4, 0.24, 0.2 }
	eq(Theme.adapt(tile), tile)
	Theme.set("dark")
	local adapted = Theme.adapt(tile)
	ok(adapted[1] > tile[1], "dark palette did not lift the color")
	eq(tile[1], 0.4, "source color was mutated")
	Theme.set("light")
end)

test("window starts at the 640x480 minimum and is resizable", function()
	local env = { love = {} }
	local chunk = assert(loadfile("conf.lua"))
	setfenv(chunk, env)
	chunk()
	local t = { window = {}, modules = {} }
	env.love.conf(t)
	eq(t.window.width, 640)
	eq(t.window.height, 480)
	eq(t.window.minwidth, 640)
	eq(t.window.minheight, 480)
	eq(t.window.resizable, true)
end)

test("game draws at minimum and larger window sizes", function()
	for _, size in ipairs({ { 640, 480 }, { 1280, 800 } }) do
		withLove({ 11, 5, 0, "Mysterious" }, function(stub, graphics)
			dofile("main.lua")
			love.load()
			love.draw()
			love.keypressed("return")
			love.draw()
			ok(#graphics.calls > 0, "no draw calls at " .. size[1] .. "x" .. size[2])
		end, size[1], size[2])
	end
end)

test("game boots and runs a short headless session", function()
	withLove({ 11, 5, 0, "Mysterious" }, function()
		dofile("main.lua")
		love.load()
		love.draw()
		love.keypressed("return")
		love.draw()
		for _, key in ipairs({ "up", "down", "left", "right", "?", "s" }) do
			love.keypressed(key)
			love.keyreleased(key)
			love.update(0.1)
			love.draw()
		end
		love.keypressed("escape")
		love.textinput("1")
		love.draw()
		love.keypressed("return")
		love.update(0.016)
		love.draw()
	end)
end)

test("workflow runs tests on PRs and keeps the XP runtime", function()
	local file = assert(io.open(".github/workflows/build.yml", "r"))
	local yaml = file:read("*a")
	file:close()
	ok(yaml:find("  test:\n", 1, true), "missing test job")
	ok(yaml:find("luajit tests/run.lua", 1, true), "missing test command")
	ok(yaml:find("needs: test", 1, true), "builds are not gated on tests")
	ok(yaml:find('love_version: "0.9.2"', 1, true), "XP version changed")
	ok(yaml:find("archive: love-0.9.2-win32.zip", 1, true), "XP archive changed")
	ok(yaml:find('t.version = "0.9.2"', 1, true), "XP conf retarget changed")
	ok(yaml:find("'tests/*'", 1, true), "tests should not ship in game.love")
end)

if failures > 0 then
	print(string.format("FAILED %d/%d tests", failures, count))
	os.exit(1)
end
print(string.format("ok %d tests", count))
