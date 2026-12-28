![Casa de Apuestas Oracle Banner](assets/banner.jpg)

# Casa de Apuestas Deportivas — Oracle PL/SQL

## Objetivo

Diseñar e implementar una base de datos relacional en **Oracle SQL y PL/SQL** para gestionar la operación de una casa de apuestas deportivas de fútbol, junto con un **panel analítico interactivo** centrado en las acciones reales de los usuarios (apuestas, exposición activa, saldos y flujo financiero en soles `S/`).

## Descripción

El proyecto cubre el ciclo completo de una casa de apuestas deportivas desde la definición del esquema hasta la visualización de datos:

- **Catálogo deportivo:** gestión de países, ligas, equipos, jugadores, partidos programados/finalizados y resultados oficiales.
- **Operación del usuario:** registro de usuarios, control de saldo, registro de apuestas por modalidad/cuota e historial de transacciones financieras.
- **Lógica de negocio en PL/SQL:** funciones de validación de saldo, cálculo de ganancia potencial, consulta de historiales y procedimientos CRUD.
- **Analítica real sin datos ficticios:** reportes SQL y un dashboard web offline (`05_dashboard/`) construido directamente sobre los registros de `02_datos/01_datos_iniciales.sql`.

> Para consultar las métricas detalladas, diagramas de flujo, secuencia, estados, gráficos de datos reales y el catálogo PL/SQL completo, revisa la documentación complementaria en **[README_ANALITICA.md](README_ANALITICA.md)**.

---

## Estructura del Proyecto

```text
Casa-de-Apuesta-Oracle/
├── assets/
│   └── banner.jpg                     Banner rectangular del repositorio
├── 01_estructura/
│   └── 01_tablas.sql                  DDL: 10 tablas, PK, FK, CHECK, índices y comentarios
├── 02_datos/
│   └── 01_datos_iniciales.sql         DML: carga inicial de datos (200 usuarios, 131 apuestas, 148 movs)
├── 03_programacion/
│   ├── 01_funciones.sql               5 funciones PL/SQL de cálculo y consulta
│   └── 02_procedimientos.sql          Secuencia Usuario_SEQ y 5 procedimientos CRUD
├── 04_consultas/
│   ├── 01_consultas_simples.sql       12 consultas básicas de una tabla
│   ├── 02_consultas_compuestas.sql    11 consultas analíticas con JOIN y agrupación
│   └── 03_ejemplos_pl_sql.sql         Invocaciones de prueba de funciones y procedimientos
├── 05_dashboard/
│   ├── index.html                     Panel analítico de 4 vistas en soles (S/)
│   ├── css/styles.css                 Estilos de consola oscura responsive e impresión PDF
│   └── js/
│       ├── data.js                    Datos extraídos 1:1 desde 01_datos_iniciales.sql
│       ├── charts.js                  Gráficos SVG interactivos
│       └── app.js                     Filtros globales, KPIs, tablas y modal por usuario
├── README.md                          Resumen principal, estructura, modelo relacional e instalación
└── README_ANALITICA.md                Documentación analítica, diagramas y catálogo PL/SQL
```

---

## Modelo Relacional

```mermaid
erDiagram
    PAIS ||--o{ EQUIPO : "alberga"
    LIGA ||--o{ EQUIPO : "agrupa"
    LIGA ||--o{ PARTIDO : "organiza"
    EQUIPO ||--o{ JUGADOR : "registra"
    EQUIPO ||--o{ PARTIDO : "juega_como_local"
    EQUIPO ||--o{ PARTIDO : "juega_como_visitante"
    PARTIDO ||--o| RESULTADO : "genera"
    PARTIDO ||--o{ APUESTA : "recibe"
    USUARIO ||--o{ APUESTA : "realiza"
    MODALIDAD ||--o{ APUESTA : "clasifica"
    USUARIO ||--o{ TRANSACCIONES : "ejecuta"
    APUESTA ||--o{ TRANSACCIONES : "origina"

    PAIS {
        NUMBER ID_Pais PK
        VARCHAR2 Nombre
        VARCHAR2 Continente
    }
    LIGA {
        NUMBER ID_Liga PK
        VARCHAR2 Nombre
        VARCHAR2 Temporada
        VARCHAR2 Nivel
    }
    EQUIPO {
        NUMBER ID_Equipo PK
        VARCHAR2 Nombre_Equipo
        NUMBER Cantidad_Jugadores
        NUMBER ID_Liga FK
        NUMBER ID_Pais FK
    }
    JUGADOR {
        NUMBER ID_Jugador PK
        VARCHAR2 Nombre_Jugador
        VARCHAR2 Apellido_Jugador
        VARCHAR2 Posicion_Jugador
        NUMBER ID_Equipo FK
    }
    PARTIDO {
        NUMBER ID_Partido PK
        DATE Fecha_Partido
        VARCHAR2 Estado
        NUMBER ID_Liga FK
        NUMBER ID_Equipo_Local FK
        NUMBER ID_Equipo_Visitante FK
    }
    RESULTADO {
        NUMBER ID_Resultado PK
        NUMBER Goles_Local
        NUMBER Goles_Visitante
        VARCHAR2 Equipo_Ganador
        NUMBER ID_Partido FK
    }
    USUARIO {
        NUMBER ID_Usuario PK
        VARCHAR2 Nombre
        VARCHAR2 Apellido
        VARCHAR2 Correo
        DATE Fecha_Registro
        NUMBER Saldo
    }
    MODALIDAD {
        NUMBER ID_Modalidad PK
        VARCHAR2 Tipo_Modalidad
        VARCHAR2 Descr_Modalidad
    }
    APUESTA {
        NUMBER ID_Apuesta PK
        DATE Fecha_Apuesta
        NUMBER Monto
        VARCHAR2 Estado
        NUMBER Cuota
        NUMBER Ganancia_Potencial
        NUMBER ID_Usuario FK
        NUMBER ID_Partido FK
        NUMBER ID_Modalidad FK
    }
    TRANSACCIONES {
        NUMBER ID_Transaccion PK
        VARCHAR2 Tipo_Transac
        NUMBER Monto_Transac
        TIMESTAMP Fecha_Hora
        NUMBER ID_Usuario FK
        NUMBER ID_Apuesta FK
    }
```

---

## Instalación y Ejecución

### Requisitos
- **Oracle Database** (XE, 19c, 21c) u **Oracle APEX** / SQL Developer.
- Navegador web moderno para abrir el panel analítico local (sin servidor ni dependencias externas).

### 1. Ejecutar scripts en Oracle (en orden)
1. `01_estructura/01_tablas.sql` — crea tablas, restricciones e índices.
2. `02_datos/01_datos_iniciales.sql` — carga los datos reales de muestra.
3. `03_programacion/01_funciones.sql` y `03_programacion/02_procedimientos.sql` — compila funciones, secuencia y procedimientos PL/SQL.
4. `04_consultas/01_consultas_simples.sql`, `04_consultas/02_consultas_compuestas.sql` y `04_consultas/03_ejemplos_pl_sql.sql` — ejecuta reportes y pruebas.

### 2. Abrir el dashboard analítico (PowerShell)
```powershell
Start-Process "d:\Proyectos\Casa-de-Apuesta-Oracle\05_dashboard\index.html"
```
