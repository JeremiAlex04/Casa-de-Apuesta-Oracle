![Casa de Apuestas Oracle Banner](assets/banner.jpg)

# Casa de Apuestas Deportivas — Oracle PL/SQL y Panel Analítico

## Objetivo del Proyecto

Este proyecto diseña e implementa un sistema relacional completo en **Oracle SQL y PL/SQL** para gestionar el ciclo operativo de una casa de apuestas deportivas de fútbol, complementado con un **dashboard analítico interactivo** centrado en las acciones reales de los usuarios (apuestas, exposición activa, saldos y flujo financiero).

El objetivo principal es integrar en un solo repositorio:
1. **Modelado relacional normalizado** de entidades deportivas y financieras (10 tablas, claves foráneas, restricciones `CHECK`/`UNIQUE` e índices).
2. **Lógica de negocio en PL/SQL** para validar saldos, calcular retornos potenciales, consultar historiales y mantener usuarios/apuestas.
3. **Explotación analítica real** mediante consultas SQL y un panel web offline (`05_dashboard/`) construido directamente sobre los registros de `02_datos/01_datos_iniciales.sql`, sin datos inventados.

---

## Resumen de Datos Reales del Proyecto

Todos los indicadores y diagramas de este documento provienen exclusivamente de `02_datos/01_datos_iniciales.sql` (montos expresados en **soles — S/**):

| Tabla / Dimensión | Registros | Detalle verificado |
| --- | ---: | --- |
| `Usuario` | 200 | Registros de `2024-01` a `2025-09` · Saldo total: `S/ 598,980.95` (prom. `S/ 2,994.90`) |
| `Apuesta` | 131 | `91` ganadas, `25` activas, `15` perdidas · Total apostado: `S/ 9,425.00` · Exposición activa: `S/ 7,223.25` |
| `Transacciones` | 148 | `44` apuestas, `44` ganancias, `30` depósitos, `10` bonos, `10` retiros, `10` comisiones |
| `Partido` / `Resultado` | 180 / 160 | `160` partidos finalizados con resultado y `20` partidos programados |
| `Liga` / `Equipo` / `Jugador` | 20 / 100 / 190 | `8` ligas concentran las 131 apuestas · `20` países registrados |
| `Modalidad` | 20 | `15` modalidades utilizadas en apuestas reales (líder: *Resultado Final* con 101) |

> **Hallazgo real de activación:** de los `200` usuarios registrados, **`20` usuarios (10%)** concentran las `131` apuestas y las `148` transacciones; los otros `180` mantienen cuenta y saldo sin actividad.

---

## Estructura de Carpetas

```text
Casa-de-Apuesta-Oracle/
├── assets/
│   └── banner.jpg                     Banner principal del repositorio
├── 01_estructura/
│   └── 01_tablas.sql                  DDL: 10 tablas, PK, FK, CHECK, índices y comentarios
├── 02_datos/
│   └── 01_datos_iniciales.sql         DML: carga inicial verificada de las 10 tablas
├── 03_programacion/
│   ├── 01_funciones.sql               5 funciones PL/SQL de cálculo y consulta
│   └── 02_procedimientos.sql          Secuencia Usuario_SEQ y 5 procedimientos CRUD
├── 04_consultas/
│   ├── 01_consultas_simples.sql       12 consultas de reportes básicos
│   ├── 02_consultas_compuestas.sql    11 consultas analíticas con JOIN y agregación
│   └── 03_ejemplos_pl_sql.sql         Bloques de prueba para funciones y procedimientos
├── 05_dashboard/
│   ├── index.html                     Panel analítico de 4 vistas (Resumen, Apuestas, Usuarios, Finanzas)
│   ├── css/styles.css                 Estilos de consola oscura responsive e impresión PDF
│   └── js/
│       ├── data.js                    Datos extraídos 1:1 desde 01_datos_iniciales.sql
│       ├── charts.js                  Gráficos SVG interactivos (dona, barras, divergentes, dispersión)
│       └── app.js                     Filtros globales, KPIs, tablas y modal de detalle de usuario
└── README.md                          Documentación general y diagramas del proyecto
```

---

## Diagramas del Sistema y de Datos Reales

### 1. Modelo Entidad-Relación (`erDiagram`)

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

### 2. Arquitectura y Flujo del Proyecto (`flowchart`)

```mermaid
flowchart LR
    A["01_estructura/01_tablas.sql (10 tablas e índices)"] --> B["02_datos/01_datos_iniciales.sql (200 usuarios, 131 apuestas, 148 movs)"]
    B --> C["03_programacion (5 funciones y 5 procedimientos PL/SQL)"]
    B --> D["04_consultas (23 reportes SQL simples y compuestos)"]
    B --> E["05_dashboard/js/data.js (Extracción 1:1 en JSON/JS)"]
    E --> F["05_dashboard/index.html (Panel interactivo en S/)"]
```

### 3. Secuencia de Validación y Registro de Apuesta (`sequenceDiagram`)

```mermaid
sequenceDiagram
    participant U as "Usuario"
    participant PL as "PL/SQL (Funciones y Procedimientos)"
    participant DB as "Oracle DB (Tablas)"

    U->>PL: "fn_validar_apuesta(ID_Usuario, Monto)"
    PL->>DB: "SELECT Saldo FROM Usuario"
    DB-->>PL: "Saldo disponible"
    PL-->>U: "Apuesta Válida / Saldo Insuficiente"
    U->>PL: "fn_calcular_ganancia_potencial(Monto, Cuota)"
    PL-->>U: "Ganancia_Potencial = Monto * Cuota"
    U->>DB: "INSERT INTO Apuesta (Estado = ACTIVA)"
    U->>DB: "INSERT INTO Transacciones (Tipo = APUESTA)"
    U->>PL: "fn_historial_apuestas_usuario(ID_Usuario)"
    PL->>DB: "SELECT Apuesta JOIN Partido (GANADA / PERDIDA)"
    DB-->>PL: "Registros resueltos"
    PL-->>U: "Historial formateado del usuario"
```

### 4. Ciclo de Vida de Partidos y Apuestas (`stateDiagram-v2`)

```mermaid
stateDiagram-v2
    state "Ciclo de Apuesta (131 registros)" as ApuestaFlow {
        [*] --> ACTIVA : "25 apuestas abiertas (S/ 2,205)"
        ACTIVA --> GANADA : "91 apuestas acertadas (S/ 6,375)"
        ACTIVA --> PERDIDA : "15 apuestas no acertadas (S/ 845)"
        GANADA --> [*]
        PERDIDA --> [*]
    }

    state "Ciclo de Partido (180 registros)" as PartidoFlow {
        [*] --> PROGRAMADO : "20 encuentros futuros"
        PROGRAMADO --> FINALIZADO : "160 encuentros con Resultado"
        FINALIZADO --> [*]
    }
```

### 5. Distribución de Apuestas, Activación y Modalidades (`pie`)

```mermaid
pie showData
    title "Estado de Apuestas (Total: 131)"
    "Ganada" : 91
    "Activa" : 25
    "Perdida" : 15
```

```mermaid
pie showData
    title "Activación de Usuarios (Total: 200)"
    "Activos con apuestas y movimientos" : 20
    "Registrados sin apuestas" : 180
```

```mermaid
pie showData
    title "Modalidades Utilizadas en Apuestas (Total: 131)"
    "Resultado Final" : 101
    "Múltiple" : 5
    "Más/Menos Goles" : 5
    "En Vivo" : 4
    "Otras 11 modalidades" : 16
```

### 6. Volumen Apostado por Liga y Evolución Mensual (`xychart-beta`)

```mermaid
xychart-beta
    title "Monto Apostado por Liga (S/)"
    x-axis ["La Liga", "Premier", "Bundesliga", "Serie A", "MLS", "Ligue 1", "Argentina", "Brasileirao"]
    y-axis "Soles (S/)" 0 --> 2000
    bar [1890, 1625, 1325, 1120, 955, 915, 820, 775]
```

```mermaid
xychart-beta
    title "Evolución Mensual del Monto Apostado (S/)"
    x-axis ["2024-01", "2024-02", "2024-03", "2024-04", "2024-08", "2024-09", "2025-01"]
    y-axis "Soles (S/)" 0 --> 3500
    bar [370, 910, 495, 775, 3285, 1385, 2205]
    line [370, 910, 495, 775, 3285, 1385, 2205]
```

```mermaid
xychart-beta
    title "Cantidad de Transacciones por Tipo (Total: 148)"
    x-axis ["Apuesta", "Ganancia", "Deposito", "Bono", "Retiro", "Comision"]
    y-axis "Movimientos" 0 --> 50
    bar [44, 44, 30, 10, 10, 10]
```

#### Resumen de Flujo Financiero Real (`Transacciones`)

| Tipo de Transacción | Movimientos | Monto Acumulado (S/) | Dirección |
| --- | ---: | ---: | --- |
| `DEPOSITO` | 30 | `+S/ 63,850.00` | Entrada |
| `GANANCIA` | 44 | `+S/ 6,298.50` | Entrada |
| `BONO` | 10 | `+S/ 795.00` | Entrada |
| `COMISION` | 10 | `-S/ 53.50` | Salida |
| `APUESTA` | 44 | `-S/ 3,030.00` | Salida |
| `RETIRO` | 10 | `-S/ 5,350.00` | Salida |

---

## Lógica de Negocio PL/SQL (`03_programacion/`)

| Objeto | Tipo | Propósito |
| --- | --- | --- |
| `fn_calcular_ganancia_potencial` | Función | Calcula `p_monto * p_cuota`. |
| `fn_saldo_usuario` | Función | Devuelve nombre completo y saldo actual del usuario. |
| `fn_validar_apuesta` | Función | Verifica si el saldo cubre el monto (`Apuesta Válida` vs `Saldo Insuficiente`). |
| `fn_historial_apuestas_usuario` | Función | Lista apuestas resueltas (`GANADA` / `PERDIDA`) ordenadas por fecha. |
| `fn_resultado_partido` | Función | Retorna marcador y equipo ganador de un partido finalizado. |
| `Insertar_Usuario` | Procedimiento | Inserta usuario usando `Usuario_SEQ` validando unicidad de correo. |
| `Actualizar_Usuario` | Procedimiento | Actualiza datos personales y saldo de un usuario. |
| `Eliminar_Usuario` | Procedimiento | Elimina un usuario por `ID_Usuario`. |
| `Actualizar_Saldo_Usuario` | Procedimiento | Actualiza saldo rechazando valores negativos. |
| `Eliminar_Apuesta` | Procedimiento | Elimina una apuesta específica por `ID_Apuesta`. |

---

## Instalación y Ejecución

### 1. Base de datos Oracle (SQL*Plus, SQL Developer u Oracle APEX)
Ejecutar los scripts en orden numérico:
1. `01_estructura/01_tablas.sql`
2. `02_datos/01_datos_iniciales.sql`
3. `03_programacion/01_funciones.sql` y `03_programacion/02_procedimientos.sql`
4. `04_consultas/01_consultas_simples.sql`, `04_consultas/02_consultas_compuestas.sql` y `04_consultas/03_ejemplos_pl_sql.sql`

### 2. Panel analítico local (PowerShell)
```powershell
Start-Process "d:\Proyectos\Casa-de-Apuesta-Oracle\05_dashboard\index.html"
```
