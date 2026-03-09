-- ============================================================
-- RACHCARGO — ALTER TABLE Colis (nouveaux champs v2)
-- Exécuter dans phpMyAdmin ou MySQL CLI :  mysql -u root rachcargo < alter_colis.sql
-- ============================================================
USE rachcargo;

ALTER TABLE Colis
  ADD COLUMN expediteur_nom       VARCHAR(255)  NULL AFTER utilisateur_id,
  ADD COLUMN expediteur_telephone VARCHAR(50)   NULL AFTER expediteur_nom,
  ADD COLUMN expediteur_email     VARCHAR(255)  NULL AFTER expediteur_telephone,
  ADD COLUMN pays_depart_id       INT           NULL AFTER expediteur_email,
  ADD COLUMN poids_kg             DECIMAL(8,2)  NULL AFTER pays_depart_id,
  ADD COLUMN longueur_cm          INT           NULL AFTER poids_kg,
  ADD COLUMN largeur_cm           INT           NULL AFTER longueur_cm,
  ADD COLUMN hauteur_cm           INT           NULL AFTER largeur_cm,
  ADD COLUMN type_contenu         VARCHAR(50)   DEFAULT 'Autre' AFTER hauteur_cm,
  ADD COLUMN description          TEXT          NULL AFTER type_contenu,
  ADD COLUMN date_creation        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- Ajout de la clé étrangère pour le pays de départ
ALTER TABLE Colis
  ADD CONSTRAINT fk_pays_depart FOREIGN KEY (pays_depart_id) REFERENCES Pays(id) ON DELETE SET NULL;

-- Confirmation
SELECT 'Migration Colis v2 effectuée avec succès !' AS message;
