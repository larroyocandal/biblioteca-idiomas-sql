# Biblioteca de idiomas — diseño e implementación de una base de datos

Base de datos relacional para la gestión de una biblioteca de recursos para el aprendizaje de idiomas: fondo bibliográfico, préstamos, cursos, profesorado e inscripciones, sobre un modelo que representa además la **genealogía de las lenguas** como jerarquía recursiva.

Trabajo final de la asignatura Bases de Datos Aplicadas a la Lingüística. **Lucas Arroyo Candal**, 2026.

El repositorio recoge el ciclo de diseño completo: especificación en lenguaje natural → modelo entidad-relación → diseño lógico → diseño físico en SQL → consultas.

---

## Modelo de datos

```mermaid
erDiagram
    IDIOMAS ||--o{ IDIOMAS : "deriva de"
    IDIOMAS ||--o{ LIBROS : "pertenece a"
    IDIOMAS ||--o{ CURSOS : "asociado a"
    AUTORES ||--o{ ESCRIBE : ""
    LIBROS  ||--o{ ESCRIBE : ""
    SOCIOS  ||--o{ PRESTAMOS : "realiza"
    LIBROS  ||--o{ PRESTAMOS : ""
    SOCIOS  ||--o{ INSCRIPCIONES : "se inscribe"
    CURSOS  ||--o{ INSCRIPCIONES : ""
    PROFESORES ||--o{ CURSOS : "imparte"
    PROFESORES ||--o{ PROFESORES : "mentoriza"

    IDIOMAS {
        varchar codigo PK
        varchar nombre
        varchar codigo_padre FK "nulo en la raiz"
    }
    AUTORES {
        varchar dni PK
        varchar nombre
        varchar nacionalidad
    }
    LIBROS {
        varchar isbn PK
        varchar titulo
        integer anio
        varchar codigo_idioma FK
    }
    ESCRIBE {
        varchar dni_autor PK,FK
        varchar isbn_libro PK,FK
    }
    SOCIOS {
        varchar codigo PK
        varchar nombre
        varchar email
        date fecha_nac "opcional"
    }
    PRESTAMOS {
        varchar codigo_socio PK,FK
        varchar isbn_libro PK,FK
        date fecha_prestamo PK
        date fecha_devolucion "nula si sigue activo"
        varchar estado
    }
    PROFESORES {
        varchar dni PK
        varchar nombre
        varchar especialidad
        varchar dni_mentor FK "opcional"
    }
    CURSOS {
        varchar codigo PK
        varchar nombre
        varchar nivel
        integer max_plazas "opcional"
        varchar codigo_idioma FK
        varchar dni_profesor FK
    }
    INSCRIPCIONES {
        varchar codigo_socio PK,FK
        varchar codigo_curso PK,FK
        date fecha_inscripcion
        decimal calificacion "nula hasta finalizar"
    }
```

El esquema incluye **dos relaciones recursivas**, que son lo que le da interés al modelo:

- `idiomas.codigo_padre` → `idiomas.codigo`, que representa la filiación entre lenguas (el español deriva del latín, que deriva del protoindoeuropeo) y convierte la tabla en un árbol genealógico recorrible con consultas recursivas.
- `profesores.dni_mentor` → `profesores.dni`, que representa la supervisión entre docentes.

Hay además dos relaciones N:M resueltas con tablas intermedias (`escribe`, `inscripciones`) y una relación ternaria débil en `prestamos`, cuya clave primaria incluye la fecha para permitir que un mismo socio tome prestado el mismo libro en momentos distintos.

Los nombres de tablas y columnas van sin tildes por portabilidad entre clientes y sistemas; los datos sí conservan la ortografía correcta del español. El diseño original de la asignatura empleaba identificadores acentuados.

El diseño conceptual original, dibujado a mano, está en `esquema_entidad_relacion.png`.

### Restricciones perdidas en la traducción

El paso del modelo E-R al relacional no conserva la participación total de `libro` en *pertenece* ni la de `curso` en *imparte* y *asociado a*. Se recuperan declarando `NOT NULL` las claves externas correspondientes.

---

## Consultas

El archivo incluye diez consultas que recorren el repertorio habitual del álgebra relacional:

| | Consulta | Técnica |
|---|---|---|
| a | Libros escritos en lenguas derivadas del latín | Reunión simple |
| b | Socios sin préstamos activos | `NOT EXISTS` |
| c | Socios inscritos en un curso de un idioma del que tienen libro prestado | Subconsulta correlacionada |
| d | Todos los socios con su número de préstamos (0 incluido) | `LEFT JOIN` + agregación |
| e | Idiomas con más libros que cualquier lengua germánica | `HAVING` + `> ANY` |
| f | Socios con media superior a la de los nacidos antes de 1995 | `HAVING` + `> ALL` |
| g | Profesores que no imparten cursos de lenguas románicas | `NOT IN` |
| h | Socios sin fecha de nacimiento y sus cursos | Filtro sobre `NULL` |
| i | Total de préstamos por idioma | Agregación y ordenación |
| j | Todos los descendientes del protoindoeuropeo | `WITH RECURSIVE` |

La última es la que justifica el modelo: recorre el árbol de filiación lingüística a profundidad arbitraria, de modo que añadir nuevas lenguas o nuevos niveles intermedios no obliga a reescribir la consulta.

---

## Uso

Requiere **PostgreSQL** (probado en la versión 16). El script crea las tablas, inserta los datos de ejemplo y ejecuta las consultas:

```bash
createdb biblioteca
psql -d biblioteca -f biblioteca_idiomas.sql
```

SQLite **no** sirve: no implementa los cuantificadores `ANY` y `ALL` que usan las consultas (e) y (f). MySQL 8 debería funcionar con cambios menores.

---

## Limitaciones conocidas

**La consulta (e) aproxima "lengua germánica" como "hija directa del protoindoeuropeo".** Con los datos actuales eso incluye el latín, que no es germánico. El esquema solo almacena cadenas de filiación, sin etiquetas de familia, así que no hay forma de expresar la condición correctamente sin introducir nodos intermedios (protogermánico, protoitálico) y resolver la consulta de forma recursiva, como en (j). La especificación menciona el protoitálico, pero el conjunto de datos de ejemplo no lo incluye y el latín cuelga directamente de la raíz.

Es un límite del modelo, no de la consulta: una jerarquía de filiación pura no distingue entre "ser descendiente de" y "pertenecer a la familia X" salvo que la familia sea un nodo explícito del árbol.

**Con el conjunto de datos de ejemplo, esa misma consulta (e) no devuelve filas**, porque los seis libros se reparten entre seis idiomas distintos y ningún idioma supera a los demás en número. La consulta es correcta; el conjunto de datos es demasiado pequeño para ilustrarla.
