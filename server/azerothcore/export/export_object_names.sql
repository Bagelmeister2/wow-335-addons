-- Writes every object name and its IDs as a Lua table for the ObjectCode addon.
-- Reads only; changes nothing. Database: acore_world. Run it with -N -r:
--   mysql -N -r -u acore -p --default-character-set=utf8mb4 acore_world \
--     < server/azerothcore/export/export_object_names.sql > ObjectCode/ObjectData.lua

SET SESSION group_concat_max_len = 1000000;

SELECT 'ObjectCodeData = {';

SELECT CONCAT('[', CHAR(34 USING utf8mb4),
              REPLACE(REPLACE(t.n, CHAR(92 USING utf8mb4), CONCAT(CHAR(92 USING utf8mb4), CHAR(92 USING utf8mb4))),
                      CHAR(34 USING utf8mb4), CONCAT(CHAR(92 USING utf8mb4), CHAR(34 USING utf8mb4))),
              CHAR(34 USING utf8mb4), ']={', GROUP_CONCAT(t.entry ORDER BY t.entry), '},')
FROM (SELECT entry, REPLACE(REPLACE(name, CHAR(10), ' '), CHAR(13), '') COLLATE utf8mb4_bin AS n
      FROM gameobject_template WHERE name <> '') t
GROUP BY t.n;

SELECT '}';
