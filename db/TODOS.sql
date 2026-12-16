-- SQLite-Schema passend zum ERM
-- Achtung: Beim Ausführen werden alle bestehenden Tabellen und Daten gelöscht!

PRAGMA foreign_keys = ON;

-- Tabellen mit Fremdschlüsseln zuerst löschen
DROP TABLE IF EXISTS angestellt;
DROP TABLE IF EXISTS produkt_lieferant;
DROP TABLE IF EXISTS warenkorb_produkt;
DROP TABLE IF EXISTS bestellt;
DROP TABLE IF EXISTS arbeiter;
DROP TABLE IF EXISTS warenkorb;
DROP TABLE IF EXISTS produkt;
DROP TABLE IF EXISTS lieferant;
DROP TABLE IF EXISTS produzent;
DROP TABLE IF EXISTS kunde;
DROP TABLE IF EXISTS users;

-- Benutzer-Tabelle der Demo-App beibehalten
CREATE TABLE users (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(250) NOT NULL UNIQUE,
    password VARCHAR(250) NOT NULL
);

CREATE TABLE kunde (
    id        INTEGER PRIMARY KEY AUTOINCREMENT,
    name      VARCHAR(100) NOT NULL,
    adresse   VARCHAR(250),
    bankdaten VARCHAR(250)
);

CREATE TABLE produzent (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    ort  VARCHAR(100)
);

-- Ein Produzent kann mehrere Produkte herstellen.
-- Jedes Produkt gehört hier zu genau einem Produzenten.
CREATE TABLE produkt (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    produzent_id  INTEGER NOT NULL,
    material      VARCHAR(100),
    lieferzeit    VARCHAR(100),
    stueck        INTEGER NOT NULL DEFAULT 0 CHECK (stueck >= 0),
    preis         REAL NOT NULL CHECK (preis >= 0),
    FOREIGN KEY (produzent_id) REFERENCES produzent(id)
);

CREATE TABLE lieferant (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Beziehung „liefert“:
-- Ein Lieferant kann mehrere Produkte liefern,
-- und ein Produkt kann von mehreren Lieferanten geliefert werden.
CREATE TABLE produkt_lieferant (
    produkt_id   INTEGER NOT NULL,
    lieferant_id INTEGER NOT NULL,
    PRIMARY KEY (produkt_id, lieferant_id),
    FOREIGN KEY (produkt_id) REFERENCES produkt(id),
    FOREIGN KEY (lieferant_id) REFERENCES lieferant(id)
);

-- Beziehung „bestellt“ zwischen Kunde und Produkt.
-- Die Kombination aus kunde_id und produkt_id kann mehrfach vorkommen,
-- damit ein Kunde dasselbe Produkt zu verschiedenen Zeitpunkten bestellen kann.
CREATE TABLE bestellt (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    kunde_id   INTEGER NOT NULL,
    produkt_id INTEGER NOT NULL,
    datum      TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    menge      INTEGER NOT NULL DEFAULT 1 CHECK (menge > 0),
    FOREIGN KEY (kunde_id) REFERENCES kunde(id),
    FOREIGN KEY (produkt_id) REFERENCES produkt(id)
);

-- Ein Warenkorb gehört genau einem Kunden.
-- UNIQUE stellt sicher, dass jeder Kunde höchstens einen Warenkorb hat.
CREATE TABLE warenkorb (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    kunde_id INTEGER NOT NULL UNIQUE,
    datum    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (kunde_id) REFERENCES kunde(id)
);

-- Ein Warenkorb kann mehrere Produkte enthalten;
-- ein Produkt kann in mehreren Warenkörben liegen.
CREATE TABLE warenkorb_produkt (
    warenkorb_id INTEGER NOT NULL,
    produkt_id   INTEGER NOT NULL,
    menge        INTEGER NOT NULL DEFAULT 1 CHECK (menge > 0),
    PRIMARY KEY (warenkorb_id, produkt_id),
    FOREIGN KEY (warenkorb_id) REFERENCES warenkorb(id),
    FOREIGN KEY (produkt_id) REFERENCES produkt(id)
);

-- Angestellte eines Produzenten
CREATE TABLE arbeiter (
    id             INTEGER PRIMARY KEY AUTOINCREMENT,
    alter_jahre    INTEGER CHECK (alter_jahre >= 0),
    arbeitsort     VARCHAR(100),
    produzenten_id INTEGER NOT NULL,
    FOREIGN KEY (produzenten_id) REFERENCES produzent(id)
);

-- Beispielbenutzer
INSERT INTO users (username, password) VALUES
('demo', 'demo');

-- Beispieldaten: Kunden
INSERT INTO kunde (name, adresse, bankdaten) VALUES
('Mia Muster', 'Musterstrasse 1, 8000 Zürich', 'CH00 0000 0000 0000 0000 0'),
('Noah Beispiel', 'Beispielweg 2, 8400 Winterthur', 'CH00 0000 0000 0000 0000 1');

-- Produzenten
INSERT INTO produzent (name, ort) VALUES
('Holzwerk Nord', 'Hamburg'),
('Metallbau Mitte', 'Zürich');

-- Produkte: produzent_id verweist auf die oben eingefügten Produzenten
INSERT INTO produkt (produzent_id, material, lieferzeit, stueck, preis) VALUES
(1, 'Holz', '3-5 Tage', 12, 19.99),
(1, 'Eiche', '5-7 Tage', 8, 29.50),
(2, 'Metall', '2-4 Tage', 20, 14.90);

-- Lieferanten
INSERT INTO lieferant (name) VALUES
('Schnelllieferung GmbH'),
('Materialhandel AG');

-- Lieferbeziehungen zwischen Lieferanten und Produkten
INSERT INTO produkt_lieferant (produkt_id, lieferant_id) VALUES
(1, 1),
(1, 2),
(2, 2),
(3, 1);

-- Bestellung: Kunde 1 bestellt zwei Stück von Produkt 1
INSERT INTO bestellt (kunde_id, produkt_id, menge) VALUES
(1, 1, 2),
(2, 3, 1);

-- Je ein Warenkorb pro Kunde
INSERT INTO warenkorb (kunde_id) VALUES
(1),
(2);

-- Produkte in Warenkörben
INSERT INTO warenkorb_produkt (warenkorb_id, produkt_id, menge) VALUES
(1, 2, 1),
(1, 3, 2),
(2, 1, 1);

-- Arbeiter bei Produzenten
INSERT INTO arbeiter (alter_jahre, arbeitsort, produzenten_id) VALUES
(28, 'Hamburg', 1),
(35, 'Hamburg', 1),
(42, 'Zürich', 2);
