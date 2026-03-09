CREATE DATABASE IF NOT EXISTS rachcargo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE rachcargo;

CREATE TABLE Utilisateurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    telephone VARCHAR(50),
    mot_de_passe VARCHAR(255) NOT NULL,
    role ENUM('admin', 'gestionnaire', 'client') NOT NULL,
    cree_le TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Pays (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom_pays VARCHAR(255) NOT NULL UNIQUE,
    type ENUM('depart', 'destination', 'relais') NOT NULL
);

CREATE TABLE Colis (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_suivi VARCHAR(50) NOT NULL UNIQUE,

    -- Expéditeur (personne qui envoie le colis)
    utilisateur_id        INT           NULL,
    expediteur_nom        VARCHAR(255)  NULL,
    expediteur_telephone  VARCHAR(50)   NULL,
    expediteur_email      VARCHAR(255)  NULL,
    pays_depart_id        INT           NULL,

    -- Destinataire (personne qui reçoit le colis)
    destinataire_nom      VARCHAR(255)  NOT NULL,
    destinataire_email    VARCHAR(255)  NULL,
    destinataire_telephone VARCHAR(50)  NULL,
    pays_destination_id   INT           NOT NULL,

    -- Caractéristiques physiques du colis
    poids_kg              DECIMAL(8,2)  NULL,
    longueur_cm           INT           NULL,
    largeur_cm            INT           NULL,
    hauteur_cm            INT           NULL,
    type_contenu          VARCHAR(50)   NOT NULL DEFAULT 'Autre',
    description           TEXT          NULL,
    est_fragile           BOOLEAN       NOT NULL DEFAULT FALSE,

    -- Logistique
    statut_actuel         VARCHAR(255)  NOT NULL DEFAULT 'Enregistré',
    cout_prevu            DECIMAL(10,2) NULL,
    cout_reel             DECIMAL(10,2) NULL,
    date_creation         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (utilisateur_id)      REFERENCES Utilisateurs(id) ON DELETE SET NULL,
    FOREIGN KEY (pays_destination_id) REFERENCES Pays(id)         ON DELETE RESTRICT,
    FOREIGN KEY (pays_depart_id)      REFERENCES Pays(id)         ON DELETE SET NULL
);

CREATE TABLE Etapes_Expedition (
    id INT AUTO_INCREMENT PRIMARY KEY,
    colis_id INT NOT NULL,
    pays_etape_id INT NOT NULL,
    description_statut VARCHAR(255) NOT NULL,
    manager_id INT, -- Audit trail: who made the update
    date_heure TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (colis_id) REFERENCES Colis(id) ON DELETE CASCADE,
    FOREIGN KEY (pays_etape_id) REFERENCES Pays(id) ON DELETE RESTRICT,
    FOREIGN KEY (manager_id) REFERENCES Utilisateurs(id) ON DELETE SET NULL
);

-- Seed data for initial testing
-- Password used below is: password123
INSERT INTO Utilisateurs (nom, email, telephone, mot_de_passe, role) VALUES 
('Admin Principal', 'admin@rachcargo.com', '+33123456789', '$2y$10$QjSH496pcT5CEjzjD/qAcOuCHtZzx.nONqWq3cMczZqB/h4/bI.3a', 'admin'),
('Gestionnaire Europe', 'manager@rachcargo.com', '+33198765432', '$2y$10$QjSH496pcT5CEjzjD/qAcOuCHtZzx.nONqWq3cMczZqB/h4/bI.3a', 'gestionnaire'),
('Client Test', 'client@test.com', '+237111222333', '$2y$10$QjSH496pcT5CEjzjD/qAcOuCHtZzx.nONqWq3cMczZqB/h4/bI.3a', 'client');

INSERT INTO Pays (nom_pays, type) VALUES
-- Pays de départ
('France',               'depart'),
('Chine',                'depart'),
('Émirats Arabes Unis',  'depart'),
('Turquie',              'depart'),
('Belgique',             'depart'),
-- Pays relais / transit
('Allemagne',            'relais'),
('Italie',               'relais'),
('Espagne',              'relais'),
('Maroc',                'relais'),
('Égypte',               'relais'),
-- Pays de destination (Afrique)
('Cameroun',             'destination'),
('Côte d''Ivoire',       'destination'),
('Sénégal',              'destination'),
('Mali',                 'destination'),
('Burkina Faso',         'destination'),
('Guinée',               'destination'),
('Congo',                'destination'),
('Gabon',                'destination'),
('Togo',                 'destination'),
('Bénin',                'destination'),
('Niger',                'destination'),
('Tchad',                'destination'),
('Madagascar',           'destination'),
('Mauritanie',           'destination'),
('Ghana',                'destination');
