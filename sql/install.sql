-- ============================================================
-- AURORA BASE — Base de données complète
-- Compatible MySQL / MariaDB, utf8mb4
-- ============================================================
CREATE DATABASE IF NOT EXISTS `aurora_base` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `aurora_base`;

-- ------------------------------------------------------------
-- Comptes (licence = identifiant permanent du joueur)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `players` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `license` VARCHAR(60) NOT NULL,
  `name` VARCHAR(64) NOT NULL DEFAULT 'unknown',
  `groups` VARCHAR(255) NOT NULL DEFAULT 'player',
  `last_seen` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_players_license` (`license`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Personnages (multicharactère)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `characters` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `slot` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `firstname` VARCHAR(32) NOT NULL,
  `lastname` VARCHAR(32) NOT NULL,
  `dob` DATE NOT NULL,
  `sex` ENUM('m','f') NOT NULL DEFAULT 'm',
  `height` SMALLINT UNSIGNED NOT NULL DEFAULT 180,
  `cash` INT NOT NULL DEFAULT 500,
  `bank` INT NOT NULL DEFAULT 5000,
  `job` VARCHAR(50) NOT NULL DEFAULT 'unemployed',
  `job_grade` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `gang` VARCHAR(50) NOT NULL DEFAULT 'none',
  `gang_grade` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `phone_number` VARCHAR(12) DEFAULT NULL,
  `is_dead` TINYINT(1) NOT NULL DEFAULT 0,
  `position` LONGTEXT DEFAULT NULL,
  `appearance` LONGTEXT DEFAULT NULL,
  `last_played` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_characters_slot` (`player_id`, `slot`),
  KEY `idx_characters_phone` (`phone_number`),
  CONSTRAINT `fk_characters_player` FOREIGN KEY (`player_id`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Inventaires (le joueur + les conteneurs/stash/coffres véhicule)
-- owner = "char:<id>" ou "stash:<nom>" ou "trunk:<plaque>"
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `inventories` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `owner` VARCHAR(80) NOT NULL,
  `item` VARCHAR(50) NOT NULL,
  `amount` INT UNSIGNED NOT NULL DEFAULT 1,
  `metadata` LONGTEXT DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_inv_slot` (`owner`, `item`),
  KEY `idx_inv_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Objets (catalogue, synchronisé avec l'inventaire)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `items` (
  `name` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  `weight` INT UNSIGNED NOT NULL DEFAULT 100,
  `stackable` TINYINT(1) NOT NULL DEFAULT 1,
  `usable` TINYINT(1) NOT NULL DEFAULT 0,
  `description` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Comptes bancaires + transactions
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bank_accounts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `character_id` INT UNSIGNED NOT NULL,
  `iban` VARCHAR(22) NOT NULL,
  `balance` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_bank_character` (`character_id`),
  UNIQUE KEY `uk_bank_iban` (`iban`),
  CONSTRAINT `fk_bank_character` FOREIGN KEY (`character_id`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `bank_transactions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `character_id` INT UNSIGNED NOT NULL,
  `type` ENUM('deposit','withdraw','transfer','salary','bill','purchase','sale','other') NOT NULL,
  `amount` INT NOT NULL,
  `balance_after` INT NOT NULL DEFAULT 0,
  `label` VARCHAR(128) NOT NULL DEFAULT '',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_tx_character` (`character_id`, `created_at`),
  CONSTRAINT `fk_tx_character` FOREIGN KEY (`character_id`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Véhicules + clés + fourrière (garage/impound)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicles` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `plate` VARCHAR(10) NOT NULL,
  `owner` INT UNSIGNED NOT NULL,
  `model` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL DEFAULT '',
  `garage` VARCHAR(50) NOT NULL DEFAULT 'legion',
  `state` ENUM('stored','out','impounded') NOT NULL DEFAULT 'stored',
  `fuel` FLOAT NOT NULL DEFAULT 100.0,
  `engine` FLOAT NOT NULL DEFAULT 1000.0,
  `props` LONGTEXT DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_vehicles_plate` (`plate`),
  KEY `idx_vehicles_owner` (`owner`),
  CONSTRAINT `fk_vehicles_owner` FOREIGN KEY (`owner`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `vehicle_keys` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `character_id` INT UNSIGNED NOT NULL,
  `plate` VARCHAR(10) NOT NULL,
  `granted_by` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_keys_char_plate` (`character_id`, `plate`),
  CONSTRAINT `fk_keys_character` FOREIGN KEY (`character_id`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `impound` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `plate` VARCHAR(10) NOT NULL,
  `reason` VARCHAR(128) NOT NULL DEFAULT '',
  `fine` INT UNSIGNED NOT NULL DEFAULT 0,
  `officer` VARCHAR(64) DEFAULT NULL,
  `impounded_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_impound_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Garages (points de stockage, définis aussi dans le config Lua)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `garages` (
  `name` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  `type` ENUM('car','boat','air') NOT NULL DEFAULT 'car',
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Téléphone : contacts, messages, appels
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `phone_contacts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `character_id` INT UNSIGNED NOT NULL,
  `name` VARCHAR(64) NOT NULL,
  `number` VARCHAR(12) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_contacts_character` (`character_id`),
  CONSTRAINT `fk_contacts_character` FOREIGN KEY (`character_id`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `phone_messages` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `from_number` VARCHAR(12) NOT NULL,
  `to_number` VARCHAR(12) NOT NULL,
  `message` VARCHAR(512) NOT NULL,
  `read` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_messages_to` (`to_number`, `created_at`),
  KEY `idx_messages_from` (`from_number`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Factures
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bills` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `character_id` INT UNSIGNED NOT NULL,
  `sender_type` ENUM('society','player','server') NOT NULL DEFAULT 'society',
  `sender_name` VARCHAR(64) NOT NULL DEFAULT 'État',
  `amount` INT NOT NULL,
  `reason` VARCHAR(128) NOT NULL DEFAULT '',
  `paid` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_bills_character` (`character_id`, `paid`),
  CONSTRAINT `fk_bills_character` FOREIGN KEY (`character_id`) REFERENCES `characters`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Métiers & grades (synchronisés avec le config Lua)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `jobs` (
  `name` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  `whitelisted` TINYINT(1) NOT NULL DEFAULT 0,
  `salary_base` INT UNSIGNED NOT NULL DEFAULT 500,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `job_grades` (
  `job` VARCHAR(50) NOT NULL,
  `grade` TINYINT UNSIGNED NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  `salary` INT UNSIGNED NOT NULL DEFAULT 500,
  `permissions` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`job`, `grade`),
  CONSTRAINT `fk_grades_job` FOREIGN KEY (`job`) REFERENCES `jobs`(`name`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Gangs
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gangs` (
  `name` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Sanctions (warn / ban / kick) + journal admin
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sanctions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `license` VARCHAR(60) NOT NULL,
  `player_name` VARCHAR(64) NOT NULL DEFAULT 'unknown',
  `type` ENUM('warn','kick','ban') NOT NULL,
  `reason` VARCHAR(255) NOT NULL DEFAULT '',
  `staff` VARCHAR(64) NOT NULL DEFAULT 'console',
  `expires_at` DATETIME DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sanctions_license` (`license`),
  KEY `idx_sanctions_active` (`type`, `expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `admin_actions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `staff` VARCHAR(64) NOT NULL,
  `target_license` VARCHAR(60) DEFAULT NULL,
  `action` VARCHAR(50) NOT NULL,
  `details` VARCHAR(255) NOT NULL DEFAULT '',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_admin_staff` (`staff`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Groupes / permissions dynamiques
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `groups` (
  `name` VARCHAR(50) NOT NULL,
  `label` VARCHAR(64) NOT NULL,
  `permissions` LONGTEXT NOT NULL DEFAULT '[]',
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Reports (modération)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `reports` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reporter_license` VARCHAR(60) NOT NULL,
  `reporter_name` VARCHAR(64) NOT NULL DEFAULT 'unknown',
  `target_name` VARCHAR(64) DEFAULT NULL,
  `reason` VARCHAR(255) NOT NULL DEFAULT '',
  `status` ENUM('open','claimed','closed') NOT NULL DEFAULT 'open',
  `staff` VARCHAR(64) DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_reports_status` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- Données initiales
-- ------------------------------------------------------------
INSERT IGNORE INTO `groups` (`name`, `label`, `permissions`) VALUES
  ('player', 'Joueur', '[]'),
  ('moderator', 'Modérateur', '["admin.spectate","admin.kick","admin.warn","admin.goto","admin.bring","admin.freeze"]'),
  ('admin', 'Administrateur', '["*"]');

INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`, `salary_base`) VALUES
  ('unemployed', 'Sans emploi', 0, 300),
  ('police', 'Police', 1, 1200),
  ('ambulance', 'Ambulancier', 1, 1100),
  ('mechanic', 'Mécanicien', 0, 900),
  ('miner', 'Mineur', 0, 600),
  ('lumberjack', 'Bûcheron', 0, 600),
  ('fisherman', 'Pêcheur', 0, 600),
  ('fueler', 'Pompiste', 0, 700);

INSERT IGNORE INTO `job_grades` (`job`, `grade`, `label`, `salary`, `permissions`) VALUES
  ('police', 0, 'Cadet', 1200, ''),
  ('police', 1, 'Agent', 1400, 'police.search,police.cuff'),
  ('police', 2, 'Sergent', 1600, 'police.search,police.cuff,police.impound'),
  ('police', 3, 'Lieutenant', 1900, 'police.search,police.cuff,police.impound,police.boss'),
  ('police', 4, 'Commandant', 2300, 'police.search,police.cuff,police.impound,police.boss'),
  ('ambulance', 0, 'Secouriste', 1100, ''),
  ('ambulance', 1, 'Paramedic', 1400, 'ems.revive'),
  ('ambulance', 2, 'Chef médical', 1800, 'ems.revive,ems.boss'),
  ('mechanic', 0, 'Apprenti', 900, ''),
  ('mechanic', 1, 'Mécanicien', 1100, 'mechanic.repair'),
  ('mechanic', 2, 'Patron', 1500, 'mechanic.repair,mechanic.boss'),
  ('unemployed', 0, 'Citoyen', 300, '');

INSERT IGNORE INTO `gangs` (`name`, `label`) VALUES
  ('none', 'Aucun'),
  ('ballas', 'Ballas'),
  ('families', 'Families'),
  ('vagos', 'Los Vagos');

INSERT IGNORE INTO `garages` (`name`, `label`, `type`) VALUES
  ('legion', 'Garage Legion Square', 'car'),
  ('airport', 'Parking Aéroport', 'car'),
  ('pillbox', 'Pillbox Hill', 'car'),
  ('docks', 'Docks', 'boat'),
  ('heliport', 'Héliport LSIA', 'air');

INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `stackable`, `usable`, `description`) VALUES
  ('water', 'Bouteille d''eau', 250, 1, 1, 'Hydratation essentielle'),
  ('bread', 'Pain', 200, 1, 1, 'Un bon pain frais'),
  ('bandage', 'Bandage', 100, 1, 1, 'Soigne légèrement'),
  ('radio', 'Radio', 500, 0, 0, 'Radio de communication'),
  ('phone', 'Téléphone', 300, 0, 1, 'Téléphone portable'),
  ('idcard', 'Carte d''identité', 20, 0, 0, 'Prouve ton identité'),
  ('lockpick', 'Lockpick', 150, 1, 0, 'Ouvre certaines serrures'),
  ('repairkit', 'Kit de réparation', 800, 0, 1, 'Répare un véhicule'),
  ('copper', 'Cuivre', 400, 1, 0, 'Minerai de cuivre'),
  ('iron', 'Fer', 400, 1, 0, 'Minerai de fer'),
  ('steel', 'Acier', 300, 1, 0, 'Métal traité'),
  ('wood', 'Bois', 500, 1, 0, 'Bois brut'),
  ('plank', 'Planche', 300, 1, 0, 'Bois transformé'),
  ('fish', 'Poisson', 600, 1, 0, 'Poisson frais'),
  ('weed_seed', 'Graine de cannabis', 10, 1, 0, 'À planter discrètement'),
  ('weed', 'Cannabis', 200, 1, 0, 'Substance illégale'),
  ('weed_baggie', 'Sachet de cannabis', 50, 1, 0, 'Prêt à la vente');
