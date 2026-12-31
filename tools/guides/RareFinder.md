RareFinder knows where every rare creature can appear, and warns you when one is close. It holds 479 rares with 1,101 places, marks them on the world map, and remembers when you killed one so that you know when it can be back.

![The rares of a zone, with the places of the picked one](rarefinder_list)

## Getting started

1. Press V to show the name bars over enemies. RareFinder reads them, and they give it the longest reach.
2. Type `/rares` for the rares of your zone, or open the world map to see them as skulls.
3. Play as usual. When a rare comes near, its name appears in the middle of the screen, and a cat meows.

`/rares` with a name or a zone searches for it.

## The alert

It is triggered by your own target, by the creature under your mouse, by whatever the people in your group have targeted, and by the name bars of enemies near you. The same rare is reported at most once in 5 minutes.

`/rares meow` changes the sound to the horn of a raid warning, `/rares sound` makes it silent, and `/rares test` plays it.

## The window

Choose a region and a zone at the left. The rares of the zone are in the middle with their level. A gold name and a plus sign mean elite. Behind the name you see what happened last:

- **back in 2h 10m:** you killed it, and it cannot be back before then.
- **could be back:** the shortest respawn time has passed.
- **seen 5m ago:** you saw it within the last hour.

**Show** has All, Near my level, which means within 5 levels, and Not on a timer.

Click a rare for its respawn time, the places where it can appear with coordinates, and when you last saw or killed it. **Show on map** opens the world map at its zone.

## On the world map

![Skulls on the map. The picked rare is gold](rarefinder_map)

A white skull stands at every place where a rare can appear. Green is where you have seen one yourself, gold is the rare picked in the window, and a pale skull is a rare that is still on its timer. Most rares have several places but stand at only one of them at a time. Point at a skull, and the other places of the same rare stay bright while the rest fade.

A button at the bottom left of the map hides and shows the skulls. With MapLayers installed, the switch is in its menu instead.

## For Game Masters

A click on a spawn point in the window writes the command to go there into the chat line. Nothing is sent until you press Enter.

## Options

| Option | At first | What it does |
|---|---|---|
| Tell me when a rare is nearby | on | The alert. The same as `/rares alert` |
| Play a sound with the alert | on | The same as `/rares sound` |
| Make that sound a meow | on | Off: the horn of a raid warning. The same as `/rares meow` |
| Show rares on the world map | on | The same as `/rares pins` |

## What it saves

Your sightings, kill times and options, for all characters of the account together. A rare that one character has killed is on its timer for the others too. `/rares forget` clears sightings and timers.

## Limitations

- **It sees only what is near.** The game does not tell addons what is farther away than its name bars reach. Without them, a rare is noticed only if somebody targets it or you point at it.
- **Timers need you there.** Kills by others count only if you were close enough for your combat log to record them.
- **Respawn times are AzerothCore's.** If your server has changed them, the timers are off.
- **88 rares have no place on a map.** They live in dungeons, or appear only through an event or a script. They are listed in the window.
- **Near a border** a rare can be listed under the neighboring zone, because the window goes by the closest landmark. The map is right.
- **English names.** On another client the name bars do not match, and the window may not open at your zone. Targeting still works.
