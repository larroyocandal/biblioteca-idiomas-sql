-- Biblioteca de idiomas - diseno e implementacion de una base de datos
-- Lucas Arroyo Candal, 2026
-- Bases de Datos Aplicadas a la Linguistica
--
-- Requiere PostgreSQL (probado en la version 16).
-- Los identificadores van sin tildes por portabilidad; los datos conservan
-- la ortografia correcta del espanol.

SET client_encoding = 'UTF8';

CREATE TABLE idiomas (
  codigo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  codigo_padre VARCHAR(10),
  FOREIGN KEY (codigo_padre) REFERENCES idiomas(codigo)
);

CREATE TABLE autores (
  dni VARCHAR(15) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  nacionalidad VARCHAR(30) NOT NULL
);

CREATE TABLE libros (
  isbn VARCHAR(20) PRIMARY KEY,
  titulo VARCHAR(100) NOT NULL,
  anio INTEGER NOT NULL,
  codigo_idioma VARCHAR(10) NOT NULL,
  FOREIGN KEY (codigo_idioma) REFERENCES idiomas(codigo)
);

CREATE TABLE escribe (
  dni_autor VARCHAR(15),
  isbn_libro VARCHAR(20),
  PRIMARY KEY (dni_autor, isbn_libro),
  FOREIGN KEY (dni_autor) REFERENCES autores(dni),
  FOREIGN KEY (isbn_libro) REFERENCES libros(isbn)
);

CREATE TABLE socios (
  codigo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  email VARCHAR(60) NOT NULL,
  fecha_nac DATE
);

CREATE TABLE prestamos (
  codigo_socio VARCHAR(10),
  isbn_libro VARCHAR(20),
  fecha_prestamo DATE,
  fecha_devolucion DATE,
  estado VARCHAR(20) NOT NULL,
  PRIMARY KEY (codigo_socio, isbn_libro, fecha_prestamo),
  FOREIGN KEY (codigo_socio) REFERENCES socios(codigo),
  FOREIGN KEY (isbn_libro) REFERENCES libros(isbn)
);

CREATE TABLE profesores (
  dni VARCHAR(15) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  especialidad VARCHAR(40) NOT NULL,
  dni_mentor VARCHAR(15),
  FOREIGN KEY (dni_mentor) REFERENCES profesores(dni)
);

CREATE TABLE cursos (
  codigo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  nivel VARCHAR(10) NOT NULL,
  max_plazas INTEGER,
  codigo_idioma VARCHAR(10) NOT NULL,
  dni_profesor VARCHAR(15) NOT NULL,
  FOREIGN KEY (codigo_idioma) REFERENCES idiomas(codigo),
  FOREIGN KEY (dni_profesor) REFERENCES profesores(dni)
);

CREATE TABLE inscripciones (
  codigo_socio VARCHAR(10),
  codigo_curso VARCHAR(10),
  fecha_inscripcion DATE NOT NULL,
  calificacion DECIMAL(4,2),
  PRIMARY KEY (codigo_socio, codigo_curso),
  FOREIGN KEY (codigo_socio) REFERENCES socios(codigo),
  FOREIGN KEY (codigo_curso) REFERENCES cursos(codigo)
);

-- DATOS
INSERT INTO idiomas VALUES ('PIE', 'Protoindoeuropeo' ,NULL);
INSERT INTO idiomas VALUES ('LAT', 'Latín', 'PIE');
INSERT INTO idiomas VALUES ('ESP', 'Español', 'LAT');
INSERT INTO idiomas VALUES ('POR', 'Portugués', 'LAT');
INSERT INTO idiomas VALUES ('FRA', 'Francés', 'LAT');
INSERT INTO idiomas VALUES ('ING', 'Inglés', 'PIE');
INSERT INTO idiomas VALUES ('ALE', 'Alemán', 'PIE');

INSERT INTO autores VALUES ('A1','Arroyo','Española');
INSERT INTO autores VALUES ('A2','Dupont','Francesa');
INSERT INTO autores VALUES ('A3','Smith','Británica');
INSERT INTO autores VALUES ('A4','Müller','Alemana');

INSERT INTO libros VALUES ('L1','Gramática Española',2020,'ESP');
INSERT INTO libros VALUES ('L2','French for Beginners',2019,'FRA');
INSERT INTO libros VALUES ('L3','English Grammar',2021,'ING');
INSERT INTO libros VALUES ('L4','Portugués Básico',2018,'POR');
INSERT INTO libros VALUES ('L5','Deutsch Lernen',2022,'ALE');
INSERT INTO libros VALUES ('L6','Latín Clásico',2015,'LAT');

INSERT INTO escribe VALUES ('A1','L1');
INSERT INTO escribe VALUES ('A2','L2');
INSERT INTO escribe VALUES ('A3','L3');
INSERT INTO escribe VALUES ('A1','L4');
INSERT INTO escribe VALUES ('A4','L5');
INSERT INTO escribe VALUES ('A3','L6');
INSERT INTO escribe VALUES ('A2','L6');

INSERT INTO socios VALUES ('S1','Ana','ana@mail.com','1995-03-15');
INSERT INTO socios VALUES ('S2','Bruno','bruno@mail.com','1990-07-22');
INSERT INTO socios VALUES ('S3','Clara','clara@mail.com',NULL);
INSERT INTO socios VALUES ('S4','Diego','diego@mail.com','2000-01-10');
INSERT INTO socios VALUES ('S5','Elena','elena@mail.com','1988-11-30');

INSERT INTO prestamos VALUES ('S1','L1','2024-01-10',NULL,'activo');
INSERT INTO prestamos VALUES ('S1','L3','2024-02-15','2024-03-01','devuelto');
INSERT INTO prestamos VALUES ('S2','L2','2024-01-20','2024-02-20','devuelto');
INSERT INTO prestamos VALUES ('S2','L5','2024-03-01',NULL,'activo');
INSERT INTO prestamos VALUES ('S3','L1','2024-02-01','2024-02-28','devuelto');
INSERT INTO prestamos VALUES ('S4','L4','2024-03-10',NULL,'activo');
INSERT INTO prestamos VALUES ('S5','L3','2024-01-05','2024-01-20','devuelto');

INSERT INTO profesores VALUES ('P1','Martínez','Románicas',NULL);
INSERT INTO profesores VALUES ('P2','Johnson','Germánicas','P1');
INSERT INTO profesores VALUES ('P3','Fernández','Románicas','P1');
INSERT INTO profesores VALUES ('P4','Weber','Germánicas','P2');

INSERT INTO cursos VALUES ('C1','Español A1','A1',30,'ESP','P3');
INSERT INTO cursos VALUES ('C2','Francés B1','B1',25,'FRA','P3');
INSERT INTO cursos VALUES ('C3','Inglés A2','A2',35,'ING','P2');
INSERT INTO cursos VALUES ('C4','Alemán A1','A1',20,'ALE','P4');
INSERT INTO cursos VALUES ('C5','Portugués B2','B2',NULL,'POR','P1');

INSERT INTO inscripciones VALUES ('S1','C1','2024-01-15',8.5);
INSERT INTO inscripciones VALUES ('S1','C3','2024-01-15',NULL);
INSERT INTO inscripciones VALUES ('S2','C2','2024-02-01',7.0);
INSERT INTO inscripciones VALUES ('S2','C3','2024-02-01',6.5);
INSERT INTO inscripciones VALUES ('S3','C1','2024-01-20',9.0);
INSERT INTO inscripciones VALUES ('S4','C4','2024-03-01',NULL);
INSERT INTO inscripciones VALUES ('S5','C5','2024-02-15',8.0);

--CONSULTAS

--a)	Nombre y año de los libros escritos en idiomas derivados del Latín.

SELECT l.titulo, l.anio
FROM libros l
JOIN idiomas i ON l.codigo_idioma = i.codigo
WHERE i.codigo_padre = 'LAT';

--b)	Nombre de los socios que no tienen ningún préstamo activo.

SELECT s.nombre
FROM socios s
WHERE NOT EXISTS (
  SELECT 1 FROM prestamos p
  WHERE p.codigo_socio = s.codigo
  AND p.estado = 'activo'
);

--c)	Nombre de los socios inscritos en algún curso de un idioma del que también tengan un libro en préstamo.

SELECT DISTINCT s.nombre
FROM socios s
JOIN inscripciones i ON s.codigo = i.codigo_socio
JOIN cursos c ON i.codigo_curso = c.codigo
WHERE EXISTS (
  SELECT 1 FROM prestamos p
  JOIN libros l ON p.isbn_libro = l.isbn
  WHERE p.codigo_socio = s.codigo
  AND l.codigo_idioma = c.codigo_idioma
);

--d)	Todos los socios con el número de préstamos que han realizado (0 si no tienen).

SELECT s.codigo, s.nombre, COUNT(p.isbn_libro) AS num_prestamos
FROM socios s
LEFT JOIN prestamos p ON s.codigo = p.codigo_socio
GROUP BY s.codigo, s.nombre
ORDER BY num_prestamos DESC;

--e)	Idiomas que tienen más libros que cualquier idioma germánico.

SELECT i.nombre, COUNT(*) AS num_libros
FROM libros l
JOIN idiomas i ON l.codigo_idioma = i.codigo
GROUP BY i.nombre
HAVING COUNT(*) > ANY (
  SELECT COUNT(*)
  FROM libros l2
  JOIN idiomas i2 ON l2.codigo_idioma = i2.codigo
  WHERE i2.codigo_padre = 'PIE'
  GROUP BY i2.codigo
);

--f)	Socios cuya calificación media sea mayor que la de todos los socios nacidos antes de 1995.

SELECT s.codigo, s.nombre, AVG(i.calificacion) AS media
FROM socios s
JOIN inscripciones i ON s.codigo = i.codigo_socio
WHERE i.calificacion IS NOT NULL
GROUP BY s.codigo, s.nombre
HAVING AVG(i.calificacion) > ALL (
  SELECT AVG(i2.calificacion)
  FROM socios s2
  JOIN inscripciones i2 ON s2.codigo = i2.codigo_socio
  WHERE s2.fecha_nac < '1995-01-01'
  AND i2.calificacion IS NOT NULL
  GROUP BY s2.codigo
);

--g)	Nombre de los profesores que no imparten ningún curso de idiomas románicos.

SELECT p.nombre
FROM profesores p
WHERE p.dni NOT IN (
  SELECT c.dni_profesor
  FROM cursos c
  JOIN idiomas i ON c.codigo_idioma = i.codigo
  WHERE i.codigo_padre = 'LAT'
);

--h)	Nombre de los socios sin fecha de nacimiento registrada, junto con los cursos en los que están inscritos.

SELECT s.nombre, c.nombre AS curso
FROM socios s
JOIN inscripciones i ON s.codigo = i.codigo_socio
JOIN cursos c ON i.codigo_curso = c.codigo
WHERE s.fecha_nac IS NULL;

--i)	Total de préstamos por idioma del libro, ordenado descendentemente.

SELECT i.nombre AS idioma, COUNT(*) AS total_prestamos
FROM prestamos p
JOIN libros l ON p.isbn_libro = l.isbn
JOIN idiomas i ON l.codigo_idioma = i.codigo
GROUP BY i.nombre
ORDER BY total_prestamos DESC;

--j)	Obtener todos los idiomas descendientes del Protoindoeuropeo.

WITH RECURSIVE descendientes (codigo, nombre, codigo_padre) AS (
  SELECT codigo, nombre, codigo_padre
  FROM idiomas
  WHERE codigo_padre = 'PIE'

  UNION ALL

  SELECT i.codigo, i.nombre, i.codigo_padre
  FROM idiomas i
  JOIN descendientes d ON i.codigo_padre = d.codigo
)
SELECT nombre FROM descendientes;