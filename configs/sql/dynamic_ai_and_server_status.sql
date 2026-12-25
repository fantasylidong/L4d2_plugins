-- annehappy_dynamic_ai_difficulty & l4d_player_count_unload_mode 动态难度与在线峰值建表脚本
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `ai_dynamic_ppm_thresholds` (
  `id` tinyint(3) unsigned NOT NULL DEFAULT '1',
  `source` varchar(32) NOT NULL DEFAULT 'daily',
  `sample_count` int(11) NOT NULL DEFAULT '0',
  `ppm_p60` float NOT NULL DEFAULT '30.89',
  `ppm_p75` float NOT NULL DEFAULT '43.23',
  `ppm_p90` float NOT NULL DEFAULT '63.7',
  `ppm_p95` float NOT NULL DEFAULT '77.57',
  `updated_at` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `ai_dynamic_ppm_quarter_samples` (
  `quarter_key` int(10) unsigned NOT NULL,
  `steamid` varchar(64) NOT NULL,
  `points` int(11) NOT NULL DEFAULT '0',
  `playtime` int(11) NOT NULL DEFAULT '0',
  `updated` int(11) NOT NULL DEFAULT '0',
  `captured_at` int(10) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`quarter_key`,`steamid`),
  KEY `quarter_ppm` (`quarter_key`,`playtime`,`points`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `l4d_peak_state` (
  `state_key` varchar(64) NOT NULL,
  `hold_until` int(11) NOT NULL DEFAULT '0',
  `updated_at` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`state_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `l4d_server_status` (
  `address_key` varchar(160) NOT NULL DEFAULT '',
  `server_id` varchar(128) NOT NULL,
  `hostname` varchar(128) NOT NULL DEFAULT '',
  `ip` varchar(64) NOT NULL DEFAULT '',
  `port` int(11) NOT NULL DEFAULT '0',
  `players` int(11) NOT NULL DEFAULT '0',
  `updated_at` int(11) NOT NULL DEFAULT '0',
  `enabled` tinyint(4) NOT NULL DEFAULT '1',
  `is_good_server` tinyint(4) NOT NULL DEFAULT '0',
  PRIMARY KEY (`address_key`),
  KEY `updated_at` (`updated_at`),
  KEY `server_id` (`server_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `l4d_online_player_history` (
  `sampled_at` int(10) unsigned NOT NULL,
  `total_players` int(10) unsigned NOT NULL DEFAULT '0',
  `active_servers` int(10) unsigned NOT NULL DEFAULT '0',
  `total_servers` int(10) unsigned NOT NULL DEFAULT '0',
  `source_rows` int(10) unsigned NOT NULL DEFAULT '0',
  `max_status_age` int(10) unsigned NOT NULL DEFAULT '0',
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`sampled_at`),
  KEY `total_players` (`total_players`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

