-- ============================================================================
-- MÓDULO: 04_consultas / 01_consultas_simples
-- DESCRIPCIÓN: Consultas de una sola tabla para reportes y métricas básicas.
-- AUTOR: Jeremi Alexander Olivares Chavez
-- VERSIÓN: 1.0
-- ============================================================================

-- 1) Contar la cantidad de usuarios
SELECT COUNT(*) FROM Usuario;

-- 2) Apuestas ganadoras grandes - Para pagos prioritarios
SELECT ID_Apuesta, ID_Usuario, Monto, Ganancia_Potencial
FROM Apuesta
WHERE Estado = 'GANADA' AND Ganancia_Potencial > 500;

-- 3) Usuarios con saldo mayor a 3000
SELECT ID_Usuario, Nombre, Apellido, Saldo
FROM Usuario
WHERE Saldo > 3000;

-- 4) Partidos programados - Eventos disponibles para apostar
SELECT ID_Partido, Fecha_Partido, ID_Equipo_Local, ID_Equipo_Visitante, Hora_Partido
FROM Partido
WHERE Estado = 'PROGRAMADO';

-- 5) Jugadores brasileños delanteros - Mercado apuestas goleador
SELECT ID_Jugador, Nombre_Jugador, Apellido_Jugador, ID_Equipo
FROM Jugador
WHERE Nacionalidad = 'Brasil' AND Posicion_Jugador = 'Delantero';

-- 6) Cantidad de apuestas activas - Exposición actual
SELECT COUNT(*) AS Apuestas_Activas
FROM Apuesta
WHERE Estado = 'ACTIVA';

-- 7) Cantidad de usuarios nuevos 2025 - Métrica de crecimiento
SELECT COUNT(*) AS Nuevos_Usuarios_2025
FROM Usuario
WHERE Fecha_Registro > '31-12-2024';

-- 8) Usuarios registrados en último trimestre 2024 - Captación reciente
SELECT ID_Usuario, Nombre, Apellido, Fecha_Registro, Saldo
FROM Usuario
WHERE Fecha_Registro BETWEEN '01-10-2024' AND '31-12-2024';

-- 9) Resultados con pocos goles - Análisis Under 2.5
SELECT ID_Resultado, ID_Partido, Goles_Local, Goles_Visitante
FROM Resultado
WHERE Goles_Local + Goles_Visitante BETWEEN 0 AND 2;

-- 10) Apuestas perdidas - Ingresos importantes de la casa
SELECT ID_Apuesta, Monto, Cuota, Ganancia_Potencial
FROM Apuesta
WHERE Estado = 'PERDIDA' AND Monto > 50;

-- 11) Apuestas activas con ganancia potencial mayor a 100
SELECT ID_Usuario, Estado, Monto, Ganancia_Potencial
FROM Apuesta
WHERE Estado = 'ACTIVA' AND Ganancia_Potencial > 100;

-- 12) Depósitos grandes recientes y mayores a 1000 - Flujo de efectivo importante
SELECT ID_Transaccion, ID_Usuario, Monto_Transac, Fecha_Hora
FROM Transacciones
WHERE Tipo_Transac = 'DEPOSITO' AND Monto_Transac > 1000;
