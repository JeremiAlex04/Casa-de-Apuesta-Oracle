-- ============================================================================
-- MÓDULO: 03_programacion / 01_funciones
-- DESCRIPCIÓN: Funciones PL/SQL de cálculo y consulta de apuestas, saldos y resultados.
-- AUTOR: Jeremi Alexander Olivares Chavez
-- VERSIÓN: 1.0
-- ============================================================================

-- 1) Calcular las ganancias potenciales de una apuesta
CREATE OR REPLACE FUNCTION fn_calcular_ganancia_potencial(
    p_monto IN NUMBER,
    p_cuota IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN p_monto * p_cuota;
END fn_calcular_ganancia_potencial;
/

-- 2) Obtener el saldo actual de un usuario
CREATE OR REPLACE FUNCTION fn_saldo_usuario(
    p_usuario_id IN NUMBER
) RETURN VARCHAR2 IS
    v_balance NUMBER;
    v_nombre_usuario VARCHAR2(100);
BEGIN
    SELECT Nombre || ' ' || Apellido, Saldo
    INTO v_nombre_usuario, v_balance
    FROM Usuario
    WHERE ID_Usuario = p_usuario_id;

    RETURN v_nombre_usuario || ': ' || TO_CHAR(v_balance);
END fn_saldo_usuario;
/

-- 3) Verificar si una apuesta es válida según el saldo
CREATE OR REPLACE FUNCTION fn_validar_apuesta(
    p_usuario_id IN NUMBER,
    p_monto IN NUMBER
) RETURN VARCHAR2 IS
    v_balance NUMBER;
BEGIN
    SELECT Saldo INTO v_balance
    FROM Usuario
    WHERE ID_Usuario = p_usuario_id;
    IF v_balance >= p_monto THEN
        RETURN 'Apuesta Válida';
    ELSE
        RETURN 'Saldo Insuficiente';
    END IF;
END fn_validar_apuesta;
/

-- 4) Historial de apuestas resueltas de un usuario
CREATE OR REPLACE FUNCTION fn_historial_apuestas_usuario(
    p_usuario_id IN NUMBER
) RETURN VARCHAR2 IS
    v_historial VARCHAR2(4000);
BEGIN
    v_historial := 'Historial de apuestas: ' || CHR(10);
    FOR r IN (
        SELECT a.ID_Apuesta,
               a.Monto,
               a.Estado,
               p.Fecha_Partido
        FROM Apuesta a
        JOIN Partido p ON a.ID_Partido = p.ID_Partido
        WHERE a.ID_Usuario = p_usuario_id
          AND a.Estado IN ('GANADA', 'PERDIDA')
        ORDER BY p.Fecha_Partido DESC
    ) LOOP
        v_historial := v_historial ||
                       'Apuesta ID: ' || r.ID_Apuesta ||
                       ' - Monto: ' || r.Monto ||
                       ' - Estado: ' || r.Estado ||
                       ' - Fecha: ' || TO_CHAR(r.Fecha_Partido, 'DD/MM/YYYY') || CHR(10);
    END LOOP;
    IF v_historial = 'Historial de apuestas: ' || CHR(10) THEN
        v_historial := 'No se encontraron apuestas resueltas.';
    END IF;
    RETURN v_historial;
END fn_historial_apuestas_usuario;
/

-- 5) Obtener el resultado final de un partido
CREATE OR REPLACE FUNCTION fn_resultado_partido(
    p_partido_id IN NUMBER
) RETURN VARCHAR2 IS
    v_goles_local NUMBER;
    v_goles_visitante NUMBER;
    v_ganador VARCHAR2(100);
    v_equipo_local VARCHAR2(100);
    v_equipo_visitante VARCHAR2(100);
BEGIN
    SELECT r.Goles_Local, r.Goles_Visitante, r.Equipo_Ganador,
           e_local.Nombre_Equipo, e_visitante.Nombre_Equipo
    INTO v_goles_local, v_goles_visitante, v_ganador, v_equipo_local, v_equipo_visitante
    FROM Resultado r
    JOIN Partido p ON r.ID_Partido = p.ID_Partido
    JOIN Equipo e_local ON p.ID_Equipo_Local = e_local.ID_Equipo
    JOIN Equipo e_visitante ON p.ID_Equipo_Visitante = e_visitante.ID_Equipo
    WHERE r.ID_Partido = p_partido_id;

    RETURN 'Partido: ' || v_equipo_local || ' vs ' || v_equipo_visitante ||
           ' | Resultado: ' || v_goles_local || ' - ' || v_goles_visitante ||
           ' | Ganador: ' || v_ganador;
END fn_resultado_partido;
/
