local Theme = {
    tile = 24,
    hudWidth = 260,
    margin = 10,
    current = "light",
}

local PALETTES = {
    light = {
        background = { 1, 0.99, 0.96 },
        victoryBackground = { 1, 0.98, 0.88 },
        panel = { 0.995, 0.985, 0.95 },
        divider = { 0.35, 0.28, 0.2 },
        ink = { 0.16, 0.14, 0.13 },
        hudInk = { 0.14, 0.12, 0.11 },
        helpInk = { 0.2, 0.17, 0.15 },
        title = { 0.26, 0.1, 0.34 },
        purple = { 0.3, 0.1, 0.5 },
        seed = { 0.28, 0.12, 0.5 },
        info = { 0.1, 0.28, 0.5 },
        success = { 0.08, 0.35, 0.14 },
        victoryTitle = { 0.58, 0.16, 0.36 },
        hint = { 0.85, 0.12, 0.1 },
        goal = { 0.78, 0.32, 0.05 },
        white = { 1, 1, 1 },
    },
    dark = {
        background = { 0.08, 0.07, 0.1 },
        victoryBackground = { 0.1, 0.08, 0.13 },
        panel = { 0.12, 0.11, 0.16 },
        divider = { 0.38, 0.34, 0.46 },
        ink = { 0.93, 0.91, 0.86 },
        hudInk = { 0.9, 0.88, 0.84 },
        helpInk = { 0.74, 0.71, 0.68 },
        title = { 0.78, 0.6, 0.95 },
        purple = { 0.74, 0.54, 0.95 },
        seed = { 0.78, 0.55, 1 },
        info = { 0.5, 0.72, 0.98 },
        success = { 0.42, 0.82, 0.5 },
        victoryTitle = { 0.95, 0.55, 0.75 },
        hint = { 1, 0.42, 0.36 },
        goal = { 1, 0.62, 0.2 },
        white = { 1, 1, 1 },
    },
}

function Theme.set(name)
    Theme.current = PALETTES[name] and name or "light"
    return Theme.current
end

function Theme.toggle()
    return Theme.set(Theme.current == "light" and "dark" or "light")
end

function Theme.palette()
    return PALETTES[Theme.current] or PALETTES.light
end

function Theme.color(key)
    return Theme.palette()[key] or PALETTES.light.white
end

-- Tile and creature colors are authored for the light palette. Lift them on
-- dark backgrounds without mutating the shared definitions.
function Theme.adapt(color)
    if Theme.current ~= "dark" then return color end
    return {
        color[1] * 0.55 + 0.42,
        color[2] * 0.55 + 0.42,
        color[3] * 0.55 + 0.42,
    }
end

return Theme
