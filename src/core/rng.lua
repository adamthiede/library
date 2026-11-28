-- Seeded linear congruential generator. Same seed always produces the same run.
local RNG = {}
RNG.__index = RNG

local MULTIPLIER = 1664525
local INCREMENT = 1013904223
local MODULUS = 4294967296

function RNG.new(seed)
    seed = seed or os.time()
    seed = math.floor(seed) % MODULUS
    if seed == 0 then seed = 1 end
    return setmetatable({ seed = seed, state = seed }, RNG)
end

function RNG:next()
    self.state = (MULTIPLIER * self.state + INCREMENT) % MODULUS
    return self.state / MODULUS
end

function RNG:int(min, max)
    if max == nil then max, min = min, 1 end
    if max < min then min, max = max, min end
    return math.floor(self:next() * (max - min + 1)) + min
end

function RNG:chance(probability)
    return self:next() < probability
end

function RNG:pick(list)
    assert(#list > 0, "Cannot pick from an empty list")
    return list[self:int(1, #list)]
end

function RNG:shuffle(list)
    for i = #list, 2, -1 do
        local j = self:int(1, i)
        list[i], list[j] = list[j], list[i]
    end
    return list
end

return RNG
