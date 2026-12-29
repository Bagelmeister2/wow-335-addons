-- Druid trainers teach Swift Flight Form from level 60 instead of 71.
-- It still needs Artisan Riding (300) and Flight Form.
UPDATE `trainer_spell` SET `ReqLevel` = 60 WHERE `SpellId` = 40120;
