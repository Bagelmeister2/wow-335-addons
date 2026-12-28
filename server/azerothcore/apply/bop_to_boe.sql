-- Bind on pickup -> bind on equip for every equippable item, epics included.
-- Database: acore_world. Safe to run more than once.
-- Heirlooms (Quality 7) and items that cannot be equipped are not changed.

CREATE TABLE IF NOT EXISTS `wow335_bop_backup` (
    `entry`   INT UNSIGNED     NOT NULL PRIMARY KEY,
    `bonding` TINYINT UNSIGNED NOT NULL
) COMMENT = 'Original bonding of items changed by bop_to_boe.sql';

INSERT IGNORE INTO `wow335_bop_backup` (`entry`, `bonding`)
SELECT `entry`, `bonding`
FROM `item_template`
WHERE `bonding` = 1 AND `InventoryType` > 0 AND `Quality` <> 7;

UPDATE `item_template`
SET `bonding` = 2
WHERE `bonding` = 1 AND `InventoryType` > 0 AND `Quality` <> 7;
