-- Fast flying mounts from level 60 instead of 70. They still need Artisan Riding (300).
-- To undo it, swap the two numbers.
UPDATE `item_template` SET `RequiredLevel` = 60
WHERE `class` = 15 AND `subclass` = 5 AND `RequiredSkill` = 762 AND `RequiredSkillRank` = 300 AND `RequiredLevel` = 70;
