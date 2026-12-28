# Documentación Analítica, Diagramas y PL/SQL

> Volver al documento principal: **[README.md](README.md)**

Este documento complementa el README principal con el análisis de los datos reales contenidos en `02_datos/01_datos_iniciales.sql`, los diagramas operativos y estadísticos del sistema y el catálogo de objetos PL/SQL implementados en `03_programacion/`. Todos los valores monetarios se expresan en **soles (`S/`)** y corresponden exactamente a los registros del SQL, sin datos ficticios.

---

## Resumen de Datos Reales del Proyecto

| Tabla / Dimensión | Registros | Detalle verificado |
| --- | ---: | --- |
| `Usuario` | 200 | Registros de `2024-01` a `2025-09` · Saldo total: `S/ 598,980.95` (prom. `S/ 2,994.90`) |
| `Apuesta` | 131 | `91` ganadas, `25` activas, `15` perdidas · Total apostado: `S/ 9,425.00` · Exposición activa: `S/ 7,223.25` |
| `Transacciones` | 148 | `44` apuestas, `44` ganancias, `30` depósitos, `10` bonos, `10` retiros, `10` comisiones |
| `Partido` / `Resultado` | 180 / 160 | `160` partidos finalizados con resultado y `20` partidos programados |
| `Liga` / `Equipo` / `Jugador` | 20 / 100 / 190 | `8` ligas concentran las 131 apuestas · `20` países registrados |
| `Modalidad` | 20 | `15` modalidades utilizadas en apuestas reales (líder: *Resultado Final* con 101) |

> **Hallazgo real de activación:** de los `200` usuarios registrados, **`20` usuarios (10%)** concentran las `131` apuestas y las `148` transacciones; los otros `180` mantienen cuenta y saldo sin movimientos.

---

## Diagramas del Sistema

### 1. Arquitectura y Flujo de Datos (`flowchart`)

```mermaid
flowchart LR
    A["01_estructura/01_tablas.sql (10 tablas e índices)"] --> B["02_datos/01_datos_iniciales.sql (200 usuarios, 131 apuestas, 148 movs)"]
    B --> C["03_programacion (5 funciones y 5 procedimientos PL/SQL)"]
    B --> D["04_consultas (23 reportes SQL simples y compuestos)"]
    B --> E["05_dashboard/js/data.js (Extracción 1:1 en JSON/JS)"]
    E --> F["05_dashboard/index.html (Panel interactivo en S/)"]
```

### 2. Secuencia de Validación y Registro de Apuesta (`sequenceDiagram`)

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

### 3. Ciclo de Vida de Apuestas y Partidos (`stateDiagram-v2`)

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

---

## Gráficos Estadísticos con Datos Reales

### 4. Distribución de Apuestas, Activación y Modalidades (`pie`)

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

### 5. Volumen por Liga, Evolución Mensual y Transacciones (`xychart-beta`)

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

#### Detalle del Flujo Financiero Real (`Transacciones`)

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

## Vistas del Dashboard Interactivo (`05_dashboard/`)

- **Resumen:** KPIs globales (`Total apostado`, `Exposición activa`, `Usuarios activos`, `Flujo neto`), estado de apuestas, flujo financiero, evolución mensual y volumen por liga.
- **Apuestas y Riesgo:** Modalidades preferidas (con filtro para excluir *Resultado Final*), dispersión `Monto vs. Cuota` por estado, apuestas por liga y rangos de cuota.
- **Usuarios y Saldos:** Barra de activación (`20` activos vs `180` sin apuestas), distribución de saldos, captación mensual (`2024-01` a `2025-09`) y ranking interactivo con modal de historial por usuario.
- **Flujo Financiero:** Barras divergentes de entradas vs. salidas, transacciones por mes y tabla filtrable de movimientos.
