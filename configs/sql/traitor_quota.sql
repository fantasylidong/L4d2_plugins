-- anne_traitor_quota 药役真人特感内鬼配额建表脚本 (Database: l4d2stats)
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `infected_control_traitor_quota` (
  `auth_id` varchar(64) NOT NULL,
  `total_count` int(11) NOT NULL DEFAULT '100',
  `used_count` int(11) NOT NULL DEFAULT '0',
  `quota_day` int(11) NOT NULL DEFAULT '0',
  `tank_block_until` int(11) NOT NULL DEFAULT '0',
  `last_name` varchar(64) NOT NULL DEFAULT '',
  `updated_at` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`auth_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

