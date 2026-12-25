-- global_chat 跨服全服聊天与跨服组队招募建表脚本 (Database: chat)
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `anne_global_chat` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` datetime NOT NULL,
  `server` varchar(126) NOT NULL,
  `port` int(11) NOT NULL DEFAULT '0',
  `steamid` varchar(32) NOT NULL,
  `name` varchar(128) NOT NULL,
  `message` varchar(255) NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_anne_global_chat_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `anne_global_chat_titles` (
  `steamid` varchar(32) NOT NULL,
  `title` varchar(64) NOT NULL,
  PRIMARY KEY (`steamid`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `anne_global_chat_usage` (
  `steamid` varchar(32) NOT NULL,
  `usage_date` date NOT NULL,
  `used_count` int(10) unsigned NOT NULL DEFAULT '0',
  `last_used_at` datetime NOT NULL,
  PRIMARY KEY (`steamid`,`usage_date`) USING BTREE,
  KEY `idx_anne_global_chat_usage_date` (`usage_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `anne_lfg_chat_usage` (
  `steamid` varchar(32) NOT NULL,
  `usage_date` date NOT NULL,
  `used_count` int(10) unsigned NOT NULL DEFAULT '0',
  `last_used_at` datetime NOT NULL,
  PRIMARY KEY (`steamid`,`usage_date`) USING BTREE,
  KEY `idx_anne_lfg_chat_usage_date` (`usage_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

