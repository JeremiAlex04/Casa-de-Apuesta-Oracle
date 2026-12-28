-- ============================================================================
-- MÓDULO: 01_estructura / 01_tablas
-- DESCRIPCIÓN: Creación de tablas, índices y comentarios del esquema de la casa de apuestas.
-- AUTOR: Jeremi Alexander Olivares Chavez
-- VERSIÓN: 1.0
-- ============================================================================

-- Tabla Pais
CREATE TABLE Pais(
    ID_Pais NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(100) NOT NULL,
    Continente VARCHAR2(50) NOT NULL
);

-- Tabla Liga
CREATE TABLE Liga(
    ID_Liga NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(100) NOT NULL,
    Temporada VARCHAR2(20) NOT NULL,
    Nivel VARCHAR2(20)
);

-- Tabla Equipo
CREATE TABLE Equipo(
    ID_Equipo NUMBER(10) PRIMARY KEY,
    Nombre_Equipo VARCHAR2(100) NOT NULL,
    Cantidad_Jugadores NUMBER(3) DEFAULT 0,
    Ciudad_Sede VARCHAR2(100),
    Año_Fundacion NUMBER(4),
    ID_Liga NUMBER(10) NOT NULL,
    ID_Pais NUMBER(10) NOT NULL,
    CONSTRAINT FK_Equipo_Liga FOREIGN KEY (ID_Liga) REFERENCES Liga(ID_Liga),
    CONSTRAINT FK_Equipo_Pais FOREIGN KEY (ID_Pais) REFERENCES Pais(ID_Pais)
);

-- Tabla Jugador
CREATE TABLE Jugador(
    ID_Jugador NUMBER(10) PRIMARY KEY,
    Nombre_Jugador VARCHAR2(100) NOT NULL,
    Apellido_Jugador VARCHAR2(100) NOT NULL,
    Posicion_Jugador VARCHAR2(50),
    Fecha_Nacimiento DATE,
    Nacionalidad VARCHAR2(50),
    ID_Equipo NUMBER(10),
    CONSTRAINT FK_Jugador_Equipo FOREIGN KEY (ID_Equipo) REFERENCES Equipo(ID_Equipo)
);

-- Tabla Partido
CREATE TABLE Partido(
    ID_Partido NUMBER(10) PRIMARY KEY,
    Fecha_Partido DATE NOT NULL,
    Jornada NUMBER(3),
    Estado VARCHAR2(50) DEFAULT 'PROGRAMADO',
    Tipo_Partido VARCHAR2(50), -- Renombrado de Tipo_Equipo
    Hora_Partido VARCHAR2(8), -- Formato HH24:MI:SS
    ID_Liga NUMBER(10) NOT NULL,
    ID_Equipo_Local NUMBER(10) NOT NULL,
    ID_Equipo_Visitante NUMBER(10) NOT NULL,
    CONSTRAINT FK_Partido_Liga FOREIGN KEY (ID_Liga) REFERENCES Liga(ID_Liga),
    CONSTRAINT FK_Partido_Local FOREIGN KEY (ID_Equipo_Local) REFERENCES Equipo(ID_Equipo),
    CONSTRAINT FK_Partido_Visitante FOREIGN KEY (ID_Equipo_Visitante) REFERENCES Equipo(ID_Equipo),
    CONSTRAINT CHK_Equipos_Diferentes CHECK (ID_Equipo_Local != ID_Equipo_Visitante)
);

-- Tabla Estadistica (renombrada a Resultado para mayor claridad)
CREATE TABLE Resultado(
    ID_Resultado NUMBER(10) PRIMARY KEY,
    Goles_Local NUMBER(2) DEFAULT 0,
    Goles_Visitante NUMBER(2) DEFAULT 0,
    Equipo_Ganador VARCHAR2(100),
    Tarjetas_Amarillas NUMBER(2) DEFAULT 0,
    Tarjetas_Rojas NUMBER(2) DEFAULT 0,
    ID_Partido NUMBER(10) NOT NULL,
    CONSTRAINT FK_Resultado_Partido FOREIGN KEY (ID_Partido) REFERENCES Partido(ID_Partido),
    CONSTRAINT UK_Resultado_Partido UNIQUE (ID_Partido)
);

-- Tabla Usuario
CREATE TABLE Usuario(
    ID_Usuario NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(100) NOT NULL,
    Apellido VARCHAR2(100) NOT NULL,
    Correo VARCHAR2(100) NOT NULL,
    Fecha_Registro DATE DEFAULT SYSDATE,
    Saldo NUMBER(10,2) DEFAULT 0.00,
    CONSTRAINT UK_Usuario_Correo UNIQUE (Correo),
    CONSTRAINT CHK_Saldo_Positivo CHECK (Saldo >= 0)
);

-- Tabla Modalidad
CREATE TABLE Modalidad(
    ID_Modalidad NUMBER(10) PRIMARY KEY,
    Tipo_Modalidad VARCHAR2(50) NOT NULL,
    Descr_Modalidad VARCHAR2(255)
);

-- Tabla Apuesta
CREATE TABLE Apuesta(
    ID_Apuesta NUMBER(10) PRIMARY KEY,
    Fecha_Apuesta DATE DEFAULT SYSDATE,
    Monto NUMBER(10,2) NOT NULL,
    Estado VARCHAR2(50) DEFAULT 'ACTIVA',
    Prediccion VARCHAR2(100), -- Qué está apostando el usuario
    Cuota NUMBER(5,2), -- Cuota de la apuesta
    Ganancia_Potencial NUMBER(10,2), -- Monto * Cuota
    ID_Usuario NUMBER(10) NOT NULL,
    ID_Partido NUMBER(10) NOT NULL,
    ID_Modalidad NUMBER(10) NOT NULL,
    CONSTRAINT FK_Apuesta_Usuario FOREIGN KEY (ID_Usuario) REFERENCES Usuario(ID_Usuario),
    CONSTRAINT FK_Apuesta_Partido FOREIGN KEY (ID_Partido) REFERENCES Partido(ID_Partido),
    CONSTRAINT FK_Apuesta_Modalidad FOREIGN KEY (ID_Modalidad) REFERENCES Modalidad(ID_Modalidad),
    CONSTRAINT CHK_Monto_Positivo CHECK (Monto > 0),
    CONSTRAINT CHK_Cuota_Positiva CHECK (Cuota > 0)
);

-- Tabla Transacciones
CREATE TABLE Transacciones(
    ID_Transaccion NUMBER(10) PRIMARY KEY,
    Tipo_Transac VARCHAR2(50) NOT NULL,
    Monto_Transac NUMBER(10,2) NOT NULL,
    Fecha_Hora TIMESTAMP DEFAULT SYSTIMESTAMP,
    Descripcion VARCHAR2(255),
    ID_Usuario NUMBER(10) NOT NULL,
    ID_Apuesta NUMBER(10), -- Referencia opcional a apuesta relacionada
    CONSTRAINT FK_Transacciones_Usuario FOREIGN KEY (ID_Usuario) REFERENCES Usuario(ID_Usuario),
    CONSTRAINT FK_Transacciones_Apuesta FOREIGN KEY (ID_Apuesta) REFERENCES Apuesta(ID_Apuesta)
);

-- Índices para optimizar consultas en Power BI
CREATE INDEX IDX_Jugador_Equipo ON Jugador(ID_Equipo);
CREATE INDEX IDX_Partido_Liga ON Partido(ID_Liga);
CREATE INDEX IDX_Partido_Fecha ON Partido(Fecha_Partido);
CREATE INDEX IDX_Apuesta_Usuario ON Apuesta(ID_Usuario);
CREATE INDEX IDX_Apuesta_Partido ON Apuesta(ID_Partido);
CREATE INDEX IDX_Transacciones_Usuario ON Transacciones(ID_Usuario);
CREATE INDEX IDX_Transacciones_Fecha ON Transacciones(Fecha_Hora);

-- Comentarios para documentación
COMMENT ON TABLE Pais IS 'Catálogo de países';
COMMENT ON TABLE Liga IS 'Catálogo de ligas deportivas';
COMMENT ON TABLE Equipo IS 'Equipos deportivos por liga';
COMMENT ON TABLE Jugador IS 'Jugadores por equipo';
COMMENT ON TABLE Partido IS 'Partidos programados y jugados';
COMMENT ON TABLE Resultado IS 'Resultados de los partidos';
COMMENT ON TABLE Usuario IS 'Usuarios del sistema de apuestas';
COMMENT ON TABLE Modalidad IS 'Tipos de apuestas disponibles';
COMMENT ON TABLE Apuesta IS 'Apuestas realizadas por usuarios';
COMMENT ON TABLE Transacciones IS 'Historial de transacciones financieras';
