-- OPTIONAL. Removes "Soulbound" from copies players already own.
-- Run by hand with the world server STOPPED, after bop_to_boe.sql.
-- Database: acore_characters. Cannot be undone except from a backup.
-- Change acore_world below if your world database has another name.

UPDATE `item_instance` ii
JOIN `acore_world`.`wow335_bop_backup` b ON b.`entry` = ii.`itemEntry`
JOIN `acore_world`.`item_template` it ON it.`entry` = ii.`itemEntry`
SET ii.`flags` = ii.`flags` & ~1      -- 0x1 = soulbound
WHERE it.`bonding` = 2 AND (ii.`flags` & 1) = 1;
