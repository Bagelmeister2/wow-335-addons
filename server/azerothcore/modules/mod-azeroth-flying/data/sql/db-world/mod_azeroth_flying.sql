-- Mounts that choose between a ground and a flying version themselves. The module's
-- script runs after the core's and takes the flying version in the old world.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azeroth_flying_mount';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(47977, 'spell_azeroth_flying_mount'),
(48025, 'spell_azeroth_flying_mount'),
(54729, 'spell_azeroth_flying_mount'),
(71342, 'spell_azeroth_flying_mount'),
(72286, 'spell_azeroth_flying_mount'),
(74856, 'spell_azeroth_flying_mount'),
(75614, 'spell_azeroth_flying_mount'),
(75973, 'spell_azeroth_flying_mount');
