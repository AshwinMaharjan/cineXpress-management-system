-- CineXpress schema for TiDB Cloud (also works on MySQL/MariaDB)
-- Run inside your database. Safe to re-run: it recreates every table.
SET NAMES utf8mb4;
SET SESSION sql_mode = 'NO_ENGINE_SUBSTITUTION';
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `booking`;
CREATE TABLE `booking` (
  `bookingid` int(11) NOT NULL AUTO_INCREMENT,
  `movieid` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `timing` varchar(50) NOT NULL,
  `seats` text NOT NULL,
  `userid` int(11) NOT NULL,
  `status` enum('pending','confirmed','failed','cancelled') NOT NULL DEFAULT 'pending',
  `esewa_transaction_uuid` varchar(100) DEFAULT NULL,
  `esewa_ref_id` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`bookingid`),
  KEY `fk_booking_movie` (`movieid`),
  KEY `fk_booking_user` (`userid`),
  CONSTRAINT `fk_booking_movie` FOREIGN KEY (`movieid`) REFERENCES `movies` (`movieid`) ON UPDATE CASCADE,
  CONSTRAINT `fk_booking_user` FOREIGN KEY (`userid`) REFERENCES `users` (`userid`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `category`;
CREATE TABLE `category` (
  `catid` int(11) NOT NULL AUTO_INCREMENT,
  `catname` varchar(100) NOT NULL,
  PRIMARY KEY (`catid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `class`;
CREATE TABLE `class` (
  `classid` int(11) NOT NULL AUTO_INCREMENT,
  `classname` varchar(100) NOT NULL,
  PRIMARY KEY (`classid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `movies`;
CREATE TABLE `movies` (
  `movieid` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `release_date` date NOT NULL,
  `image` varchar(1000) NOT NULL,
  `trailer` varchar(1000) NOT NULL,
  `movie` varchar(1000) NOT NULL DEFAULT '',
  `rating` decimal(3,1) NOT NULL DEFAULT 0.0,
  `catid` int(11) NOT NULL,
  `movie_type` enum('now_showing','coming_soon') NOT NULL DEFAULT 'coming_soon',
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`movieid`),
  KEY `fk_movies_category` (`catid`),
  CONSTRAINT `fk_movies_category` FOREIGN KEY (`catid`) REFERENCES `category` (`catid`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL AUTO_INCREMENT,
  `bookingid` int(11) NOT NULL,
  `userid` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` enum('esewa','cod') NOT NULL,
  `transaction_id` varchar(100) DEFAULT NULL,
  `status` enum('pending','completed','failed') NOT NULL DEFAULT 'pending',
  `payment_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`payment_id`),
  KEY `fk_payments_booking` (`bookingid`),
  KEY `fk_payments_user` (`userid`),
  CONSTRAINT `fk_payments_booking` FOREIGN KEY (`bookingid`) REFERENCES `booking` (`bookingid`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_payments_user` FOREIGN KEY (`userid`) REFERENCES `users` (`userid`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `theater`;
CREATE TABLE `theater` (
  `theaterid` int(11) NOT NULL AUTO_INCREMENT,
  `theater_name` varchar(100) NOT NULL,
  `movieid` int(11) NOT NULL,
  `timing` varchar(10) NOT NULL DEFAULT '',
  `timing2` varchar(10) NOT NULL DEFAULT '',
  `timing3` varchar(10) NOT NULL DEFAULT '',
  `timing4` varchar(10) NOT NULL DEFAULT '',
  `days` varchar(100) NOT NULL DEFAULT '',
  `date` date NOT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `location` varchar(400) NOT NULL,
  PRIMARY KEY (`theaterid`),
  KEY `fk_theater_movie` (`movieid`),
  CONSTRAINT `fk_theater_movie` FOREIGN KEY (`movieid`) REFERENCES `movies` (`movieid`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `transactions`;
CREATE TABLE `transactions` (
  `transactionid` int(11) NOT NULL AUTO_INCREMENT,
  `transaction_ref` varchar(30) NOT NULL,
  `bookingid` int(11) NOT NULL,
  `userid` int(11) NOT NULL,
  `movieid` int(11) NOT NULL,
  `seats` varchar(255) NOT NULL,
  `seat_count` int(11) NOT NULL DEFAULT 1,
  `timing` varchar(50) NOT NULL,
  `booking_date` date NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Direct',
  `status` varchar(20) NOT NULL DEFAULT 'success',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`transactionid`),
  UNIQUE KEY `uq_transaction_ref` (`transaction_ref`),
  KEY `fk_transactions_booking` (`bookingid`),
  KEY `fk_transactions_user` (`userid`),
  KEY `fk_transactions_movie` (`movieid`),
  CONSTRAINT `fk_transactions_booking` FOREIGN KEY (`bookingid`) REFERENCES `booking` (`bookingid`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_transactions_movie` FOREIGN KEY (`movieid`) REFERENCES `movies` (`movieid`) ON UPDATE CASCADE,
  CONSTRAINT `fk_transactions_user` FOREIGN KEY (`userid`) REFERENCES `users` (`userid`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `userid` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `roletype` tinyint(1) NOT NULL DEFAULT 2 COMMENT '1 = Admin, 2 = User',
  `phone_number` varchar(20) NOT NULL,
  `profile_pic` varchar(1000) NOT NULL DEFAULT '',
  PRIMARY KEY (`userid`),
  UNIQUE KEY `uq_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci /*T![auto_id_cache] AUTO_ID_CACHE=1 */;

SET FOREIGN_KEY_CHECKS = 1;
