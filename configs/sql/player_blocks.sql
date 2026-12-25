-- l4d2_blacklist 玩家黑名单屏蔽建表脚本 (Database: l4d2stats)
-- MySQL 5.7+ / MariaDB 10.3+ UTF8MB4 Schema (Idempotent)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS `player_blocks` (
  `blocker` varchar(32) NOT NULL,
  `blocked` varchar(32) NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`blocker`,`blocked`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

