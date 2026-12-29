RareFinder: showing every spawn point on the world map
------------------------------------------------------
Spawn points need one file from your own server, WorldMapArea.dbc. It is in the
"dbc" folder inside the server's data folder (DataDir in worldserver.conf).

1. Get tools/rares/make_map_data.py from the addon repository.
2. Run:
   python make_map_data.py PATH_TO/dbc/WorldMapArea.dbc --addons PATH_TO/Interface/AddOns
   This also sets up QuestFinder, if you have it.
3. Restart the game.

Without it, everything else still works, and the map shows where you saw rares.
