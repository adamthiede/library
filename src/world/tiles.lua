local Tiles = {
    SHELF = 1,
    AISLE = 2,
    STAIRS = 3,
    BOOK = 4,
}

Tiles.info = {
    [Tiles.SHELF] = { glyph = "#", color = { 0.4, 0.24, 0.2 }, solid = true, opaque = true },
    [Tiles.AISLE] = { glyph = ".", color = { 0.68, 0.62, 0.5 }, solid = false, opaque = false },
    [Tiles.STAIRS] = { glyph = "S", color = { 0.12, 0.3, 0.6 }, solid = false, opaque = false },
    [Tiles.BOOK] = { glyph = "B", color = { 0.82, 0.28, 0.08 }, solid = false, opaque = false },
}

function Tiles.get(id)
    return Tiles.info[id] or Tiles.info[Tiles.SHELF]
end

function Tiles.solid(id)
    return Tiles.get(id).solid
end

function Tiles.blocksSight(id)
    return Tiles.get(id).opaque
end

return Tiles
