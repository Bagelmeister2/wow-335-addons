-- Riding trainers beside the flight masters of Stormwind and Orgrimmar. They teach every
-- rank up to Artisan Riding, like the trainers in Outland (trainer 35), but Artisan from level 60.
-- Safe to run again. To move one, change its line in the second part.
SET @STORMWIND := 910001;
SET @ORGRIMMAR := 910002;
SET @LESSONS := 910001;
SET @ARTISAN_LEVEL := 60;

DELETE FROM `creature` WHERE `id` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `creature_default_trainer` WHERE `CreatureId` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `creature_template_model` WHERE `CreatureID` IN (@STORMWIND, @ORGRIMMAR);
DELETE FROM `creature_template` WHERE `entry` IN (@STORMWIND, @ORGRIMMAR);

-- Copies of the trainers at Honor Hold and Thrallmar, with names of their own.
DROP TEMPORARY TABLE IF EXISTS `azeroth_flying_copy`;
CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `creature_template` WHERE `entry` IN (35100, 35093);
UPDATE `azeroth_flying_copy` SET `name` = 'Torvin Cloudhammer', `entry` = @STORMWIND WHERE `entry` = 35100;
UPDATE `azeroth_flying_copy` SET `name` = 'Wind Rider Krugha', `entry` = @ORGRIMMAR WHERE `entry` = 35093;
UPDATE `azeroth_flying_copy` SET `minlevel` = 70, `maxlevel` = 70, `gossip_menu_id` = 0, `npcflag` = 80;
INSERT INTO `creature_template` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;

CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `creature_template_model` WHERE `CreatureID` IN (35100, 35093);
UPDATE `azeroth_flying_copy` SET `CreatureID` = IF(`CreatureID` = 35100, @STORMWIND, @ORGRIMMAR);
INSERT INTO `creature_template_model` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;

-- Their own list of lessons, so the trainers in Outland and Northrend stay as they are.
DELETE FROM `trainer_spell` WHERE `TrainerId` = @LESSONS;
DELETE FROM `trainer` WHERE `Id` = @LESSONS;
CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `trainer` WHERE `Id` = 35;
UPDATE `azeroth_flying_copy` SET `Id` = @LESSONS;
INSERT INTO `trainer` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;
CREATE TEMPORARY TABLE `azeroth_flying_copy` SELECT * FROM `trainer_spell` WHERE `TrainerId` = 35;
UPDATE `azeroth_flying_copy` SET `TrainerId` = @LESSONS, `ReqLevel` = IF(`SpellId` = 34091, @ARTISAN_LEVEL, `ReqLevel`);
INSERT INTO `trainer_spell` SELECT * FROM `azeroth_flying_copy`;
DROP TEMPORARY TABLE `azeroth_flying_copy`;

INSERT INTO `creature_default_trainer` (`CreatureId`, `TrainerId`) VALUES (@STORMWIND, @LESSONS), (@ORGRIMMAR, @LESSONS);

-- Where they stand: map, x, y, z, direction.
SET @GUID := (SELECT MAX(`guid`) FROM `creature`);
INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `curhealth`) VALUES
(@GUID + 1, @STORMWIND, 0, 1, 1, -8838.52, 492.24, 109.62, 4.05, 300, 1),
(@GUID + 2, @ORGRIMMAR, 1, 1, 1, 1674.54, -4316.51, 61.73, 5.25, 300, 1);
