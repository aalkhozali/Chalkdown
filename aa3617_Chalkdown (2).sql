-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Jan 18, 2026 at 02:54 PM
-- Server version: 8.0.43
-- PHP Version: 8.3.26

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `aa3617_Chalkdown`
--

-- --------------------------------------------------------

--
-- Table structure for table `accommodation_type`
--

CREATE TABLE `accommodation_type` (
  `accommodation_type_code` varchar(30) NOT NULL,
  `description` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `accommodation_type`
--

INSERT INTO `accommodation_type` (`accommodation_type_code`, `description`) VALUES
('FLAT', 'Flat'),
('ROOM', 'Room');

-- --------------------------------------------------------

--
-- Table structure for table `accommodation_unit`
--

CREATE TABLE `accommodation_unit` (
  `accommodation_id` bigint NOT NULL,
  `building_id` bigint NOT NULL,
  `room_no` varchar(30) NOT NULL,
  `accommodation_type_code` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `building`
--

CREATE TABLE `building` (
  `building_id` bigint NOT NULL,
  `building_name` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `building`
--

INSERT INTO `building` (`building_id`, `building_name`) VALUES
(3, 'Butterfly'),
(2, 'Hillview'),
(1, 'Shoreway');

-- --------------------------------------------------------

--
-- Table structure for table `emergency_contact`
--

CREATE TABLE `emergency_contact` (
  `emergency_contact_id` bigint NOT NULL,
  `member_id` bigint NOT NULL,
  `full_name` varchar(160) NOT NULL,
  `phone_number` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `member`
--

CREATE TABLE `member` (
  `member_id` bigint NOT NULL,
  `first_name` varchar(80) NOT NULL,
  `last_name` varchar(80) NOT NULL,
  `member_status_code` varchar(20) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `member_contact`
--

CREATE TABLE `member_contact` (
  `member_contact_id` bigint NOT NULL,
  `member_id` bigint NOT NULL,
  `phone_number` varchar(30) DEFAULT NULL,
  `email_address` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `member_status`
--

CREATE TABLE `member_status` (
  `member_status_code` varchar(20) NOT NULL,
  `description` varchar(255) NOT NULL,
  `required_hours_to_apply` decimal(6,2) DEFAULT NULL,
  `expected_hours_per_month` decimal(6,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `member_status`
--

INSERT INTO `member_status` (`member_status_code`, `description`, `required_hours_to_apply`, `expected_hours_per_month`) VALUES
('APPLICANT', 'Applicant (no tenancy yet)', 30.00, NULL),
('FULL', 'Full member', NULL, 4.00);

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `payment_id` bigint NOT NULL,
  `tenancy_id` bigint NOT NULL,
  `payment_type_code` varchar(20) NOT NULL,
  `payment_date` date NOT NULL,
  `reference_no` varchar(80) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `card_last4` char(4) DEFAULT NULL,
  `bank_account_hint` varchar(64) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `payment_type`
--

CREATE TABLE `payment_type` (
  `payment_type_code` varchar(20) NOT NULL,
  `description` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `payment_type`
--

INSERT INTO `payment_type` (`payment_type_code`, `description`) VALUES
('CARD', 'Card'),
('CASH', 'Cash'),
('TRANSFER', 'Bank transfer');

-- --------------------------------------------------------

--
-- Table structure for table `tenancy`
--

CREATE TABLE `tenancy` (
  `tenancy_id` bigint NOT NULL,
  `member_id` bigint NOT NULL,
  `accommodation_id` bigint NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `rent_pcm` decimal(10,2) NOT NULL
) ;

--
-- Triggers `tenancy`
--
DELIMITER $$
CREATE TRIGGER `trg_tenancy_no_overlap_ins` BEFORE INSERT ON `tenancy` FOR EACH ROW BEGIN
  IF EXISTS (
    SELECT 1
    FROM tenancy t
    WHERE t.accommodation_id = NEW.accommodation_id
      AND (t.end_date IS NULL OR t.end_date >= NEW.start_date)
      AND (NEW.end_date IS NULL OR NEW.end_date >= t.start_date)
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Overlap: accommodation unit already has a tenancy in that date range';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_tenancy_no_overlap_upd` BEFORE UPDATE ON `tenancy` FOR EACH ROW BEGIN
  IF EXISTS (
    SELECT 1
    FROM tenancy t
    WHERE t.accommodation_id = NEW.accommodation_id
      AND t.tenancy_id <> NEW.tenancy_id
      AND (t.end_date IS NULL OR t.end_date >= NEW.start_date)
      AND (NEW.end_date IS NULL OR NEW.end_date >= t.start_date)
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Overlap: accommodation unit already has a tenancy in that date range';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `TenancyHistory`
-- (See below for the actual view)
--
CREATE TABLE `TenancyHistory` (
`building_name` varchar(120)
,`room_no` varchar(30)
,`accommodation_type_code` varchar(30)
,`tenancy_id` bigint
,`member_id` bigint
,`first_name` varchar(80)
,`last_name` varchar(80)
,`start_date` date
,`end_date` date
,`rent_pcm` decimal(10,2)
);

-- --------------------------------------------------------

--
-- Table structure for table `work_log`
--

CREATE TABLE `work_log` (
  `work_log_id` bigint NOT NULL,
  `member_id` bigint NOT NULL,
  `work_code` varchar(30) NOT NULL,
  `work_date` date NOT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `break_mins` int NOT NULL DEFAULT '0',
  `hours` decimal(6,2) NOT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `work_type`
--

CREATE TABLE `work_type` (
  `work_code` varchar(30) NOT NULL,
  `project_name` varchar(120) NOT NULL,
  `location` varchar(120) DEFAULT NULL,
  `is_approved` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `work_type`
--

INSERT INTO `work_type` (`work_code`, `project_name`, `location`, `is_approved`) VALUES
('CLEANING', 'Organising/cleaning common areas', NULL, 1),
('FINANCE', 'Managing rent and maintenance payments', NULL, 1),
('GARDENING', 'Maintaining common gardens', NULL, 1),
('MAINTENANCE', 'Repairs, decoration, fire-safety, long-term plans', NULL, 1),
('PASTORAL', 'New members, dispute resolution', NULL, 1);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accommodation_type`
--
ALTER TABLE `accommodation_type`
  ADD PRIMARY KEY (`accommodation_type_code`);

--
-- Indexes for table `accommodation_unit`
--
ALTER TABLE `accommodation_unit`
  ADD PRIMARY KEY (`accommodation_id`),
  ADD UNIQUE KEY `uq_building_room` (`building_id`,`room_no`),
  ADD KEY `fk_accommodation_unit_type` (`accommodation_type_code`);

--
-- Indexes for table `building`
--
ALTER TABLE `building`
  ADD PRIMARY KEY (`building_id`),
  ADD UNIQUE KEY `uq_building_name` (`building_name`);

--
-- Indexes for table `emergency_contact`
--
ALTER TABLE `emergency_contact`
  ADD PRIMARY KEY (`emergency_contact_id`),
  ADD KEY `fk_emergency_contact_member` (`member_id`);

--
-- Indexes for table `member`
--
ALTER TABLE `member`
  ADD PRIMARY KEY (`member_id`),
  ADD KEY `fk_member_status` (`member_status_code`);

--
-- Indexes for table `member_contact`
--
ALTER TABLE `member_contact`
  ADD PRIMARY KEY (`member_contact_id`),
  ADD UNIQUE KEY `uq_member_contact_member` (`member_id`),
  ADD UNIQUE KEY `uq_member_email` (`email_address`);

--
-- Indexes for table `member_status`
--
ALTER TABLE `member_status`
  ADD PRIMARY KEY (`member_status_code`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `fk_payment_type` (`payment_type_code`),
  ADD KEY `ix_payment_tenancy_date` (`tenancy_id`,`payment_date`);

--
-- Indexes for table `payment_type`
--
ALTER TABLE `payment_type`
  ADD PRIMARY KEY (`payment_type_code`);

--
-- Indexes for table `tenancy`
--
ALTER TABLE `tenancy`
  ADD PRIMARY KEY (`tenancy_id`),
  ADD KEY `fk_tenancy_member` (`member_id`),
  ADD KEY `fk_tenancy_accommodation` (`accommodation_id`);

--
-- Indexes for table `work_log`
--
ALTER TABLE `work_log`
  ADD PRIMARY KEY (`work_log_id`),
  ADD KEY `fk_worklog_type` (`work_code`),
  ADD KEY `ix_worklog_member_date` (`member_id`,`work_date`);

--
-- Indexes for table `work_type`
--
ALTER TABLE `work_type`
  ADD PRIMARY KEY (`work_code`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accommodation_unit`
--
ALTER TABLE `accommodation_unit`
  MODIFY `accommodation_id` bigint NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `building`
--
ALTER TABLE `building`
  MODIFY `building_id` bigint NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `emergency_contact`
--
ALTER TABLE `emergency_contact`
  MODIFY `emergency_contact_id` bigint NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `member`
--
ALTER TABLE `member`
  MODIFY `member_id` bigint NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `member_contact`
--
ALTER TABLE `member_contact`
  MODIFY `member_contact_id` bigint NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `payment_id` bigint NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `tenancy`
--
ALTER TABLE `tenancy`
  MODIFY `tenancy_id` bigint NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `work_log`
--
ALTER TABLE `work_log`
  MODIFY `work_log_id` bigint NOT NULL AUTO_INCREMENT;

-- --------------------------------------------------------

--
-- Structure for view `TenancyHistory`
--
DROP TABLE IF EXISTS `TenancyHistory`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_aa7ssp135h`@`localhost` SQL SECURITY DEFINER VIEW `TenancyHistory`  AS SELECT `b`.`building_name` AS `building_name`, `au`.`room_no` AS `room_no`, `au`.`accommodation_type_code` AS `accommodation_type_code`, `t`.`tenancy_id` AS `tenancy_id`, `t`.`member_id` AS `member_id`, `m`.`first_name` AS `first_name`, `m`.`last_name` AS `last_name`, `t`.`start_date` AS `start_date`, `t`.`end_date` AS `end_date`, `t`.`rent_pcm` AS `rent_pcm` FROM (((`tenancy` `t` join `member` `m` on((`m`.`member_id` = `t`.`member_id`))) join `accommodation_unit` `au` on((`au`.`accommodation_id` = `t`.`accommodation_id`))) join `building` `b` on((`b`.`building_id` = `au`.`building_id`))) ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `accommodation_unit`
--
ALTER TABLE `accommodation_unit`
  ADD CONSTRAINT `fk_accommodation_unit_building` FOREIGN KEY (`building_id`) REFERENCES `building` (`building_id`),
  ADD CONSTRAINT `fk_accommodation_unit_type` FOREIGN KEY (`accommodation_type_code`) REFERENCES `accommodation_type` (`accommodation_type_code`);

--
-- Constraints for table `emergency_contact`
--
ALTER TABLE `emergency_contact`
  ADD CONSTRAINT `fk_emergency_contact_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`) ON DELETE CASCADE;

--
-- Constraints for table `member`
--
ALTER TABLE `member`
  ADD CONSTRAINT `fk_member_status` FOREIGN KEY (`member_status_code`) REFERENCES `member_status` (`member_status_code`);

--
-- Constraints for table `member_contact`
--
ALTER TABLE `member_contact`
  ADD CONSTRAINT `fk_member_contact_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`) ON DELETE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `fk_payment_tenancy` FOREIGN KEY (`tenancy_id`) REFERENCES `tenancy` (`tenancy_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_payment_type` FOREIGN KEY (`payment_type_code`) REFERENCES `payment_type` (`payment_type_code`);

--
-- Constraints for table `tenancy`
--
ALTER TABLE `tenancy`
  ADD CONSTRAINT `fk_tenancy_accommodation` FOREIGN KEY (`accommodation_id`) REFERENCES `accommodation_unit` (`accommodation_id`),
  ADD CONSTRAINT `fk_tenancy_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`);

--
-- Constraints for table `work_log`
--
ALTER TABLE `work_log`
  ADD CONSTRAINT `fk_worklog_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_worklog_type` FOREIGN KEY (`work_code`) REFERENCES `work_type` (`work_code`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
