
-- Contar la cantidad de Usuarios
SELECT COUNT(*) FROM usuario;

--------------------------------------
-- Consultas (Simples / Compuestas)
--------------------------------------
------------------------
-- Consultas Simples ---
------------------------

-- 1)APUESTAS GANADORAS GRANDES - Para pagos prioritarios
SELECT ID_Apuesta, ID_Usuario, Monto, Ganancia_Potencial
FROM Apuesta WHERE Estado = 'GANADA' AND Ganancia_Potencial > 500;


-- 2)USUARIOS CON SALDO MAYOR A 3000
SELECT ID_Usuario, Nombre, Apellido, Saldo
FROM Usuario
WHERE Saldo > 3000;

-- 3)PARTIDOS PROGRAMADOS - Eventos disponibles para apostar
SELECT ID_Partido, Fecha_Partido, ID_Equipo_Local, ID_Equipo_Visitante, Hora_Partido
FROM Partido
WHERE Estado = 'PROGRAMADO';

-- 4)JUGADORES BRASILEÑOS DELANTEROS - Mercado apuestas goleador
SELECT ID_Jugador, Nombre_Jugador, Apellido_Jugador, ID_Equipo
FROM Jugador
WHERE Nacionalidad = 'Brasil' AND Posicion_Jugador = 'Delantero';


-- 5)CANTIDAD DE APUESTAS ACTIVAS - Exposición actual
SELECT COUNT(*) AS Apuestas_Activas
FROM Apuesta
WHERE Estado = 'ACTIVA';

--6) CANTIDAD DE USUARIOS NUEVOS 2025 - Métrica de crecimiento
SELECT COUNT(*) AS Nuevos_Usuarios_2025
FROM Usuario
WHERE Fecha_Registro > '31-12-2024';


-- 7) USUARIOS REGISTRADOS EN ÚLTIMO TRIMESTRE 2024 - Captación reciente
SELECT ID_Usuario, Nombre, Apellido, Fecha_Registro, Saldo
FROM Usuario
WHERE Fecha_Registro BETWEEN '01-10-2024' AND '31-12-2024';


--8) RESULTADOS CON POCOS GOLES - Análisis Under 2.5
SELECT ID_Resultado, ID_Partido, Goles_Local, Goles_Visitante
FROM Resultado
WHERE Goles_Local + Goles_Visitante BETWEEN 0 AND 2;


-- 9) APUESTAS PERDIDAS - Ingresos importantes de la casa
SELECT ID_Apuesta, Monto, Cuota, Ganancia_Potencial
FROM Apuesta
WHERE Estado = 'PERDIDA' AND Monto > 50;

--10) Usuarios en donde el pago potencial o final sea mayor a el valor de 100
SELECT ID_Usuario, estado, monto, ganancia_potencial
FROM Apuesta
WHERE Estado = 'ACTIVA' AND Ganancia_Potencial > 100;





-- 6)DEPÓSITOS GRANDES RECIENTES Y MAYORES A 1000 - Flujo de efectivo importante
SELECT ID_Transaccion, ID_Usuario, Monto_Transac, Fecha_Hora
FROM Transacciones
WHERE Tipo_Transac = 'DEPOSITO' AND Monto_Transac > 1000;


-------------------------------------
------ CONSULTAS COMPUESTAS ---------
-------------------------------------
--1)Resumir las estadísticas de apuestas de los usuarios
SELECT u.ID_Usuario, 
       u.Nombre, 
       u.Apellido, 
       COUNT(a.ID_Apuesta) AS Total_Apuestas, 
       SUM(a.Monto) AS Total_Apostado, 
       SUM(a.Monto * a.Cuota) AS Total_Ganado
FROM Usuario u
JOIN Apuesta a ON u.ID_Usuario = a.ID_Usuario
GROUP BY u.ID_Usuario, u.Nombre, u.Apellido;

--2)Obtener los equipos con el mayor número de goles marcados en sus partidos durante la temporada
SELECT e.Nombre_Equipo, SUM(r.Goles_Local + r.Goles_Visitante) AS Goles_Total
FROM Equipo e
JOIN Partido p ON e.ID_Equipo IN (p.ID_Equipo_Local, p.ID_Equipo_Visitante)
JOIN Resultado r ON p.ID_Partido = r.ID_Partido
WHERE p.Fecha_Partido BETWEEN TO_DATE('2024-08-01', 'YYYY-MM-DD') AND TO_DATE('2025-05-31', 'YYYY-MM-DD')
GROUP BY e.Nombre_Equipo
ORDER BY Goles_Total DESC;

--3)Listar el total apostado por los usuarios por liga
SELECT l.Nombre AS Liga, SUM(a.Monto) AS Total_Apuestas
FROM Apuesta a
JOIN Partido p ON a.ID_Partido = p.ID_Partido
JOIN Liga l ON p.ID_Liga = l.ID_Liga
GROUP BY l.Nombre
ORDER BY Total_Apuestas DESC;

--4)Obtener los equipos que han jugado el mayor número de partidos en la temporada.
SELECT e.Nombre_Equipo, COUNT(p.ID_Partido) AS Partidos_Jugados
FROM Equipo e
JOIN Partido p ON e.ID_Equipo IN (p.ID_Equipo_Local, p.ID_Equipo_Visitante)
WHERE p.Fecha_Partido BETWEEN TO_DATE('2024-08-01', 'YYYY-MM-DD') AND TO_DATE('2025-05-31', 'YYYY-MM-DD')
GROUP BY e.Nombre_Equipo
ORDER BY Partidos_Jugados DESC;


--5)Obtener los equipos de cada liga con más goles marcados (5 equipos)
SELECT l.Nombre AS Liga, e.Nombre_Equipo, SUM(r.Goles_Local + r.Goles_Visitante) AS Goles_Marcados
FROM Liga l
JOIN Partido p ON l.ID_Liga = p.ID_Liga
JOIN Resultado r ON p.ID_Partido = r.ID_Partido
JOIN Equipo e ON p.ID_Equipo_Local = e.ID_Equipo OR p.ID_Equipo_Visitante = e.ID_Equipo
GROUP BY l.Nombre, e.Nombre_Equipo
ORDER BY Goles_Marcados DESC
FETCH FIRST 5 ROWS ONLY;


-- 6)Obtener los 3 jugadores con más tarjetas rojas
SELECT j.Nombre_Jugador, j.Apellido_Jugador, SUM(r.Tarjetas_Rojas) AS Total_Tarjetas_Rojas
FROM Jugador j
JOIN Equipo e ON j.ID_Equipo = e.ID_Equipo
JOIN Partido p ON e.ID_Equipo IN (p.ID_Equipo_Local, p.ID_Equipo_Visitante)
JOIN Resultado r ON p.ID_Partido = r.ID_Partido
GROUP BY j.Nombre_Jugador, j.Apellido_Jugador
ORDER BY Total_Tarjetas_Rojas DESC
FETCH FIRST 3 ROWS ONLY;


-- 6)Obtener los equipos con más apuestas realizadas durante un período
SELECT e.Nombre_Equipo, COUNT(a.ID_Apuesta) AS Total_Apuestas
FROM Apuesta a
JOIN Partido p ON a.ID_Partido = p.ID_Partido
JOIN Equipo e ON p.ID_Equipo_Local = e.ID_Equipo OR p.ID_Equipo_Visitante = e.ID_Equipo
WHERE p.Fecha_Partido BETWEEN TO_DATE('2024-08-01', 'YYYY-MM-DD') AND TO_DATE('2025-05-31', 'YYYY-MM-DD')
GROUP BY e.Nombre_Equipo
ORDER BY Total_Apuestas DESC;



-- 7)Obtener el partido con mayor número de apuestas realizadas, mostrando los equipos que se enfrentaron en dicho partido y el número total de apuestas.
SELECT p.ID_Partido, e1.Nombre_Equipo AS Equipo_Local, e2.Nombre_Equipo AS Equipo_Visitante, COUNT(a.ID_Apuesta) AS Total_Apuestas
FROM Apuesta a
JOIN Partido p ON a.ID_Partido = p.ID_Partido
JOIN Equipo e1 ON p.ID_Equipo_Local = e1.ID_Equipo
JOIN Equipo e2 ON p.ID_Equipo_Visitante = e2.ID_Equipo
GROUP BY p.ID_Partido, e1.Nombre_Equipo, e2.Nombre_Equipo
ORDER BY Total_Apuestas DESC
FETCH FIRST 3 ROW ONLY;



--8)Obtener los usuarios que han apostado en más de 5 partidos
SELECT u.Nombre, u.Apellido, COUNT(DISTINCT a.ID_Partido) AS Total_Partidos_Apostados
FROM Apuesta a
JOIN Usuario u ON a.ID_Usuario = u.ID_Usuario
GROUP BY u.Nombre, u.Apellido
HAVING COUNT(DISTINCT a.ID_Partido) > 5;


--9)Listar las apuestas activas por cada modalidad
SELECT m.Tipo_Modalidad, COUNT(a.ID_Apuesta) AS Total_Apuestas_Activas
FROM Apuesta a
JOIN Modalidad m ON a.ID_Modalidad = m.ID_Modalidad
WHERE a.Estado = 'ACTIVA'
GROUP BY m.Tipo_Modalidad;



-- 10) Obtener los 5 usuarios que más han apostado
SELECT u.Nombre, u.Apellido, SUM(a.Monto) AS Total_Apostado
FROM Apuesta a
JOIN Usuario u ON a.ID_Usuario = u.ID_Usuario
GROUP BY u.Nombre, u.Apellido
ORDER BY Total_Apostado DESC
FETCH FIRST 5 ROWS ONLY;






























