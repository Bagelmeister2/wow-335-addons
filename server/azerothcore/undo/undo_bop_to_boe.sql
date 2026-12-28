-- Restores the original binding of every item changed by bop_to_boe.sql.
-- Run by hand with the world server stopped. Database: acore_world.
-- NEVER put this file in data/sql/custom: the server would run it by itself.

UPDATE `item_template` it
JOIN `wow335_bop_backup` b ON b.`entry` = it.`entry`
SET it.`bonding` = b.`bonding`;

DROP TABLE `wow335_bop_backup`;
