-- LodeMap: ore locations on the world map for 3.3.5a. NodeMap.lua does the work.

local _, UI = ...

UI.NodeMap({
    word = "ore", noun = "ore", action = "mined", example = "copper, mithril, cobalt or titanium",
    about = "Ore locations on the world map.", slash = "/lode", db = "LodeMapDB",
    spell = 2575, skill = 2575,         -- Mining
    side = "LEFT", icons = false, size = 6,
    colors = {
        Copper = { 0.90, 0.50, 0.20 }, Tin = { 0.75, 0.75, 0.65 }, Silver = { 0.95, 0.95, 1.00 }, Iron = { 0.60, 0.55, 0.50 }, Gold = { 1.00, 0.85, 0.10 },
        Mithril = { 0.35, 0.60, 0.75 }, Truesilver = { 0.45, 0.75, 1.00 }, ["Dark Iron"] = { 0.65, 0.25, 0.20 }, Thorium = { 0.25, 0.85, 0.75 },
        ["Fel Iron"] = { 0.45, 0.80, 0.35 }, Adamantite = { 0.55, 0.65, 0.95 }, Khorium = { 0.95, 0.55, 0.85 }, Cobalt = { 0.20, 0.45, 1.00 },
        Saronite = { 0.30, 0.90, 0.30 }, Titanium = { 1.00, 0.40, 0.40 },
    },
})
SLASH_LODEMAP1 = "/lode"
