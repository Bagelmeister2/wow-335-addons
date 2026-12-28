# WoW 3.3.5a addons

Three independent addons for the 3.3.5a client (build 12340, interface 30300).

| Addon | Purpose | Command |
|---|---|---|
| TempoBars | Cast bars with latency zone, global cooldown bar, cooldown timer bars | `/tempo` |
| MapReadout | Player and cursor coordinates on the world map and minimap | `/coords` |
| ReadyWatch | Cooldown icons with pinned abilities and ready alerts | `/rwatch` |

## Install

Copy the `TempoBars`, `MapReadout` and `ReadyWatch` folders into
`World of Warcraft/Interface/AddOns/`, then restart the client.
Type a command with no arguments to list its options.

## Tests

The tests run the addons against a simulated client. They do not replace
testing in the game.

    lua5.1 tests/run.lua "$PWD"
    CLASS=DEATHKNIGHT lua5.1 tests/run.lua "$PWD"
