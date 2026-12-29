-- Flying mount vendors beside the riding trainers of Stormwind and Orgrimmar.
-- Safe to run again. To move one, change its line at the end.
SET @STORMWIND := 910003;
SET @ORGRIMMAR := 910004;

DELETE FROM `creature` WHERE `id` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `npc_vendor` WHERE `entry` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `creature_template_model` WHERE `CreatureID` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `creature_template` WHERE `entry` IN (@STORMWIND, @ORGRIMMAR);

-- Copies of the vendors at Honor Hold and Thrallmar, with names of their own and the city's faction.
DROP TEMPORARY TABLE IF EXISTS `azeroth_flying_copy`;
CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `creature_template` WHERE `entry` IN (35101, 35099);
UPDATE `azeroth_flying_copy` SET `name` = 'Marda Cloudhammer', `faction` = 12, `entry` = @STORMWIND WHERE `entry` = 35101;
UPDATE `azeroth_flying_copy` SET `name` = 'Sharga Windmane', `faction` = 29, `entry` = @ORGRIMMAR WHERE `entry` = 35099;
INSERT INTO `creature_template` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;

CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `creature_template_model` WHERE `CreatureID` IN (35101, 35099);
UPDATE `azeroth_flying_copy` SET `CreatureID` = IF(`CreatureID` = 35101, @STORMWIND, @ORGRIMMAR);
INSERT INTO `creature_template_model` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;

INSERT INTO `npc_vendor` (`entry`, `slot`, `item`) VALUES
(@STORMWIND, 1, 25473), -- Swift Blue Gryphon
(@STORMWIND, 2, 25527), -- Swift Red Gryphon
(@STORMWIND, 3, 25528), -- Swift Green Gryphon
(@STORMWIND, 4, 25529), -- Swift Purple Gryphon
(@STORMWIND, 5, 44689), -- Armored Snowy Gryphon
(@STORMWIND, 6, 25470), -- Golden Gryphon
(@STORMWIND, 7, 25471), -- Ebon Gryphon
(@STORMWIND, 8, 25472), -- Snowy Gryphon
(@ORGRIMMAR, 1, 25477), -- Swift Red Wind Rider
(@ORGRIMMAR, 2, 25531), -- Swift Green Wind Rider
(@ORGRIMMAR, 3, 25532), -- Swift Yellow Wind Rider
(@ORGRIMMAR, 4, 25533), -- Swift Purple Wind Rider
(@ORGRIMMAR, 5, 44690), -- Armored Blue Wind Rider
(@ORGRIMMAR, 6, 25474), -- Tawny Wind Rider
(@ORGRIMMAR, 7, 25475), -- Blue Wind Rider
(@ORGRIMMAR, 8, 25476); -- Green Wind Rider

-- Where they stand: map, x, y, z, direction.
SET @GUID := (SELECT MAX(`guid`) FROM `creature`);
INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `curhealth`) VALUES
(@GUID + 1, @STORMWIND, 0, 1, 1, -8834.45, 486.84, 109.62, 4.05, 300, 1),
(@GUID + 2, @ORGRIMMAR, 1, 1, 1, 1683.25, -4313.35, 61.61, 5.25, 300, 1);
