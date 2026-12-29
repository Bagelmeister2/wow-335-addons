-- BloomMap: herb locations on the world map for 3.3.5a. NodeMap.lua does the work.

local _, UI = ...

UI.NodeMap({
    word = "herb", noun = "herbs", action = "picked", example = "peacebloom, dreamfoil, icethorn or frost lotus",
    about = "Herb locations on the world map.", slash = "/bloom", db = "BloomMapDB",
    spell = 2366, skill = 9134,         -- the spell is "Herb Gathering", the skill "Herbalism"
    side = "RIGHT", icons = true, size = 11,
})
SLASH_BLOOMMAP1 = "/bloom"
SLASH_BLOOMMAP2 = "/bloommap"
