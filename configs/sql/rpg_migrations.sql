-- === 20260820_hitsound_personal_prefs.sql ===
-- Add per-player hitsound playback preferences.
-- hitsound_headkill stores a legacy preset source (>0) or shared sound source (<0); 0 follows the regular headshot sound.
-- NULL lets the plugin migrate an existing player's SoundSelect.txt values on first load.
-- For a custom sm_hitsound_db_table, run SET @hitsound_table = 'YourTable'; first.

SET @hitsound_schema = DATABASE();
SET @hitsound_table = IF(
  COALESCE(@hitsound_table, '') REGEXP '^[A-Za-z0-9_]+$',
  @hitsound_table,
  'RPG'
);

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_stack_mode'
  ),
  'SELECT 1',
  CONCAT('ALTER TABLE `', @hitsound_table, '` ADD COLUMN `hitsound_stack_mode` tinyint(4) DEFAULT NULL AFTER `hiticon_si_only`')
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_headkill'
  ),
  'SELECT 1',
  CONCAT('ALTER TABLE `', @hitsound_table, '` ADD COLUMN `hitsound_headkill` tinyint(4) DEFAULT NULL AFTER `hitsound_stack_mode`')
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;


-- === 20260823_hitsound_sound_catalog.sql ===
-- Public sound choices use -1..-127; legacy preset choices keep using positive IDs.
-- The four preference columns must therefore be signed integers.
-- For a custom sm_hitsound_db_table, run SET @hitsound_table = 'YourTable'; first.

SET @hitsound_schema = DATABASE();
SET @hitsound_table = IF(
  COALESCE(@hitsound_table, '') REGEXP '^[A-Za-z0-9_]+$',
  @hitsound_table,
  'RPG'
);

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_head'
      AND `COLUMN_TYPE` LIKE '%unsigned%'
  ),
  CONCAT('ALTER TABLE `', @hitsound_table, '` MODIFY COLUMN `hitsound_head` tinyint(4) NOT NULL DEFAULT 0'),
  'SELECT 1'
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_hit'
      AND `COLUMN_TYPE` LIKE '%unsigned%'
  ),
  CONCAT('ALTER TABLE `', @hitsound_table, '` MODIFY COLUMN `hitsound_hit` tinyint(4) NOT NULL DEFAULT 0'),
  'SELECT 1'
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_kill'
      AND `COLUMN_TYPE` LIKE '%unsigned%'
  ),
  CONCAT('ALTER TABLE `', @hitsound_table, '` MODIFY COLUMN `hitsound_kill` tinyint(4) NOT NULL DEFAULT 0'),
  'SELECT 1'
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;

SET @hitsound_sql = IF(
  EXISTS(
    SELECT 1 FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = @hitsound_schema
      AND `TABLE_NAME` = @hitsound_table
      AND `COLUMN_NAME` = 'hitsound_headkill'
      AND `COLUMN_TYPE` LIKE '%unsigned%'
  ),
  CONCAT('ALTER TABLE `', @hitsound_table, '` MODIFY COLUMN `hitsound_headkill` tinyint(4) DEFAULT NULL'),
  'SELECT 1'
);
PREPARE hitsound_stmt FROM @hitsound_sql;
EXECUTE hitsound_stmt;
DEALLOCATE PREPARE hitsound_stmt;


-- === 20260823_hat_preferences.sql ===
-- Add per-player hat wear/view/visibility preferences.
-- NULL lets the plugin migrate existing clientprefs values on first load.
-- Idempotent: each column is added only when missing.

SET @db := DATABASE();

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `HAT_ENABLED` tinyint(4) DEFAULT NULL AFTER `HAT`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'HAT_ENABLED'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `HAT_VIEW_FIRST` tinyint(4) DEFAULT NULL AFTER `HAT_ENABLED`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'HAT_VIEW_FIRST'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `HAT_VIEW_THIRD` tinyint(4) DEFAULT NULL AFTER `HAT_VIEW_FIRST`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'HAT_VIEW_THIRD'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `HAT_SHOW_OTHERS` tinyint(4) DEFAULT NULL AFTER `HAT_VIEW_THIRD`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'HAT_SHOW_OTHERS'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- === 20261213_survivor_preferences.sql ===
-- Add per-admin multi-priority survivor character preferences.
-- SURVIVOR_PREF stores comma-separated character indices (0..7) in priority order, e.g. "5,1,0"; empty disables auto-switch.
-- SURVIVOR_PREF_FORCE controls displacing non-admins or strictly lower-immunity admins (1 = enabled, 0 = empty/bot only).
-- Idempotent: each column is added only when missing.

SET @db := DATABASE();

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `SURVIVOR_PREF` varchar(32) NOT NULL DEFAULT '''' AFTER `ANNE_GUIDE_PROMPT`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'SURVIVOR_PREF'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `SURVIVOR_PREF_FORCE` tinyint(4) NOT NULL DEFAULT 1 AFTER `SURVIVOR_PREF`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'SURVIVOR_PREF_FORCE'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- === 20261216_pickup_secondary.sql ===
-- NULL keeps the default (no automatic switch) for players with a starting weapon.
-- Without a starting weapon, the server's clientprefs setting still applies.
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `RPG` ADD COLUMN `PICKUP_SECONDARY` tinyint(4) DEFAULT NULL AFTER `MELEE_DATA`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'RPG' AND COLUMN_NAME = 'PICKUP_SECONDARY'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

