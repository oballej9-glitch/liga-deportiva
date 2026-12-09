DROP TABLE IF EXISTS goles, partidos, jugadores, equipos CASCADE;

-- ===== TABLAS =====
CREATE TABLE equipos (
    num            SERIAL PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    salario        NUMERIC(10,2) CHECK (salario > 0),
    num_jugadores  INT CHECK (num_jugadores > 0)
);

CREATE TABLE jugadores (
    num        SERIAL PRIMARY KEY,
    equipo     INT REFERENCES equipos(num),
    nombre     VARCHAR(50) NOT NULL,
    apellido   VARCHAR(50) NOT NULL,
    fecha_nac  DATE,
    pais       VARCHAR(50)
);

CREATE TABLE partidos (
    id          SERIAL PRIMARY KEY,
    estadio     VARCHAR(100) NOT NULL,
    equipo1     INT REFERENCES equipos(num),
    equipo2     INT REFERENCES equipos(num),
    ciudad      VARCHAR(50),
    fecha_part  DATE,
    CHECK (equipo1 <> equipo2)
);

-- Registro de goles: quién (jugador y equipo), cuántos, cuándo y dónde
CREATE TABLE goles (
    id           SERIAL PRIMARY KEY,
    jugador_num  INT NOT NULL REFERENCES jugadores(num) ON DELETE CASCADE,
    equipo_num   INT NOT NULL REFERENCES equipos(num) ON DELETE CASCADE,
    goles        INT CHECK (goles BETWEEN 0 AND 20),
    fecha        DATE DEFAULT CURRENT_DATE,
    lugar        VARCHAR(100) NOT NULL
);

-- ===== DATOS (equipos primero, porque los demás dependen de ellos) =====
INSERT INTO equipos (num, nombre, salario, num_jugadores) VALUES
(2200, 'Las Estrellas', 6600500, 15),
(3536, 'Los Gigantes',  7200600, 22),
(2308, 'Las Aguilas',   6700800, 33);

INSERT INTO jugadores (num, equipo, nombre, apellido, fecha_nac, pais) VALUES
(69,  2200, 'Juan',      'Granos de Oro', '2005-05-12', 'Republica Dominicana'),
(134, 2308, 'Michael',   'Kaiser',        '2003-04-22', 'Alemania'),
(12,  3536, 'Mertinez',  'Perez',         '2006-07-30', 'Grecia'),
(18,  2200, 'Jensen',    'Huang',         '2003-11-21', 'Japon'),
(22,  2308, 'Francisco', 'Surarez',       '2002-12-20', 'Republica Dominicana'),
(67,  3536, 'Tamara',    'Estila',        '2002-03-09', 'Republica Dominicana');

INSERT INTO partidos (estadio, equipo1, equipo2, ciudad, fecha_part) VALUES
('Olimpico',          2200, 2308, 'Santo Domingo',            '2009-10-22'),
('Cibao',             3536, 2308, 'Santiago',                 '2014-09-20'),
('Quisqueya',         2200, 3536, 'Santo Domingo',            '2022-10-11'),
('Julian Javier',     2308, 3536, 'San Francisco de Macoris', '2026-07-14'),
('Francisco Micheli', 2200, 2308, 'La Romana',                '2024-02-24');

INSERT INTO goles (jugador_num, equipo_num, goles, fecha, lugar) VALUES
(69,  2200, 2, '2026-05-23', 'Olimpico'),
(134, 2308, 3, '2026-01-16', 'Quisqueya'),
(67,  3536, 1, '2026-02-23', 'Julian Javier'),
(12,  3536, 5, '2026-03-22', 'Cibao'),
(18,  2200, 4, '2026-12-25', 'Julian Javier'),
(22,  2308, 3, '2026-12-18', 'Francisco Micheli');

-- Como se insertaron números manualmente en columnas SERIAL, se ajustan las secuencias
SELECT setval(pg_get_serial_sequence('equipos', 'num'),    (SELECT MAX(num) FROM equipos));
SELECT setval(pg_get_serial_sequence('jugadores', 'num'),  (SELECT MAX(num) FROM jugadores));

-- ===== CONOCIENDO LOS DATOS =====

-- 1. Todo
SELECT * FROM jugadores;

-- 2. Columnas específicas + alias
SELECT nombre || ' ' || apellido AS nombre_completo, equipo FROM jugadores;

-- 3. WHERE
SELECT * FROM jugadores WHERE pais = 'Republica Dominicana';

-- 4. IN
SELECT * FROM partidos WHERE ciudad IN ('Santiago', 'La Romana');

-- 5. LIKE (empieza con)
SELECT * FROM jugadores WHERE nombre LIKE 'J%';

-- 6. BETWEEN
SELECT * FROM jugadores WHERE fecha_nac BETWEEN '2003-01-01' AND '2005-12-31';

-- 7. ORDER BY + LIMIT
SELECT nombre, salario FROM equipos ORDER BY salario DESC LIMIT 5;

-- 8. DISTINCT
SELECT DISTINCT ciudad FROM partidos;

-- 9. GROUP BY
SELECT pais, COUNT(*) AS cantidad FROM jugadores GROUP BY pais;

-- 10. HAVING (filtrar grupos)
SELECT equipo_num, AVG(goles) AS promedio
FROM goles
GROUP BY equipo_num
HAVING AVG(goles) > 2;

-- 11. INNER JOIN (partidos con el nombre de ambos equipos)
SELECT p.estadio, p.fecha_part,
       e1.nombre AS equipo_local,
       e2.nombre AS equipo_visitante
FROM partidos p
INNER JOIN equipos e1 ON e1.num = p.equipo1
INNER JOIN equipos e2 ON e2.num = p.equipo2;

-- 12. LEFT JOIN (jugadores por equipo, con su fecha de nacimiento)
SELECT e.nombre AS equipo,
       j.nombre || ' ' || j.apellido AS jugador,
       j.fecha_nac
FROM equipos e
LEFT JOIN jugadores j ON j.equipo = e.num
ORDER BY e.nombre, j.fecha_nac;

-- 13. Subconsulta: registros con más goles que el promedio general
SELECT * FROM goles WHERE goles > (SELECT AVG(goles) FROM goles);
