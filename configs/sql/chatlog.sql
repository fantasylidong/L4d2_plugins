-- chatlog 聊天记录与管理员指令审计建表脚本 (Database: chat)
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `chat_log` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `date` datetime DEFAULT NULL,
  `map` varchar(128) NOT NULL,
  `steamid` varchar(21) NOT NULL,
  `name` varchar(128) NOT NULL,
  `message_style` tinyint(2) DEFAULT '0',
  `message` varchar(126) NOT NULL,
  `server` varchar(126) DEFAULT NULL,
  `port` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_chat_log_date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `chat_audit_log` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `date` datetime NOT NULL,
  `server` varchar(126) DEFAULT NULL,
  `port` int(11) DEFAULT NULL,
  `map` varchar(128) NOT NULL,
  `event_type` varchar(24) NOT NULL,
  `team` varchar(16) NOT NULL DEFAULT '',
  `steamid` varchar(32) NOT NULL DEFAULT '',
  `name` varchar(128) NOT NULL DEFAULT '',
  `ip` varchar(45) NOT NULL DEFAULT '',
  `country` varchar(4) NOT NULL DEFAULT '',
  `detail` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_chat_audit_log_date` (`date`),
  KEY `idx_chat_audit_log_steamid_date` (`steamid`,`date`),
  KEY `idx_chat_audit_log_event_date` (`event_type`,`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `chat_audit_ignore` (
  `match_type` varchar(16) NOT NULL DEFAULT 'cmd',
  `command_key` varchar(64) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `is_builtin` tinyint(1) NOT NULL DEFAULT '0',
  `note` varchar(128) NOT NULL DEFAULT '',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`match_type`,`command_key`) USING BTREE,
  KEY `idx_chat_audit_ignore_enabled` (`enabled`,`match_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

