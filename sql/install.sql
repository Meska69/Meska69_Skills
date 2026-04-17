CREATE TABLE IF NOT EXISTS `meska69_skills` (
    `identifier` varchar(64) NOT NULL,
    `progress_data` longtext NOT NULL,
    `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
