DROP TABLE IF EXISTS AKTIVNOST_GRUPA CASCADE;
DROP TABLE IF EXISTS DIJETE CASCADE;
DROP TABLE IF EXISTS VRTIC CASCADE;
DROP TABLE IF EXISTS AKTIVNOST CASCADE;
DROP TABLE IF EXISTS RADNIK CASCADE;
DROP TABLE IF EXISTS GRUPA CASCADE;

CREATE TABLE Vrtic (
    vrtic_id SERIAL PRIMARY KEY,
    naziv VARCHAR(100) NOT NULL,
    adresa VARCHAR(255) NOT NULL,
    kapacitet INT NOT NULL,
    ravnatelj VARCHAR(100) NOT NULL,
    broj_telefona VARCHAR(20) NOT NULL
);

CREATE TABLE Grupa (
    grupa_id SERIAL PRIMARY KEY,
    kapacitet INT NOT NULL,
    naziv VARCHAR(50) NOT NULL,
    vrtic_id INT NOT NULL,
	CONSTRAINT fk_vrtic
		FOREIGN KEY(vrtic_id)
		REFERENCES VRTIC(vrtic_id)
);

CREATE TABLE Dijete (
    oib VARCHAR(11) PRIMARY KEY,
    ime VARCHAR(50) NOT NULL,
    prezime VARCHAR(50) NOT NULL,
    otac VARCHAR(100),
    majka VARCHAR(100),
    telefon VARCHAR(20) NOT NULL,
    datum_rodenja DATE NOT NULL,
    grupa_id INT,
	CONSTRAINT fk_grupa
		FOREIGN KEY(grupa_id)
		REFERENCES GRUPA(grupa_id)
);

CREATE TABLE Radnik (
    oib VARCHAR(11) PRIMARY KEY,
    ime VARCHAR(50) NOT NULL,
    prezime VARCHAR(50) NOT NULL,
    adresa VARCHAR(255) NOT NULL,
    broj_telefona VARCHAR(20) NOT NULL,
    radno_mjesto VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    grupa_id INT,
	CONSTRAINT fk_grupa
		FOREIGN KEY(grupa_id)
		REFERENCES GRUPA(grupa_id),
    vrtic_id INT NOT NULL,
	CONSTRAINT fk_vrtic
		FOREIGN KEY(vrtic_id)
		REFERENCES VRTIC(vrtic_id)
);

CREATE TABLE Aktivnost (
    aktivnost_id SERIAL PRIMARY KEY,
    naziv VARCHAR(100) NOT NULL,
    opis VARCHAR(255) NOT NULL,
    datum DATE NOT NULL
);

CREATE TABLE Aktivnost_Grupa (
    aktivnost_id INT NOT NULL,
    grupa_id INT NOT NULL,
    PRIMARY KEY (aktivnost_id, grupa_id),
	CONSTRAINT fk_aktivnost
        FOREIGN KEY(aktivnost_id) 
        REFERENCES AKTIVNOST(aktivnost_id),
    CONSTRAINT fk_grupa
        FOREIGN KEY(grupa_id) 
        REFERENCES GRUPA(grupa_id)
);

-- VRTIC
INSERT INTO Vrtic (naziv, adresa, kapacitet, ravnatelj, broj_telefona) VALUES
('DV Sreća', 'Srećkova 1, Zagreb', 100, 'Ana Anić', '012345678'),
('DV Cvrčak', 'Cvjetna 15, Osijek', 80, 'Ivan Ivić', '031123456');

-- GRUPA
INSERT INTO Grupa (kapacitet, naziv, vrtic_id) VALUES
(20, 'Pčelice', 5),
(18, 'Leptirići', 5),
(15, 'Ribice', 6);

-- DIJETE
INSERT INTO Dijete (oib, ime, prezime, otac, majka, telefon, datum_rodenja, grupa_id) VALUES
('11122233344', 'Marko', 'Marić', 'Josip Marić', 'Iva Marić', '091111111', '2020-04-15', 10),
('22233344455', 'Ana', 'Anić', 'Ivan Anić', 'Marija Anić', '092222222', '2019-11-25', 10),
('33344455566', 'Luka', 'Lukić', 'Stjepan Lukić', 'Petra Lukić', '093333333', '2021-02-10', 11),
('44455566677', 'Mia', 'Mišić', 'Ante Mišić', 'Sanja Mišić', '094444444', '2020-07-05', 12);

-- RADNIK
INSERT INTO Radnik (oib, ime, prezime, adresa, broj_telefona, radno_mjesto, email, grupa_id, vrtic_id) VALUES
('55566677788', 'Ivana', 'Ivić', 'Ulica 1, Zagreb', '095555555', 'Odgojitelj', 'ivana.ivic@email.com', 10, 5),
('66677788899', 'Tomislav', 'Tomić', 'Ulica 2, Osijek', '096666666', 'Kuhar', 'tomislav.tomic@email.com', NULL, 5);

-- AKTIVNOST
INSERT INTO Aktivnost (naziv, opis, datum) VALUES
('Engleski jezik', 'Radionica engleskog jezika', '2025-03-15'),
('Glazbena radionica', 'Učenje pjesmica i sviranje instrumenata', '2025-04-10'),
('Sportske igre', 'Tjelesne aktivnosti i igre na otvorenom', '2025-05-05');

-- AKTIVNOST_GRUPA
INSERT INTO Aktivnost_Grupa (aktivnost_id, grupa_id) VALUES
(1, 10),
(2, 10),
(2, 11),
(3, 11);

SELECT * FROM Vrtic;

SELECT ime, prezime FROM Dijete WHERE grupa_id = 10;

SELECT ime, prezime FROM Radnik WHERE radno_mjesto = 'Kuhar';

SELECT naziv, datum FROM Aktivnost WHERE datum > '2025-04-01';

SELECT naziv FROM Grupa WHERE kapacitet > 15;


--------------
--------------

SELECT d.ime, d.prezime, g.naziv AS grupa FROM Dijete d 
JOIN Grupa g ON d.grupa_id = g.grupa_id;

SELECT d.ime, d.prezime, v.naziv AS vrtic
FROM Dijete d
JOIN Grupa g ON d.grupa_id = g.grupa_id
JOIN Vrtic v ON g.vrtic_id = v.vrtic_id;

SELECT g.naziv AS grupa, a.naziv AS aktivnost
FROM Grupa g
JOIN Aktivnost_Grupa ag ON g.grupa_id = ag.grupa_id
JOIN Aktivnost a ON ag.aktivnost_id = a.aktivnost_id;

SELECT d.ime, d.prezime, a.naziv AS aktivnost
FROM Dijete d
JOIN Grupa g ON d.grupa_id = g.grupa_id
JOIN Aktivnost_Grupa ag ON g.grupa_id = ag.grupa_id
JOIN Aktivnost a ON ag.aktivnost_id = a.aktivnost_id;

SELECT r.ime, r.prezime, v.naziv AS vrtic
FROM Radnik r
JOIN Vrtic v ON r.vrtic_id = v.vrtic_id;

-----------------------------------------------
-----------------------------------------------
-------------------------
----------------------
SELECT g.naziv, COUNT(d.oib) AS broj_djece
FROM Grupa g
LEFT JOIN Dijete d ON g.grupa_id = d.grupa_id
GROUP BY g.naziv;

SELECT v.naziv, AVG(g.kapacitet) AS prosjecan_kapacitet
FROM Vrtic v
JOIN Grupa g ON v.vrtic_id = g.vrtic_id
GROUP BY v.naziv;

SELECT MIN(datum) AS najranija_aktivnost FROM Aktivnost;

SELECT g.naziv, COUNT(ag.aktivnost_id) AS broj_aktivnosti
FROM Grupa g
LEFT JOIN Aktivnost_Grupa ag ON g.grupa_id = ag.grupa_id
GROUP BY g.naziv;

SELECT radno_mjesto, COUNT(*) AS broj_radnika FROM Radnik GROUP BY radno_mjesto;

-----------------------------------------------------
--------------------------------------------------------
------------------------------------------------------

SELECT ime, prezime FROM Dijete WHERE grupa_id 
IN (SELECT grupa_id FROM Grupa WHERE kapacitet > 15);

SELECT naziv FROM Grupa WHERE grupa_id NOT IN (SELECT grupa_id FROM Aktivnost_Grupa);

SELECT naziv FROM Vrtic WHERE vrtic_id IN (
    SELECT vrtic_id FROM Grupa GROUP BY vrtic_id HAVING COUNT(*) > 1
);

SELECT v.naziv, d.ime, d.prezime, d.datum_rodenja
FROM Vrtic v
JOIN Grupa g ON v.vrtic_id = g.vrtic_id
JOIN Dijete d ON g.grupa_id = d.grupa_id
WHERE (d.datum_rodenja) = (
    SELECT MAX(d2.datum_rodenja)
    FROM Grupa g2
    JOIN Dijete d2 ON g2.grupa_id = d2.grupa_id
    WHERE g2.vrtic_id = v.vrtic_id
);

SELECT DISTINCT a.naziv
FROM Aktivnost a
JOIN Aktivnost_Grupa ag ON a.aktivnost_id = ag.aktivnost_id
JOIN Grupa g ON ag.grupa_id = g.grupa_id
JOIN Dijete d ON g.grupa_id = d.grupa_id
WHERE d.prezime = 'Marić';

-------------------------------------------
-------------------------------------------
-------------------------------------------
ALTER TABLE Dijete ALTER COLUMN otac SET DEFAULT '-';
ALTER TABLE Dijete ALTER COLUMN majka SET DEFAULT '-';
ALTER TABLE Grupa ALTER COLUMN kapacitet SET DEFAULT 15;
ALTER TABLE Vrtic ALTER COLUMN kapacitet SET DEFAULT 50;
---------------------------------------------------------
---------------------------------------------------------
-----------------------------------------------------------

ALTER TABLE Dijete ADD CONSTRAINT check_oib CHECK (LENGTH(oib) = 11);
ALTER TABLE Grupa ADD CONSTRAINT check_kapacitet CHECK (kapacitet > 0);
ALTER TABLE Aktivnost ADD CONSTRAINT check_datum CHECK (datum >= '2024-01-01');
ALTER TABLE Radnik ADD CONSTRAINT check_email CHECK (email LIKE '%@%');

---------------------------------------------------------
---------------------------------------------------------
-----------------------------------------------------------

COMMENT ON TABLE Vrtic IS 'Tablica svih vrtića u sustavu';
COMMENT ON COLUMN Vrtic.kapacitet IS 'Maksimalni broj djece u vrtiću';
COMMENT ON TABLE Dijete IS 'Podaci o djeci upisanoj u vrtić';
COMMENT ON COLUMN Dijete.oib IS 'Jedinstveni identifikator djeteta';
COMMENT ON TABLE Radnik IS 'Zaposlenici vrtića';
COMMENT ON COLUMN Radnik.radno_mjesto IS 'Pozicija radnika u vrtiću';
COMMENT ON TABLE Aktivnost IS 'Dodatne aktivnosti za grupe';
COMMENT ON TABLE Grupa IS 'Grupe unutar vrtića';

---------------------------------------------------------
---------------------------------------------------------
-----------------------------------------------------------

CREATE INDEX idx_dijete_prezime ON Dijete(prezime);
CREATE INDEX idx_grupa_vrtic_id ON Grupa(vrtic_id);
CREATE INDEX idx_radnik_radno_mjesto ON Radnik(radno_mjesto);

SELECT *
FROM Dijete
WHERE prezime = 'Marić';

Select *
FROM Grupa
WHERE vrtic_id = 5;

---------------------------------------------------------
---------------------------------------------------------
-----------------------------------------------------------

CREATE OR REPLACE FUNCTION broj_djece_u_grupi(p_grupa_id INT)
RETURNS INT AS $$
DECLARE
    broj INT;
BEGIN
    SELECT COUNT(*) INTO broj
    FROM Dijete
    WHERE grupa_id = p_grupa_id;
    RETURN broj;
END;
$$ LANGUAGE plpgsql;

SELECT broj_djece_u_grupi(10);

CREATE OR REPLACE FUNCTION aktivnosti_za_dijete(p_oib VARCHAR)
RETURNS TABLE(naziv_aktivnosti VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT a.naziv
    FROM Dijete d
    JOIN Aktivnost_Grupa ag ON d.grupa_id = ag.grupa_id
    JOIN Aktivnost a ON ag.aktivnost_id = a.aktivnost_id
    WHERE d.oib = p_oib;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM aktivnosti_za_dijete('11122233344');

---------------------------------------------------------
---------------------------------------------------------
-----------------------------------------------------------
CREATE OR REPLACE PROCEDURE upisi_dijete(
    p_oib VARCHAR(11),
    p_ime VARCHAR(50),
    p_prezime VARCHAR(50),
	p_telefon VARCHAR(20),
    p_datum_rodenja DATE,
    p_grupa_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Dijete(oib, ime, prezime, telefon, datum_rodenja,  grupa_id)
    VALUES(p_oib, p_ime, p_prezime, p_telefon, p_datum_rodenja,  p_grupa_id);
END;
$$;


CALL upisi_dijete('31896406056', 'Tony', 'Vargek', '0951110000' , '2024-10-21', 10)

Select *
From Dijete
Where Ime = 'Tony'

CREATE OR REPLACE PROCEDURE promijeni_grupu(
    p_oib VARCHAR(11),
    p_nova_grupa_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Dijete SET grupa_id = p_nova_grupa_id WHERE oib = p_oib;
END;
$$;

CALL promijeni_grupu('31896406056', 11);

Select *
From dijete
Where Ime = 'Tony'


CREATE OR REPLACE FUNCTION brisi_stare_aktivnosti()
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM Aktivnost WHERE datum < CURRENT_DATE;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER brisi_stare_aktivnosti
AFTER INSERT OR UPDATE ON Aktivnost
FOR EACH STATEMENT
EXECUTE FUNCTION brisi_stare_aktivnosti();






















