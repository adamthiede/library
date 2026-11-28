local States = require("src.core.states")
local RNG = require("src.core.rng")
local Log = require("src.core.log")
local Explorer = require("src.entities.explorer")
local Level = require("src.world.level")
local Books = require("src.data.books")

local LEVEL_SIZES = {
    small = { width = 48, height = 30, rooms = 14, scenery = 10 },
    large = { width = 96, height = 60, rooms = 28, scenery = 20 },
}
local REPEAT_DELAY = 0.24
local REPEAT_INTERVAL = 0.10

local states = States.new()
local ctx = {
    seed = 0,
    seedInput = "",
    rng = RNG.new(os.time()),
    log = Log.new(7),
    floor = 1,
    levelSize = "small",
    totalFloors = 1,
    needsFloor = false,
    won = false,
}

function ctx:newRun(seed)
    self.seed = seed or os.time()
    self.rng = RNG.new(self.seed)
    self.levelsToDescend = self.rng:int(5, 10)
    self.totalFloors = self.levelsToDescend + 1
    self.book = Books.pick(self.rng)
    self.floor = 1
    self.needsFloor = false
    self.won = false
    self.log = Log.new(7)
    self.player = Explorer.new(1, 1)
    self.level = nil
    self.log:add("Welcome to the Mysterious Library. Start searching.",
        { 0.45, 0.25, 0.65 })
    self.log:add("Find " .. self.book.title .. " (B).", { 0.45, 0.25, 0.65 })
end

function ctx:buildFloor()
    local size = LEVEL_SIZES[self.levelSize] or LEVEL_SIZES.small
    self.level = Level.new(size.width, size.height, self.rng, {
        final = self.floor == self.totalFloors,
        floor = self.floor,
        maxRooms = size.rooms,
        scenery = size.scenery,
    })
    self.player.x, self.player.y = self.level.entry.x, self.level.entry.y
    self.level:updateFOV(self.player.x, self.player.y, self.player.sight)
    self.hintSteps = 0
    self.hintDx, self.hintDy = nil, nil
end

states:register("menu", require("src.states.menu"))
states:register("game", require("src.states.game"))
states:register("victory", require("src.states.victory"))
states:switch("menu", ctx)

local held = {}
local activeState = nil

local function allowsRepeat(state, key)
    if not state or not state.allowsRepeat then return false end
    return state:allowsRepeat(ctx, states, key)
end

function love.load()
    love.keyboard.setKeyRepeat(false)
    ctx.fontTitle = love.graphics.newFont(48)
    ctx.font = love.graphics.newFont(18)
    ctx.fontSmall = love.graphics.newFont(14)
    love.graphics.setBackgroundColor(1, 0.99, 0.96)
end

function love.keypressed(key, scancode, isrepeat)
    if isrepeat then return end
    states:call("keypressed", ctx, key, scancode, isrepeat)
    if allowsRepeat(states.current, key) then held[key] = { timer = REPEAT_DELAY } end
    activeState = states.currentName
end

function love.keyreleased(key)
    held[key] = nil
end

function love.update(dt)
    if activeState ~= states.currentName then
        held = {}
        activeState = states.currentName
    end

    for key, info in pairs(held) do
        if not love.keyboard.isDown(key) then
            held[key] = nil
        else
            info.timer = info.timer - dt
            local repeats = 0
            while info.timer <= 0 and repeats < 4 do
                local before = states.currentName
                states:call("keypressed", ctx, key)
                repeats = repeats + 1
                if states.currentName ~= before then
                    held[key] = nil
                    break
                end
                info.timer = info.timer + REPEAT_INTERVAL
            end
            if repeats >= 4 then info.timer = REPEAT_INTERVAL end
        end
    end

    states:call("update", ctx, dt)
end

function love.draw()
    states:call("draw", ctx)
end

function love.textinput(text)
    states:call("textinput", ctx, text)
end
