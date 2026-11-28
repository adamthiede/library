-- Decorative library clutter. Look at it, but never pocket it.
local Scenery = {
	{
		id = "hair_tie",
		name = "hair tie",
		article = "a",
		glyph = "o",
		color = { 0.4, 0.16, 0.5 },
		note = "Somewhere, a ponytail has unraveled."
	},
	{
		id = "bookmark",
		name = "bookmark",
		article = "a",
		glyph = "|",
		color = { 0.7, 0.18, 0.2 },
		note = "Pressed flat and nearly worn away."
	},
	{
		id = "tea",
		name = "cup of tea",
		article = "a",
		glyph = "t",
		color = { 0.6, 0.38, 0.08 },
		note = "Too cold and too strong!"
	},
	{
		id = "coffee",
		name = "mug of coffee",
		article = "a",
		glyph = "c",
		color = { 0.3, 0.18, 0.12 },
		note = "Mocha!!"
	},
	{
		id = "crumbs",
		name = "cookie crumbs",
		article = "some",
		glyph = "*",
		color = { 0.55, 0.34, 0.12 },
		note = "Sadly not leading anywhere."
	},
	{
		id = "bottle",
		name = "water bottle",
		article = "a",
		glyph = "b",
		color = { 0.1, 0.36, 0.58 },
		note = "Half full, or half empty?"
	},
	{
		id = "charger",
		name = "laptop charger",
		article = "a",
		glyph = "~",
		color = { 0.25, 0.25, 0.3 },
		note = "Powered up."
	},
	{
		id = "study_guide",
		name = "study guide",
		article = "a",
		glyph = "=",
		color = { 0.12, 0.32, 0.62 },
		note = "Highlighted with far too much enthusiasm."
	},
	{
		id = "homework",
		name = "homework",
		article = "some",
		glyph = "H",
		color = { 0.62, 0.12, 0.18 },
		note = "At least the dog didn't eat it."
	},
	{
		id = "sticky_note",
		name = "sticky note",
		article = "a",
		glyph = "n",
		color = { 0.7, 0.54, 0.06 },
		notes = {
			"'Remember!'",
			"'ask the librarian'",
			"'chapter 7 is the one'",
			"'bring snacks' underlined three times.",
			"A small drawing of a very sleepy cat.",
			"'back soon', written a very long time ago.",
			"'why??'",
		}
	},
	{
		id = "glasses",
		name = "reading glasses",
		article = "some",
		glyph = "8",
		color = { 0.28, 0.26, 0.24 },
		note = "Bring them back to Grandma."
	},
	{
		id = "mitten",
		name = "lost mitten",
		article = "a",
		glyph = "m",
		color = { 0.7, 0.26, 0.44 },
		note = "Its partner is probably in another wing."
	},
	{
		id = "library_card",
		name = "library card",
		article = "a",
		glyph = "c",
		color = { 0.12, 0.32, 0.58 },
		note = "Return it to the front desk."
	},
	{
		id = "pencil",
		name = "golf pencil",
		article = "a",
		glyph = "p",
		color = { 0.62, 0.48, 0.08 },
		note = "Too short and no eraser!"
	},
	{
		id = "eraser",
		name = "pink eraser",
		article = "a",
		glyph = "e",
		color = { 0.72, 0.28, 0.4 },
		note = "Squeek squeek."
	},
	{
		id = "paperclip",
		name = "paper clip",
		article = "a",
		glyph = "&",
		color = { 0.3, 0.3, 0.34 },
		note = "Missing its stack of papers."
	},
	{
		id = "bus_pass",
		name = "bus pass",
		article = "a",
		glyph = "T",
		color = { 0.12, 0.45, 0.4 },
		note = "For the Portland Metro area."
	},
	{
		id = "gum_wrapper",
		name = "gum wrapper",
		article = "a",
		glyph = "g",
		color = { 0.7, 0.3, 0.5 },
		note = "This shouldn't be here!"
	},
	{
		id = "pressed_flower",
		name = "pressed flower",
		article = "a",
		glyph = "f",
		color = { 0.45, 0.2, 0.5 },
		note = "Flattened between pages and wax paper. Pretty!"
	},
	{
		id = "ink_pad",
		name = "ink pad",
		article = "an",
		glyph = "I",
		color = { 0.1, 0.18, 0.45 },
		note = "Where did the stamp go?"
	},
	{
		id = "receipt",
		name = "crumpled receipt",
		article = "a",
		glyph = "r",
		color = { 0.5, 0.42, 0.32 },
		note = "$15.95 on Macaroni & Cheese."
	},
	{
		id = "folder",
		name = "manila folder",
		article = "a",
		glyph = "F",
		color = { 0.6, 0.42, 0.12 },
		note = "Someone's research notes."
	},
	{
		id = "highlighter",
		name = "highlighter",
		article = "a",
		glyph = "!",
		color = { 0.7, 0.6, 0.05 },
		note = "Standing out!"
	},
	{
		id = "key",
		name = "small brass key",
		article = "a",
		glyph = "k",
		color = { 0.55, 0.38, 0.08 },
		note = "Possibly to unlock the rare book cases."
	},
	{
		id = "map",
		name = "folded map",
		article = "a",
		glyph = "M",
		color = { 0.2, 0.4, 0.3 },
		note = "It's not a map of the library."
	},
	{
		id = "birthday_card",
		name = "birthday card",
		article = "a",
		glyph = "C",
		color = { 0.65, 0.2, 0.35 },
		note = "Someone wrote 'sappy' instead of 'happy'."
	},
	{
		id = "shoelace",
		name = "shoelace",
		article = "a",
		glyph = "s",
		color = { 0.25, 0.25, 0.28 },
		note = "Looks much longer off of the shoe."
	},
	{
		id = "quill",
		name = "quill pen",
		article = "a",
		glyph = "q",
		color = { 0.45, 0.28, 0.12 },
		note = "What animal is this from?"
	},
	{
		id = "inkpot",
		name = "ink pot",
		article = "an",
		glyph = "i",
		color = { 0, 0, 0 },
		note = "It's missing the quill pen."
	},
}

function Scenery.pick(rng)
	return rng:pick(Scenery)
end

return Scenery
