-- ============================================================================
-- TALLER PRÁCTICO INTEGRADO: ANALÍTICA ACADÉMICA CON SQL Y TEXT-TO-SQL
-- Base de datos: university.db (SQLite - 11 tablas, 480 registros)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- BLOQUE A: EXPLORACIÓN, ORDENAMIENTO Y FILTROS BÁSICOS
-- ----------------------------------------------------------------------------

-- A1. Mostrar todos los registros de la tabla USUARIOS.
SELECT *
FROM USUARIOS;

-- A2. Mostrar únicamente el NOMBRE y APELLIDO de todos los usuarios.
SELECT NOMBRE, APELLIDO
FROM USUARIOS;

-- A3. Mostrar todas las carreras ordenadas alfabéticamente de forma ascendente.
SELECT *
FROM CARRERAS
ORDER BY NOMBRE ASC;

-- A4. Mostrar los cursos ordenados alfabéticamente de forma descendente.
SELECT *
FROM CURSOS
ORDER BY NOMBRE DESC;

-- A5. Mostrar los estudiantes que estén cursando el semestre 2.
SELECT *
FROM USUARIOS
WHERE ID_ROL = 1
  AND SEMESTRE = 2;

-- A6. Mostrar los usuarios cuyo apellido sea 'Gomez'.
SELECT *
FROM USUARIOS
WHERE APELLIDO = 'Gomez';

-- A7. Mostrar los estudiantes que pertenezcan al semestre 1 o al semestre 2.
SELECT *
FROM USUARIOS
WHERE ID_ROL = 1
  AND SEMESTRE IN (1, 2);

-- A8. Listar ID_CURSO y NOMBRE de asignaturas de Ingeniería y Ciencias (ID_FACULTAD = 1)
--     relacionadas con inteligencia o datos, ordenadas alfabéticamente.
SELECT ID_CURSO, NOMBRE
FROM CURSOS
WHERE ID_FACULTAD = 1
  AND (
      NOMBRE LIKE '%Inteligentes%'
      OR NOMBRE LIKE '%Aprendizaje%'
      OR NOMBRE LIKE '%Datos%'
  )
ORDER BY NOMBRE ASC;


-- ----------------------------------------------------------------------------
-- BLOQUE B: MANIPULACIÓN DE DATOS — DML (INSERT, UPDATE, DELETE)
-- ----------------------------------------------------------------------------

-- B1. Insertar una nueva facultad en la tabla FACULTADES y verificar.
INSERT INTO FACULTADES (ID_FACULTAD, NOMBRE)
VALUES (3, 'Ciencias Económicas y Administrativas');

SELECT *
FROM FACULTADES;

-- B2. Eliminar la facultad recién insertada en el punto anterior.
DELETE FROM FACULTADES
WHERE ID_FACULTAD = 3;

-- B3. Verificar mediante SELECT que la facultad fue eliminada correctamente.
SELECT *
FROM FACULTADES;

-- B4. Insertar un nuevo estudiante en la tabla USUARIOS (ID_ROL = 1: Estudiante).
INSERT INTO USUARIOS (ID_USUARIO, NOMBRE, APELLIDO, SEMESTRE, ID_ROL)
VALUES (22, 'Laura', 'Gomez', 1, 1);

-- B5. Verificar que el nuevo registro del estudiante se haya guardado correctamente.
SELECT *
FROM USUARIOS
WHERE ID_USUARIO = 22;

-- B6. Actualizar el semestre del estudiante con ID_USUARIO = 22 a semestre 4 y verificar.
UPDATE USUARIOS
SET SEMESTRE = 4
WHERE ID_USUARIO = 22;

SELECT *
FROM USUARIOS
WHERE ID_USUARIO = 22;

-- B7. Eliminar el registro del estudiante ingresado en el punto B4.
DELETE FROM USUARIOS
WHERE ID_USUARIO = 22;

-- B8. Verificar que el registro del estudiante haya sido eliminado de la base de datos.
SELECT *
FROM USUARIOS
WHERE ID_USUARIO = 22;

SELECT COUNT(*) AS TOTAL_USUARIOS
FROM USUARIOS;


-- ----------------------------------------------------------------------------
-- BLOQUE C: CRUCES RELACIONALES Y CARTELERAS (INNER JOIN)
-- ----------------------------------------------------------------------------

-- C1. Mostrar cada carrera junto con el nombre de su facultad.
SELECT ca.ID_CARRERA,
       ca.NOMBRE AS CARRERA,
       f.NOMBRE AS FACULTAD
FROM CARRERAS ca
INNER JOIN FACULTADES f ON ca.ID_FACULTAD = f.ID_FACULTAD
ORDER BY ca.ID_CARRERA;

-- C2. Mostrar el nombre de solo los usuarios que tienen rol de estudiante.
SELECT u.ID_USUARIO,
       u.NOMBRE,
       u.APELLIDO,
       u.SEMESTRE,
       r.NOMBRE AS ROL
FROM USUARIOS u
INNER JOIN ROLES r ON u.ID_ROL = r.ID_ROL
WHERE r.NOMBRE = 'Estudiante';

-- C3. Mostrar el nombre de solo los usuarios que tienen rol de profesor.
SELECT u.ID_USUARIO,
       u.NOMBRE,
       u.APELLIDO,
       r.NOMBRE AS ROL
FROM USUARIOS u
INNER JOIN ROLES r ON u.ID_ROL = r.ID_ROL
WHERE r.NOMBRE = 'Profesor';

-- C4. Mostrar los cursos matriculados por cada estudiante (nombre del estudiante y del curso).
SELECT DISTINCT
       u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       c.NOMBRE AS CURSO
FROM USUARIOS u
INNER JOIN CURSOS_ESTUDIANTES ce ON u.ID_USUARIO = ce.ID_USUARIO
INNER JOIN CALENDARIO_CURSOS cc ON ce.ID_CALENDARIO = cc.ID_CALENDARIO
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
ORDER BY ESTUDIANTE, CURSO;

-- C5. Mostrar todos los cursos programados junto con el nombre del salón y del edificio.
SELECT cc.ID_CALENDARIO,
       c.NOMBRE AS CURSO,
       cc.DIA,
       cc.HORA_INICIO,
       cc.HORA_FIN,
       s.NOMBRE AS SALON,
       e.NOMBRE AS EDIFICIO
FROM CALENDARIO_CURSOS cc
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
INNER JOIN SALONES s ON cc.ID_SALON = s.ID_SALON
INNER JOIN EDIFICIOS e ON s.ID_EDIFICIO = e.ID_EDIFICIO
ORDER BY cc.ID_CALENDARIO;

-- C6. Generar la cartelera de programación para el día Martes.
SELECT c.NOMBRE AS CURSO,
       cc.HORA_INICIO,
       cc.HORA_FIN,
       s.NOMBRE AS SALON,
       e.NOMBRE AS EDIFICIO,
       p.NOMBRE || ' ' || p.APELLIDO AS PROFESOR
FROM CALENDARIO_CURSOS cc
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
INNER JOIN SALONES s ON cc.ID_SALON = s.ID_SALON
INNER JOIN EDIFICIOS e ON s.ID_EDIFICIO = e.ID_EDIFICIO
INNER JOIN USUARIOS p ON cc.ID_PROFESOR = p.ID_USUARIO
WHERE cc.DIA = 'Martes'
ORDER BY (
    (CAST(substr(trim(cc.HORA_INICIO), 1, 2) AS INTEGER) % 12) * 60
    + CAST(substr(trim(cc.HORA_INICIO), 4, 2) AS INTEGER)
    + CASE WHEN upper(trim(cc.HORA_INICIO)) LIKE '%PM' THEN 720 ELSE 0 END
), c.NOMBRE;

-- C7. Mostrar el horario completo de un estudiante específico (ejemplo: ID_USUARIO = 11, Olive Stone).
SELECT u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       cc.DIA,
       cc.HORA_INICIO,
       cc.HORA_FIN,
       c.NOMBRE AS CURSO,
       s.NOMBRE AS SALON
FROM CURSOS_ESTUDIANTES ce
INNER JOIN USUARIOS u ON ce.ID_USUARIO = u.ID_USUARIO
INNER JOIN CALENDARIO_CURSOS cc ON ce.ID_CALENDARIO = cc.ID_CALENDARIO
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
INNER JOIN SALONES s ON cc.ID_SALON = s.ID_SALON
WHERE u.ID_USUARIO = 11
ORDER BY CASE cc.DIA
    WHEN 'Lunes' THEN 1
    WHEN 'Martes' THEN 2
    WHEN 'Miércoles' THEN 3
    WHEN 'Jueves' THEN 4
    WHEN 'Viernes' THEN 5
    ELSE 6
END,
(
    (CAST(substr(trim(cc.HORA_INICIO), 1, 2) AS INTEGER) % 12) * 60
    + CAST(substr(trim(cc.HORA_INICIO), 4, 2) AS INTEGER)
    + CASE WHEN upper(trim(cc.HORA_INICIO)) LIKE '%PM' THEN 720 ELSE 0 END
);

-- C8. Listar los profesores que dictan cursos en general y los que tienen cursos ofertados en el calendario.
-- Parte 1: Profesores registrados en el sistema (rol Profesor)
SELECT u.ID_USUARIO,
       u.NOMBRE || ' ' || u.APELLIDO AS PROFESOR
FROM USUARIOS u
INNER JOIN ROLES r ON u.ID_ROL = r.ID_ROL
WHERE r.NOMBRE = 'Profesor'
ORDER BY u.ID_USUARIO;

-- Parte 2: Profesores con cursos ofertados en CALENDARIO_CURSOS
SELECT DISTINCT
       p.ID_USUARIO,
       p.NOMBRE || ' ' || p.APELLIDO AS PROFESOR
FROM USUARIOS p
INNER JOIN CALENDARIO_CURSOS cc ON p.ID_USUARIO = cc.ID_PROFESOR
ORDER BY p.ID_USUARIO;

-- C9. Mostrar los profesores junto con los nombres de los cursos ofertados que orientan.
SELECT DISTINCT
       p.NOMBRE || ' ' || p.APELLIDO AS PROFESOR,
       c.NOMBRE AS CURSO_OFERTADO
FROM USUARIOS p
INNER JOIN CALENDARIO_CURSOS cc ON p.ID_USUARIO = cc.ID_PROFESOR
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
ORDER BY PROFESOR, CURSO_OFERTADO;


-- ----------------------------------------------------------------------------
-- BLOQUE D: AUDITORÍA DE REGISTROS HUÉRFANOS (LEFT JOIN / SUBCONSULTAS)
-- ----------------------------------------------------------------------------

-- D1. Estudiantes registrados sin ningún curso matriculado en CURSOS_ESTUDIANTES.
SELECT u.ID_USUARIO,
       u.NOMBRE,
       u.APELLIDO,
       u.SEMESTRE
FROM USUARIOS u
LEFT JOIN CURSOS_ESTUDIANTES ce ON u.ID_USUARIO = ce.ID_USUARIO
WHERE u.ID_ROL = 1
  AND ce.ID_USUARIO IS NULL;

-- D2. Cursos en el catálogo general (CURSOS) sin horario programado en CALENDARIO_CURSOS.
SELECT c.ID_CURSO,
       c.NOMBRE
FROM CURSOS c
LEFT JOIN CALENDARIO_CURSOS cc ON c.ID_CURSO = cc.ID_CURSO
WHERE cc.ID_CALENDARIO IS NULL
ORDER BY c.ID_CURSO;

-- D3. Cursos en el sistema que no tienen ningún estudiante matriculado.
SELECT c.ID_CURSO,
       c.NOMBRE
FROM CURSOS c
LEFT JOIN CALENDARIO_CURSOS cc ON c.ID_CURSO = cc.ID_CURSO
LEFT JOIN CURSOS_ESTUDIANTES ce ON cc.ID_CALENDARIO = ce.ID_CALENDARIO
GROUP BY c.ID_CURSO, c.NOMBRE
HAVING COUNT(ce.ID_USUARIO) = 0
ORDER BY c.ID_CURSO;

-- D4. Cursos ofertados en CALENDARIO_CURSOS que no tienen estudiantes matriculados.
SELECT DISTINCT
       c.ID_CURSO,
       c.NOMBRE,
       cc.ID_CALENDARIO,
       cc.DIA,
       cc.HORA_INICIO
FROM CALENDARIO_CURSOS cc
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
LEFT JOIN CURSOS_ESTUDIANTES ce ON cc.ID_CALENDARIO = ce.ID_CALENDARIO
WHERE ce.ID_USUARIO IS NULL
ORDER BY c.ID_CURSO, cc.ID_CALENDARIO;


-- ----------------------------------------------------------------------------
-- BLOQUE E: AGREGACIONES, ESTADÍSTICAS Y CUPOS (GROUP BY / HAVING)
-- ----------------------------------------------------------------------------

-- E1. Contar cuántos estudiantes existen en total en la universidad.
SELECT COUNT(*) AS TOTAL_ESTUDIANTES
FROM USUARIOS
WHERE ID_ROL = 1;

-- E2. Mostrar en una sola consulta el total de profesores y el total de estudiantes registrados.
SELECT
    SUM(CASE WHEN r.NOMBRE = 'Profesor' THEN 1 ELSE 0 END) AS TOTAL_PROFESORES,
    SUM(CASE WHEN r.NOMBRE = 'Estudiante' THEN 1 ELSE 0 END) AS TOTAL_ESTUDIANTES
FROM USUARIOS u
INNER JOIN ROLES r ON u.ID_ROL = r.ID_ROL;

-- E3. Calcular el promedio del semestre en el que se encuentran los estudiantes.
SELECT ROUND(AVG(SEMESTRE), 2) AS PROMEDIO_SEMESTRE
FROM USUARIOS
WHERE ID_ROL = 1;

-- E4. Mostrar el estudiante (o estudiantes) que cursa el semestre más alto.
SELECT ID_USUARIO,
       NOMBRE,
       APELLIDO,
       SEMESTRE
FROM USUARIOS
WHERE ID_ROL = 1
  AND SEMESTRE = (
      SELECT MAX(SEMESTRE)
      FROM USUARIOS
      WHERE ID_ROL = 1
  );

-- E5. Mostrar la cantidad de cursos ofertados por cada facultad.
SELECT f.NOMBRE AS FACULTAD,
       COUNT(DISTINCT c.ID_CURSO) AS CURSOS_CATALOGO,
       COUNT(DISTINCT cc.ID_CURSO) AS CURSOS_CON_HORARIO,
       COUNT(cc.ID_CALENDARIO) AS TOTAL_SECCIONES_OFERTADAS
FROM FACULTADES f
LEFT JOIN CURSOS c ON f.ID_FACULTAD = c.ID_FACULTAD
LEFT JOIN CALENDARIO_CURSOS cc ON c.ID_CURSO = cc.ID_CURSO
GROUP BY f.ID_FACULTAD, f.NOMBRE;

-- E6. Mostrar las facultades que tienen más de 3 carreras asociadas.
SELECT f.NOMBRE AS FACULTAD,
       COUNT(ca.ID_CARRERA) AS TOTAL_CARRERAS
FROM FACULTADES f
INNER JOIN CARRERAS ca ON f.ID_FACULTAD = ca.ID_FACULTAD
GROUP BY f.ID_FACULTAD, f.NOMBRE
HAVING COUNT(ca.ID_CARRERA) > 3;

-- E7. Mostrar la cantidad de estudiantes matriculados por cada carrera.
SELECT ca.NOMBRE AS CARRERA,
       COUNT(ce.ID_USUARIO) AS TOTAL_ESTUDIANTES
FROM CARRERAS ca
LEFT JOIN CARRERAS_ESTUDIANTES ce ON ca.ID_CARRERA = ce.ID_CARRERA
GROUP BY ca.ID_CARRERA, ca.NOMBRE
ORDER BY TOTAL_ESTUDIANTES DESC;

-- E8. Identificar la carrera con mayor cantidad de estudiantes matriculados.
SELECT ca.NOMBRE AS CARRERA,
       COUNT(ce.ID_USUARIO) AS TOTAL_ESTUDIANTES
FROM CARRERAS ca
INNER JOIN CARRERAS_ESTUDIANTES ce ON ca.ID_CARRERA = ce.ID_CARRERA
GROUP BY ca.ID_CARRERA, ca.NOMBRE
ORDER BY TOTAL_ESTUDIANTES DESC
LIMIT 1;

-- E9. Mostrar el edificio con mayor cantidad de salones registrados.
SELECT e.NOMBRE AS EDIFICIO,
       COUNT(s.ID_SALON) AS TOTAL_SALONES
FROM EDIFICIOS e
INNER JOIN SALONES s ON e.ID_EDIFICIO = s.ID_EDIFICIO
GROUP BY e.ID_EDIFICIO, e.NOMBRE
ORDER BY TOTAL_SALONES DESC
LIMIT 1;

-- E10. Mostrar el total de cursos ofertados que orienta cada docente e identificar los de mayor carga.
SELECT p.ID_USUARIO,
       p.NOMBRE || ' ' || p.APELLIDO AS PROFESOR,
       COUNT(cc.ID_CALENDARIO) AS SECCIONES_OFERTADAS,
       COUNT(DISTINCT cc.ID_CURSO) AS CURSOS_DISTINTOS
FROM USUARIOS p
INNER JOIN ROLES r ON p.ID_ROL = r.ID_ROL
LEFT JOIN CALENDARIO_CURSOS cc ON p.ID_USUARIO = cc.ID_PROFESOR
WHERE r.NOMBRE = 'Profesor'
GROUP BY p.ID_USUARIO, PROFESOR
ORDER BY SECCIONES_OFERTADAS DESC, CURSOS_DISTINTOS DESC;

-- E11. Mostrar el número de matrículas realizadas por cada estudiante.
SELECT u.ID_USUARIO,
       u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       COUNT(ce.ID_CALENDARIO) AS TOTAL_INSCRIPCIONES_SECCION,
       COUNT(DISTINCT cc.ID_CURSO) AS CURSOS_DISTINTOS
FROM USUARIOS u
LEFT JOIN CURSOS_ESTUDIANTES ce ON u.ID_USUARIO = ce.ID_USUARIO
LEFT JOIN CALENDARIO_CURSOS cc ON ce.ID_CALENDARIO = cc.ID_CALENDARIO
WHERE u.ID_ROL = 1
GROUP BY u.ID_USUARIO, ESTUDIANTE
ORDER BY TOTAL_INSCRIPCIONES_SECCION DESC, u.ID_USUARIO;

-- E12. Listar los estudiantes que están matriculados en menos de 10 cursos.
SELECT u.ID_USUARIO,
       u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       COUNT(DISTINCT cc.ID_CURSO) AS CURSOS_DISTINTOS,
       COUNT(ce.ID_CALENDARIO) AS SECCIONES_INSCRITAS
FROM USUARIOS u
LEFT JOIN CURSOS_ESTUDIANTES ce ON u.ID_USUARIO = ce.ID_USUARIO
LEFT JOIN CALENDARIO_CURSOS cc ON ce.ID_CALENDARIO = cc.ID_CALENDARIO
WHERE u.ID_ROL = 1
GROUP BY u.ID_USUARIO, ESTUDIANTE
HAVING COUNT(DISTINCT cc.ID_CURSO) < 10
ORDER BY CURSOS_DISTINTOS ASC, u.ID_USUARIO;

-- E13. Curso con mayor cantidad de matrículas (inscripciones) y curso con mayor estudiantes únicos.
SELECT c.ID_CURSO,
       c.NOMBRE AS CURSO,
       COUNT(ce.ID_USUARIO) AS TOTAL_MATRICULAS,
       COUNT(DISTINCT ce.ID_USUARIO) AS ESTUDIANTES_UNICOS
FROM CURSOS c
INNER JOIN CALENDARIO_CURSOS cc ON c.ID_CURSO = cc.ID_CURSO
INNER JOIN CURSOS_ESTUDIANTES ce ON cc.ID_CALENDARIO = ce.ID_CALENDARIO
GROUP BY c.ID_CURSO, c.NOMBRE
ORDER BY TOTAL_MATRICULAS DESC, ESTUDIANTES_UNICOS DESC;

-- E14. Análisis de Demanda y Cupos: secciones con 5 o más estudiantes inscritos.
SELECT cc.ID_CALENDARIO,
       c.NOMBRE AS CURSO,
       cc.DIA,
       cc.CUPO,
       COUNT(ce.ID_USUARIO) AS INSCRITOS
FROM CALENDARIO_CURSOS cc
INNER JOIN CURSOS c ON cc.ID_CURSO = c.ID_CURSO
INNER JOIN CURSOS_ESTUDIANTES ce ON cc.ID_CALENDARIO = ce.ID_CALENDARIO
GROUP BY cc.ID_CALENDARIO, c.NOMBRE, cc.DIA, cc.CUPO
HAVING COUNT(ce.ID_USUARIO) >= 5
ORDER BY INSCRITOS DESC, cc.ID_CALENDARIO;


-- ----------------------------------------------------------------------------
-- PARTE II — RETO INTEGRADOR 1: CARGA ACADÉMICA POR CARRERA
-- ----------------------------------------------------------------------------
SELECT ca.NOMBRE AS CARRERA,
       f.NOMBRE AS FACULTAD,
       COUNT(DISTINCT cc.ID_CURSO) AS TOTAL_CURSOS_MALLA,
       COUNT(DISTINCT ce.ID_USUARIO) AS ESTUDIANTES_MATRICULADOS
FROM CARRERAS ca
INNER JOIN FACULTADES f ON ca.ID_FACULTAD = f.ID_FACULTAD
LEFT JOIN CURSOS_CARRERAS cc ON ca.ID_CARRERA = cc.ID_CARRERA
LEFT JOIN CARRERAS_ESTUDIANTES ce ON ca.ID_CARRERA = ce.ID_CARRERA
GROUP BY ca.ID_CARRERA, ca.NOMBRE, f.NOMBRE
ORDER BY ca.ID_CARRERA;


-- ----------------------------------------------------------------------------
-- PARTE II — RETO INTEGRADOR 2: AUDITORÍA TEXT-TO-SQL (CRUCES DE HORARIO)
-- ----------------------------------------------------------------------------

-- A) Consulta típica generada por agente Text-to-SQL (solo igualdad en HORA_INICIO):
SELECT DISTINCT
       u.ID_USUARIO,
       u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       c1.DIA,
       c1.HORA_INICIO,
       c1.ID_CALENDARIO AS SEC_1,
       c2.ID_CALENDARIO AS SEC_2
FROM CURSOS_ESTUDIANTES ce1
INNER JOIN CURSOS_ESTUDIANTES ce2
    ON ce1.ID_USUARIO = ce2.ID_USUARIO
   AND ce1.ID_CALENDARIO < ce2.ID_CALENDARIO
INNER JOIN CALENDARIO_CURSOS c1 ON ce1.ID_CALENDARIO = c1.ID_CALENDARIO
INNER JOIN CALENDARIO_CURSOS c2 ON ce2.ID_CALENDARIO = c2.ID_CALENDARIO
INNER JOIN USUARIOS u ON ce1.ID_USUARIO = u.ID_USUARIO
WHERE c1.DIA = c2.DIA
  AND c1.HORA_INICIO = c2.HORA_INICIO
ORDER BY u.ID_USUARIO, c1.DIA;

-- B) Consulta auditada y corregida (conversión a minutos 24h y solapamiento parcial):
WITH horarios_min AS (
    SELECT ID_CALENDARIO,
           ID_CURSO,
           DIA,
           HORA_INICIO,
           HORA_FIN,
           (
               (CAST(substr(trim(HORA_INICIO), 1, 2) AS INTEGER) % 12) * 60
               + CAST(substr(trim(HORA_INICIO), 4, 2) AS INTEGER)
               + CASE WHEN upper(trim(HORA_INICIO)) LIKE '%PM' THEN 720 ELSE 0 END
           ) AS MIN_INICIO,
           (
               (CAST(substr(trim(HORA_FIN), 1, 2) AS INTEGER) % 12) * 60
               + CAST(substr(trim(HORA_FIN), 4, 2) AS INTEGER)
               + CASE WHEN upper(trim(HORA_FIN)) LIKE '%PM' THEN 720 ELSE 0 END
           ) AS MIN_FIN
    FROM CALENDARIO_CURSOS
)
SELECT u.ID_USUARIO,
       u.NOMBRE || ' ' || u.APELLIDO AS ESTUDIANTE,
       h1.DIA,
       cur1.NOMBRE AS CURSO_1,
       h1.HORA_INICIO || ' - ' || h1.HORA_FIN AS HORARIO_1,
       cur2.NOMBRE AS CURSO_2,
       h2.HORA_INICIO || ' - ' || h2.HORA_FIN AS HORARIO_2
FROM CURSOS_ESTUDIANTES ce1
INNER JOIN CURSOS_ESTUDIANTES ce2
    ON ce1.ID_USUARIO = ce2.ID_USUARIO
   AND ce1.ID_CALENDARIO < ce2.ID_CALENDARIO
INNER JOIN horarios_min h1 ON ce1.ID_CALENDARIO = h1.ID_CALENDARIO
INNER JOIN horarios_min h2 ON ce2.ID_CALENDARIO = h2.ID_CALENDARIO
INNER JOIN CURSOS cur1 ON h1.ID_CURSO = cur1.ID_CURSO
INNER JOIN CURSOS cur2 ON h2.ID_CURSO = cur2.ID_CURSO
INNER JOIN USUARIOS u ON ce1.ID_USUARIO = u.ID_USUARIO
WHERE h1.DIA = h2.DIA
  AND h1.MIN_INICIO < h2.MIN_FIN
  AND h2.MIN_INICIO < h1.MIN_FIN
ORDER BY u.ID_USUARIO, h1.DIA, h1.MIN_INICIO;
