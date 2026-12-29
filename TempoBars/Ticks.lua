-- Channeled spells and their ticks. Written by tools/tempobars/make_ticks.py.
-- ticks: how many in a full channel. every: seconds between them, whatever your haste.
-- first: the first one comes at once. rank: only for this rank of the spell.
local _, shared = ...
shared.ticks = {
    { id = 5143, ticks = 3, rank = true },
    { id = 5144, ticks = 4, rank = true },
    { id = 42846, ticks = 5 },
    { id = 42650, every = 0.5 },
    { id = 42940, ticks = 8 },
    { id = 64843, ticks = 4 },
    { id = 47857, ticks = 5 },
    { id = 5138, ticks = 5 },
    { id = 47855, ticks = 5 },
    { id = 12051, ticks = 4 },
    { id = 746, every = 1 },
    { id = 47856, ticks = 10 },
    { id = 47823, ticks = 15 },
    { id = 48467, ticks = 10 },
    { id = 64901, ticks = 4 },
    { id = 48156, ticks = 3 },
    { id = 53023, ticks = 5 },
    { id = 53003, ticks = 3, first = true },
    { id = 47820, ticks = 4 },
    { id = 48447, ticks = 4 },
    { id = 58434, ticks = 6 },
}
