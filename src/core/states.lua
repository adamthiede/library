-- Minimal state machine. Each state may define enter, exit, update, draw,
-- keypressed, and textinput; callbacks receive (state, ctx, states, ...).
local States = {}
States.__index = States

function States.new()
    return setmetatable({ states = {}, current = nil, currentName = nil }, States)
end

function States:register(name, state)
    self.states[name] = assert(state, "State cannot be nil: " .. tostring(name))
end

function States:switch(name, ctx)
    local nextState = assert(self.states[name], "Unknown state: " .. tostring(name))
    if self.current and self.current.exit then self.current:exit(ctx) end
    self.current = nextState
    self.currentName = name
    if self.current.enter then self.current:enter(ctx, self) end
end

function States:call(callback, ctx, ...)
    local state = self.current
    if state and state[callback] then state[callback](state, ctx, self, ...) end
end

return States
