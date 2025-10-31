-------------------------------------
---- FUNCIONES  Y PROCEDIMIENTOS ----
-------------------------------------
---- FUNCIONES (5) ------------------

--1)calcular las ganancias potenciales de una apuesta
CREATE OR REPLACE FUNCTION fn_calcular_ganancia_potencial(
    p_monto IN NUMBER, 
    p_cuota IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN p_monto * p_cuota;
END fn_calcular_ganancia_potencial;

SELECT fn_calcular_ganancia_potencial(20, 8.5) FROM DUAL;

--- 2)Obtener el saldo actual de un usuario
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

SELECT * FROM usuario;

SELECT fn_saldo_usuario(3619506) FROM DUAL;



--3)Verificar si una apuesta es válida según el saldo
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

SELECT fn_validar_apuesta(3619506, 50) FROM DUAL;


--4) Historial de apuestas de un usuario en especifico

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

SELECT fn_historial_apuestas_usuario(6948258) FROM DUAL;

SELECT * FROM Apuesta;

--5)Obtener el resultado final de partido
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

SELECT fn_resultado_partido(86532020) FROM DUAL;

SELECT * FROM partido;

---- PROCEDIMIENTOS (5) ------------------
-- Secuencia para generar IDs
CREATE SEQUENCE Usuario_SEQ
START WITH 1
INCREMENT BY 1
NOCACHE;

--1)Crear un nuevo Usuario
CREATE OR REPLACE PROCEDURE Insertar_Usuario (
    p_nombre IN VARCHAR2, 
    p_apellido IN VARCHAR2, 
    p_correo IN VARCHAR2, 
    p_saldo IN NUMBER
) AS
BEGIN
    DECLARE
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM Usuario
        WHERE Correo = p_correo;
        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'El correo ya está registrado. Por favor, usa otro correo.');
        ELSE
            INSERT INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo)
            VALUES (Usuario_SEQ.NEXTVAL, p_nombre, p_apellido, p_correo, SYSDATE, p_saldo);
            COMMIT;
            RAISE_APPLICATION_ERROR(-20002, 'Usuario insertado correctamente.');
        END IF;
    END;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20003, 'Error: ' || SQLERRM);
        ROLLBACK; 
END Insertar_Usuario;
/

EXEC Insertar_Usuario('Juan', 'Chavez', 'jan.chav@email.com', 100.00);

SELECT * FROM usuario;

--2)Actualizar un Usuario existente

CREATE OR REPLACE PROCEDURE Actualizar_Usuario (
    p_id_usuario IN NUMBER, 
    p_nombre IN VARCHAR2, 
    p_apellido IN VARCHAR2, 
    p_correo IN VARCHAR2, 
    p_saldo IN NUMBER
) AS
BEGIN
    UPDATE Usuario
    SET Nombre = p_nombre, Apellido = p_apellido, Correo = p_correo, Saldo = p_saldo
    WHERE ID_Usuario = p_id_usuario;
    COMMIT;  
    RAISE_APPLICATION_ERROR(-20007, 'Usuario actualizado correctamente.');
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20008, 'Error: ' || SQLERRM);
        ROLLBACK; 
END Actualizar_Usuario;
/

SELECT * FROM usuario;

EXEC Actualizar_Usuario(10, 'Carlos', 'González', 'cr.go@email.com', 150.00);


--3)Eliminar Usuario
CREATE OR REPLACE PROCEDURE Eliminar_Usuario (
    p_id_usuario IN NUMBER
) AS
BEGIN
    -- Eliminar un usuario por ID
    DELETE FROM Usuario WHERE ID_Usuario = p_id_usuario;
    COMMIT;  -- Confirmar la eliminación
    RAISE_APPLICATION_ERROR(-20009, 'Usuario eliminado correctamente.');
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20010, 'Error: ' || SQLERRM);
        ROLLBACK;  -- Revertir en caso de error
END Eliminar_Usuario;
/

EXEC Eliminar_Usuario(1);

SELECT * FROM usuario;


--4)Actualizar saldo de usuario
CREATE OR REPLACE PROCEDURE Actualizar_Saldo_Usuario (
    p_id_usuario IN NUMBER, 
    p_nuevo_saldo IN NUMBER 
) AS
BEGIN
    IF p_nuevo_saldo < 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'El saldo no puede ser negativo.');
    ELSE
        UPDATE Usuario
        SET Saldo = p_nuevo_saldo
        WHERE ID_Usuario = p_id_usuario;
        COMMIT;
        RAISE_APPLICATION_ERROR(-20012, 'Saldo actualizado correctamente para el usuario con ID ' || p_id_usuario || '.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20013, 'Error: ' || SQLERRM);
        ROLLBACK; 
END Actualizar_Saldo_Usuario;
/

EXEC Actualizar_Saldo_Usuario(4728616, 200.00);

SELECT * FROM usuario;



--5)Eliminar una apuesta
CREATE OR REPLACE PROCEDURE Eliminar_Apuesta(
    p_id_apuesta IN NUMBER
) IS
BEGIN
    DELETE FROM Apuesta
    WHERE ID_Apuesta = p_id_apuesta;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Apuesta eliminada con éxito.');
END;

BEGIN
    Eliminar_Apuesta(34571302);
END;
/

SELECT * FROM Apuesta;









