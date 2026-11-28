CREATE TABLE idiomas (
  c�digo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  c�digo_padre VARCHAR(10),
  FOREIGN KEY (c�digo_padre) REFERENCES idiomas(c�digo)
);

CREATE TABLE autores (
  dni VARCHAR(15) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  nacionalidad VARCHAR(30) NOT NULL
);

CREATE TABLE libros (
  isbn VARCHAR(20) PRIMARY KEY,
  t�tulo VARCHAR(100) NOT NULL,
  a�o INTEGER NOT NULL,
  c�digo_idioma VARCHAR(10) NOT NULL,
  FOREIGN KEY (c�digo_idioma) REFERENCES idiomas(c�digo)
);

CREATE TABLE escribe (
  dni_autor VARCHAR(15),
  isbn_libro VARCHAR(20),
  PRIMARY KEY (dni_autor, isbn_libro),
  FOREIGN KEY (dni_autor) REFERENCES autores(dni),
  FOREIGN KEY (isbn_libro) REFERENCES libros(isbn)
);

CREATE TABLE socios (
  c�digo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  email VARCHAR(60) NOT NULL,
  fecha_nac DATE
);

CREATE TABLE pr�stamos (
  c�digo_socio VARCHAR(10),
  isbn_libro VARCHAR(20),
  fecha_pr�stamo DATE,
  fecha_devoluci�n DATE,
  estado VARCHAR(20) NOT NULL,
  PRIMARY KEY (c�digo_socio, isbn_libro, fecha_pr�stamo),
  FOREIGN KEY (c�digo_socio) REFERENCES socios(c�digo),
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
  c�digo VARCHAR(10) PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  nivel VARCHAR(10) NOT NULL,
  max_plazas INTEGER,
  c�digo_idioma VARCHAR(10) NOT NULL,
  dni_profesor VARCHAR(15) NOT NULL,
  FOREIGN KEY (c�digo_idioma) REFERENCES idiomas(c�digo),
  FOREIGN KEY (dni_profesor) REFERENCES profesores(dni)
);

CREATE TABLE inscripciones (
  c�digo_socio VARCHAR(10),
  c�digo_curso VARCHAR(10),
  fecha_inscripci�n DATE NOT NULL,
  calificaci�n DECIMAL(4,2),
  PRIMARY KEY (c�digo_socio, c�digo_curso),
  FOREIGN KEY (c�digo_socio) REFERENCES socios(c�digo),
  FOREIGN KEY (c�digo_curso) REFERENCES cursos(c�digo)
);

-- DATOS
INSERT INTO idiomas VALUES ('PIE', 'Protoindoeuropeo' ,NULL);
INSERT INTO idiomas VALUES ('LAT', 'Lat�n', 'PIE');
INSERT INTO idiomas VALUES ('ESP', 'Espa�ol', 'LAT');
INSERT INTO idiomas VALUES ('POR', 'Portugu�s', 'LAT');
INSERT INTO idiomas VALUES ('FRA', 'Franc�s', 'LAT');
INSERT INTO idiomas VALUES ('ING', 'Ingl�s', 'PIE');
INSERT INTO idiomas VALUES ('ALE', 'Alem�n', 'PIE');

INSERT INTO autores VALUES ('A1','Arroyo','Espa�ola');
INSERT INTO autores VALUES ('A2','Dupont','Francesa');
INSERT INTO autores VALUES ('A3','Smith','Brit�nica');
INSERT INTO autores VALUES ('A4','M�ller','Alemana');

INSERT INTO libros VALUES ('L1','Gram�tica Espa�ola',2020,'ESP');
INSERT INTO libros VALUES ('L2','French for Beginners',2019,'FRA');
INSERT INTO libros VALUES ('L3','English Grammar',2021,'ING');
INSERT INTO libros VALUES ('L4','Portugu�s B�sico',2018,'POR');
INSERT INTO libros VALUES ('L5','Deutsch Lernen',2022,'ALE');
INSERT INTO libros VALUES ('L6','Lat�n Cl�sico',2015,'LAT');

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

INSERT INTO pr�stamos VALUES ('S1','L1','2024-01-10',NULL,'activo');
INSERT INTO pr�stamos VALUES ('S1','L3','2024-02-15','2024-03-01','devuelto');
INSERT INTO pr�stamos VALUES ('S2','L2','2024-01-20','2024-02-20','devuelto');
INSERT INTO pr�stamos VALUES ('S2','L5','2024-03-01',NULL,'activo');
INSERT INTO pr�stamos VALUES ('S3','L1','2024-02-01','2024-02-28','devuelto');
INSERT INTO pr�stamos VALUES ('S4','L4','2024-03-10',NULL,'activo');
INSERT INTO pr�stamos VALUES ('S5','L3','2024-01-05','2024-01-20','devuelto');

INSERT INTO profesores VALUES ('P1','Mart�nez','Rom�nicas',NULL);
INSERT INTO profesores VALUES ('P2','Johnson','Germ�nicas','P1');
INSERT INTO profesores VALUES ('P3','Fern�ndez','Rom�nicas','P1');
INSERT INTO profesores VALUES ('P4','Weber','Germ�nicas','P2');

INSERT INTO cursos VALUES ('C1','Espa�ol A1','A1',30,'ESP','P3');
INSERT INTO cursos VALUES ('C2','Franc�s B1','B1',25,'FRA','P3');
INSERT INTO cursos VALUES ('C3','Ingl�s A2','A2',35,'ING','P2');
INSERT INTO cursos VALUES ('C4','Alem�n A1','A1',20,'ALE','P4');
INSERT INTO cursos VALUES ('C5','Portugu�s B2','B2',NULL,'POR','P1');

INSERT INTO inscripciones VALUES ('S1','C1','2024-01-15',8.5);
INSERT INTO inscripciones VALUES ('S1','C3','2024-01-15',NULL);
INSERT INTO inscripciones VALUES ('S2','C2','2024-02-01',7.0);
INSERT INTO inscripciones VALUES ('S2','C3','2024-02-01',6.5);
INSERT INTO inscripciones VALUES ('S3','C1','2024-01-20',9.0);
INSERT INTO inscripciones VALUES ('S4','C4','2024-03-01',NULL);
INSERT INTO inscripciones VALUES ('S5','C5','2024-02-15',8.0);

--CONSULTAS

--a)	Nombre y a�o de los libros escritos en idiomas derivados del Lat�n.

SELECT l.t�tulo, l.a�o
FROM libros l
JOIN idiomas i ON l.c�digo_idioma = i.c�digo
WHERE i.c�digo_padre = 'LAT';

--b)	Nombre de los socios que no tienen ning�n pr�stamo activo.

SELECT s.nombre
FROM socios s
WHERE NOT EXISTS (
  SELECT 1 FROM pr�stamos p
  WHERE p.c�digo_socio = s.c�digo
  AND p.estado = 'activo'
);

--c)	Nombre de los socios inscritos en alg�n curso de un idioma del que tambi�n tengan un libro en pr�stamo.

SELECT DISTINCT s.nombre
FROM socios s
JOIN inscripciones i ON s.c�digo = i.c�digo_socio
JOIN cursos c ON i.c�digo_curso = c.c�digo
WHERE EXISTS (
  SELECT 1 FROM pr�stamos p
  JOIN libros l ON p.isbn_libro = l.isbn
  WHERE p.c�digo_socio = s.c�digo
  AND l.c�digo_idioma = c.c�digo_idioma
);

--d)	Todos los socios con el n�mero de pr�stamos que han realizado (0 si no tienen).

SELECT s.c�digo, s.nombre, COUNT(p.isbn_libro) AS num_pr�stamos
FROM socios s
LEFT JOIN pr�stamos p ON s.c�digo = p.c�digo_socio
GROUP BY s.c�digo, s.nombre
ORDER BY num_pr�stamos DESC;

--e)	Idiomas que tienen m�s libros que cualquier idioma germ�nico.

SELECT i.nombre, COUNT(*) AS num_libros
FROM libros l
JOIN idiomas i ON l.c�digo_idioma = i.c�digo
GROUP BY i.nombre
HAVING COUNT(*) > ANY (
  SELECT COUNT(*)
  FROM libros l2
  JOIN idiomas i2 ON l2.c�digo_idioma = i2.c�digo
  WHERE i2.c�digo_padre = 'PIE'
  GROUP BY i2.c�digo
);

--f)	Socios cuya calificaci�n media sea mayor que la de todos los socios nacidos antes de 1995.

SELECT s.c�digo, s.nombre, AVG(i.calificaci�n) AS media
FROM socios s
JOIN inscripciones i ON s.c�digo = i.c�digo_socio
WHERE i.calificaci�n IS NOT NULL
GROUP BY s.c�digo, s.nombre
HAVING AVG(i.calificaci�n) > ALL (
  SELECT AVG(i2.calificaci�n)
  FROM socios s2
  JOIN inscripciones i2 ON s2.c�digo = i2.c�digo_socio
  WHERE s2.fecha_nac < '1995-01-01'
  AND i2.calificaci�n IS NOT NULL
  GROUP BY s2.c�digo
);

--g)	Nombre de los profesores que no imparten ning�n curso de idiomas rom�nicos.

SELECT p.nombre
FROM profesores p
WHERE p.dni NOT IN (
  SELECT c.dni_profesor
  FROM cursos c
  JOIN idiomas i ON c.c�digo_idioma = i.c�digo
  WHERE i.c�digo_padre = 'LAT'
);

--h)	Nombre de los socios sin fecha de nacimiento registrada, junto con los cursos en los que est�n inscritos.

SELECT s.nombre, c.nombre AS curso
FROM socios s
JOIN inscripciones i ON s.c�digo = i.c�digo_socio
JOIN cursos c ON i.c�digo_curso = c.c�digo
WHERE s.fecha_nac IS NULL;

--i)	Total de pr�stamos por idioma del libro, ordenado descendentemente.

SELECT i.nombre AS idioma, COUNT(*) AS total_pr�stamos
FROM pr�stamos p
JOIN libros l ON p.isbn_libro = l.isbn
JOIN idiomas i ON l.c�digo_idioma = i.c�digo
GROUP BY i.nombre
ORDER BY total_pr�stamos DESC;

--j)	Obtener todos los idiomas descendientes del Protoindoeuropeo.

WITH RECURSIVE descendientes (c�digo, nombre, codigo_padre) AS (
  SELECT c�digo, nombre, c�digo_padre
  FROM idiomas
  WHERE c�digo_padre = 'PIE'

  UNION ALL

  SELECT i.c�digo, i.nombre, i.c�digo_padre
  FROM idiomas i
  JOIN descendientes d ON i.c�digo_padre = d.c�digo
)
SELECT nombre FROM descendientes;