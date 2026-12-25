-- RPG 商店、玩家偏好、光束、伤害数字与脚本 HUD 偏好建表脚本 (Database: l4d2stats)
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `RPG` (
  `steamid` varchar(255) CHARACTER SET utf8mb4 NOT NULL,
  `MELEE_DATA` int(10) NOT NULL DEFAULT '0',
  `PICKUP_SECONDARY` tinyint(4) DEFAULT NULL,
  `BLOOD_DATA` int(10) NOT NULL DEFAULT '0',
  `HAT` int(10) NOT NULL DEFAULT '0',
  `HAT_ENABLED` tinyint(4) DEFAULT NULL,
  `HAT_VIEW_FIRST` tinyint(4) DEFAULT NULL,
  `HAT_VIEW_THIRD` tinyint(4) DEFAULT NULL,
  `HAT_SHOW_OTHERS` tinyint(4) DEFAULT NULL,
  `GLOW` int(10) NOT NULL DEFAULT '0',
  `SKIN` int(10) NOT NULL DEFAULT '0',
  `RECOIL` int(10) NOT NULL DEFAULT '0',
  `ANNE_GUIDE_PROMPT` tinyint(4) NOT NULL DEFAULT '1',
  `SURVIVOR_PREF` varchar(32) NOT NULL DEFAULT '',
  `SURVIVOR_PREF_FORCE` tinyint(4) NOT NULL DEFAULT '1',
  `CHATTAG` varchar(128) CHARACTER SET utf8mb4 DEFAULT NULL,
  `hitsound_cfg` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_overlay` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_head` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_hit` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_kill` tinyint(4) NOT NULL DEFAULT '0',
  `hiticon_head` tinyint(4) NOT NULL DEFAULT '0',
  `hiticon_hit` tinyint(4) NOT NULL DEFAULT '0',
  `hiticon_kill` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_si_only` tinyint(4) NOT NULL DEFAULT '0',
  `hiticon_si_only` tinyint(4) NOT NULL DEFAULT '0',
  `hitsound_stack_mode` tinyint(4) DEFAULT NULL,
  `hitsound_headkill` tinyint(4) DEFAULT NULL,
  `hitsound_lethal_mode` tinyint(4) DEFAULT NULL,
  PRIMARY KEY (`steamid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rpgdamage` (
  `steamid` varchar(255) NOT NULL,
  `enable` tinyint(4) NOT NULL DEFAULT '0',
  `see_others` tinyint(4) NOT NULL DEFAULT '1',
  `share_scope` tinyint(4) NOT NULL DEFAULT '0',
  `size` float NOT NULL DEFAULT '5',
  `gap` float NOT NULL DEFAULT '5',
  `alpha` int(11) NOT NULL DEFAULT '70',
  `xoff` float NOT NULL DEFAULT '20',
  `yoff` float NOT NULL DEFAULT '10',
  `showdist` float NOT NULL DEFAULT '1500',
  `summode` tinyint(4) NOT NULL DEFAULT '1',
  `sg_merge` tinyint(4) NOT NULL DEFAULT '1',
  PRIMARY KEY (`steamid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `beam_item_prefs` (
  `steamid` varchar(64) NOT NULL,
  `prefs` varchar(2048) NOT NULL DEFAULT '',
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`steamid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `scripted_hud_prefs` (
  `steamid` varchar(64) NOT NULL,
  `hud_mask` smallint(5) unsigned NOT NULL DEFAULT '3',
  `hud2_mask` tinyint(3) unsigned NOT NULL DEFAULT '127',
  `layout_preset` tinyint(3) unsigned NOT NULL DEFAULT '0',
  `revision` int(10) unsigned NOT NULL DEFAULT '0',
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `hud3_source` tinyint(3) unsigned NOT NULL DEFAULT '0',
  `hud4_source` tinyint(3) unsigned NOT NULL DEFAULT '0',
  `slot_sources` varchar(80) NOT NULL DEFAULT '',
  `kill_feed_enabled` tinyint(3) unsigned DEFAULT NULL,
  `slot_team_masks` varchar(80) NOT NULL DEFAULT '',
  PRIMARY KEY (`steamid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

