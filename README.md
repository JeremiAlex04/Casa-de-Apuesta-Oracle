# ⚽ Sistema de Gestión de Casa de Apuestas Deportivas (Oracle PL/SQL)

Este proyecto implementa una base de datos relacional completa para la gestión de una **Casa de Apuestas de Fútbol**. Desarrollado en **Oracle SQL**, el sistema abarca desde la administración de usuarios y transacciones financieras hasta la gestión de ligas, equipos, partidos y la resolución de apuestas mediante lógica programada en PL/SQL.

## 📋 Tabla de Contenidos
- [Descripción del Proyecto](#descripción-del-proyecto)
- [Estructura de la Base de Datos](#estructura-de-la-base-de-datos)
- [Archivos del Repositorio](#archivos-del-repositorio)
- [Funcionalidades y Lógica de Negocio (PL/SQL)](#funcionalidades-y-lógica-de-negocio-plsql)
- [Datos de Muestra](#datos-de-muestra)
- [Instalación y Uso](#instalación-y-uso)
- [Consultas y Reportes](#consultas-y-reportes)

## 📖 Descripción del Proyecto
El sistema permite simular el ciclo de vida completo de una apuesta deportiva. Gestiona entidades geográficas y deportivas (Países, Ligas, Equipos, Jugadores), programa encuentros (Partidos), registra marcadores finales (Resultados) y administra la billetera del usuario (Saldos, Depósitos, Apuestas).

## 🗂 Estructura de la Base de Datos
El modelo relacional consta de las siguientes tablas principales:

### Entidades Deportivas
* **Pais / Liga:** Catálogos geográficos y de competiciones.
* **Equipo:** Clubes asociados a ligas y países.
* **Jugador:** Plantillas de jugadores vinculados a equipos.
* **Partido:** Encuentros programados con fecha, hora y estado (e.g., 'PROGRAMADO', 'FINALIZADO').
* **Resultado:** Marcador final, equipo ganador y estadísticas (tarjetas) de partidos finalizados.

### Entidades de Negocio
* **Usuario:** Información personal, saldo actual y fecha de registro.
* **Modalidad:** Tipos de apuestas disponibles (e.g., "Resultado Final", "Más/Menos Goles", "Goleador").
* **Apuesta:** Registro de predicciones, cuotas, monto apostado y estado ('ACTIVA', 'GANADA', 'PERDIDA').
* **Transacciones:** Historial financiero (Depósitos, Retiros, Pago de Apuestas, Bonos).

## 📂 Archivos del Repositorio

1.  **`ScriptBaseDatos.sql`**:
    * **DDL:** Creación de todas las tablas, claves primarias (PK), foráneas (FK) e índices (e.g., `IDX_Apuesta_Usuario`, `IDX_Partido_Liga`).
    * **DML:** Inserción masiva de datos reales, incluyendo ligas como La Liga, Premier League, Serie A y sus respectivos equipos y jugadores.
2.  **`FuncionesyProcedimientos.sql`**:
    * Contiene la lógica de negocio encapsulada en Funciones y Procedimientos Almacenados (PL/SQL).
3.  **`ConsultasSimplesYCompuestas.sql`**:
    * Scripts de análisis de datos para generar reportes de negocio y estadísticas deportivas, como "Usuarios con saldo mayor a 3000" o "Equipos con más goles".

## ⚙️ Funcionalidades y Lógica de Negocio (PL/SQL)

El sistema utiliza bloques PL/SQL para garantizar la integridad y automatizar cálculos:

### Funciones (`Functions`)
* `fn_calcular_ganancia_potencial`: Calcula el retorno esperado (`p_monto * p_cuota`).
* `fn_saldo_usuario`: Retorna el nombre del usuario concatenado con su saldo actual.
* `fn_validar_apuesta`: Verifica si el usuario tiene saldo suficiente antes de realizar una apuesta ('Apuesta Válida' vs 'Saldo Insuficiente').
* `fn_historial_apuestas_usuario`: Genera un reporte de texto detallado con el historial de apuestas (`GANADA`/`PERDIDA`) de un usuario.
* `fn_resultado_partido`: Devuelve una cadena con el resumen del marcador y ganador de un partido específico.

### Procedimientos (`Procedures`)
* `Insertar_Usuario`: Registra nuevos usuarios usando una secuencia (`Usuario_SEQ`), validando previamente que el correo no exista.
* `Actualizar_Usuario`: Modifica datos personales y saldo de un usuario existente.
* `Eliminar_Usuario`: Borra usuarios por ID.
* `Actualizar_Saldo_Usuario`: Modifica el saldo, lanzando una excepción si el nuevo saldo es negativo.
* `Eliminar_Apuesta`: Elimina una apuesta específica de la base de datos.

## 📊 Datos de Muestra
El script de base de datos incluye una carga masiva de datos para pruebas inmediatas:
* **Ligas:** La Liga, Premier League, Serie A, Bundesliga, Ligue 1, Brasileirão, Liga Argentina, MLS, etc..
* **Equipos:** Real Madrid, FC Barcelona, Manchester City, Boca Juniors, Flamengo, PSG, etc..
* **Jugadores:** Datos detallados (e.g., Karim Benzema, Lionel Messi, Erling Haaland).
* **Historial:** Partidos jugados con resultados detallados (goles, tarjetas) y partidos futuros programados para 2025.

## 🚀 Instalación y Uso

1.  **Requisitos:** Tener instalado Oracle Database (XE, 19c, 21c) o acceso a Oracle Apex.
2.  **Orden de Ejecución:**
    1.  Ejecutar todo el contenido de `ScriptBaseDatos.sql` para crear el esquema y poblar los datos.
    2.  Ejecutar `FuncionesyProcedimientos.sql` para compilar los objetos PL/SQL.
    3.  Usar `ConsultasSimplesYCompuestas.sql` para probar la extracción de datos.

### Ejemplo de uso (PL/SQL):
```sql
-- Verificar si una apuesta de 50 es válida para el usuario 3619506
SELECT fn_validar_apuesta(3619506, 50) FROM DUAL;

-- Calcular ganancia potencial
SELECT fn_calcular_ganancia_potencial(20, 8.5) FROM DUAL;

-- Insertar un usuario mediante procedimiento
EXEC Insertar_Usuario('Juan', 'Perez', 'juan.perez@email.com', 100.00);
