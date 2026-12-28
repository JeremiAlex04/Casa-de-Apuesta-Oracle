-- ============================================================================
-- MÓDULO: 04_consultas / 03_ejemplos_pl_sql
-- DESCRIPCIÓN: Invocaciones de prueba para funciones y procedimientos PL/SQL.
-- AUTOR: Jeremi Alexander Olivares Chavez
-- VERSIÓN: 1.0
-- ============================================================================

-- Funciones
SELECT fn_calcular_ganancia_potencial(20, 8.5) FROM DUAL;
SELECT fn_saldo_usuario(3619506) FROM DUAL;
SELECT fn_validar_apuesta(3619506, 50) FROM DUAL;
SELECT fn_historial_apuestas_usuario(6948258) FROM DUAL;
SELECT fn_resultado_partido(86532020) FROM DUAL;

-- Procedimientos
EXEC Insertar_Usuario('Juan', 'Chavez', 'jan.chav@email.com', 100.00);
EXEC Actualizar_Usuario(10, 'Carlos', 'González', 'cr.go@email.com', 150.00);
EXEC Eliminar_Usuario(1);
EXEC Actualizar_Saldo_Usuario(4728616, 200.00);

BEGIN
    Eliminar_Apuesta(34571302);
END;
/
