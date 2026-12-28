-- ============================================================================
-- MÓDULO: 03_programacion / 02_procedimientos
-- DESCRIPCIÓN: Secuencia y procedimientos PL/SQL de mantenimiento de usuarios y apuestas.
-- AUTOR: Jeremi Alexander Olivares Chavez
-- VERSIÓN: 1.0
-- ============================================================================

CREATE SEQUENCE Usuario_SEQ
START WITH 1
INCREMENT BY 1
NOCACHE;

-- 1) Crear un nuevo usuario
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

-- 2) Actualizar un usuario existente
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

-- 3) Eliminar un usuario por ID
CREATE OR REPLACE PROCEDURE Eliminar_Usuario (
    p_id_usuario IN NUMBER
) AS
BEGIN
    DELETE FROM Usuario WHERE ID_Usuario = p_id_usuario;
    COMMIT;
    RAISE_APPLICATION_ERROR(-20009, 'Usuario eliminado correctamente.');
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20010, 'Error: ' || SQLERRM);
        ROLLBACK;
END Eliminar_Usuario;
/

-- 4) Actualizar el saldo de un usuario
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

-- 5) Eliminar una apuesta
CREATE OR REPLACE PROCEDURE Eliminar_Apuesta(
    p_id_apuesta IN NUMBER
) IS
BEGIN
    DELETE FROM Apuesta
    WHERE ID_Apuesta = p_id_apuesta;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Apuesta eliminada con éxito.');
END;
/
