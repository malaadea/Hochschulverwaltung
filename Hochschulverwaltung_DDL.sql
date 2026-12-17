-- Hochschulverwaltung FHNW | fiktive Beispieldaten
-- Nur einmal in einer neuen Datenbank ausführen.

CREATE DATABASE hochschulverwaltung;
USE hochschulverwaltung;

-- Tabellen erstellen

CREATE TABLE hochschule (

    HochschulNr int NOT NULL,
    Bezeichnung varchar(100) NOT NULL,
    Standort varchar(100) DEFAULT NULL,
    PRIMARY KEY (HochschulNr)

) ENGINE=InnoDB;

CREATE TABLE studiengang (

    StudiengangNr int NOT NULL,
    Bezeichnung varchar(100) NOT NULL,
    Regelstudienzeit int DEFAULT NULL,
    Abschlussart varchar(50) DEFAULT NULL,
    GesamtECTS int DEFAULT NULL,
    HochschulNr int NOT NULL,
    PRIMARY KEY (StudiengangNr),
    KEY HochschulNr (HochschulNr),
    CONSTRAINT studiengang_ibfk_1
        FOREIGN KEY (HochschulNr)
        REFERENCES hochschule (HochschulNr),
    CONSTRAINT chk_regelstudienzeit CHECK (Regelstudienzeit > 0),
    CONSTRAINT chk_gesamtects CHECK (GesamtECTS > 0)

) ENGINE=InnoDB;

CREATE TABLE modulkategorie (

    KategorieNr int NOT NULL,
    Bezeichnung varchar(100) NOT NULL,
    PRIMARY KEY (KategorieNr)

) ENGINE=InnoDB;

CREATE TABLE modul (

    ModulNr int NOT NULL,
    Bezeichnung varchar(100) NOT NULL,
    ECTS int DEFAULT NULL,
    KategorieNr int NOT NULL,
    PRIMARY KEY (ModulNr),
    KEY fk_modul_kategorie (KategorieNr),
    CONSTRAINT fk_modul_kategorie
        FOREIGN KEY (KategorieNr)
        REFERENCES modulkategorie (KategorieNr),
    CONSTRAINT chk_ects CHECK (ECTS > 0)

) ENGINE=InnoDB;

CREATE TABLE studiengang_modul (

    StudiengangNr int NOT NULL,
    ModulNr int NOT NULL,
    PRIMARY KEY (StudiengangNr,ModulNr),
    KEY ModulNr (ModulNr),
    CONSTRAINT studiengang_modul_ibfk_1
        FOREIGN KEY (StudiengangNr)
        REFERENCES studiengang (StudiengangNr),
    CONSTRAINT studiengang_modul_ibfk_2
        FOREIGN KEY (ModulNr)
        REFERENCES modul (ModulNr)

) ENGINE=InnoDB;

CREATE TABLE hochschulangehoerige (

    PersNr int NOT NULL,
    VName varchar(100) NOT NULL,
    NName varchar(100) NOT NULL,
    Geburtsdatum date DEFAULT NULL,
    Geschlecht enum('m','w') DEFAULT NULL,
    Adresse varchar(250) DEFAULT NULL,
    Email varchar(150) DEFAULT NULL,
    PRIMARY KEY (PersNr),
    UNIQUE KEY uq_email (Email)

) ENGINE=InnoDB;

CREATE TABLE student (

    PersNr int NOT NULL,
    MatrNr int NOT NULL,
    Immatrikulationsdatum date NOT NULL,
    Semester int NOT NULL,
    PRIMARY KEY (PersNr),
    UNIQUE KEY MatrNr (MatrNr),
    CONSTRAINT student_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES hochschulangehoerige (PersNr),
    CONSTRAINT chk_semester_student CHECK (Semester >= 1)

) ENGINE=InnoDB;

CREATE TABLE mitarbeiter (

    PersNr int NOT NULL,
    Gehalt int DEFAULT NULL,
    Pensum int DEFAULT NULL,
    Eintrittsdatum date NOT NULL,
    Vertragsart varchar(50) DEFAULT NULL,
    PRIMARY KEY (PersNr),
    CONSTRAINT mitarbeiter_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES hochschulangehoerige (PersNr),
    CONSTRAINT chk_pensum CHECK ((Pensum between 0 and 100))

) ENGINE=InnoDB;

CREATE TABLE dozent (

    PersNr int NOT NULL,
    Fachgebiet varchar(100) DEFAULT NULL,
    PRIMARY KEY (PersNr),
    CONSTRAINT dozent_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES mitarbeiter (PersNr)

) ENGINE=InnoDB;

CREATE TABLE assistent (

    PersNr int NOT NULL,
    Fachgebiet varchar(100) DEFAULT NULL,
    DozentPersNr int NOT NULL,
    PRIMARY KEY (PersNr),
    KEY fk_assistent_dozent (DozentPersNr),
    CONSTRAINT assistent_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES mitarbeiter (PersNr),
    CONSTRAINT fk_assistent_dozent
        FOREIGN KEY (DozentPersNr)
        REFERENCES dozent (PersNr)

) ENGINE=InnoDB;

CREATE TABLE betriebs_verwaltungspersonal (

    PersNr int NOT NULL,
    Bereich enum('Technik','Administration') NOT NULL,
    Funktion varchar(100) NOT NULL,
    PRIMARY KEY (PersNr),
    CONSTRAINT betriebs_verwaltungspersonal_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES mitarbeiter (PersNr)

) ENGINE=InnoDB;

CREATE TABLE einschreibung (

    PersNr int NOT NULL,
    StudiengangNr int NOT NULL,
    Einschreibedatum date DEFAULT NULL,
    Einschreibestatus enum('aktiv','unterbrochen','abgeschlossen','exmatrikuliert') NOT NULL DEFAULT 'aktiv',
    PRIMARY KEY (PersNr,StudiengangNr),
    KEY StudiengangNr (StudiengangNr),
    CONSTRAINT einschreibung_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES student (PersNr),
    CONSTRAINT einschreibung_ibfk_2
        FOREIGN KEY (StudiengangNr)
        REFERENCES studiengang (StudiengangNr)

) ENGINE=InnoDB;

CREATE TABLE raum (

    RaumNr int NOT NULL,
    Standort varchar(100) DEFAULT NULL,
    Gebaeude varchar(100) DEFAULT NULL,
    Kapazitaet int DEFAULT NULL,
    Verfuegbarkeit tinyint(1) DEFAULT NULL,
    PRIMARY KEY (RaumNr),
    CONSTRAINT chk_kapazitaet CHECK (Kapazitaet > 0)

) ENGINE=InnoDB;

CREATE TABLE vorlesung (

    VorlNr int NOT NULL,
    Bezeichnung varchar(100) NOT NULL,
    ModulNr int NOT NULL,
    DozentPersNr int NOT NULL,
    PRIMARY KEY (VorlNr),
    KEY ModulNr (ModulNr),
    KEY fk_vorlesung_dozent (DozentPersNr),
    CONSTRAINT fk_vorlesung_dozent
        FOREIGN KEY (DozentPersNr)
        REFERENCES dozent (PersNr),
    CONSTRAINT vorlesung_ibfk_1
        FOREIGN KEY (ModulNr)
        REFERENCES modul (ModulNr)

) ENGINE=InnoDB;

CREATE TABLE vorlesungstermin (

    TerminNr int NOT NULL,
    Datum date NOT NULL,
    Startzeit time NOT NULL,
    Endzeit time NOT NULL,
    VorlNr int NOT NULL,
    RaumNr int NOT NULL,
    PRIMARY KEY (TerminNr),
    UNIQUE KEY uq_raum_belegung (RaumNr, Datum, Startzeit),
    KEY VorlNr (VorlNr),
    KEY fk_termin_raum (RaumNr),
    CONSTRAINT fk_termin_raum
        FOREIGN KEY (RaumNr)
        REFERENCES raum (RaumNr),
    CONSTRAINT vorlesungstermin_ibfk_1
        FOREIGN KEY (VorlNr)
        REFERENCES vorlesung (VorlNr),
    CONSTRAINT chk_termin_zeit CHECK (Endzeit > Startzeit)

) ENGINE=InnoDB;

CREATE TABLE student_vorlesung (

    PersNr int NOT NULL,
    VorlNr int NOT NULL,
    PRIMARY KEY (PersNr,VorlNr),
    KEY VorlNr (VorlNr),
    CONSTRAINT student_vorlesung_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES student (PersNr),
    CONSTRAINT student_vorlesung_ibfk_2
        FOREIGN KEY (VorlNr)
        REFERENCES vorlesung (VorlNr)

) ENGINE=InnoDB;

CREATE TABLE pruefung (

    PruefungsNr int NOT NULL,
    Pruefungsdatum date NOT NULL,
    Pruefungsdauer int DEFAULT NULL,
    Pruefungsart enum('schriftlich','muendlich','praktisch') NOT NULL,
    VorlNr int NOT NULL,
    PRIMARY KEY (PruefungsNr),
    KEY fk_pruefung_vorlesung (VorlNr),
    CONSTRAINT fk_pruefung_vorlesung
        FOREIGN KEY (VorlNr)
        REFERENCES vorlesung (VorlNr),
    CONSTRAINT chk_pruefungsdauer CHECK (Pruefungsdauer > 0)

) ENGINE=InnoDB;

CREATE TABLE dozent_pruefung (

    PersNr int NOT NULL,
    PruefungsNr int NOT NULL,
    PRIMARY KEY (PersNr,PruefungsNr),
    KEY PruefungsNr (PruefungsNr),
    CONSTRAINT dozent_pruefung_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES dozent (PersNr),
    CONSTRAINT dozent_pruefung_ibfk_2
        FOREIGN KEY (PruefungsNr)
        REFERENCES pruefung (PruefungsNr)

) ENGINE=InnoDB;

CREATE TABLE pruefungsversuch (

    VersuchsNr int NOT NULL,
    Versuchsdatum date NOT NULL,
    Versuchszahl int NOT NULL,
    Note decimal(3,2) DEFAULT NULL,
    PersNr int NOT NULL,
    PruefungsNr int NOT NULL,
    PRIMARY KEY (VersuchsNr),
    UNIQUE KEY uq_versuch (PersNr, PruefungsNr, Versuchszahl),
    KEY PersNr (PersNr),
    KEY PruefungsNr (PruefungsNr),
    CONSTRAINT pruefungsversuch_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES student (PersNr),
    CONSTRAINT pruefungsversuch_ibfk_2
        FOREIGN KEY (PruefungsNr)
        REFERENCES pruefung (PruefungsNr),
    CONSTRAINT chk_note CHECK ((Note between 1 and 6)),
    CONSTRAINT chk_versuchszahl CHECK ((Versuchszahl >= 1))

) ENGINE=InnoDB;

CREATE TABLE modulbuchung (

    BuchungsNr int NOT NULL,
    Buchungsdatum date NOT NULL,
    Buchungsstatus enum('angemeldet','abgemeldet','abgeschlossen') NOT NULL DEFAULT 'angemeldet',
    Semester int NOT NULL,
    PersNr int NOT NULL,
    ModulNr int NOT NULL,
    PRIMARY KEY (BuchungsNr),
    KEY PersNr (PersNr),
    KEY ModulNr (ModulNr),
    CONSTRAINT modulbuchung_ibfk_1
        FOREIGN KEY (PersNr)
        REFERENCES student (PersNr),
    CONSTRAINT modulbuchung_ibfk_2
        FOREIGN KEY (ModulNr)
        REFERENCES modul (ModulNr),
    CONSTRAINT chk_semester_buchung CHECK (Semester >= 1)

) ENGINE=InnoDB;

CREATE TABLE modul_voraussetzung (

    ModulNr int NOT NULL,
    VoraussetzungNr int NOT NULL,
    PRIMARY KEY (ModulNr,VoraussetzungNr),
    KEY VoraussetzungNr (VoraussetzungNr),
    CONSTRAINT modul_voraussetzung_ibfk_1
        FOREIGN KEY (ModulNr)
        REFERENCES modul (ModulNr),
    CONSTRAINT modul_voraussetzung_ibfk_2
        FOREIGN KEY (VoraussetzungNr)
        REFERENCES modul (ModulNr),
    CONSTRAINT chk_modul_voraussetzung CHECK ((ModulNr <> VoraussetzungNr))

) ENGINE=InnoDB;

-- Beispieldaten einfügen
BEGIN;

INSERT INTO hochschule
    (HochschulNr, Bezeichnung, Standort)
VALUES
    (1, 'Fachhochschule Nordwestschweiz (FHNW)', 'Basel'),
    (2, 'Fachhochschule Nordwestschweiz (FHNW)', 'Brugg-Windisch'),
    (3, 'Fachhochschule Nordwestschweiz (FHNW)', 'Muttenz'),
    (4, 'Fachhochschule Nordwestschweiz (FHNW)', 'Olten');

INSERT INTO studiengang
    (StudiengangNr, Bezeichnung, Regelstudienzeit, Abschlussart, GesamtECTS, HochschulNr)
VALUES
    (1, 'Wirtschaftsinformatik', 6, 'Bachelor', 180, 4),
    (2, 'Informatik', 6, 'Bachelor', 180, 3),
    (3, 'Betriebsökonomie', 6, 'Bachelor', 180, 4),
    (4, 'Primarstufe', 6, 'Bachelor', 180, 2),
    (5, 'Visuelle Kommunikation', 6, 'Bachelor', 180, 1),
    (6, 'Wirtschaftsinformatik', 4, 'Master', 90, 4);

INSERT INTO modulkategorie
    (KategorieNr, Bezeichnung)
VALUES
    (1, 'Pflichtmodul'),
    (2, 'Wahlpflichtmodul'),
    (3, 'Wahlmodul');

INSERT INTO modul
    (ModulNr, Bezeichnung, ECTS, KategorieNr)
VALUES
    (1, 'Datenbanken', 6, 1),
    (2, 'Programmierung', 6, 1),
    (3, 'Prozessmanagement', 6, 1),
    (4, 'Finanzmanagement', 6, 1),
    (5, 'Data Analytics', 6, 2),
    (6, 'Didaktik', 6, 1),
    (7, 'Typografie', 6, 1),
    (8, 'IT-Sicherheit', 3, 3),
    (9, 'Advanced Databases', 6, 1),
    (10, 'Projektmanagement', 3, 2);

INSERT INTO studiengang_modul
    (StudiengangNr, ModulNr)
VALUES
    (1, 1),
    (1, 2),
    (1, 3),
    (1, 4),
    (1, 5),
    (1, 8),
    (1, 10),
    (2, 1),
    (2, 2),
    (2, 5),
    (2, 8),
    (3, 4),
    (3, 10),
    (4, 6),
    (5, 7),
    (6, 9),
    (6, 5);

INSERT INTO hochschulangehoerige
    (PersNr, VName, NName, Geburtsdatum, Geschlecht, Adresse, Email)
VALUES
    (1, 'Lina', 'Meier', '1999-02-15', 'w', 'Aarau', 'person1@example.org'),
    (2, 'Noah', 'Keller', '1998-03-15', 'm', 'Basel', 'person2@example.org'),
    (3, 'Mia', 'Baumann', '1997-04-15', 'w', 'Windisch', 'person3@example.org'),
    (4, 'Luca', 'Frei', '1996-05-15', 'm', 'Muttenz', 'person4@example.org'),
    (5, 'Emma', 'Graf', '2000-06-15', 'w', 'Zofingen', 'person5@example.org'),
    (6, 'Leon', 'Huber', '1999-07-15', 'm', 'Olten', 'person6@example.org'),
    (7, 'Nina', 'Weber', '1998-08-15', 'w', 'Aarau', 'person7@example.org'),
    (8, 'Elias', 'Schmid', '1997-09-15', 'm', 'Basel', 'person8@example.org'),
    (9, 'Sofia', 'Roth', '1996-01-15', 'w', 'Windisch', 'person9@example.org'),
    (10, 'Jan', 'Vogel', '2000-02-15', 'm', 'Muttenz', 'person10@example.org'),
    (11, 'Lea', 'Brunner', '1999-03-15', 'w', 'Zofingen', 'person11@example.org'),
    (12, 'Tim', 'Fischer', '1998-04-15', 'm', 'Olten', 'person12@example.org'),
    (13, 'Anna', 'Berger', '1988-05-15', 'w', 'Aarau', 'person13@example.org'),
    (14, 'David', 'Steiner', '1989-06-15', 'm', 'Basel', 'person14@example.org'),
    (15, 'Sara', 'Moser', '1990-07-15', 'w', 'Windisch', 'person15@example.org'),
    (16, 'Jonas', 'Bühler', '1991-08-15', 'm', 'Muttenz', 'person16@example.org'),
    (17, 'Clara', 'Wyss', '1992-09-15', 'w', 'Zofingen', 'person17@example.org'),
    (18, 'Simon', 'Hofer', '1993-01-15', 'm', 'Olten', 'person18@example.org'),
    (19, 'Laura', 'Kunz', '1994-02-15', 'w', 'Aarau', 'person19@example.org'),
    (20, 'Marco', 'Egger', '1975-03-15', 'm', 'Basel', 'person20@example.org'),
    (21, 'Julia', 'Fuchs', '1976-04-15', 'w', 'Windisch', 'person21@example.org'),
    (22, 'Nico', 'Schärer', '1977-05-15', 'm', 'Muttenz', 'person22@example.org'),
    (23, 'Eva', 'Maurer', '1978-06-15', 'w', 'Zofingen', 'person23@example.org'),
    (24, 'Paul', 'Studer', '1979-07-15', 'm', 'Olten', 'person24@example.org'),
    (25, 'Lena', 'Arnold', '1980-08-15', 'w', 'Aarau', 'person25@example.org'),
    (26, 'Fabian', 'Suter', '1981-09-15', 'm', 'Basel', 'person26@example.org');

INSERT INTO student
    (PersNr, MatrNr, Immatrikulationsdatum, Semester)
VALUES
    (1, 260001, '2025-09-15', 3),
    (2, 260002, '2025-09-15', 3),
    (3, 260003, '2026-09-14', 1),
    (4, 260004, '2025-09-15', 3),
    (5, 260005, '2026-09-14', 1),
    (6, 260006, '2025-09-15', 3),
    (7, 260007, '2026-09-14', 1),
    (8, 260008, '2025-09-15', 3),
    (9, 260009, '2026-09-14', 1),
    (10, 260010, '2025-09-15', 3),
    (11, 260011, '2026-09-14', 1),
    (12, 260012, '2026-09-14', 1);

INSERT INTO mitarbeiter
    (PersNr, Gehalt, Pensum, Eintrittsdatum, Vertragsart)
VALUES
    (2, 54000, 40, '2026-09-01', 'befristet'),
    (13, 90000, 80, '2024-08-01', 'unbefristet'),
    (14, 93000, 100, '2024-08-01', 'unbefristet'),
    (15, 96000, 60, '2024-08-01', 'unbefristet'),
    (16, 99000, 80, '2024-08-01', 'unbefristet'),
    (17, 102000, 100, '2024-08-01', 'unbefristet'),
    (18, 105000, 60, '2024-08-01', 'unbefristet'),
    (19, 108000, 80, '2024-08-01', 'unbefristet'),
    (20, 42000, 100, '2024-08-01', 'befristet'),
    (21, 48000, 60, '2024-08-01', 'befristet'),
    (22, 54000, 80, '2024-08-01', 'befristet'),
    (23, 60000, 100, '2024-08-01', 'unbefristet'),
    (24, 42000, 60, '2024-08-01', 'unbefristet'),
    (25, 48000, 80, '2024-08-01', 'unbefristet'),
    (26, 54000, 100, '2024-08-01', 'unbefristet');

INSERT INTO dozent
    (PersNr, Fachgebiet)
VALUES
    (13, 'Datenbanken'),
    (14, 'Informatik'),
    (15, 'Prozessmanagement'),
    (16, 'Finanzen'),
    (17, 'Didaktik'),
    (18, 'Design'),
    (19, 'Data Analytics');

INSERT INTO assistent
    (PersNr, Fachgebiet, DozentPersNr)
VALUES
    (2, 'Datenbanken', 13),
    (20, 'Informatik', 14),
    (21, 'Finanzen', 16),
    (22, 'Data Analytics', 19);

INSERT INTO betriebs_verwaltungspersonal
    (PersNr, Bereich, Funktion)
VALUES
    (23, 'Administration', 'Studiensekretariat'),
    (24, 'Technik', 'IT-Support'),
    (25, 'Administration', 'Personalwesen'),
    (26, 'Technik', 'Hauswart');

INSERT INTO einschreibung
    (PersNr, StudiengangNr, Einschreibedatum, Einschreibestatus)
VALUES
    (1, 1, '2025-09-15', 'aktiv'),
    (2, 1, '2025-09-15', 'aktiv'),
    (3, 1, '2026-09-14', 'aktiv'),
    (4, 2, '2025-09-15', 'aktiv'),
    (5, 2, '2026-09-14', 'aktiv'),
    (6, 3, '2025-09-15', 'aktiv'),
    (7, 3, '2026-09-14', 'aktiv'),
    (8, 4, '2025-09-15', 'aktiv'),
    (9, 4, '2026-09-14', 'aktiv'),
    (10, 5, '2025-09-15', 'aktiv'),
    (11, 5, '2026-09-14', 'unterbrochen'),
    (12, 6, '2026-09-14', 'aktiv'),
    (2, 2, '2026-09-14', 'aktiv');

INSERT INTO raum
    (RaumNr, Standort, Gebaeude, Kapazitaet, Verfuegbarkeit)
VALUES
    (1, 'Olten', 'A', 60, 1),
    (2, 'Olten', 'B', 30, 1),
    (3, 'Muttenz', 'A', 80, 1),
    (4, 'Brugg-Windisch', 'A', 45, 1),
    (5, 'Basel', 'A', 25, 1),
    (6, 'Olten', 'C', 100, 0),
    (7, 'Muttenz', 'B', 35, 1);

INSERT INTO vorlesung
    (VorlNr, Bezeichnung, ModulNr, DozentPersNr)
VALUES
    (1, 'Datenbanken Grundlagen', 1, 13),
    (2, 'SQL Übungen', 1, 13),
    (3, 'Python Grundlagen', 2, 14),
    (4, 'BPMN', 3, 15),
    (5, 'Rechnungswesen', 4, 16),
    (6, 'Statistische Analyse', 5, 19),
    (7, 'Unterrichtsplanung', 6, 17),
    (8, 'Schriftgestaltung', 7, 18),
    (9, 'Netzwerksicherheit', 8, 14),
    (10, 'Datenbankoptimierung', 9, 13),
    (11, 'Projektplanung', 10, 15);

INSERT INTO vorlesungstermin
    (TerminNr, Datum, Startzeit, Endzeit, VorlNr, RaumNr)
VALUES
    (1, '2026-10-06', '09:00:00', '10:30:00', 1, 1),
    (2, '2026-10-13', '09:00:00', '10:30:00', 1, 1),
    (3, '2026-10-07', '09:00:00', '10:30:00', 2, 2),
    (4, '2026-10-14', '09:00:00', '10:30:00', 2, 2),
    (5, '2026-10-08', '09:00:00', '10:30:00', 3, 3),
    (6, '2026-10-15', '09:00:00', '10:30:00', 3, 3),
    (7, '2026-10-09', '09:00:00', '10:30:00', 4, 1),
    (8, '2026-10-16', '09:00:00', '10:30:00', 4, 1),
    (9, '2026-10-10', '09:00:00', '10:30:00', 5, 2),
    (10, '2026-10-17', '09:00:00', '10:30:00', 5, 2),
    (11, '2026-10-10', '10:45:00', '12:15:00', 6, 3),
    (12, '2026-10-17', '10:45:00', '12:15:00', 6, 3),
    (13, '2026-10-12', '09:00:00', '10:30:00', 7, 4),
    (14, '2026-10-19', '09:00:00', '10:30:00', 7, 4),
    (15, '2026-10-13', '09:00:00', '10:30:00', 8, 5),
    (16, '2026-10-20', '09:00:00', '10:30:00', 8, 5),
    (17, '2026-10-14', '10:45:00', '12:15:00', 9, 7),
    (18, '2026-10-21', '09:00:00', '10:30:00', 9, 7),
    (19, '2026-10-15', '09:00:00', '10:30:00', 10, 2),
    (20, '2026-10-22', '09:00:00', '10:30:00', 10, 2),
    (21, '2026-10-16', '10:45:00', '12:15:00', 11, 1),
    (22, '2026-10-23', '09:00:00', '10:30:00', 11, 1);

INSERT INTO student_vorlesung
    (PersNr, VorlNr)
VALUES
    (1, 1),
    (1, 2),
    (1, 3),
    (1, 4),
    (1, 5),
    (1, 6),
    (1, 11),
    (2, 1),
    (2, 2),
    (2, 3),
    (2, 4),
    (2, 5),
    (2, 6),
    (2, 9),
    (3, 1),
    (3, 2),
    (3, 3),
    (3, 4),
    (3, 5),
    (3, 6),
    (3, 11),
    (4, 1),
    (4, 2),
    (4, 3),
    (4, 6),
    (4, 9),
    (5, 1),
    (5, 2),
    (5, 3),
    (5, 6),
    (6, 5),
    (7, 5),
    (7, 11),
    (8, 7),
    (9, 7),
    (10, 8),
    (12, 6),
    (12, 10);

INSERT INTO pruefung
    (PruefungsNr, Pruefungsdatum, Pruefungsdauer, Pruefungsart, VorlNr)
VALUES
    (1, '2026-11-11', 90, 'muendlich', 1),
    (2, '2026-11-12', 120, 'praktisch', 2),
    (3, '2026-11-13', 60, 'schriftlich', 3),
    (4, '2026-11-14', 90, 'muendlich', 4),
    (5, '2026-11-15', 120, 'praktisch', 5),
    (6, '2026-11-16', 60, 'schriftlich', 6),
    (7, '2026-11-17', 90, 'muendlich', 7),
    (8, '2026-11-18', 120, 'praktisch', 8),
    (9, '2026-11-19', 60, 'schriftlich', 9),
    (10, '2026-11-20', 90, 'muendlich', 10),
    (11, '2026-11-21', 120, 'praktisch', 11);

INSERT INTO dozent_pruefung
    (PersNr, PruefungsNr)
VALUES
    (13, 1),
    (13, 2),
    (14, 3),
    (15, 4),
    (16, 5),
    (19, 6),
    (17, 7),
    (18, 8),
    (14, 9),
    (13, 10),
    (15, 11),
    (14, 1),
    (19, 10);

INSERT INTO pruefungsversuch
    (VersuchsNr, Versuchsdatum, Versuchszahl, Note, PersNr, PruefungsNr)
VALUES
    (1, '2026-11-11', 1, 4.5, 1, 1),
    (2, '2026-11-12', 1, 5, 1, 2),
    (3, '2026-11-14', 1, 6, 1, 4),
    (4, '2026-11-15', 1, 3.5, 1, 5),
    (5, '2026-12-15', 2, 4.5, 1, 5),
    (6, '2026-11-16', 1, 4, 1, 6),
    (7, '2026-11-11', 1, 5, 2, 1),
    (8, '2026-11-13', 1, 6, 2, 3),
    (9, '2026-11-14', 1, 3.5, 2, 4),
    (10, '2026-12-15', 2, 4.5, 2, 4),
    (11, '2026-11-15', 1, 4, 2, 5),
    (12, '2026-11-19', 1, 6, 2, 9),
    (13, '2026-11-12', 1, 6, 3, 2),
    (14, '2026-11-13', 1, 3.5, 3, 3),
    (15, '2026-12-15', 2, 4.5, 3, 3),
    (16, '2026-11-14', 1, 4, 3, 4),
    (17, '2026-11-16', 1, 5, 3, 6),
    (18, '2026-11-21', 1, 4.5, 3, 11),
    (19, '2026-11-11', 1, 6, 4, 1),
    (20, '2026-11-12', 1, 3.5, 4, 2),
    (21, '2026-12-15', 2, 4.5, 4, 2),
    (22, '2026-11-13', 1, 4, 4, 3),
    (23, '2026-11-16', 1, 5.5, 4, 6),
    (24, '2026-11-19', 1, 4, 4, 9),
    (25, '2026-11-11', 1, 3.5, 5, 1),
    (26, '2026-12-15', 2, 4.5, 5, 1),
    (27, '2026-11-12', 1, 4, 5, 2),
    (28, '2026-11-16', 1, 6, 5, 6),
    (29, '2026-11-15', 1, 6, 6, 5),
    (30, '2026-11-21', 1, 3.5, 7, 11),
    (31, '2026-12-15', 2, 4.5, 7, 11),
    (32, '2026-11-17', 1, 5, 8, 7),
    (33, '2026-11-18', 1, 3.5, 10, 8),
    (34, '2026-12-15', 2, 4.5, 10, 8),
    (35, '2026-11-16', 1, 3.5, 12, 6),
    (36, '2026-12-15', 2, 4.5, 12, 6),
    (37, '2026-11-20', 1, 5.5, 12, 10);

INSERT INTO modulbuchung
    (BuchungsNr, Buchungsdatum, Buchungsstatus, Semester, PersNr, ModulNr)
VALUES
    (1, '2026-09-14', 'abgeschlossen', 3, 1, 1),
    (2, '2026-09-14', 'angemeldet', 3, 1, 2),
    (3, '2026-09-14', 'abgeschlossen', 3, 1, 3),
    (4, '2026-09-14', 'abgeschlossen', 3, 1, 4),
    (5, '2026-09-14', 'abgeschlossen', 3, 1, 5),
    (6, '2026-09-14', 'angemeldet', 3, 1, 10),
    (7, '2026-09-14', 'angemeldet', 3, 2, 1),
    (8, '2026-09-14', 'abgeschlossen', 3, 2, 2),
    (9, '2026-09-14', 'abgeschlossen', 3, 2, 3),
    (10, '2026-09-14', 'abgeschlossen', 3, 2, 4),
    (11, '2026-09-14', 'angemeldet', 3, 2, 5),
    (12, '2026-09-14', 'abgeschlossen', 3, 2, 8),
    (13, '2026-09-14', 'angemeldet', 1, 3, 1),
    (14, '2026-09-14', 'abgeschlossen', 1, 3, 2),
    (15, '2026-09-14', 'abgeschlossen', 1, 3, 3),
    (16, '2026-09-14', 'angemeldet', 1, 3, 4),
    (17, '2026-09-14', 'abgeschlossen', 1, 3, 5),
    (18, '2026-09-14', 'abgeschlossen', 1, 3, 10),
    (19, '2026-09-14', 'abgeschlossen', 3, 4, 1),
    (20, '2026-09-14', 'abgeschlossen', 3, 4, 2),
    (21, '2026-09-14', 'abgeschlossen', 3, 4, 5),
    (22, '2026-09-14', 'abgeschlossen', 3, 4, 8),
    (23, '2026-09-14', 'abgeschlossen', 1, 5, 1),
    (24, '2026-09-14', 'angemeldet', 1, 5, 2),
    (25, '2026-09-14', 'abgeschlossen', 1, 5, 5),
    (26, '2026-09-14', 'abgeschlossen', 3, 6, 4),
    (27, '2026-09-14', 'angemeldet', 1, 7, 4),
    (28, '2026-09-14', 'abgeschlossen', 1, 7, 10),
    (29, '2026-09-14', 'abgeschlossen', 3, 8, 6),
    (30, '2026-09-14', 'angemeldet', 1, 9, 6),
    (31, '2026-09-14', 'abgeschlossen', 3, 10, 7),
    (32, '2026-09-14', 'abgeschlossen', 1, 12, 5),
    (33, '2026-09-14', 'abgeschlossen', 1, 12, 9),
    (34, '2026-09-14', 'abgemeldet', 1, 11, 7);

INSERT INTO modul_voraussetzung
    (ModulNr, VoraussetzungNr)
VALUES
    (5, 1),
    (8, 2),
    (9, 1),
    (9, 2);

COMMIT;

-- Kontrollabfragen
SHOW TABLES;

SELECT 'hochschule' AS Tabelle, COUNT(*) AS Anzahl FROM hochschule
UNION ALL
SELECT 'studiengang' AS Tabelle, COUNT(*) AS Anzahl FROM studiengang
UNION ALL
SELECT 'modulkategorie' AS Tabelle, COUNT(*) AS Anzahl FROM modulkategorie
UNION ALL
SELECT 'modul' AS Tabelle, COUNT(*) AS Anzahl FROM modul
UNION ALL
SELECT 'studiengang_modul' AS Tabelle, COUNT(*) AS Anzahl FROM studiengang_modul
UNION ALL
SELECT 'hochschulangehoerige' AS Tabelle, COUNT(*) AS Anzahl FROM hochschulangehoerige
UNION ALL
SELECT 'student' AS Tabelle, COUNT(*) AS Anzahl FROM student
UNION ALL
SELECT 'mitarbeiter' AS Tabelle, COUNT(*) AS Anzahl FROM mitarbeiter
UNION ALL
SELECT 'dozent' AS Tabelle, COUNT(*) AS Anzahl FROM dozent
UNION ALL
SELECT 'assistent' AS Tabelle, COUNT(*) AS Anzahl FROM assistent
UNION ALL
SELECT 'betriebs_verwaltungspersonal' AS Tabelle, COUNT(*) AS Anzahl FROM betriebs_verwaltungspersonal
UNION ALL
SELECT 'einschreibung' AS Tabelle, COUNT(*) AS Anzahl FROM einschreibung
UNION ALL
SELECT 'raum' AS Tabelle, COUNT(*) AS Anzahl FROM raum
UNION ALL
SELECT 'vorlesung' AS Tabelle, COUNT(*) AS Anzahl FROM vorlesung
UNION ALL
SELECT 'vorlesungstermin' AS Tabelle, COUNT(*) AS Anzahl FROM vorlesungstermin
UNION ALL
SELECT 'student_vorlesung' AS Tabelle, COUNT(*) AS Anzahl FROM student_vorlesung
UNION ALL
SELECT 'pruefung' AS Tabelle, COUNT(*) AS Anzahl FROM pruefung
UNION ALL
SELECT 'dozent_pruefung' AS Tabelle, COUNT(*) AS Anzahl FROM dozent_pruefung
UNION ALL
SELECT 'pruefungsversuch' AS Tabelle, COUNT(*) AS Anzahl FROM pruefungsversuch
UNION ALL
SELECT 'modulbuchung' AS Tabelle, COUNT(*) AS Anzahl FROM modulbuchung
UNION ALL
SELECT 'modul_voraussetzung' AS Tabelle, COUNT(*) AS Anzahl FROM modul_voraussetzung;