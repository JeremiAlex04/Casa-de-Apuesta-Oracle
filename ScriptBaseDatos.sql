-- PROYECTO: CASA DE APUESTAS DE UN SOLO DEPORTE(FUTBOL) - ORACLE
-- CREACION DE LAS TABLAS

-- CREATE DATABASE casadeapuestas;
-- USE casadeapuestas;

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


--REGISTROS PARA CADA TABLA
--Insercion a las siguientes tablas 

--Pais
INSERT ALL
INTO Pais (ID_Pais, Nombre, Continente) VALUES (15743, 'España', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (28901, 'Inglaterra', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (39287, 'Italia', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (47562, 'Alemania', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (51839, 'Francia', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (63274, 'Portugal', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (78451, 'Países Bajos', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (82967, 'Bélgica', 'Europa')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (94738, 'Brasil', 'América del Sur')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (16589, 'Argentina', 'América del Sur')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (25847, 'Colombia', 'América del Sur')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (37429, 'Uruguay', 'América del Sur')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (48673, 'Chile', 'América del Sur')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (59281, 'México', 'América del Norte')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (67394, 'Estados Unidos', 'América del Norte')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (73856, 'Canadá', 'América del Norte')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (81247, 'Japón', 'Asia')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (92568, 'Corea del Sur', 'Asia')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (13794, 'Australia', 'Oceanía')
INTO Pais (ID_Pais, Nombre, Continente) VALUES (24861, 'Marruecos', 'África')
SELECT * FROM DUAL;

--Pais
INSERT ALL
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (18745, 'La Liga', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (29863, 'Premier League', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (34571, 'Serie A', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (41298, 'Bundesliga', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (57629, 'Ligue 1', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (63847, 'Primeira Liga', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (75194, 'Eredivisie', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (86532, 'Brasileirão', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (92847, 'Liga Argentina', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (17396, 'MLS', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (28574, 'Liga MX', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (39681, 'J-League', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (45729, 'K-League', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (51863, 'A-League', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (67294, 'Liga Colombiana', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (73518, 'Liga Chilena', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (84692, 'Liga Uruguaya', '2024', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (91375, 'Liga Marroquí', '2024-25', 'Primera')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (16847, 'Segunda División España', '2024-25', 'Segunda')
INTO Liga (ID_Liga, Nombre, Temporada, Nivel) VALUES (27594, 'Championship', '2024-25', 'Segunda')
SELECT * FROM DUAL;

--Equipo
INSERT ALL
-- LA LIGA
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (147859, 'Real Madrid', 28, 'Madrid', 1902, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (259374, 'FC Barcelona', 29, 'Barcelona', 1899, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (368127, 'Atlético Madrid', 26, 'Madrid', 1903, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (471593, 'Athletic Bilbao', 25, 'Bilbao', 1898, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (528467, 'Real Sociedad', 27, 'San Sebastián', 1909, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (634791, 'Sevilla FC', 26, 'Sevilla', 1890, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (748256, 'Valencia CF', 25, 'Valencia', 1919, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (851739, 'Real Betis', 27, 'Sevilla', 1907, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (963482, 'Villarreal CF', 26, 'Villarreal', 1923, 18745, 15743)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (174625, 'Celta de Vigo', 25, 'Vigo', 1923, 18745, 15743)
-- PREMIER LEAGUE
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (285947, 'Manchester City', 29, 'Manchester', 1880, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (397816, 'Arsenal', 28, 'Londres', 1886, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (418572, 'Liverpool', 27, 'Liverpool', 1892, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (526349, 'Chelsea', 26, 'Londres', 1905, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (637428, 'Manchester United', 28, 'Manchester', 1878, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (749583, 'Tottenham', 27, 'Londres', 1882, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (851697, 'Newcastle United', 26, 'Newcastle', 1892, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (962834, 'Aston Villa', 25, 'Birmingham', 1874, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (173946, 'West Ham United', 26, 'Londres', 1895, 29863, 28901)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (284751, 'Brighton', 25, 'Brighton', 1901, 29863, 28901)
-- SERIE A
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (395862, 'Juventus', 28, 'Turín', 1897, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (417539, 'AC Milan', 29, 'Milán', 1899, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (529684, 'Inter Milan', 27, 'Milán', 1908, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (638175, 'Napoli', 26, 'Nápoles', 1926, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (741926, 'AS Roma', 28, 'Roma', 1927, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (853467, 'Lazio', 25, 'Roma', 1900, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (964728, 'Atalanta', 27, 'Bérgamo', 1907, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (175839, 'Fiorentina', 26, 'Florencia', 1926, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (286594, 'Torino', 25, 'Turín', 1906, 34571, 39287)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (397415, 'Bologna', 26, 'Bolonia', 1909, 34571, 39287)
-- BUNDESLIGA
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (518736, 'Bayern Munich', 29, 'Múnich', 1900, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (629847, 'Borussia Dortmund', 28, 'Dortmund', 1909, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738592, 'RB Leipzig', 27, 'Leipzig', 2009, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (847163, 'Bayer Leverkusen', 26, 'Leverkusen', 1904, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (952478, 'Eintracht Frankfurt', 25, 'Frankfurt', 1899, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (164735, 'Borussia M.gladbach', 27, 'Mönchengladbach', 1900, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273846, 'VfL Wolfsburg', 26, 'Wolfsburg', 1945, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384957, 'FC Union Berlin', 25, 'Berlín', 1966, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495168, 'VfB Stuttgart', 28, 'Stuttgart', 1893, 41298, 47562)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516279, 'SC Freiburg', 25, 'Friburgo', 1904, 41298, 47562)
-- LIGUE 1
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627384, 'Paris Saint-Germain', 30, 'París', 1970, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738495, 'Olympique Marseille', 28, 'Marsella', 1899, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849516, 'AS Monaco', 27, 'Mónaco', 1924, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951627, 'Olympique Lyon', 26, 'Lyon', 1950, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162738, 'Lille OSC', 25, 'Lille', 1944, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273849, 'OGC Nice', 27, 'Niza', 1904, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384951, 'Stade Rennais', 26, 'Rennes', 1901, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495162, 'RC Lens', 25, 'Lens', 1906, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516273, 'Montpellier HSC', 24, 'Montpellier', 1919, 57629, 51839)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627385, 'FC Nantes', 26, 'Nantes', 1943, 57629, 51839)
-- PRIMEIRA LIGA
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738496, 'FC Porto', 28, 'Oporto', 1893, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849517, 'Benfica', 29, 'Lisboa', 1904, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951628, 'Sporting CP', 27, 'Lisboa', 1906, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162739, 'SC Braga', 26, 'Braga', 1921, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273851, 'Vitória Guimarães', 25, 'Guimarães', 1922, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384952, 'FC Famalicão', 24, 'Famalicão', 1931, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495163, 'Boavista FC', 25, 'Oporto', 1903, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516274, 'Rio Ave FC', 24, 'Vila do Conde', 1939, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627386, 'Moreirense FC', 23, 'Moreira de Cónegos', 1938, 63847, 63274)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738497, 'Arouca', 25, 'Arouca', 1951, 63847, 63274)
-- EREDIVISIE
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849518, 'Ajax', 28, 'Ámsterdam', 1900, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951629, 'PSV Eindhoven', 27, 'Eindhoven', 1913, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162741, 'Feyenoord', 26, 'Róterdam', 1908, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273852, 'FC Twente', 25, 'Enschede', 1965, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384953, 'AZ Alkmaar', 24, 'Alkmaar', 1967, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495164, 'FC Utrecht', 25, 'Utrecht', 1970, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516275, 'Vitesse', 24, 'Arnhem', 1892, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627387, 'SC Heerenveen', 23, 'Heerenveen', 1920, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738498, 'FC Groningen', 25, 'Groningen', 1971, 75194, 78451)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849519, 'Willem II', 24, 'Tilburg', 1896, 75194, 78451)
-- BRASILEIRÃO
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951631, 'Flamengo', 30, 'Río de Janeiro', 1895, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162742, 'Palmeiras', 29, 'São Paulo', 1914, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273853, 'Corinthians', 28, 'São Paulo', 1910, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384954, 'São Paulo', 27, 'São Paulo', 1930, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495165, 'Atlético Mineiro', 26, 'Belo Horizonte', 1908, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516276, 'Fluminense', 28, 'Río de Janeiro', 1902, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627388, 'Botafogo', 27, 'Río de Janeiro', 1904, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738499, 'Internacional', 26, 'Porto Alegre', 1909, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849521, 'Grêmio', 25, 'Porto Alegre', 1903, 86532, 94738)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951632, 'Santos', 24, 'Santos', 1912, 86532, 94738)
-- LIGA ARGENTINA
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162743, 'Boca Juniors', 29, 'Buenos Aires', 1905, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273854, 'River Plate', 28, 'Buenos Aires', 1901, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384955, 'Racing Club', 27, 'Avellaneda', 1903, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495166, 'Independiente', 26, 'Avellaneda', 1905, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516277, 'San Lorenzo', 25, 'Buenos Aires', 1908, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627389, 'Estudiantes', 24, 'La Plata', 1905, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738511, 'Vélez Sarsfield', 25, 'Buenos Aires', 1910, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849522, 'Talleres', 24, 'Córdoba', 1913, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951633, 'Lanús', 23, 'Lanús', 1915, 92847, 16589)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162744, 'Rosario Central', 26, 'Rosario', 1889, 92847, 16589)
-- MLS
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273855, 'Inter Miami', 28, 'Miami', 2018, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (384956, 'LA Galaxy', 27, 'Los Angeles', 1996, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (495167, 'LAFC', 26, 'Los Angeles', 2014, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (516278, 'Atlanta United', 25, 'Atlanta', 2014, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (627391, 'Seattle Sounders', 26, 'Seattle', 2007, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (738512, 'New York City FC', 25, 'Nueva York', 2013, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (849523, 'Portland Timbers', 24, 'Portland', 2009, 17396, 67394)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (951634, 'Toronto FC', 25, 'Toronto', 2005, 17396, 73856)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (162745, 'Vancouver Whitecaps', 24, 'Vancouver', 2009, 17396, 73856)
INTO Equipo (ID_Equipo, Nombre_Equipo, Cantidad_Jugadores, Ciudad_Sede, Año_Fundacion, ID_Liga, ID_Pais) VALUES (273856, 'CF Montréal', 23, 'Montreal', 2010, 17396, 73856)
SELECT * FROM DUAL;

--Jugador
INSERT ALL
-- REAL MADRID (ID_Equipo: 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472001, 'Karim', 'Benzema', 'Delantero', DATE '1987-12-19', 'Francia', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472002, 'Luka', 'Modrić', 'Centrocampista', DATE '1985-09-09', 'Croacia', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472003, 'Thibaut', 'Courtois', 'Portero', DATE '1992-05-11', 'Bélgica', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472004, 'Vinícius', 'Júnior', 'Extremo', DATE '2000-07-12', 'Brasil', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472005, 'Federico', 'Valverde', 'Centrocampista', DATE '1998-07-22', 'Uruguay', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472006, 'David', 'Alaba', 'Defensa', DATE '1992-06-24', 'Austria', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472007, 'Toni', 'Kroos', 'Centrocampista', DATE '1990-01-04', 'Alemania', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472008, 'Éder', 'Militão', 'Defensa', DATE '1998-01-18', 'Brasil', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472009, 'Rodrygo', 'Goes', 'Extremo', DATE '2001-01-09', 'Brasil', 147859)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (18472010, 'Eduardo', 'Camavinga', 'Centrocampista', DATE '2002-11-10', 'Francia', 147859)

-- FC BARCELONA (ID_Equipo: 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937401, 'Robert', 'Lewandowski', 'Delantero', DATE '1988-08-21', 'Polonia', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937402, 'Pedri', 'González', 'Centrocampista', DATE '2002-11-25', 'España', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937403, 'Frenkie', 'de Jong', 'Centrocampista', DATE '1997-05-12', 'Países Bajos', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937404, 'Marc-André', 'ter Stegen', 'Portero', DATE '1992-04-30', 'Alemania', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937405, 'Gavi', 'Páez', 'Centrocampista', DATE '2004-08-05', 'España', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937406, 'Ousmane', 'Dembélé', 'Extremo', DATE '1997-05-15', 'Francia', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937407, 'Jules', 'Koundé', 'Defensa', DATE '1998-11-12', 'Francia', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937408, 'Raphinha', 'Belloli', 'Extremo', DATE '1996-12-14', 'Brasil', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937409, 'Ronald', 'Araújo', 'Defensa', DATE '1999-03-07', 'Uruguay', 259374)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (25937410, 'Ansu', 'Fati', 'Delantero', DATE '2002-10-31', 'España', 259374)

-- MANCHESTER CITY (ID_Equipo: 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594701, 'Erling', 'Haaland', 'Delantero', DATE '2000-07-21', 'Noruega', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594702, 'Kevin', 'De Bruyne', 'Centrocampista', DATE '1991-06-28', 'Bélgica', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594703, 'Rúben', 'Dias', 'Defensa', DATE '1997-05-14', 'Portugal', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594704, 'Ederson', 'Moraes', 'Portero', DATE '1993-08-17', 'Brasil', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594705, 'Phil', 'Foden', 'Centrocampista', DATE '2000-05-28', 'Inglaterra', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594706, 'Jack', 'Grealish', 'Extremo', DATE '1995-09-10', 'Inglaterra', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594707, 'Bernardo', 'Silva', 'Centrocampista', DATE '1994-08-10', 'Portugal', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594708, 'João', 'Cancelo', 'Defensa', DATE '1994-05-27', 'Portugal', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594709, 'Rodri', 'Hernández', 'Centrocampista', DATE '1996-06-22', 'España', 285947)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (28594710, 'Kyle', 'Walker', 'Defensa', DATE '1990-05-28', 'Inglaterra', 285947)

-- ARSENAL (ID_Equipo: 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781601, 'Bukayo', 'Saka', 'Extremo', DATE '2001-09-05', 'Inglaterra', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781602, 'Martin', 'Ødegaard', 'Centrocampista', DATE '1998-12-17', 'Noruega', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781603, 'William', 'Saliba', 'Defensa', DATE '2001-03-24', 'Francia', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781604, 'Aaron', 'Ramsdale', 'Portero', DATE '1998-05-14', 'Inglaterra', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781605, 'Gabriel', 'Jesus', 'Delantero', DATE '1997-04-03', 'Brasil', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781606, 'Thomas', 'Partey', 'Centrocampista', DATE '1993-06-13', 'Ghana', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781607, 'Gabriel', 'Magalhães', 'Defensa', DATE '1997-12-19', 'Brasil', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781608, 'Granit', 'Xhaka', 'Centrocampista', DATE '1992-09-27', 'Suiza', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781609, 'Ben', 'White', 'Defensa', DATE '1997-10-08', 'Inglaterra', 397816)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39781610, 'Eddie', 'Nketiah', 'Delantero', DATE '1999-05-30', 'Inglaterra', 397816)

-- LIVERPOOL (ID_Equipo: 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857201, 'Mohamed', 'Salah', 'Extremo', DATE '1992-06-15', 'Egipto', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857202, 'Virgil', 'van Dijk', 'Defensa', DATE '1991-07-08', 'Países Bajos', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857203, 'Sadio', 'Mané', 'Extremo', DATE '1992-04-10', 'Senegal', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857204, 'Alisson', 'Becker', 'Portero', DATE '1993-10-02', 'Brasil', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857205, 'Jordan', 'Henderson', 'Centrocampista', DATE '1990-06-17', 'Inglaterra', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857206, 'Thiago', 'Alcântara', 'Centrocampista', DATE '1991-04-11', 'España', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857207, 'Andrew', 'Robertson', 'Defensa', DATE '1994-03-11', 'Escocia', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857208, 'Trent', 'Alexander-Arnold', 'Defensa', DATE '1998-10-07', 'Inglaterra', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857209, 'Fabinho', 'Tavares', 'Centrocampista', DATE '1993-10-23', 'Brasil', 418572)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41857210, 'Diogo', 'Jota', 'Delantero', DATE '1996-12-04', 'Portugal', 418572)

-- JUVENTUS (ID_Equipo: 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586201, 'Dušan', 'Vlahović', 'Delantero', DATE '2000-01-28', 'Serbia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586202, 'Federico', 'Chiesa', 'Extremo', DATE '1997-10-25', 'Italia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586203, 'Manuel', 'Locatelli', 'Centrocampista', DATE '1998-01-08', 'Italia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586204, 'Wojciech', 'Szczęsny', 'Portero', DATE '1990-04-18', 'Polonia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586205, 'Gleison', 'Bremer', 'Defensa', DATE '1997-03-18', 'Brasil', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586206, 'Adrien', 'Rabiot', 'Centrocampista', DATE '1995-04-03', 'Francia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586207, 'Weston', 'McKennie', 'Centrocampista', DATE '1998-08-28', 'Estados Unidos', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586208, 'Leonardo', 'Bonucci', 'Defensa', DATE '1987-05-01', 'Italia', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586209, 'Ángel', 'Di María', 'Extremo', DATE '1988-02-14', 'Argentina', 395862)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (39586210, 'Mattia', 'Perin', 'Portero', DATE '1992-11-10', 'Italia', 395862)

-- AC MILAN (ID_Equipo: 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753901, 'Rafael', 'Leão', 'Extremo', DATE '1999-06-10', 'Portugal', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753902, 'Sandro', 'Tonali', 'Centrocampista', DATE '2000-05-08', 'Italia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753903, 'Theo', 'Hernández', 'Defensa', DATE '1997-10-06', 'Francia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753904, 'Mike', 'Maignan', 'Portero', DATE '1995-07-03', 'Francia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753905, 'Olivier', 'Giroud', 'Delantero', DATE '1986-09-30', 'Francia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753906, 'Ismaël', 'Bennacer', 'Centrocampista', DATE '1997-12-01', 'Argelia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753907, 'Fikayo', 'Tomori', 'Defensa', DATE '1997-12-19', 'Inglaterra', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753908, 'Pierre', 'Kalulu', 'Defensa', DATE '2000-06-05', 'Francia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753909, 'Davide', 'Calabria', 'Defensa', DATE '1996-12-06', 'Italia', 417539)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (41753910, 'Brahim', 'Díaz', 'Centrocampista', DATE '1999-08-03', 'España', 417539)

-- INTER MILAN (ID_Equipo: 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968401, 'Lautaro', 'Martínez', 'Delantero', DATE '1997-08-22', 'Argentina', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968402, 'Niccolò', 'Barella', 'Centrocampista', DATE '1997-02-07', 'Italia', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968403, 'Alessandro', 'Bastoni', 'Defensa', DATE '1999-04-13', 'Italia', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968404, 'Samir', 'Handanović', 'Portero', DATE '1984-07-14', 'Eslovenia', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968405, 'Romelu', 'Lukaku', 'Delantero', DATE '1993-05-13', 'Bélgica', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968406, 'Marcelo', 'Brozović', 'Centrocampista', DATE '1992-11-16', 'Croacia', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968407, 'Milan', 'Škriniar', 'Defensa', DATE '1995-02-11', 'Eslovaquia', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968408, 'Hakan', 'Çalhanoğlu', 'Centrocampista', DATE '1994-02-08', 'Turquía', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968409, 'Denzel', 'Dumfries', 'Defensa', DATE '1996-04-18', 'Países Bajos', 529684)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (52968410, 'Edin', 'Džeko', 'Delantero', DATE '1986-03-17', 'Bosnia y Herzegovina', 529684)

-- BAYERN MUNICH (ID_Equipo: 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873601, 'Harry', 'Kane', 'Delantero', DATE '1993-07-28', 'Inglaterra', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873602, 'Jamal', 'Musiala', 'Centrocampista', DATE '2003-02-26', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873603, 'Joshua', 'Kimmich', 'Centrocampista', DATE '1995-02-08', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873604, 'Manuel', 'Neuer', 'Portero', DATE '1986-03-27', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873605, 'Alphonso', 'Davies', 'Defensa', DATE '2000-11-02', 'Canadá', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873606, 'Leon', 'Goretzka', 'Centrocampista', DATE '1995-02-06', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873607, 'Dayot', 'Upamecano', 'Defensa', DATE '1998-10-27', 'Francia', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873608, 'Serge', 'Gnabry', 'Extremo', DATE '1995-07-14', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873609, 'Leroy', 'Sané', 'Extremo', DATE '1996-01-11', 'Alemania', 518736)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (51873610, 'Matthijs', 'de Ligt', 'Defensa', DATE '1999-08-12', 'Países Bajos', 518736)

-- BORUSSIA DORTMUND (ID_Equipo: 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984701, 'Jude', 'Bellingham', 'Centrocampista', DATE '2003-06-29', 'Inglaterra', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984702, 'Marco', 'Reus', 'Centrocampista', DATE '1989-05-31', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984703, 'Mats', 'Hummels', 'Defensa', DATE '1988-12-16', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984704, 'Gregor', 'Kobel', 'Portero', DATE '1997-12-06', 'Suiza', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984705, 'Karim', 'Adeyemi', 'Extremo', DATE '2002-01-18', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984706, 'Youssoufa', 'Moukoko', 'Delantero', DATE '2004-11-20', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984707, 'Julian', 'Brandt', 'Centrocampista', DATE '1996-05-02', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984708, 'Raphaël', 'Guerreiro', 'Defensa', DATE '1993-12-22', 'Portugal', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984709, 'Nico', 'Schlotterbeck', 'Defensa', DATE '1999-12-01', 'Alemania', 629847)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62984710, 'Emre', 'Can', 'Centrocampista', DATE '1994-01-12', 'Alemania', 629847)

-- PSG (ID_Equipo: 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738401, 'Kylian', 'Mbappé', 'Delantero', DATE '1998-12-20', 'Francia', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738402, 'Neymar', 'Jr', 'Extremo', DATE '1992-02-05', 'Brasil', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738403, 'Marco', 'Verratti', 'Centrocampista', DATE '1992-11-05', 'Italia', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738404, 'Gianluigi', 'Donnarumma', 'Portero', DATE '1999-02-25', 'Italia', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738405, 'Achraf', 'Hakimi', 'Defensa', DATE '1998-11-04', 'Marruecos', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738406, 'Sergio', 'Ramos', 'Defensa', DATE '1986-03-30', 'España', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738407, 'Vitinha', 'Ferreira', 'Centrocampista', DATE '2000-02-13', 'Portugal', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738408, 'Marquinhos', 'Corrêa', 'Defensa', DATE '1994-05-14', 'Brasil', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738409, 'Fabián', 'Ruiz', 'Centrocampista', DATE '1996-04-03', 'España', 627384)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (62738410, 'Hugo', 'Ekitike', 'Delantero', DATE '2002-06-20', 'Francia', 627384)

-- FLAMENGO (ID_Equipo: 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163101, 'Gabriel', 'Barbosa', 'Delantero', DATE '1996-08-30', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163102, 'Giorgian', 'de Arrascaeta', 'Centrocampista', DATE '1994-06-01', 'Uruguay', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163103, 'Bruno', 'Henrique', 'Extremo', DATE '1990-12-30', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163104, 'Everton', 'Ribeiro', 'Centrocampista', DATE '1989-04-10', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163105, 'Diego', 'Alves', 'Portero', DATE '1985-06-24', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163106, 'Filipe', 'Luís', 'Defensa', DATE '1985-08-09', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163107, 'Gerson', 'Santos', 'Centrocampista', DATE '1997-05-20', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163108, 'David', 'Luiz', 'Defensa', DATE '1987-04-22', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163109, 'Pedro', 'Guilherme', 'Delantero', DATE '1997-06-20', 'Brasil', 951631)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (95163110, 'Thiago', 'Maia', 'Centrocampista', DATE '1997-03-23', 'Brasil', 951631)

-- PALMEIRAS (ID_Equipo: 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274201, 'Endrick', 'Felipe', 'Delantero', DATE '2006-07-21', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274202, 'Gustavo', 'Gómez', 'Defensa', DATE '1993-05-06', 'Paraguay', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274203, 'Weverton', 'Pereira', 'Portero', DATE '1987-12-13', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274204, 'Raphael', 'Veiga', 'Centrocampista', DATE '1995-06-19', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274205, 'Dudu', 'Alves', 'Extremo', DATE '1992-01-07', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274206, 'Zé', 'Rafael', 'Centrocampista', DATE '1993-04-19', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274207, 'Marcos', 'Rocha', 'Defensa', DATE '1988-03-14', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274208, 'Piquerez', 'Joaquín', 'Defensa', DATE '1998-02-24', 'Uruguay', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274209, 'Rony', 'Rústico', 'Delantero', DATE '1995-02-12', 'Brasil', 162742)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274210, 'Danilo', 'Barbosa', 'Centrocampista', DATE '1991-07-07', 'Brasil', 162742)

-- BOCA JUNIORS (ID_Equipo: 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274301, 'Darío', 'Benedetto', 'Delantero', DATE '1990-05-17', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274302, 'Óscar', 'Romero', 'Centrocampista', DATE '1992-07-04', 'Paraguay', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274303, 'Marcos', 'Rojo', 'Defensa', DATE '1990-03-20', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274304, 'Agustín', 'Rossi', 'Portero', DATE '1995-08-21', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274305, 'Sebastián', 'Villa', 'Extremo', DATE '1996-04-03', 'Colombia', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274306, 'Guillermo', 'Fernández', 'Centrocampista', DATE '1994-01-16', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274307, 'Frank', 'Fabra', 'Defensa', DATE '1991-06-15', 'Colombia', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274308, 'Eduardo', 'Salvio', 'Extremo', DATE '1990-07-13', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274309, 'Carlos', 'Izquierdoz', 'Defensa', DATE '1988-12-15', 'Argentina', 162743)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (16274310, 'Alan', 'Varela', 'Centrocampista', DATE '2001-07-13', 'Argentina', 162743)

-- RIVER PLATE (ID_Equipo: 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385401, 'Julián', 'Álvarez', 'Delantero', DATE '2000-01-31', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385402, 'Enzo', 'Fernández', 'Centrocampista', DATE '2001-01-17', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385403, 'Franco', 'Armani', 'Portero', DATE '1986-10-16', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385404, 'Nicolás', 'De La Cruz', 'Centrocampista', DATE '1997-06-01', 'Uruguay', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385405, 'Matías', 'Suárez', 'Delantero', DATE '1988-05-09', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385406, 'Germán', 'Pezzella', 'Defensa', DATE '1991-06-27', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385407, 'Milton', 'Casco', 'Defensa', DATE '1988-04-11', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385408, 'Paulo', 'Díaz', 'Defensa', DATE '1994-08-25', 'Chile', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385409, 'Esequiel', 'Barco', 'Extremo', DATE '1999-03-29', 'Argentina', 273854)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385410, 'Bruno', 'Zuculini', 'Centrocampista', DATE '1992-04-01', 'Argentina', 273854)

-- INTER MIAMI (ID_Equipo: 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385501, 'Lionel', 'Messi', 'Delantero', DATE '1987-06-24', 'Argentina', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385502, 'Sergio', 'Busquets', 'Centrocampista', DATE '1988-07-16', 'España', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385503, 'Jordi', 'Alba', 'Defensa', DATE '1989-03-21', 'España', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385504, 'Drake', 'Callender', 'Portero', DATE '1997-10-07', 'Estados Unidos', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385505, 'Leonardo', 'Campana', 'Delantero', DATE '2000-07-24', 'Ecuador', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385506, 'Josef', 'Martínez', 'Delantero', DATE '1993-05-19', 'Venezuela', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385507, 'DeAndre', 'Yedlin', 'Defensa', DATE '1993-07-09', 'Estados Unidos', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385508, 'Gregore', 'Magalhães', 'Centrocampista', DATE '1994-03-18', 'Brasil', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385509, 'Robert', 'Taylor', 'Extremo', DATE '1994-04-18', 'Finlandia', 273855)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385510, 'Kamal', 'Miller', 'Defensa', DATE '1997-10-16', 'Canadá', 273855)

-- AJAX (ID_Equipo: 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951801, 'Brian', 'Brobbey', 'Delantero', DATE '2002-02-01', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951802, 'Steven', 'Berghuis', 'Centrocampista', DATE '1991-12-19', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951803, 'Jurriën', 'Timber', 'Defensa', DATE '2001-06-17', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951804, 'Remko', 'Pasveer', 'Portero', DATE '1983-11-08', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951805, 'Mohammed', 'Kudus', 'Centrocampista', DATE '2000-08-02', 'Ghana', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951806, 'Dusan', 'Tadic', 'Extremo', DATE '1988-11-20', 'Serbia', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951807, 'Ryan', 'Gravenberch', 'Centrocampista', DATE '2002-05-16', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951808, 'Daley', 'Blind', 'Defensa', DATE '1990-03-09', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951809, 'Devyne', 'Rensch', 'Defensa', DATE '2003-05-18', 'Países Bajos', 849518)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (84951810, 'Antony', 'Santos', 'Extremo', DATE '2000-02-24', 'Brasil', 849518)

-- CORINTHIANS (ID_Equipo: 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385301, 'Róger', 'Guedes', 'Delantero', DATE '1996-12-27', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385302, 'Renato', 'Augusto', 'Centrocampista', DATE '1988-02-08', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385303, 'Gil', 'Ferreira', 'Defensa', DATE '1997-01-01', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385304, 'Cássio', 'Ramos', 'Portero', DATE '1987-06-06', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385305, 'Yuri', 'Alberto', 'Delantero', DATE '2001-03-18', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385306, 'Fábio', 'Santos', 'Defensa', DATE '1985-09-16', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385307, 'Du', 'Queiroz', 'Centrocampista', DATE '1995-04-30', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385308, 'Adson', 'Silva', 'Extremo', DATE '2000-01-23', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385309, 'Raul', 'Gustavo', 'Defensa', DATE '1996-07-17', 'Brasil', 273853)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (27385310, 'Paulinho', 'Silva', 'Centrocampista', DATE '1999-07-15', 'Brasil', 273853)

-- ATLETICO MADRID (ID_Equipo: 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812701, 'Antoine', 'Griezmann', 'Delantero', DATE '1991-03-21', 'Francia', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812702, 'Koke', 'Resurrección', 'Centrocampista', DATE '1992-01-08', 'España', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812703, 'Jan', 'Oblak', 'Portero', DATE '1993-01-07', 'Eslovenia', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812704, 'José', 'Giménez', 'Defensa', DATE '1995-01-20', 'Uruguay', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812705, 'João', 'Félix', 'Delantero', DATE '1999-11-10', 'Portugal', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812706, 'Marcos', 'Llorente', 'Centrocampista', DATE '1995-01-30', 'España', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812707, 'Rodrigo', 'de Paul', 'Centrocampista', DATE '1994-05-24', 'Argentina', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812708, 'Stefan', 'Savić', 'Defensa', DATE '1991-01-08', 'Montenegro', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812709, 'Yannick', 'Carrasco', 'Extremo', DATE '1993-09-04', 'Bélgica', 368127)
INTO Jugador (ID_Jugador, Nombre_Jugador, Apellido_Jugador, Posicion_Jugador, Fecha_Nacimiento, Nacionalidad, ID_Equipo) VALUES (36812710, 'Thomas', 'Lemar', 'Extremo', DATE '1995-11-12', 'Francia', 368127)
SELECT * FROM DUAL;


--Partido (Encuentros)

INSERT ALL
-- LA LIGA 2024-25 (ID_Liga: 18745)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745001, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '21:00', 18745, 147859, 259374)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745002, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '19:30', 18745, 368127, 471593)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745003, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '16:15', 18745, 528467, 634791)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745004, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '21:00', 18745, 748256, 851739)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745005, DATE '2024-08-20', 1, 'FINALIZADO', 'Liga', '19:30', 18745, 963482, 174625)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745006, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '21:00', 18745, 259374, 368127)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745007, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '19:30', 18745, 471593, 147859)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745008, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '16:15', 18745, 634791, 528467)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745009, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '21:00', 18745, 851739, 748256)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745010, DATE '2024-08-27', 2, 'FINALIZADO', 'Liga', '19:30', 18745, 174625, 963482)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745011, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '21:00', 18745, 147859, 634791)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745012, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '19:30', 18745, 368127, 851739)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745013, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '16:15', 18745, 259374, 174625)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745014, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '21:00', 18745, 528467, 963482)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745015, DATE '2024-09-03', 3, 'FINALIZADO', 'Liga', '19:30', 18745, 471593, 748256)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745016, DATE '2024-09-15', 4, 'FINALIZADO', 'Liga', '21:00', 18745, 634791, 259374)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745017, DATE '2024-09-15', 4, 'FINALIZADO', 'Liga', '19:30', 18745, 851739, 147859)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745018, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '16:15', 18745, 174625, 368127)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745019, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '21:00', 18745, 963482, 528467)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745020, DATE '2024-09-17', 4, 'FINALIZADO', 'Liga', '19:30', 18745, 748256, 471593)

-- PREMIER LEAGUE 2024-25 (ID_Liga: 29863)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863001, DATE '2024-08-17', 1, 'FINALIZADO', 'Liga', '15:00', 29863, 285947, 397816)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863002, DATE '2024-08-17', 1, 'FINALIZADO', 'Liga', '17:30', 29863, 418572, 526349)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863003, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '12:30', 29863, 637428, 749583)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863004, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '15:00', 29863, 851697, 962834)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863005, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '17:30', 29863, 173946, 284751)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863006, DATE '2024-08-24', 2, 'FINALIZADO', 'Liga', '15:00', 29863, 397816, 418572)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863007, DATE '2024-08-24', 2, 'FINALIZADO', 'Liga', '17:30', 29863, 526349, 285947)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863008, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '12:30', 29863, 749583, 637428)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863009, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '15:00', 29863, 962834, 851697)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863010, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '17:30', 29863, 284751, 173946)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863011, DATE '2024-08-31', 3, 'FINALIZADO', 'Liga', '15:00', 29863, 285947, 526349)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863012, DATE '2024-08-31', 3, 'FINALIZADO', 'Liga', '17:30', 29863, 418572, 637428)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863013, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '12:30', 29863, 397816, 749583)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863014, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '15:00', 29863, 851697, 173946)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863015, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '17:30', 29863, 962834, 284751)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863016, DATE '2024-09-14', 4, 'FINALIZADO', 'Liga', '15:00', 29863, 526349, 397816)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863017, DATE '2024-09-14', 4, 'FINALIZADO', 'Liga', '17:30', 29863, 637428, 418572)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863018, DATE '2024-09-15', 4, 'FINALIZADO', 'Liga', '12:30', 29863, 749583, 285947)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863019, DATE '2024-09-15', 4, 'FINALIZADO', 'Liga', '15:00', 29863, 173946, 851697)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863020, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '17:30', 29863, 284751, 962834)

-- SERIE A 2024-25 (ID_Liga: 34571)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571001, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '20:45', 34571, 395862, 417539)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571002, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '18:30', 34571, 529684, 638175)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571003, DATE '2024-08-20', 1, 'FINALIZADO', 'Liga', '20:45', 34571, 741926, 853467)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571004, DATE '2024-08-20', 1, 'FINALIZADO', 'Liga', '18:30', 34571, 964728, 175839)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571005, DATE '2024-08-21', 1, 'FINALIZADO', 'Liga', '20:45', 34571, 286594, 397415)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571006, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '20:45', 34571, 417539, 529684)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571007, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '18:30', 34571, 638175, 395862)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571008, DATE '2024-08-27', 2, 'FINALIZADO', 'Liga', '20:45', 34571, 853467, 741926)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571009, DATE '2024-08-27', 2, 'FINALIZADO', 'Liga', '18:30', 34571, 175839, 964728)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571010, DATE '2024-08-28', 2, 'FINALIZADO', 'Liga', '20:45', 34571, 397415, 286594)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571011, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '20:45', 34571, 395862, 638175)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571012, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '18:30', 34571, 529684, 853467)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571013, DATE '2024-09-03', 3, 'FINALIZADO', 'Liga', '20:45', 34571, 417539, 175839)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571014, DATE '2024-09-03', 3, 'FINALIZADO', 'Liga', '18:30', 34571, 741926, 964728)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571015, DATE '2024-09-04', 3, 'FINALIZADO', 'Liga', '20:45', 34571, 286594, 397415)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571016, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '20:45', 34571, 638175, 417539)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571017, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '18:30', 34571, 853467, 395862)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571018, DATE '2024-09-17', 4, 'FINALIZADO', 'Liga', '20:45', 34571, 175839, 529684)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571019, DATE '2024-09-17', 4, 'FINALIZADO', 'Liga', '18:30', 34571, 964728, 741926)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571020, DATE '2024-09-18', 4, 'FINALIZADO', 'Liga', '20:45', 34571, 397415, 286594)

-- BUNDESLIGA 2024-25 (ID_Liga: 41298)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298001, DATE '2024-08-24', 1, 'FINALIZADO', 'Liga', '18:30', 41298, 518736, 629847)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298002, DATE '2024-08-24', 1, 'FINALIZADO', 'Liga', '15:30', 41298, 738592, 847163)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298003, DATE '2024-08-25', 1, 'FINALIZADO', 'Liga', '18:30', 41298, 952478, 164735)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298004, DATE '2024-08-25', 1, 'FINALIZADO', 'Liga', '15:30', 41298, 273846, 384957)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298005, DATE '2024-08-26', 1, 'FINALIZADO', 'Liga', '18:30', 41298, 495168, 516279)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298006, DATE '2024-08-31', 2, 'FINALIZADO', 'Liga', '18:30', 41298, 629847, 738592)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298007, DATE '2024-08-31', 2, 'FINALIZADO', 'Liga', '15:30', 41298, 847163, 518736)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298008, DATE '2024-09-01', 2, 'FINALIZADO', 'Liga', '18:30', 41298, 164735, 952478)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298009, DATE '2024-09-01', 2, 'FINALIZADO', 'Liga', '15:30', 41298, 384957, 273846)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298010, DATE '2024-09-02', 2, 'FINALIZADO', 'Liga', '18:30', 41298, 516279, 495168)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298011, DATE '2024-09-14', 3, 'FINALIZADO', 'Liga', '18:30', 41298, 518736, 847163)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298012, DATE '2024-09-14', 3, 'FINALIZADO', 'Liga', '15:30', 41298, 738592, 164735)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298013, DATE '2024-09-15', 3, 'FINALIZADO', 'Liga', '18:30', 41298, 629847, 384957)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298014, DATE '2024-09-15', 3, 'FINALIZADO', 'Liga', '15:30', 41298, 952478, 516279)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298015, DATE '2024-09-16', 3, 'FINALIZADO', 'Liga', '18:30', 41298, 273846, 495168)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298016, DATE '2024-09-21', 4, 'FINALIZADO', 'Liga', '18:30', 41298, 847163, 629847)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298017, DATE '2024-09-21', 4, 'FINALIZADO', 'Liga', '15:30', 41298, 164735, 518736)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298018, DATE '2024-09-22', 4, 'FINALIZADO', 'Liga', '18:30', 41298, 384957, 738592)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298019, DATE '2024-09-22', 4, 'FINALIZADO', 'Liga', '15:30', 41298, 516279, 952478)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298020, DATE '2024-09-23', 4, 'FINALIZADO', 'Liga', '18:30', 41298, 495168, 273846)

-- LIGUE 1 2024-25 (ID_Liga: 57629)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629001, DATE '2024-08-16', 1, 'FINALIZADO', 'Liga', '21:00', 57629, 627384, 738495)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629002, DATE '2024-08-17', 1, 'FINALIZADO', 'Liga', '17:00', 57629, 849516, 951627)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629003, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '15:00', 57629, 162738, 273849)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629004, DATE '2024-08-18', 1, 'FINALIZADO', 'Liga', '21:00', 57629, 384951, 495162)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629005, DATE '2024-08-19', 1, 'FINALIZADO', 'Liga', '17:00', 57629, 516273, 627385)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629006, DATE '2024-08-23', 2, 'FINALIZADO', 'Liga', '21:00', 57629, 738495, 849516)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629007, DATE '2024-08-24', 2, 'FINALIZADO', 'Liga', '17:00', 57629, 951627, 627384)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629008, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '15:00', 57629, 273849, 162738)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629009, DATE '2024-08-25', 2, 'FINALIZADO', 'Liga', '21:00', 57629, 495162, 384951)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629010, DATE '2024-08-26', 2, 'FINALIZADO', 'Liga', '17:00', 57629, 627385, 516273)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629011, DATE '2024-08-30', 3, 'FINALIZADO', 'Liga', '21:00', 57629, 627384, 162738)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629012, DATE '2024-08-31', 3, 'FINALIZADO', 'Liga', '17:00', 57629, 849516, 273849)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629013, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '15:00', 57629, 738495, 495162)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629014, DATE '2024-09-01', 3, 'FINALIZADO', 'Liga', '21:00', 57629, 951627, 384951)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629015, DATE '2024-09-02', 3, 'FINALIZADO', 'Liga', '17:00', 57629, 516273, 627385)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629016, DATE '2024-09-14', 4, 'FINALIZADO', 'Liga', '21:00', 57629, 162738, 738495)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629017, DATE '2024-09-15', 4, 'FINALIZADO', 'Liga', '17:00', 57629, 273849, 627384)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629018, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '15:00', 57629, 495162, 849516)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629019, DATE '2024-09-16', 4, 'FINALIZADO', 'Liga', '21:00', 57629, 384951, 951627)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (57629020, DATE '2024-09-17', 4, 'FINALIZADO', 'Liga', '17:00', 57629, 627385, 516273)

-- BRASILEIRÃO 2024 (ID_Liga: 86532)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532001, DATE '2024-04-14', 1, 'FINALIZADO', 'Liga', '16:00', 86532, 951631, 162742)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532002, DATE '2024-04-14', 1, 'FINALIZADO', 'Liga', '18:30', 86532, 273853, 384954)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532003, DATE '2024-04-15', 1, 'FINALIZADO', 'Liga', '20:00', 86532, 495165, 516276)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532004, DATE '2024-04-15', 1, 'FINALIZADO', 'Liga', '16:00', 86532, 627388, 738499)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532005, DATE '2024-04-16', 1, 'FINALIZADO', 'Liga', '18:30', 86532, 849521, 951632)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532006, DATE '2024-04-21', 2, 'FINALIZADO', 'Liga', '16:00', 86532, 162742, 273853)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532007, DATE '2024-04-21', 2, 'FINALIZADO', 'Liga', '18:30', 86532, 384954, 951631)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532008, DATE '2024-04-22', 2, 'FINALIZADO', 'Liga', '20:00', 86532, 516276, 495165)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532009, DATE '2024-04-22', 2, 'FINALIZADO', 'Liga', '16:00', 86532, 738499, 627388)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532010, DATE '2024-04-23', 2, 'FINALIZADO', 'Liga', '18:30', 86532, 951632, 849521)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532011, DATE '2024-04-28', 3, 'FINALIZADO', 'Liga', '16:00', 86532, 951631, 516276)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532012, DATE '2024-04-28', 3, 'FINALIZADO', 'Liga', '18:30', 86532, 273853, 738499)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532013, DATE '2024-04-29', 3, 'FINALIZADO', 'Liga', '20:00', 86532, 162742, 627388)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532014, DATE '2024-04-29', 3, 'FINALIZADO', 'Liga', '16:00', 86532, 384954, 849521)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532015, DATE '2024-04-30', 3, 'FINALIZADO', 'Liga', '18:30', 86532, 495165, 951632)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532016, DATE '2024-05-05', 4, 'FINALIZADO', 'Liga', '16:00', 86532, 516276, 273853)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532017, DATE '2024-05-05', 4, 'FINALIZADO', 'Liga', '18:30', 86532, 738499, 162742)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532018, DATE '2024-05-06', 4, 'FINALIZADO', 'Liga', '20:00', 86532, 627388, 951631)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532019, DATE '2024-05-06', 4, 'FINALIZADO', 'Liga', '16:00', 86532, 849521, 384954)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (86532020, DATE '2024-05-07', 4, 'FINALIZADO', 'Liga', '18:30', 86532, 951632, 495165)

-- LIGA ARGENTINA 2024 (ID_Liga: 92847)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847001, DATE '2024-01-27', 1, 'FINALIZADO', 'Liga', '21:30', 92847, 162743, 273854)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847002, DATE '2024-01-28', 1, 'FINALIZADO', 'Liga', '19:15', 92847, 384955, 495166)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847003, DATE '2024-01-29', 1, 'FINALIZADO', 'Liga', '21:30', 92847, 516277, 627389)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847004, DATE '2024-01-29', 1, 'FINALIZADO', 'Liga', '19:15', 92847, 738511, 849522)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847005, DATE '2024-01-30', 1, 'FINALIZADO', 'Liga', '21:30', 92847, 951633, 162744)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847006, DATE '2024-02-03', 2, 'FINALIZADO', 'Liga', '21:30', 92847, 273854, 384955)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847007, DATE '2024-02-04', 2, 'FINALIZADO', 'Liga', '19:15', 92847, 495166, 162743)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847008, DATE '2024-02-05', 2, 'FINALIZADO', 'Liga', '21:30', 92847, 627389, 516277)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847009, DATE '2024-02-05', 2, 'FINALIZADO', 'Liga', '19:15', 92847, 849522, 738511)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847010, DATE '2024-02-06', 2, 'FINALIZADO', 'Liga', '21:30', 92847, 162744, 951633)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847011, DATE '2024-02-10', 3, 'FINALIZADO', 'Liga', '21:30', 92847, 162743, 627389)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847012, DATE '2024-02-11', 3, 'FINALIZADO', 'Liga', '19:15', 92847, 384955, 849522)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847013, DATE '2024-02-12', 3, 'FINALIZADO', 'Liga', '21:30', 92847, 273854, 162744)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847014, DATE '2024-02-12', 3, 'FINALIZADO', 'Liga', '19:15', 92847, 495166, 738511)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847015, DATE '2024-02-13', 3, 'FINALIZADO', 'Liga', '21:30', 92847, 516277, 951633)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847016, DATE '2024-02-17', 4, 'FINALIZADO', 'Liga', '21:30', 92847, 627389, 495166)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847017, DATE '2024-02-18', 4, 'FINALIZADO', 'Liga', '19:15', 92847, 849522, 273854)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847018, DATE '2024-02-19', 4, 'FINALIZADO', 'Liga', '21:30', 92847, 162744, 162743)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847019, DATE '2024-02-19', 4, 'FINALIZADO', 'Liga', '19:15', 92847, 738511, 384955)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (92847020, DATE '2024-02-20', 4, 'FINALIZADO', 'Liga', '21:30', 92847, 951633, 516277)

-- MLS 2024 (ID_Liga: 17396)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396001, DATE '2024-02-25', 1, 'FINALIZADO', 'Liga', '19:30', 17396, 273855, 384956)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396002, DATE '2024-02-25', 1, 'FINALIZADO', 'Liga', '22:00', 17396, 495167, 516278)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396003, DATE '2024-02-26', 1, 'FINALIZADO', 'Liga', '17:00', 17396, 627391, 738512)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396004, DATE '2024-02-26', 1, 'FINALIZADO', 'Liga', '20:30', 17396, 849523, 951634)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396005, DATE '2024-02-27', 1, 'FINALIZADO', 'Liga', '19:00', 17396, 162745, 273856)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396006, DATE '2024-03-03', 2, 'FINALIZADO', 'Liga', '19:30', 17396, 384956, 495167)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396007, DATE '2024-03-03', 2, 'FINALIZADO', 'Liga', '22:00', 17396, 516278, 273855)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396008, DATE '2024-03-04', 2, 'FINALIZADO', 'Liga', '17:00', 17396, 738512, 627391)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396009, DATE '2024-03-04', 2, 'FINALIZADO', 'Liga', '20:30', 17396, 951634, 849523)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396010, DATE '2024-03-05', 2, 'FINALIZADO', 'Liga', '19:00', 17396, 273856, 162745)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396011, DATE '2024-03-10', 3, 'FINALIZADO', 'Liga', '19:30', 17396, 273855, 627391)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396012, DATE '2024-03-10', 3, 'FINALIZADO', 'Liga', '22:00', 17396, 495167, 738512)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396013, DATE '2024-03-11', 3, 'FINALIZADO', 'Liga', '17:00', 17396, 384956, 849523)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396014, DATE '2024-03-11', 3, 'FINALIZADO', 'Liga', '20:30', 17396, 516278, 162745)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396015, DATE '2024-03-12', 3, 'FINALIZADO', 'Liga', '19:00', 17396, 951634, 273856)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396016, DATE '2024-03-17', 4, 'FINALIZADO', 'Liga', '19:30', 17396, 627391, 384956)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396017, DATE '2024-03-17', 4, 'FINALIZADO', 'Liga', '22:00', 17396, 738512, 516278)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396018, DATE '2024-03-18', 4, 'FINALIZADO', 'Liga', '17:00', 17396, 849523, 495167)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396019, DATE '2024-03-18', 4, 'FINALIZADO', 'Liga', '20:30', 17396, 162745, 273855)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (17396020, DATE '2024-03-19', 4, 'FINALIZADO', 'Liga', '19:00', 17396, 273856, 951634)

-- PARTIDOS FUTUROS (PROGRAMADOS) - Diferentes Ligas
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745101, DATE '2025-01-15', 20, 'PROGRAMADO', 'Liga', '21:00', 18745, 147859, 368127)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745102, DATE '2025-01-18', 20, 'PROGRAMADO', 'Liga', '19:30', 18745, 259374, 471593)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745103, DATE '2025-01-22', 21, 'PROGRAMADO', 'Liga', '21:00', 18745, 528467, 851739)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745104, DATE '2025-01-25', 21, 'PROGRAMADO', 'Liga', '16:15', 18745, 634791, 963482)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (18745105, DATE '2025-01-29', 22, 'PROGRAMADO', 'Liga', '21:00', 18745, 748256, 174625)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863101, DATE '2025-01-12', 21, 'PROGRAMADO', 'Liga', '15:00', 29863, 285947, 397816)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863102, DATE '2025-01-15', 21, 'PROGRAMADO', 'Liga', '17:30', 29863, 418572, 526349)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863103, DATE '2025-01-19', 22, 'PROGRAMADO', 'Liga', '12:30', 29863, 637428, 749583)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863104, DATE '2025-01-22', 22, 'PROGRAMADO', 'Liga', '15:00', 29863, 851697, 962834)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (29863105, DATE '2025-01-26', 23, 'PROGRAMADO', 'Liga', '17:30', 29863, 173946, 284751)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571101, DATE '2025-01-13', 19, 'PROGRAMADO', 'Liga', '20:45', 34571, 395862, 417539)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571102, DATE '2025-01-16', 19, 'PROGRAMADO', 'Liga', '18:30', 34571, 529684, 638175)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571103, DATE '2025-01-20', 20, 'PROGRAMADO', 'Liga', '20:45', 34571, 741926, 853467)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571104, DATE '2025-01-23', 20, 'PROGRAMADO', 'Liga', '18:30', 34571, 964728, 175839)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (34571105, DATE '2025-01-27', 21, 'PROGRAMADO', 'Liga', '20:45', 34571, 286594, 397415)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298101, DATE '2025-01-11', 18, 'PROGRAMADO', 'Liga', '18:30', 41298, 518736, 629847)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298102, DATE '2025-01-14', 18, 'PROGRAMADO', 'Liga', '15:30', 41298, 738592, 847163)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298103, DATE '2025-01-18', 19, 'PROGRAMADO', 'Liga', '18:30', 41298, 952478, 164735)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298104, DATE '2025-01-21', 19, 'PROGRAMADO', 'Liga', '15:30', 41298, 273846, 384957)
INTO Partido (ID_Partido, Fecha_Partido, Jornada, Estado, Tipo_Partido, Hora_Partido, ID_Liga, ID_Equipo_Local, ID_Equipo_Visitante) VALUES (41298105, DATE '2025-01-25', 20, 'PROGRAMADO', 'Liga', '18:30', 41298, 495168, 516279)
SELECT * FROM DUAL;


-- Resultado
INSERT ALL
-- RESULTADOS LA LIGA 2024-25
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745101, 2, 1, 'Real Madrid', 4, 0, 18745001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745102, 1, 0, 'Atlético Madrid', 3, 1, 18745002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745103, 2, 2, 'Empate', 6, 0, 18745003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745104, 0, 1, 'Real Betis', 5, 0, 18745004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745105, 3, 0, 'Villarreal CF', 2, 0, 18745005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745106, 1, 2, 'Atlético Madrid', 4, 1, 18745006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745107, 0, 3, 'Real Madrid', 3, 0, 18745007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745108, 2, 0, 'Sevilla FC', 2, 0, 18745008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745109, 1, 1, 'Empate', 7, 0, 18745009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745110, 4, 1, 'Celta de Vigo', 1, 0, 18745010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745111, 2, 0, 'Real Madrid', 3, 0, 18745011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745112, 0, 1, 'Real Betis', 4, 1, 18745012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745113, 5, 0, 'FC Barcelona', 2, 0, 18745013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745114, 1, 3, 'Villarreal CF', 5, 0, 18745014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745115, 2, 1, 'Athletic Bilbao', 3, 1, 18745015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745116, 0, 2, 'FC Barcelona', 6, 0, 18745016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745117, 3, 1, 'Real Betis', 2, 0, 18745017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745118, 1, 1, 'Empate', 4, 0, 18745018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745119, 2, 0, 'Villarreal CF', 5, 1, 18745019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (18745120, 0, 0, 'Empate', 3, 0, 18745020)

-- RESULTADOS PREMIER LEAGUE 2024-25
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863101, 3, 1, 'Manchester City', 3, 0, 29863001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863102, 2, 0, 'Liverpool', 2, 0, 29863002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863103, 1, 1, 'Empate', 5, 1, 29863003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863104, 4, 1, 'Newcastle United', 4, 0, 29863004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863105, 0, 2, 'Brighton', 3, 0, 29863005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863106, 1, 0, 'Arsenal', 2, 0, 29863006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863107, 2, 1, 'Chelsea', 6, 0, 29863007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863108, 3, 0, 'Tottenham', 1, 0, 29863008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863109, 1, 3, 'Newcastle United', 4, 1, 29863009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863110, 2, 2, 'Empate', 7, 0, 29863010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863111, 4, 0, 'Manchester City', 2, 0, 29863011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863112, 0, 1, 'Manchester United', 5, 0, 29863012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863113, 2, 1, 'Arsenal', 3, 1, 29863013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863114, 3, 2, 'Newcastle United', 4, 0, 29863014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863115, 1, 0, 'Aston Villa', 6, 1, 29863015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863116, 0, 3, 'Arsenal', 2, 0, 29863016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863117, 2, 2, 'Empate', 5, 0, 29863017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863118, 1, 4, 'Manchester City', 3, 1, 29863018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863119, 3, 0, 'West Ham United', 4, 0, 29863019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (29863120, 0, 1, 'Aston Villa', 3, 0, 29863020)

-- RESULTADOS SERIE A 2024-25
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571101, 0, 1, 'AC Milan', 5, 0, 34571001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571102, 2, 0, 'Inter Milan', 3, 0, 34571002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571103, 1, 2, 'Lazio', 4, 1, 34571003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571104, 3, 1, 'Atalanta', 2, 0, 34571004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571105, 0, 0, 'Empate', 6, 0, 34571005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571106, 2, 1, 'AC Milan', 4, 1, 34571006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571107, 0, 2, 'Juventus', 3, 0, 34571007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571108, 3, 0, 'Lazio', 2, 0, 34571008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571109, 1, 1, 'Empate', 5, 0, 34571009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571110, 2, 0, 'Bologna', 4, 0, 34571010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571111, 1, 0, 'Juventus', 3, 1, 34571011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571112, 4, 1, 'Inter Milan', 2, 0, 34571012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571113, 0, 3, 'Fiorentina', 5, 0, 34571013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571114, 2, 2, 'Empate', 6, 1, 34571014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571115, 1, 0, 'Torino', 3, 0, 34571015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571116, 3, 0, 'Napoli', 2, 0, 34571016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571117, 0, 1, 'Juventus', 4, 0, 34571017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571118, 2, 1, 'Fiorentina', 5, 1, 34571018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571119, 1, 3, 'AS Roma', 4, 0, 34571019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (34571120, 0, 0, 'Empate', 2, 0, 34571020)

-- RESULTADOS BUNDESLIGA 2024-25
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298101, 4, 1, 'Bayern Munich', 2, 0, 41298001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298102, 2, 1, 'RB Leipzig', 3, 0, 41298002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298103, 1, 1, 'Empate', 5, 1, 41298003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298104, 3, 0, 'VfL Wolfsburg', 1, 0, 41298004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298105, 0, 2, 'SC Freiburg', 4, 0, 41298005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298106, 3, 2, 'Borussia Dortmund', 4, 1, 41298006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298107, 0, 1, 'Bayern Munich', 3, 0, 41298007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298108, 2, 0, 'Borussia M.gladbach', 2, 0, 41298008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298109, 1, 2, 'VfL Wolfsburg', 5, 0, 41298009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298110, 4, 0, 'SC Freiburg', 3, 1, 41298010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298111, 2, 0, 'Bayern Munich', 2, 0, 41298011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298112, 1, 3, 'Borussia M.gladbach', 4, 0, 41298012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298113, 3, 1, 'Borussia Dortmund', 3, 1, 41298013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298114, 0, 1, 'SC Freiburg', 6, 0, 41298014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298115, 2, 2, 'Empate', 4, 0, 41298015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298116, 1, 0, 'Bayer Leverkusen', 3, 0, 41298016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298117, 2, 3, 'Bayern Munich', 5, 1, 41298017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298118, 4, 0, 'FC Union Berlin', 2, 0, 41298018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298119, 0, 2, 'Eintracht Frankfurt', 4, 0, 41298019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (41298120, 1, 1, 'Empate', 6, 1, 41298020)

-- RESULTADOS LIGUE 1 2024-25
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629101, 3, 0, 'Paris Saint-Germain', 2, 0, 57629001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629102, 1, 2, 'Olympique Lyon', 4, 1, 57629002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629103, 2, 1, 'Lille OSC', 3, 0, 57629003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629104, 0, 1, 'RC Lens', 5, 0, 57629004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629105, 3, 1, 'Montpellier HSC', 2, 0, 57629005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629106, 2, 0, 'Olympique Marseille', 3, 1, 57629006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629107, 1, 4, 'Paris Saint-Germain', 4, 0, 57629007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629108, 0, 2, 'Lille OSC', 6, 0, 57629008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629109, 2, 1, 'RC Lens', 3, 1, 57629009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629110, 1, 1, 'Empate', 5, 0, 57629010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629111, 5, 1, 'Paris Saint-Germain', 1, 0, 57629011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629112, 0, 1, 'OGC Nice', 4, 0, 57629012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629113, 3, 0, 'Olympique Marseille', 2, 0, 57629013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629114, 2, 2, 'Empate', 7, 1, 57629014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629115, 1, 0, 'Montpellier HSC', 3, 0, 57629015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629116, 0, 3, 'Olympique Marseille', 5, 0, 57629016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629117, 4, 1, 'OGC Nice', 2, 1, 57629017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629118, 1, 2, 'AS Monaco', 6, 0, 57629018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629119, 3, 0, 'Stade Rennais', 3, 0, 57629019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (57629120, 2, 1, 'FC Nantes', 4, 1, 57629020)

-- RESULTADOS BRASILEIRÃO 2024
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532101, 2, 1, 'Flamengo', 3, 0, 86532001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532102, 0, 3, 'São Paulo', 4, 1, 86532002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532103, 1, 0, 'Atlético Mineiro', 2, 0, 86532003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532104, 2, 2, 'Empate', 5, 0, 86532004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532105, 3, 1, 'Grêmio', 4, 1, 86532005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532106, 1, 2, 'Corinthians', 6, 0, 86532006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532107, 4, 0, 'São Paulo', 2, 0, 86532007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532108, 0, 1, 'Atlético Mineiro', 3, 0, 86532008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532109, 2, 1, 'Internacional', 4, 1, 86532009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532110, 1, 1, 'Empate', 5, 0, 86532010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532111, 3, 0, 'Flamengo', 1, 0, 86532011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532112, 0, 2, 'Internacional', 4, 0, 86532012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532113, 2, 1, 'Palmeiras', 3, 1, 86532013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532114, 1, 3, 'Grêmio', 5, 0, 86532014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532115, 4, 1, 'Atlético Mineiro', 2, 0, 86532015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532116, 0, 0, 'Empate', 6, 1, 86532016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532117, 2, 0, 'Internacional', 3, 0, 86532017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532118, 1, 2, 'Flamengo', 4, 0, 86532018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532119, 3, 1, 'Grêmio', 2, 1, 86532019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (86532120, 0, 1, 'Atlético Mineiro', 5, 0, 86532020)

-- RESULTADOS LIGA ARGENTINA 2024
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847101, 1, 2, 'River Plate', 5, 1, 92847001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847102, 3, 0, 'Racing Club', 2, 0, 92847002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847103, 0, 1, 'Estudiantes', 4, 0, 92847003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847104, 2, 1, 'Vélez Sarsfield', 3, 1, 92847004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847105, 1, 1, 'Empate', 6, 0, 92847005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847106, 0, 2, 'Racing Club', 4, 0, 92847006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847107, 3, 1, 'Independiente', 3, 1, 92847007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847108, 2, 2, 'Empate', 7, 0, 92847008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847109, 1, 0, 'Talleres', 2, 0, 92847009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847110, 4, 1, 'Rosario Central', 4, 1, 92847010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847111, 0, 3, 'Estudiantes', 5, 0, 92847011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847112, 2, 0, 'Racing Club', 3, 0, 92847012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847113, 1, 1, 'Empate', 4, 1, 92847013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847114, 3, 2, 'Independiente', 6, 0, 92847014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847115, 0, 1, 'Lanús', 3, 0, 92847015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847116, 2, 1, 'Estudiantes', 4, 1, 92847016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847117, 1, 3, 'River Plate', 5, 0, 92847017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847118, 2, 0, 'Rosario Central', 2, 0, 92847018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847119, 0, 2, 'Racing Club', 6, 1, 92847019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (92847120, 3, 1, 'Lanús', 3, 0, 92847020)

-- RESULTADOS MLS 2024
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396101, 4, 0, 'Inter Miami', 2, 0, 17396001)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396102, 1, 2, 'Atlanta United', 4, 1, 17396002)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396103, 3, 1, 'Seattle Sounders', 3, 0, 17396003)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396104, 0, 1, 'Toronto FC', 5, 0, 17396004)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396105, 2, 2, 'Empate', 6, 1, 17396005)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396106, 1, 3, 'LAFC', 4, 0, 17396006)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396107, 2, 0, 'Atlanta United', 2, 0, 17396007)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396108, 0, 2, 'Seattle Sounders', 3, 1, 17396008)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396109, 3, 0, 'Toronto FC', 1, 0, 17396009)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396110, 1, 1, 'Empate', 7, 0, 17396010)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396111, 5, 1, 'Inter Miami', 2, 0, 17396011)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396112, 0, 1, 'New York City FC', 4, 0, 17396012)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396113, 2, 1, 'LA Galaxy', 3, 1, 17396013)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396114, 1, 2, 'Vancouver Whitecaps', 5, 0, 17396014)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396115, 4, 0, 'Toronto FC', 1, 0, 17396015)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396116, 0, 3, 'LA Galaxy', 6, 1, 17396016)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396117, 2, 1, 'New York City FC', 4, 0, 17396017)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396118, 1, 0, 'Portland Timbers', 3, 0, 17396018)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396119, 3, 2, 'Vancouver Whitecaps', 5, 1, 17396019)
INTO Resultado (ID_Resultado, Goles_Local, Goles_Visitante, Equipo_Ganador, Tarjetas_Amarillas, Tarjetas_Rojas, ID_Partido) VALUES (17396120, 0, 1, 'Toronto FC', 2, 0, 17396020)
SELECT * FROM DUAL;


--Usuario
INSERT ALL
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1847293, 'Carlos', 'González', 'carlos.gonzalez@email.com', TO_DATE('2024-01-15', 'YYYY-MM-DD'), 2500.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2958174, 'María', 'López', 'maria.lopez@email.com', TO_DATE('2024-01-18', 'YYYY-MM-DD'), 1750.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619485, 'Juan', 'Martínez', 'juan.martinez@email.com', TO_DATE('2024-01-22', 'YYYY-MM-DD'), 3200.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728596, 'Ana', 'Rodríguez', 'ana.rodriguez@email.com', TO_DATE('2024-01-25', 'YYYY-MM-DD'), 850.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837147, 'Pedro', 'Sánchez', 'pedro.sanchez@email.com', TO_DATE('2024-02-01', 'YYYY-MM-DD'), 4125.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948258, 'Laura', 'Fernández', 'laura.fernandez@email.com', TO_DATE('2024-02-03', 'YYYY-MM-DD'), 675.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159369, 'Miguel', 'Torres', 'miguel.torres@email.com', TO_DATE('2024-02-08', 'YYYY-MM-DD'), 5000.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261471, 'Carmen', 'Ruiz', 'carmen.ruiz@email.com', TO_DATE('2024-02-12', 'YYYY-MM-DD'), 1200.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372582, 'José', 'Moreno', 'jose.moreno@email.com', TO_DATE('2024-02-15', 'YYYY-MM-DD'), 2850.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483693, 'Isabel', 'Jiménez', 'isabel.jimenez@email.com', TO_DATE('2024-02-20', 'YYYY-MM-DD'), 950.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594714, 'Antonio', 'Álvarez', 'antonio.alvarez@email.com', TO_DATE('2024-02-22', 'YYYY-MM-DD'), 3750.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3615825, 'Sofía', 'Romero', 'sofia.romero@email.com', TO_DATE('2024-02-28', 'YYYY-MM-DD'), 1425.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4726936, 'Francisco', 'Navarro', 'francisco.navarro@email.com', TO_DATE('2024-03-05', 'YYYY-MM-DD'), 625.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837148, 'Elena', 'Domínguez', 'elena.dominguez@email.com', TO_DATE('2024-03-08', 'YYYY-MM-DD'), 2100.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948259, 'Roberto', 'Gil', 'roberto.gil@email.com', TO_DATE('2024-03-12', 'YYYY-MM-DD'), 875.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159371, 'Cristina', 'Vázquez', 'cristina.vazquez@email.com', TO_DATE('2024-03-15', 'YYYY-MM-DD'), 4500.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261472, 'David', 'Ramos', 'david.ramos@email.com', TO_DATE('2024-03-18', 'YYYY-MM-DD'), 1650.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372583, 'Lucía', 'Castro', 'lucia.castro@email.com', TO_DATE('2024-03-22', 'YYYY-MM-DD'), 3300.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483694, 'Fernando', 'Ortega', 'fernando.ortega@email.com', TO_DATE('2024-03-25', 'YYYY-MM-DD'), 725.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594715, 'Beatriz', 'Delgado', 'beatriz.delgado@email.com', TO_DATE('2024-03-28', 'YYYY-MM-DD'), 2750.40)
SELECT * FROM DUAL;

INSERT ALL
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619486, 'Carlos', 'Martínez', 'carlos.martinez@email.com', TO_DATE('2024-04-01', 'YYYY-MM-DD'), 3500.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728597, 'Sofía', 'González', 'sofia.gonzalez@email.com', TO_DATE('2024-04-02', 'YYYY-MM-DD'), 4100.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837149, 'Gabriel', 'Hernández', 'gabriel.hernandez@email.com', TO_DATE('2024-04-05', 'YYYY-MM-DD'), 1350.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948260, 'Valeria', 'Pérez', 'valeria.perez@email.com', TO_DATE('2024-04-08', 'YYYY-MM-DD'), 900.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159372, 'Eduardo', 'Martínez', 'eduardo.martinez@email.com', TO_DATE('2024-04-10', 'YYYY-MM-DD'), 2200.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261473, 'Lorena', 'Fernández', 'lorena.fernandez@email.com', TO_DATE('2024-04-12', 'YYYY-MM-DD'), 800.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372584, 'Alberto', 'Castillo', 'alberto.castillo@email.com', TO_DATE('2024-04-14', 'YYYY-MM-DD'), 3650.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483695, 'Olga', 'Ríos', 'olga.rios@email.com', TO_DATE('2024-04-17', 'YYYY-MM-DD'), 2700.15)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594716, 'Ricardo', 'Martín', 'ricardo.martin@email.com', TO_DATE('2024-04-20', 'YYYY-MM-DD'), 4400.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619487, 'Carmen', 'Almeida', 'carmen.almeida@email.com', TO_DATE('2024-04-22', 'YYYY-MM-DD'), 1800.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728598, 'Ricardo', 'González', 'ricardo.gonzalez@email.com', TO_DATE('2024-04-25', 'YYYY-MM-DD'), 2950.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837150, 'Marta', 'Vega', 'marta.vega@email.com', TO_DATE('2024-04-27', 'YYYY-MM-DD'), 1200.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948261, 'Javier', 'Paredes', 'javier.paredes@email.com', TO_DATE('2024-04-30', 'YYYY-MM-DD'), 5100.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159373, 'Celia', 'Pérez', 'celia.perez@email.com', TO_DATE('2024-05-02', 'YYYY-MM-DD'), 2800.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261474, 'Luis', 'Gómez', 'luis.gomez@email.com', TO_DATE('2024-05-05', 'YYYY-MM-DD'), 1800.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372585, 'Bea', 'Sánchez', 'bea.sanchez@email.com', TO_DATE('2024-05-07', 'YYYY-MM-DD'), 4550.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483696, 'Simón', 'Hernández', 'simon.hernandez@email.com', TO_DATE('2024-05-10', 'YYYY-MM-DD'), 6700.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594717, 'Paula', 'Álvarez', 'paula.alvarez@email.com', TO_DATE('2024-05-12', 'YYYY-MM-DD'), 1500.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619488, 'Sandra', 'Rodríguez', 'sandra.rodriguez@email.com', TO_DATE('2024-05-15', 'YYYY-MM-DD'), 3200.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728599, 'Antonio', 'Jiménez', 'antonio.jimenez@email.com', TO_DATE('2024-05-18', 'YYYY-MM-DD'), 2350.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837151, 'Esteban', 'Villar', 'esteban.villar@email.com', TO_DATE('2024-05-20', 'YYYY-MM-DD'), 4450.00)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948262, 'Marcos', 'Mora', 'marcos.mora@email.com', TO_DATE('2024-05-23', 'YYYY-MM-DD'), 3250.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159374, 'Dolores', 'Gómez', 'dolores.gomez@email.com', TO_DATE('2024-05-25', 'YYYY-MM-DD'), 1800.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261475, 'Julia', 'González', 'julia.gonzalez@email.com', TO_DATE('2024-05-28', 'YYYY-MM-DD'), 1200.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372586, 'Andrés', 'Castro', 'andres.castro@email.com', TO_DATE('2024-05-30', 'YYYY-MM-DD'), 4050.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483697, 'Raúl', 'Romero', 'raul.romero@email.com', TO_DATE('2024-06-02', 'YYYY-MM-DD'), 5500.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594718, 'Elena', 'Vega', 'elena.vega@email.com', TO_DATE('2024-06-05', 'YYYY-MM-DD'), 2900.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619489, 'Francisco', 'Lozano', 'francisco.lozano@email.com', TO_DATE('2024-06-08', 'YYYY-MM-DD'), 2100.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728600, 'Fernando', 'Moreno', 'fernando.moreno@email.com', TO_DATE('2024-06-10', 'YYYY-MM-DD'), 5150.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837152, 'Carla', 'Serrano', 'carla.serrano@email.com', TO_DATE('2024-06-12', 'YYYY-MM-DD'), 3950.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948263, 'Pablo', 'Castillo', 'pablo.castillo@email.com', TO_DATE('2024-06-15', 'YYYY-MM-DD'), 2300.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159375, 'José', 'López', 'jose.lopez@email.com', TO_DATE('2024-06-18', 'YYYY-MM-DD'), 2850.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261476, 'Raquel', 'Gutiérrez', 'raquel.gutierrez@email.com', TO_DATE('2024-06-20', 'YYYY-MM-DD'), 2700.00)
SELECT * FROM DUAL;

INSERT ALL
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619490, 'Alfredo', 'Martínez', 'alfredo.martinez@email.com', TO_DATE('2024-06-23', 'YYYY-MM-DD'), 2100.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728601, 'Marina', 'Sánchez', 'marina.sanchez@email.com', TO_DATE('2024-06-25', 'YYYY-MM-DD'), 1800.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837153, 'Alma', 'Rojas', 'alma.rojas@email.com', TO_DATE('2024-06-28', 'YYYY-MM-DD'), 4600.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948264, 'Iván', 'Pérez', 'ivan.perez@email.com', TO_DATE('2024-07-01', 'YYYY-MM-DD'), 3200.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159376, 'Lucía', 'Vázquez', 'lucia.vazquez@email.com', TO_DATE('2024-07-03', 'YYYY-MM-DD'), 2500.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261477, 'Tomás', 'González', 'tomas.gonzalez@email.com', TO_DATE('2024-07-05', 'YYYY-MM-DD'), 3900.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372587, 'Emilia', 'Jiménez', 'emilia.jimenez@email.com', TO_DATE('2024-07-08', 'YYYY-MM-DD'), 2050.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483698, 'Simona', 'Castillo', 'simona.castillo@email.com', TO_DATE('2024-07-10', 'YYYY-MM-DD'), 4500.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594719, 'Martín', 'Torres', 'martin.torres@email.com', TO_DATE('2024-07-12', 'YYYY-MM-DD'), 3550.15)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619491, 'Esteban', 'González', 'esteban.gonzalez@email.com', TO_DATE('2024-07-15', 'YYYY-MM-DD'), 4900.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728602, 'Felipe', 'Ramírez', 'felipe.ramirez@email.com', TO_DATE('2024-07-17', 'YYYY-MM-DD'), 2800.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837154, 'Raúl', 'Gutiérrez', 'raul.gutierrez@email.com', TO_DATE('2024-07-19', 'YYYY-MM-DD'), 4100.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948265, 'Nadia', 'Hernández', 'nadia.hernandez@email.com', TO_DATE('2024-07-22', 'YYYY-MM-DD'), 2300.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159377, 'Joaquín', 'Serrano', 'joaquin.serrano@email.com', TO_DATE('2024-07-24', 'YYYY-MM-DD'), 2750.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261478, 'Renata', 'Morales', 'renata.morales@email.com', TO_DATE('2024-07-26', 'YYYY-MM-DD'), 1900.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372588, 'Lorenzo', 'Álvarez', 'lorenzo.alvarez@email.com', TO_DATE('2024-07-29', 'YYYY-MM-DD'), 5000.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483699, 'Mónica', 'Vega', 'monica.vega@email.com', TO_DATE('2024-07-31', 'YYYY-MM-DD'), 3950.10)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594720, 'Oscar', 'Ríos', 'oscar.rios@email.com', TO_DATE('2024-08-02', 'YYYY-MM-DD'), 3300.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619492, 'Sandra', 'Martínez', 'sandra.martinez@email.com', TO_DATE('2024-08-04', 'YYYY-MM-DD'), 2200.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728603, 'Carlos', 'López', 'carlos.lopez@email.com', TO_DATE('2024-08-07', 'YYYY-MM-DD'), 3800.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837155, 'Esther', 'Gómez', 'esther.gomez@email.com', TO_DATE('2024-08-09', 'YYYY-MM-DD'), 2950.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948266, 'Ricardo', 'Pacheco', 'ricardo.pacheco@email.com', TO_DATE('2024-08-12', 'YYYY-MM-DD'), 2500.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159378, 'Lucía', 'Reyes', 'lucia.reyes@email.com', TO_DATE('2024-08-14', 'YYYY-MM-DD'), 2900.10)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261479, 'Jaime', 'Ramírez', 'jaime.ramirez@email.com', TO_DATE('2024-08-17', 'YYYY-MM-DD'), 2000.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372589, 'Marta', 'Moreno', 'marta.moreno@email.com', TO_DATE('2024-08-19', 'YYYY-MM-DD'), 4000.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483700, 'José', 'Martín', 'jose.martin@email.com', TO_DATE('2024-08-21', 'YYYY-MM-DD'), 2800.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594721, 'Carla', 'Vázquez', 'carla.vazquez@email.com', TO_DATE('2024-08-23', 'YYYY-MM-DD'), 3700.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619493, 'Fernando', 'Gómez', 'fernando.gomez@email.com', TO_DATE('2024-08-26', 'YYYY-MM-DD'), 4500.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728604, 'Sonia', 'Méndez', 'sonia.mendez@email.com', TO_DATE('2024-08-28', 'YYYY-MM-DD'), 2900.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837156, 'Felipe', 'Serrano', 'felipe.serrano@email.com', TO_DATE('2024-08-30', 'YYYY-MM-DD'), 3200.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948267, 'Cristina', 'Álvarez', 'cristina.alvarez@email.com', TO_DATE('2024-09-02', 'YYYY-MM-DD'), 2500.80)
SELECT * FROM DUAL;

INSERT ALL
-- USUARIOS 117-148 (Diciembre 2024 - Enero 2025)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594725, 'Enzo', 'Salinas', 'enzo.salinas@email.com', TO_DATE('2024-12-22', 'YYYY-MM-DD'), 2450.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619497, 'Regina', 'Fuentes', 'regina.fuentes@email.com', TO_DATE('2024-12-25', 'YYYY-MM-DD'), 5150.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728608, 'Leonardo', 'Campos', 'leonardo.campos@email.com', TO_DATE('2024-12-28', 'YYYY-MM-DD'), 1950.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837160, 'Abril', 'Rojas', 'abril.rojas2@email.com', TO_DATE('2025-01-02', 'YYYY-MM-DD'), 3550.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948272, 'Dante', 'Paz', 'dante.paz@email.com', TO_DATE('2025-01-05', 'YYYY-MM-DD'), 2750.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159383, 'Ariana', 'Luna', 'ariana.luna@email.com', TO_DATE('2025-01-08', 'YYYY-MM-DD'), 4450.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261484, 'Álvaro', 'Mendez', 'alvaro.mendez@email.com', TO_DATE('2025-01-12', 'YYYY-MM-DD'), 1750.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372594, 'Delfina', 'Castillo', 'delfina.castillo2@email.com', TO_DATE('2025-01-15', 'YYYY-MM-DD'), 3250.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483705, 'Patricio', 'Bravo', 'patricio.bravo@email.com', TO_DATE('2025-01-18', 'YYYY-MM-DD'), 2150.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594726, 'Julieta', 'Cortés', 'julieta.cortes@email.com', TO_DATE('2025-01-22', 'YYYY-MM-DD'), 4850.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619498, 'Rodrigo', 'Ibarra', 'rodrigo.ibarra@email.com', TO_DATE('2025-01-25', 'YYYY-MM-DD'), 1850.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728609, 'Antonella', 'Varela', 'antonella.varela@email.com', TO_DATE('2025-01-28', 'YYYY-MM-DD'), 3650.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837161, 'Agustín', 'Acosta', 'agustin.acosta@email.com', TO_DATE('2025-02-02', 'YYYY-MM-DD'), 2950.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948273, 'Florencia', 'Maldonado', 'florencia.maldonado@email.com', TO_DATE('2025-02-05', 'YYYY-MM-DD'), 1650.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159384, 'Octavio', 'Pereira', 'octavio.pereira@email.com', TO_DATE('2025-02-08', 'YYYY-MM-DD'), 4150.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261485, 'Maite', 'Sandoval', 'maite.sandoval@email.com', TO_DATE('2025-02-12', 'YYYY-MM-DD'), 2750.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372595, 'Bruno', 'Valdez', 'bruno.valdez@email.com', TO_DATE('2025-02-15', 'YYYY-MM-DD'), 3850.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483706, 'Pilar', 'Coronado', 'pilar.coronado@email.com', TO_DATE('2025-02-18', 'YYYY-MM-DD'), 1950.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594727, 'Facundo', 'Molina', 'facundo.molina@email.com', TO_DATE('2025-02-22', 'YYYY-MM-DD'), 3150.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619499, 'Alma', 'Figueroa', 'alma.figueroa@email.com', TO_DATE('2025-02-25', 'YYYY-MM-DD'), 2450.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728610, 'Bautista', 'Carrasco', 'bautista.carrasco@email.com', TO_DATE('2025-02-28', 'YYYY-MM-DD'), 4250.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837162, 'Constanza', 'Vásquez', 'constanza.vasquez@email.com', TO_DATE('2025-03-03', 'YYYY-MM-DD'), 1750.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948274, 'Aurelio', 'Paredes', 'aurelio.paredes@email.com', TO_DATE('2025-03-06', 'YYYY-MM-DD'), 3450.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159385, 'Esperanza', 'Quintero', 'esperanza.quintero@email.com', TO_DATE('2025-03-09', 'YYYY-MM-DD'), 2650.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261486, 'Máximo', 'Becerra', 'maximo.becerra@email.com', TO_DATE('2025-03-12', 'YYYY-MM-DD'), 5250.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372596, 'Jazmín', 'Cordero', 'jazmin.cordero@email.com', TO_DATE('2025-03-15', 'YYYY-MM-DD'), 1850.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483707, 'Gaspar', 'Montoya', 'gaspar.montoya@email.com', TO_DATE('2025-03-18', 'YYYY-MM-DD'), 3750.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594728, 'Micaela', 'Arias', 'micaela.arias@email.com', TO_DATE('2025-03-22', 'YYYY-MM-DD'), 2850.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619500, 'Cristóbal', 'Ponce', 'cristobal.ponce@email.com', TO_DATE('2025-03-25', 'YYYY-MM-DD'), 4150.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728611, 'Isadora', 'Cáceres', 'isadora.caceres@email.com', TO_DATE('2025-03-28', 'YYYY-MM-DD'), 1950.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837163, 'Adrián', 'Estrada', 'adrian.estrada@email.com', TO_DATE('2025-04-01', 'YYYY-MM-DD'), 3550.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948275, 'Paloma', 'Ochoa', 'paloma.ochoa@email.com', TO_DATE('2025-04-04', 'YYYY-MM-DD'), 2750.20)
SELECT * FROM DUAL;

INSERT ALL
-- USUARIOS 149-180 (Abril - Mayo 2025)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159386, 'Esteban', 'Villalobos', 'esteban.villalobos@email.com', TO_DATE('2025-04-07', 'YYYY-MM-DD'), 4850.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261487, 'Celeste', 'Bermúdez', 'celeste.bermudez@email.com', TO_DATE('2025-04-10', 'YYYY-MM-DD'), 1650.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372597, 'Damián', 'Chávez', 'damian.chavez@email.com', TO_DATE('2025-04-13', 'YYYY-MM-DD'), 3250.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483708, 'Lola', 'Esquivel', 'lola.esquivel@email.com', TO_DATE('2025-04-16', 'YYYY-MM-DD'), 2450.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594729, 'Emiliano', 'Contreras', 'emiliano.contreras@email.com', TO_DATE('2025-04-19', 'YYYY-MM-DD'), 5150.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619501, 'Guadalupe', 'Marín', 'guadalupe.marin@email.com', TO_DATE('2025-04-22', 'YYYY-MM-DD'), 1750.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728612, 'Leandro', 'Sepúlveda', 'leandro.sepulveda@email.com', TO_DATE('2025-04-25', 'YYYY-MM-DD'), 3950.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837164, 'Julieta', 'Vega', 'julieta.vega2@email.com', TO_DATE('2025-04-28', 'YYYY-MM-DD'), 2650.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948276, 'Valentín', 'Galindo', 'valentin.galindo@email.com', TO_DATE('2025-05-01', 'YYYY-MM-DD'), 4450.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159387, 'Camila', 'Morales', 'camila.morales2@email.com', TO_DATE('2025-05-04', 'YYYY-MM-DD'), 1850.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261488, 'Joaquín', 'Escobar', 'joaquin.escobar@email.com', TO_DATE('2025-05-07', 'YYYY-MM-DD'), 3150.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372598, 'Daniela', 'Restrepo', 'daniela.restrepo@email.com', TO_DATE('2025-05-10', 'YYYY-MM-DD'), 2250.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483709, 'Santino', 'Herrera', 'santino.herrera2@email.com', TO_DATE('2025-05-13', 'YYYY-MM-DD'), 4750.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594730, 'Francisca', 'Medina', 'francisca.medina2@email.com', TO_DATE('2025-05-16', 'YYYY-MM-DD'), 1950.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619502, 'Emiliano', 'Lara', 'emiliano.lara@email.com', TO_DATE('2025-05-19', 'YYYY-MM-DD'), 3450.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728613, 'Agustina', 'Pineda', 'agustina.pineda@email.com', TO_DATE('2025-05-22', 'YYYY-MM-DD'), 2550.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837165, 'Nicolás', 'Duarte', 'nicolas.duarte@email.com', TO_DATE('2025-05-25', 'YYYY-MM-DD'), 5050.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948277, 'Antonella', 'Burgos', 'antonella.burgos@email.com', TO_DATE('2025-05-28', 'YYYY-MM-DD'), 1750.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159388, 'Gael', 'Mendoza', 'gael.mendoza2@email.com', TO_DATE('2025-05-31', 'YYYY-MM-DD'), 3750.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261489, 'Mariana', 'Santander', 'mariana.santander@email.com', TO_DATE('2025-06-03', 'YYYY-MM-DD'), 2850.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372599, 'Matías', 'Cervantes', 'matias.cervantes@email.com', TO_DATE('2025-06-06', 'YYYY-MM-DD'), 4350.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483710, 'Renata', 'Gallegos', 'renata.gallegos@email.com', TO_DATE('2025-06-09', 'YYYY-MM-DD'), 1950.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594731, 'Tomás', 'Villegas', 'tomas.villegas@email.com', TO_DATE('2025-06-12', 'YYYY-MM-DD'), 3550.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619503, 'Valentina', 'Caballero', 'valentina.caballero@email.com', TO_DATE('2025-06-15', 'YYYY-MM-DD'), 2650.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728614, 'Ian', 'Montes', 'ian.montes@email.com', TO_DATE('2025-06-18', 'YYYY-MM-DD'), 4950.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837166, 'Martina', 'Valdés', 'martina.valdes@email.com', TO_DATE('2025-06-21', 'YYYY-MM-DD'), 1850.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948278, 'Axel', 'Pantoja', 'axel.pantoja@email.com', TO_DATE('2025-06-24', 'YYYY-MM-DD'), 3250.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159389, 'Luciana', 'Portillo', 'luciana.portillo@email.com', TO_DATE('2025-06-27', 'YYYY-MM-DD'), 2450.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261490, 'Dylan', 'Henríquez', 'dylan.henriquez@email.com', TO_DATE('2025-06-30', 'YYYY-MM-DD'), 4650.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372600, 'Sofía', 'Navarrete', 'sofia.navarrete@email.com', TO_DATE('2025-07-03', 'YYYY-MM-DD'), 2050.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483711, 'Sebastián', 'Ávila', 'sebastian.avila@email.com', TO_DATE('2025-07-06', 'YYYY-MM-DD'), 3850.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594732, 'Amanda', 'Solís', 'amanda.solis@email.com', TO_DATE('2025-07-09', 'YYYY-MM-DD'), 1750.20)
SELECT * FROM DUAL;

INSERT ALL
-- USUARIOS 85-116 (Septiembre-Octubre 2024)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948268, 'Diego', 'Mendoza', 'diego.mendoza@email.com', TO_DATE('2024-09-05', 'YYYY-MM-DD'), 2100.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159379, 'Valentina', 'Castro', 'valentina.castro@email.com', TO_DATE('2024-09-08', 'YYYY-MM-DD'), 1850.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261480, 'Sebastián', 'Torres', 'sebastian.torres@email.com', TO_DATE('2024-09-12', 'YYYY-MM-DD'), 3200.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372590, 'Isabella', 'Ruiz', 'isabella.ruiz@email.com', TO_DATE('2024-09-15', 'YYYY-MM-DD'), 975.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483701, 'Andrés', 'Silva', 'andres.silva@email.com', TO_DATE('2024-09-18', 'YYYY-MM-DD'), 4150.60)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594722, 'Camila', 'Hernández', 'camila.hernandez@email.com', TO_DATE('2024-09-22', 'YYYY-MM-DD'), 2800.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619494, 'Mateo', 'García', 'mateo.garcia@email.com', TO_DATE('2024-09-25', 'YYYY-MM-DD'), 1650.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728605, 'Sofía', 'López', 'sofia.lopez2@email.com', TO_DATE('2024-09-28', 'YYYY-MM-DD'), 3850.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837157, 'Nicolás', 'Ramírez', 'nicolas.ramirez@email.com', TO_DATE('2024-10-02', 'YYYY-MM-DD'), 2200.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948269, 'Martina', 'Morales', 'martina.morales@email.com', TO_DATE('2024-10-05', 'YYYY-MM-DD'), 1400.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159380, 'Lucas', 'Vargas', 'lucas.vargas@email.com', TO_DATE('2024-10-08', 'YYYY-MM-DD'), 5200.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261481, 'Emma', 'Jiménez', 'emma.jimenez@email.com', TO_DATE('2024-10-12', 'YYYY-MM-DD'), 2950.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372591, 'Santiago', 'Cruz', 'santiago.cruz@email.com', TO_DATE('2024-10-15', 'YYYY-MM-DD'), 1750.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483702, 'Mía', 'Ortega', 'mia.ortega@email.com', TO_DATE('2024-10-18', 'YYYY-MM-DD'), 3650.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594723, 'Thiago', 'Romero', 'thiago.romero@email.com', TO_DATE('2024-10-22', 'YYYY-MM-DD'), 2150.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619495, 'Olivia', 'Díaz', 'olivia.diaz@email.com', TO_DATE('2024-10-25', 'YYYY-MM-DD'), 4100.55)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728606, 'Emilio', 'Soto', 'emilio.soto@email.com', TO_DATE('2024-10-28', 'YYYY-MM-DD'), 1850.90)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837158, 'Zoe', 'Medina', 'zoe.medina@email.com', TO_DATE('2024-11-02', 'YYYY-MM-DD'), 2750.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948270, 'Joaquín', 'Aguilar', 'joaquin.aguilar@email.com', TO_DATE('2024-11-05', 'YYYY-MM-DD'), 3350.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159381, 'Luna', 'Peña', 'luna.pena@email.com', TO_DATE('2024-11-08', 'YYYY-MM-DD'), 1950.15)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261482, 'Gabriel', 'Vega', 'gabriel.vega2@email.com', TO_DATE('2024-11-12', 'YYYY-MM-DD'), 4850.80)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372592, 'Amelia', 'Santos', 'amelia.santos@email.com', TO_DATE('2024-11-15', 'YYYY-MM-DD'), 2650.35)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483703, 'Maximiliano', 'Ramos', 'maximiliano.ramos@email.com', TO_DATE('2024-11-18', 'YYYY-MM-DD'), 1750.70)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594724, 'Victoria', 'Flores', 'victoria.flores@email.com', TO_DATE('2024-11-22', 'YYYY-MM-DD'), 3450.25)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619496, 'Alessandro', 'Guerrero', 'alessandro.guerrero@email.com', TO_DATE('2024-11-25', 'YYYY-MM-DD'), 2250.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728607, 'Catalina', 'Herrera', 'catalina.herrera@email.com', TO_DATE('2024-11-28', 'YYYY-MM-DD'), 4650.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837159, 'Benjamín', 'Moreno', 'benjamin.moreno2@email.com', TO_DATE('2024-12-02', 'YYYY-MM-DD'), 1850.45)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948271, 'Renata', 'Cabrera', 'renata.cabrera@email.com', TO_DATE('2024-12-05', 'YYYY-MM-DD'), 3150.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159382, 'Ignacio', 'Delgado', 'ignacio.delgado@email.com', TO_DATE('2024-12-08', 'YYYY-MM-DD'), 2850.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261483, 'Bianca', 'Navarro', 'bianca.navarro@email.com', TO_DATE('2024-12-12', 'YYYY-MM-DD'), 4250.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372593, 'Tomás', 'Espinoza', 'tomas.espinoza@email.com', TO_DATE('2024-12-15', 'YYYY-MM-DD'), 1650.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483704, 'Valeria', 'Miranda', 'valeria.miranda@email.com', TO_DATE('2024-12-18', 'YYYY-MM-DD'), 3750.60)
SELECT * FROM DUAL;

INSERT ALL
-- USUARIOS 181-200 (Julio - Agosto 2025) - ÚLTIMOS 20 USUARIOS
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619504, 'Bruno', 'Arredondo', 'bruno.arredondo@email.com', TO_DATE('2025-07-12', 'YYYY-MM-DD'), 4550.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728615, 'Valeria', 'Espejo', 'valeria.espejo@email.com', TO_DATE('2025-07-15', 'YYYY-MM-DD'), 2350.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837167, 'Lautaro', 'Maldonado', 'lautaro.maldonado@email.com', TO_DATE('2025-07-18', 'YYYY-MM-DD'), 3450.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948279, 'Isidora', 'Tapia', 'isidora.tapia@email.com', TO_DATE('2025-07-21', 'YYYY-MM-DD'), 1950.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159390, 'Agustín', 'Ibáñez', 'agustin.ibanez@email.com', TO_DATE('2025-07-24', 'YYYY-MM-DD'), 4850.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261491, 'Trinidad', 'Henríquez', 'trinidad.henriquez@email.com', TO_DATE('2025-07-27', 'YYYY-MM-DD'), 2650.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372601, 'Emilio', 'Villarroel', 'emilio.villarroel@email.com', TO_DATE('2025-07-30', 'YYYY-MM-DD'), 3750.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483712, 'Macarena', 'Briceño', 'macarena.briceno@email.com', TO_DATE('2025-08-02', 'YYYY-MM-DD'), 1850.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594733, 'Gonzalo', 'Pizarro', 'gonzalo.pizarro@email.com', TO_DATE('2025-08-05', 'YYYY-MM-DD'), 5150.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619505, 'Fernanda', 'Carvajal', 'fernanda.carvajal@email.com', TO_DATE('2025-08-08', 'YYYY-MM-DD'), 2450.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728616, 'Rodrigo', 'Montero', 'rodrigo.montero2@email.com', TO_DATE('2025-08-11', 'YYYY-MM-DD'), 3950.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (5837168, 'Javiera', 'Salazar', 'javiera.salazar@email.com', TO_DATE('2025-08-14', 'YYYY-MM-DD'), 1750.30)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (6948280, 'Felipe', 'Andrade', 'felipe.andrade@email.com', TO_DATE('2025-08-17', 'YYYY-MM-DD'), 4250.95)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (7159391, 'Antonia', 'Leiva', 'antonia.leiva@email.com', TO_DATE('2025-08-20', 'YYYY-MM-DD'), 2850.40)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (8261492, 'Cristian', 'Córdoba', 'cristian.cordoba@email.com', TO_DATE('2025-08-23', 'YYYY-MM-DD'), 3650.65)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (9372602, 'Josefa', 'Orellana', 'josefa.orellana@email.com', TO_DATE('2025-08-26', 'YYYY-MM-DD'), 2150.20)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (1483713, 'Vicente', 'Guerrero', 'vicente.guerrero2@email.com', TO_DATE('2025-08-29', 'YYYY-MM-DD'), 4750.85)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (2594734, 'Agustina', 'Vera', 'agustina.vera@email.com', TO_DATE('2025-09-01', 'YYYY-MM-DD'), 1950.50)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (3619506, 'Franco', 'Peña', 'franco.pena2@email.com', TO_DATE('2025-09-04', 'YYYY-MM-DD'), 3550.75)
INTO Usuario (ID_Usuario, Nombre, Apellido, Correo, Fecha_Registro, Saldo) VALUES (4728617, 'Monserrat', 'Robles', 'monserrat.robles@email.com', TO_DATE('2025-09-07', 'YYYY-MM-DD'), 2650.30)
SELECT * FROM DUAL;


-- Modalidad
INSERT ALL
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (1847293, 'Resultado Final', 'Apuesta al resultado final del partido: Local, Visitante o Empate')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (2958174, 'Más/Menos Goles', 'Apuesta si el total de goles será mayor o menor a un número determinado')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (3619485, 'Ambos Equipos Marcan', 'Apuesta si ambos equipos anotarán al menos un gol')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (4728596, 'Primer Gol', 'Apuesta sobre qué equipo marcará el primer gol del partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (5837147, 'Resultado Primer Tiempo', 'Apuesta al resultado del primer tiempo del partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (6948258, 'Total Tarjetas', 'Apuesta al número total de tarjetas en el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (7159369, 'Goleador', 'Apuesta a qué jugador marcará gol en el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (8261471, 'Handicap Asiático', 'Apuesta con ventaja o desventaja de goles a uno de los equipos')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (9372582, 'Córners', 'Apuesta al número total de tiros de esquina en el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (1483693, 'Expulsados', 'Apuesta si habrá tarjetas rojas en el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (2594714, 'Goles en Tiempo Agregado', 'Apuesta si se marcarán goles en tiempo de descuento')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (3615825, 'Resultado Exacto', 'Apuesta al marcador exacto del partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (4726936, 'Doble Oportunidad', 'Apuesta que combina dos resultados posibles')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (5837148, 'Más/Menos Goles Equipo', 'Apuesta si un equipo específico marcará más o menos goles')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (6948259, 'Minuto Primer Gol', 'Apuesta en qué minuto se marcará el primer gol')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (7159371, 'Penalti en el Partido', 'Apuesta si habrá penalti durante el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (8261472, 'Fuera de Juego', 'Apuesta al número de fueras de juego en el partido')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (9372583, 'Gol de Cabeza', 'Apuesta si se marcará algún gol de cabeza')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (1483694, 'Múltiple', 'Combinación de múltiples apuestas en diferentes partidos')
INTO Modalidad (ID_Modalidad, Tipo_Modalidad, Descr_Modalidad) VALUES (2594715, 'En Vivo', 'Apuestas realizadas durante el desarrollo del partido')
SELECT * FROM DUAL;

--Apuestas

INSERT ALL
-- APUESTAS FINALIZADAS - GANADAS
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745201, DATE '2024-08-17', 50.00, 'GANADA', 'Real Madrid Gana', 1.85, 92.50, 1847293, 18745001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745202, DATE '2024-08-17', 100.00, 'GANADA', 'Más de 2.5 Goles', 1.75, 175.00, 2958174, 18745001, 2958174)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745203, DATE '2024-08-18', 75.00, 'GANADA', 'Atlético Madrid Gana', 2.20, 165.00, 3619485, 18745002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745204, DATE '2024-08-18', 40.00, 'GANADA', 'Empate', 3.10, 124.00, 4728596, 18745003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745205, DATE '2024-08-19', 60.00, 'GANADA', 'Real Betis Gana', 2.75, 165.00, 5837147, 18745004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745206, DATE '2024-08-20', 90.00, 'GANADA', 'Villarreal CF Gana', 1.95, 175.50, 6948258, 18745005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745207, DATE '2024-08-24', 35.00, 'GANADA', 'Atlético Madrid Gana', 2.40, 84.00, 7159369, 18745006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745208, DATE '2024-08-25', 120.00, 'GANADA', 'Real Madrid Gana', 2.10, 252.00, 8261471, 18745007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745209, DATE '2024-08-26', 55.00, 'GANADA', 'Sevilla FC Gana', 1.80, 99.00, 9372582, 18745008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745210, DATE '2024-08-26', 25.00, 'GANADA', 'Empate', 3.20, 80.00, 1483693, 18745009, 1847293)

-- APUESTAS FINALIZADAS - PERDIDAS
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863201, DATE '2024-08-16', 25.00, 'PERDIDA', 'Arsenal Gana', 2.10, 52.50, 2594714, 29863001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863202, DATE '2024-08-17', 80.00, 'PERDIDA', 'Chelsea Gana', 2.40, 192.00, 3615825, 29863002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863203, DATE '2024-08-18', 45.00, 'PERDIDA', 'Manchester United Gana', 1.95, 87.75, 4726936, 29863003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863204, DATE '2024-08-18', 30.00, 'PERDIDA', 'Aston Villa Gana', 1.85, 55.50, 5837148, 29863004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863205, DATE '2024-08-19', 65.00, 'PERDIDA', 'West Ham United Gana', 2.60, 169.00, 6948259, 29863005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863206, DATE '2024-08-23', 50.00, 'PERDIDA', 'Liverpool Gana', 1.70, 85.00, 7159371, 29863006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863207, DATE '2024-08-24', 40.00, 'PERDIDA', 'Manchester City Gana', 1.65, 66.00, 8261472, 29863007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863208, DATE '2024-08-25', 75.00, 'PERDIDA', 'Manchester United Gana', 2.20, 165.00, 9372583, 29863008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863209, DATE '2024-08-25', 35.00, 'PERDIDA', 'Newcastle United Gana', 1.90, 66.50, 1483694, 29863009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863210, DATE '2024-08-26', 20.00, 'PERDIDA', 'West Ham United Gana', 2.80, 56.00, 2594715, 29863010, 1847293)

-- APUESTAS SERIE A
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571201, DATE '2024-08-18', 85.00, 'GANADA', 'AC Milan Gana', 2.15, 182.75, 1847293, 34571001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571202, DATE '2024-08-19', 70.00, 'GANADA', 'Inter Milan Gana', 1.80, 126.00, 2958174, 34571002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571203, DATE '2024-08-20', 40.00, 'GANADA', 'Lazio Gana', 2.40, 96.00, 3619485, 34571003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571204, DATE '2024-08-20', 95.00, 'GANADA', 'Atalanta Gana', 1.95, 185.25, 4728596, 34571004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571205, DATE '2024-08-21', 30.00, 'GANADA', 'Empate', 3.40, 102.00, 5837147, 34571005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571206, DATE '2024-08-25', 60.00, 'GANADA', 'AC Milan Gana', 2.05, 123.00, 6948258, 34571006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571207, DATE '2024-08-26', 45.00, 'GANADA', 'Juventus Gana', 2.60, 117.00, 7159369, 34571007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571208, DATE '2024-08-27', 80.00, 'GANADA', 'Lazio Gana', 1.75, 140.00, 8261471, 34571008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571209, DATE '2024-08-27', 25.00, 'GANADA', 'Empate', 3.10, 77.50, 9372582, 34571009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571210, DATE '2024-08-28', 55.00, 'GANADA', 'Bologna Gana', 1.90, 104.50, 1483693, 34571010, 1847293)

-- APUESTAS BUNDESLIGA
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298201, DATE '2024-08-23', 100.00, 'GANADA', 'Bayern Munich Gana', 1.60, 160.00, 2594714, 41298001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298202, DATE '2024-08-24', 75.00, 'GANADA', 'RB Leipzig Gana', 1.85, 138.75, 3615825, 41298002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298203, DATE '2024-08-25', 50.00, 'GANADA', 'Empate', 3.00, 150.00, 4726936, 41298003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298204, DATE '2024-08-25', 90.00, 'GANADA', 'VfL Wolfsburg Gana', 1.70, 153.00, 5837148, 41298004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298205, DATE '2024-08-26', 35.00, 'GANADA', 'SC Freiburg Gana', 2.50, 87.50, 6948259, 41298005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298206, DATE '2024-08-30', 65.00, 'GANADA', 'Borussia Dortmund Gana', 2.10, 136.50, 7159371, 41298006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298207, DATE '2024-08-31', 40.00, 'GANADA', 'Bayern Munich Gana', 2.30, 92.00, 8261472, 41298007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298208, DATE '2024-09-01', 80.00, 'GANADA', 'Borussia M.gladbach Gana', 1.75, 140.00, 9372583, 41298008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298209, DATE '2024-09-01', 45.00, 'GANADA', 'VfL Wolfsburg Gana', 2.20, 99.00, 1483694, 41298009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298210, DATE '2024-09-02', 110.00, 'GANADA', 'SC Freiburg Gana', 1.65, 181.50, 2594715, 41298010, 1847293)

-- APUESTAS LIGUE 1
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629201, DATE '2024-08-15', 150.00, 'GANADA', 'Paris Saint-Germain Gana', 1.45, 217.50, 1847293, 57629001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629202, DATE '2024-08-16', 60.00, 'GANADA', 'Olympique Lyon Gana', 2.35, 141.00, 2958174, 57629002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629203, DATE '2024-08-17', 85.00, 'GANADA', 'Lille OSC Gana', 1.80, 153.00, 3619485, 57629003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629204, DATE '2024-08-18', 40.00, 'GANADA', 'RC Lens Gana', 2.65, 106.00, 4728596, 57629004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629205, DATE '2024-08-19', 70.00, 'GANADA', 'Montpellier HSC Gana', 1.95, 136.50, 5837147, 57629005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629206, DATE '2024-08-22', 55.00, 'GANADA', 'Olympique Marseille Gana', 2.10, 115.50, 6948258, 57629006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629207, DATE '2024-08-23', 95.00, 'GANADA', 'Paris Saint-Germain Gana', 1.55, 147.25, 7159369, 57629007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629208, DATE '2024-08-24', 30.00, 'GANADA', 'Lille OSC Gana', 2.45, 73.50, 8261471, 57629008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629209, DATE '2024-08-25', 75.00, 'GANADA', 'RC Lens Gana', 1.85, 138.75, 9372582, 57629009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629210, DATE '2024-08-26', 25.00, 'GANADA', 'Empate', 3.20, 80.00, 1483693, 57629010, 1847293)

-- APUESTAS BRASILEIRÃO
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532201, DATE '2024-04-13', 80.00, 'GANADA', 'Flamengo Gana', 1.75, 140.00, 2594714, 86532001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532202, DATE '2024-04-14', 65.00, 'GANADA', 'São Paulo Gana', 2.30, 149.50, 3615825, 86532002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532203, DATE '2024-04-15', 50.00, 'GANADA', 'Atlético Mineiro Gana', 2.05, 102.50, 4726936, 86532003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532204, DATE '2024-04-15', 35.00, 'GANADA', 'Empate', 3.10, 108.50, 5837148, 86532004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532205, DATE '2024-04-16', 90.00, 'GANADA', 'Grêmio Gana', 1.90, 171.00, 6948259, 86532005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532206, DATE '2024-04-20', 45.00, 'GANADA', 'Corinthians Gana', 2.15, 96.75, 7159371, 86532006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532207, DATE '2024-04-21', 100.00, 'GANADA', 'São Paulo Gana', 1.60, 160.00, 8261472, 86532007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532208, DATE '2024-04-22', 60.00, 'GANADA', 'Atlético Mineiro Gana', 2.40, 144.00, 9372583, 86532008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532209, DATE '2024-04-22', 75.00, 'GANADA', 'Internacional Gana', 1.85, 138.75, 1483694, 86532009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532210, DATE '2024-04-23', 30.00, 'GANADA', 'Empate', 3.25, 97.50, 2594715, 86532010, 1847293)

-- APUESTAS LIGA ARGENTINA
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847201, DATE '2024-01-26', 120.00, 'GANADA', 'River Plate Gana', 2.05, 246.00, 1847293, 92847001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847202, DATE '2024-01-27', 85.00, 'GANADA', 'Racing Club Gana', 1.80, 153.00, 2958174, 92847002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847203, DATE '2024-01-28', 55.00, 'GANADA', 'Estudiantes Gana', 2.35, 129.25, 3619485, 92847003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847204, DATE '2024-01-29', 70.00, 'GANADA', 'Vélez Sarsfield Gana', 1.95, 136.50, 4728596, 92847004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847205, DATE '2024-01-30', 40.00, 'GANADA', 'Empate', 3.15, 126.00, 5837147, 92847005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847206, DATE '2024-02-02', 65.00, 'GANADA', 'Racing Club Gana', 2.25, 146.25, 6948258, 92847006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847207, DATE '2024-02-03', 95.00, 'GANADA', 'Independiente Gana', 1.70, 161.50, 7159369, 92847007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847208, DATE '2024-02-04', 50.00, 'GANADA', 'Empate', 3.00, 150.00, 8261471, 92847008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847209, DATE '2024-02-05', 80.00, 'GANADA', 'Talleres Gana', 2.10, 168.00, 9372582, 92847009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847210, DATE '2024-02-06', 45.00, 'GANADA', 'Rosario Central Gana', 1.85, 83.25, 1483693, 92847010, 1847293)

-- APUESTAS MLS
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396201, DATE '2024-02-24', 200.00, 'GANADA', 'Inter Miami Gana', 1.50, 300.00, 2594714, 17396001, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396202, DATE '2024-02-25', 75.00, 'GANADA', 'Atlanta United Gana', 2.20, 165.00, 3615825, 17396002, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396203, DATE '2024-02-26', 90.00, 'GANADA', 'Seattle Sounders Gana', 1.85, 166.50, 4726936, 17396003, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396204, DATE '2024-02-26', 60.00, 'GANADA', 'Toronto FC Gana', 2.45, 147.00, 5837148, 17396004, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396205, DATE '2024-02-27', 35.00, 'GANADA', 'Empate', 3.10, 108.50, 6948259, 17396005, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396206, DATE '2024-03-02', 85.00, 'GANADA', 'LAFC Gana', 2.05, 174.25, 7159371, 17396006, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396207, DATE '2024-03-03', 55.00, 'GANADA', 'Atlanta United Gana', 1.90, 104.50, 8261472, 17396007, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396208, DATE '2024-03-04', 70.00, 'GANADA', 'Seattle Sounders Gana', 2.30, 161.00, 9372583, 17396008, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396209, DATE '2024-03-04', 100.00, 'GANADA', 'Toronto FC Gana', 1.75, 175.00, 1483694, 17396009, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396210, DATE '2024-03-05', 25.00, 'GANADA', 'Empate', 3.25, 81.25, 2594715, 17396010, 1847293)

-- APUESTAS MÚLTIPLES Y ESPECIALES
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745301, DATE '2024-09-01', 150.00, 'GANADA', 'Más de 4.5 Goles', 2.80, 420.00, 1847293, 18745013, 2958174)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745302, DATE '2024-09-02', 80.00, 'GANADA', 'Ambos Equipos Marcan', 1.65, 132.00, 2958174, 18745014, 3619485)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863301, DATE '2024-08-30', 120.00, 'GANADA', 'Más de 3 Tarjetas', 1.85, 222.00, 3619485, 29863011, 6948258)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863302, DATE '2024-08-31', 95.00, 'PERDIDA', 'Liverpool Gana', 1.95, 185.25, 4728596, 29863012, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571301, DATE '2024-09-01', 65.00, 'GANADA', 'Gol de Cabeza', 2.50, 162.50, 5837147, 34571012, 9372582)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571302, DATE '2024-09-02', 40.00, 'GANADA', 'Primer Gol Inter Milan', 1.75, 70.00, 6948258, 34571012, 4728596)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298301, DATE '2024-09-13', 110.00, 'GANADA', 'Bayern Munich 2-0', 3.20, 352.00, 7159369, 41298011, 3615825)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298302, DATE '2024-09-14', 75.00, 'PERDIDA', 'RB Leipzig Gana', 2.10, 157.50, 8261471, 41298012, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629301, DATE '2024-08-29', 180.00, 'GANADA', 'PSG Más de 4 Goles', 2.40, 432.00, 9372582, 57629011, 5837147)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (57629302, DATE '2024-08-30', 50.00, 'GANADA', 'Mbappé Goleador', 1.90, 95.00, 1483693, 57629011, 7159369)

-- APUESTAS EN VIVO (DURANTE EL PARTIDO)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532301, DATE '2024-04-28', 60.00, 'GANADA', 'Flamengo Próximo Gol', 2.20, 132.00, 2594714, 86532011, 2594715)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (86532302, DATE '2024-04-29', 85.00, 'PERDIDA', 'Penalti en 2do Tiempo', 3.50, 297.50, 3615825, 86532013, 7159371)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847301, DATE '2024-02-10', 45.00, 'GANADA', 'Estudiantes Gana 2da Mitad', 2.80, 126.00, 4726936, 92847011, 2594715)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (92847302, DATE '2024-02-11', 70.00, 'GANADA', 'Racing Mantiene Ventaja', 1.65, 115.50, 5837147, 92847012, 2594715)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396301, DATE '2024-03-09', 125.00, 'GANADA', 'Messi Hat-trick', 4.50, 562.50, 6948258, 17396011, 7159369)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (17396302, DATE '2024-03-10', 35.00, 'PERDIDA', 'LAFC Remonta', 3.80, 133.00, 7159369, 17396012, 2594715)

-- APUESTAS ACTIVAS (PARTIDOS FUTUROS)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745401, DATE '2025-01-10', 120.00, 'ACTIVA', 'Real Madrid Gana', 1.75, 210.00, 8261471, 18745101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745402, DATE '2025-01-12', 80.00, 'ACTIVA', 'Más de 2.5 Goles', 1.95, 156.00, 9372582, 18745101, 2958174)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745403, DATE '2025-01-15', 95.00, 'ACTIVA', 'Atlético Madrid Empate', 2.80, 266.00, 1483693, 18745101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745404, DATE '2025-01-17', 65.00, 'ACTIVA', 'Barcelona Gana', 1.85, 120.25, 2594714, 18745102, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745405, DATE '2025-01-19', 50.00, 'ACTIVA', 'Ambos Equipos Marcan', 1.70, 85.00, 3615825, 18745102, 3619485)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863401, DATE '2025-01-08', 150.00, 'ACTIVA', 'Manchester City Gana', 1.60, 240.00, 4726936, 29863101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863402, DATE '2025-01-11', 75.00, 'ACTIVA', 'Arsenal Empate', 3.20, 240.00, 5837147, 29863101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863403, DATE '2025-01-13', 90.00, 'ACTIVA', 'Liverpool Gana', 1.90, 171.00, 6948258, 29863102, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863404, DATE '2025-01-14', 40.00, 'ACTIVA', 'Más de 3.5 Goles', 2.60, 104.00, 7159369, 29863102, 2958174)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863405, DATE '2025-01-16', 110.00, 'ACTIVA', 'Chelsea Resultado Exacto 2-1', 5.20, 572.00, 8261471, 29863102, 3615825)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571401, DATE '2025-01-09', 85.00, 'ACTIVA', 'Juventus Gana', 2.10, 178.50, 9372582, 34571101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571402, DATE '2025-01-12', 70.00, 'ACTIVA', 'AC Milan Doble Oportunidad', 1.45, 101.50, 1483693, 34571101, 4726936)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571403, DATE '2025-01-15', 55.00, 'ACTIVA', 'Inter Milan Gana', 1.80, 99.00, 2594714, 34571102, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571404, DATE '2025-01-17', 100.00, 'ACTIVA', 'Napoli Primer Tiempo', 2.30, 230.00, 3615825, 34571102, 5837147)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (34571405, DATE '2025-01-19', 45.00, 'ACTIVA', 'Más de 5 Tarjetas', 2.80, 126.00, 4726936, 34571103, 6948258)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298401, DATE '2025-01-07', 130.00, 'ACTIVA', 'Bayern Munich Gana', 1.55, 201.50, 5837147, 41298101, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298402, DATE '2025-01-10', 60.00, 'ACTIVA', 'Dortmund Handicap +1', 1.85, 111.00, 6948258, 41298101, 8261471)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298403, DATE '2025-01-13', 80.00, 'ACTIVA', 'RB Leipzig Gana', 2.05, 164.00, 7159369, 41298102, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298404, DATE '2025-01-15', 95.00, 'ACTIVA', 'Bayer Leverkusen Empate', 3.40, 323.00, 8261471, 41298102, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (41298405, DATE '2025-01-17', 35.00, 'ACTIVA', 'Gol en Minuto 90+', 4.20, 147.00, 9372582, 41298103, 2594714)

-- APUESTAS MÚLTIPLES ACTIVAS
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (99999401, DATE '2025-01-05', 200.00, 'ACTIVA', 'Triple: Real Madrid + Man City + Bayern', 4.80, 960.00, 1483693, 18745101, 1483694)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (99999402, DATE '2025-01-06', 150.00, 'ACTIVA', 'Combo: Barcelona + Liverpool + Inter', 3.60, 540.00, 2594714, 18745102, 1483694)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (99999403, DATE '2025-01-08', 100.00, 'ACTIVA', 'Sistema: 4 Equipos Europeos', 6.20, 620.00, 3615825, 29863101, 1483694)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (99999404, DATE '2025-01-09', 75.00, 'ACTIVA', 'Acumulador: Top 5 Ligas', 8.50, 637.50, 4726936, 34571101, 1483694)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (99999405, DATE '2025-01-11', 50.00, 'ACTIVA', 'Quinquiña Europea', 12.40, 620.00, 5837147, 41298101, 1483694)

-- APUESTAS ADICIONALES PARA COMPLETAR 200
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745501, DATE '2024-09-15', 65.00, 'GANADA', 'Real Madrid Gana', 1.85, 120.25, 6948258, 18745016, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745502, DATE '2024-09-15', 45.00, 'GANADA', 'Más de 1.5 Goles', 1.55, 69.75, 7159369, 18745017, 2958174)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745503, DATE '2024-09-16', 80.00, 'GANADA', 'Empate', 3.10, 248.00, 8261471, 18745018, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745504, DATE '2024-09-16', 35.00, 'GANADA', 'Villarreal CF Gana', 2.25, 78.75, 9372582, 18745019, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (18745505, DATE '2024-09-17', 25.00, 'GANADA', 'Empate', 3.45, 86.25, 1483693, 18745020, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863501, DATE '2024-09-14', 90.00, 'PERDIDA', 'Arsenal Gana', 1.95, 175.50, 2594714, 29863016, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863502, DATE '2024-09-14', 55.00, 'GANADA', 'Empate', 3.20, 176.00, 3615825, 29863017, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863503, DATE '2024-09-15', 120.00, 'GANADA', 'Manchester City Gana', 1.70, 204.00, 4726936, 29863018, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863504, DATE '2024-09-15', 40.00, 'GANADA', 'West Ham United Gana', 2.80, 112.00, 5837147, 29863019, 1847293)
INTO Apuesta (ID_Apuesta, Fecha_Apuesta, Monto, Estado, Prediccion, Cuota, Ganancia_Potencial, ID_Usuario, ID_Partido, ID_Modalidad) VALUES (29863505, DATE '2024-09-16', 75.00, 'GANADA', 'Aston Villa Gana', 2.15, 161.25, 6948258, 29863020, 1847293)
SELECT * FROM DUAL;


--Transacciones
INSERT ALL
-- DEPÓSITOS INICIALES (REGISTRO DE USUARIOS)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18472001, 'DEPOSITO', 3000.00, TIMESTAMP '2024-01-15 10:30:00', 'Depósito inicial registro', 1847293, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29581002, 'DEPOSITO', 2000.00, TIMESTAMP '2024-01-18 14:15:00', 'Depósito inicial registro', 2958174, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (36194003, 'DEPOSITO', 3500.00, TIMESTAMP '2024-01-22 09:45:00', 'Depósito inicial registro', 3619485, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (47285004, 'DEPOSITO', 1000.00, TIMESTAMP '2024-01-25 16:20:00', 'Depósito inicial registro', 4728596, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (58371005, 'DEPOSITO', 5000.00, TIMESTAMP '2024-02-01 11:10:00', 'Depósito inicial registro', 5837147, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (69482006, 'DEPOSITO', 2500.00, TIMESTAMP '2024-02-03 15:45:00', 'Depósito inicial registro', 6948258, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (71593007, 'DEPOSITO', 1800.00, TIMESTAMP '2024-02-08 12:30:00', 'Depósito inicial registro', 7159369, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (82614008, 'DEPOSITO', 4200.00, TIMESTAMP '2024-02-12 08:45:00', 'Depósito inicial registro', 8261471, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (93725009, 'DEPOSITO', 3100.00, TIMESTAMP '2024-02-15 17:20:00', 'Depósito inicial registro', 9372582, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (14836010, 'DEPOSITO', 2200.00, TIMESTAMP '2024-02-20 13:15:00', 'Depósito inicial registro', 1483693, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (25947011, 'DEPOSITO', 3800.00, TIMESTAMP '2024-02-22 10:00:00', 'Depósito inicial registro', 2594714, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (36158012, 'DEPOSITO', 1600.00, TIMESTAMP '2024-02-28 16:30:00', 'Depósito inicial registro', 3615825, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (47269013, 'DEPOSITO', 2800.00, TIMESTAMP '2024-03-05 11:45:00', 'Depósito inicial registro', 4726936, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (58371014, 'DEPOSITO', 2300.00, TIMESTAMP '2024-03-08 14:20:00', 'Depósito inicial registro', 5837148, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (69482015, 'DEPOSITO', 4500.00, TIMESTAMP '2024-03-12 09:30:00', 'Depósito inicial registro', 6948259, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (71593016, 'DEPOSITO', 1900.00, TIMESTAMP '2024-03-15 15:10:00', 'Depósito inicial registro', 7159371, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (82614017, 'DEPOSITO', 3400.00, TIMESTAMP '2024-03-18 12:50:00', 'Depósito inicial registro', 8261472, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (93725018, 'DEPOSITO', 2700.00, TIMESTAMP '2024-03-22 16:40:00', 'Depósito inicial registro', 9372583, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (14836019, 'DEPOSITO', 1400.00, TIMESTAMP '2024-03-25 13:25:00', 'Depósito inicial registro', 1483694, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (25947020, 'DEPOSITO', 3200.00, TIMESTAMP '2024-03-28 10:15:00', 'Depósito inicial registro', 2594715, NULL)

-- APUESTAS REALIZADAS (DÉBITOS) - LA LIGA
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745021, 'APUESTA', -50.00, TIMESTAMP '2024-08-17 19:30:00', 'Apuesta Real Madrid vs Barcelona', 1847293, 18745201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745022, 'APUESTA', -100.00, TIMESTAMP '2024-08-17 19:45:00', 'Apuesta Real Madrid vs Barcelona', 2958174, 18745202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745023, 'APUESTA', -75.00, TIMESTAMP '2024-08-18 18:15:00', 'Apuesta Atlético vs Athletic', 3619485, 18745203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745024, 'APUESTA', -40.00, TIMESTAMP '2024-08-18 18:30:00', 'Apuesta Real Sociedad vs Sevilla', 4728596, 18745204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745025, 'APUESTA', -60.00, TIMESTAMP '2024-08-19 17:45:00', 'Apuesta Valencia vs Real Betis', 5837147, 18745205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745026, 'APUESTA', -90.00, TIMESTAMP '2024-08-20 18:00:00', 'Apuesta Villarreal vs Celta', 6948258, 18745206)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745027, 'APUESTA', -35.00, TIMESTAMP '2024-08-24 19:00:00', 'Apuesta Barcelona vs Atlético', 7159369, 18745207)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745028, 'APUESTA', -120.00, TIMESTAMP '2024-08-25 18:45:00', 'Apuesta Athletic vs Real Madrid', 8261471, 18745208)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745029, 'APUESTA', -55.00, TIMESTAMP '2024-08-26 19:15:00', 'Apuesta Sevilla vs Real Sociedad', 9372582, 18745209)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745030, 'APUESTA', -25.00, TIMESTAMP '2024-08-26 19:30:00', 'Apuesta Real Betis vs Valencia', 1483693, 18745210)

-- APUESTAS REALIZADAS (DÉBITOS) - PREMIER LEAGUE
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863031, 'APUESTA', -25.00, TIMESTAMP '2024-08-16 14:30:00', 'Apuesta Man City vs Arsenal', 2594714, 29863201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863032, 'APUESTA', -80.00, TIMESTAMP '2024-08-17 16:45:00', 'Apuesta Liverpool vs Chelsea', 3615825, 29863202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863033, 'APUESTA', -45.00, TIMESTAMP '2024-08-18 11:45:00', 'Apuesta Man United vs Tottenham', 4726936, 29863203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863034, 'APUESTA', -30.00, TIMESTAMP '2024-08-18 14:15:00', 'Apuesta Newcastle vs Aston Villa', 5837148, 29863204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863035, 'APUESTA', -65.00, TIMESTAMP '2024-08-19 16:45:00', 'Apuesta West Ham vs Brighton', 6948259, 29863205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863036, 'APUESTA', -50.00, TIMESTAMP '2024-08-23 14:30:00', 'Apuesta Arsenal vs Liverpool', 7159371, 29863206)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863037, 'APUESTA', -40.00, TIMESTAMP '2024-08-24 16:45:00', 'Apuesta Chelsea vs Man City', 8261472, 29863207)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863038, 'APUESTA', -75.00, TIMESTAMP '2024-08-25 11:45:00', 'Apuesta Tottenham vs Man United', 9372583, 29863208)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863039, 'APUESTA', -35.00, TIMESTAMP '2024-08-25 14:15:00', 'Apuesta Aston Villa vs Newcastle', 1483694, 29863209)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (29863040, 'APUESTA', -20.00, TIMESTAMP '2024-08-26 16:45:00', 'Apuesta Brighton vs West Ham', 2594715, 29863210)

-- GANANCIAS DE APUESTAS GANADAS (CRÉDITOS) - LA LIGA
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745041, 'GANANCIA', 92.50, TIMESTAMP '2024-08-18 23:15:00', 'Ganancia apuesta Real Madrid ganó', 1847293, 18745201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745042, 'GANANCIA', 175.00, TIMESTAMP '2024-08-18 23:15:00', 'Ganancia apuesta más de 2.5 goles', 2958174, 18745202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745043, 'GANANCIA', 165.00, TIMESTAMP '2024-08-18 22:45:00', 'Ganancia apuesta Atlético Madrid ganó', 3619485, 18745203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745044, 'GANANCIA', 124.00, TIMESTAMP '2024-08-18 23:00:00', 'Ganancia apuesta empate', 4728596, 18745204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745045, 'GANANCIA', 165.00, TIMESTAMP '2024-08-19 23:00:00', 'Ganancia apuesta Real Betis ganó', 5837147, 18745205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745046, 'GANANCIA', 175.50, TIMESTAMP '2024-08-20 23:00:00', 'Ganancia apuesta Villarreal ganó', 6948258, 18745206)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745047, 'GANANCIA', 84.00, TIMESTAMP '2024-08-25 22:45:00', 'Ganancia apuesta Atlético Madrid ganó', 7159369, 18745207)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745048, 'GANANCIA', 252.00, TIMESTAMP '2024-08-25 23:15:00', 'Ganancia apuesta Real Madrid ganó', 8261471, 18745208)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745049, 'GANANCIA', 99.00, TIMESTAMP '2024-08-26 23:00:00', 'Ganancia apuesta Sevilla ganó', 9372582, 18745209)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (18745050, 'GANANCIA', 80.00, TIMESTAMP '2024-08-26 23:00:00', 'Ganancia apuesta empate', 1483693, 18745210)

-- GANANCIAS DE APUESTAS GANADAS (CRÉDITOS) - SERIE A
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571051, 'GANANCIA', 182.75, TIMESTAMP '2024-08-19 23:00:00', 'Ganancia apuesta AC Milan ganó', 1847293, 34571201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571052, 'GANANCIA', 126.00, TIMESTAMP '2024-08-19 22:45:00', 'Ganancia apuesta Inter Milan ganó', 2958174, 34571202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571053, 'GANANCIA', 96.00, TIMESTAMP '2024-08-20 23:15:00', 'Ganancia apuesta Lazio ganó', 3619485, 34571203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571054, 'GANANCIA', 185.25, TIMESTAMP '2024-08-20 22:30:00', 'Ganancia apuesta Atalanta ganó', 4728596, 34571204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571055, 'GANANCIA', 102.00, TIMESTAMP '2024-08-21 23:00:00', 'Ganancia apuesta empate', 5837147, 34571205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571056, 'GANANCIA', 123.00, TIMESTAMP '2024-08-26 23:00:00', 'Ganancia apuesta AC Milan ganó', 6948258, 34571206)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571057, 'GANANCIA', 117.00, TIMESTAMP '2024-08-26 22:45:00', 'Ganancia apuesta Juventus ganó', 7159369, 34571207)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571058, 'GANANCIA', 140.00, TIMESTAMP '2024-08-27 23:15:00', 'Ganancia apuesta Lazio ganó', 8261471, 34571208)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571059, 'GANANCIA', 77.50, TIMESTAMP '2024-08-27 22:30:00', 'Ganancia apuesta empate', 9372582, 34571209)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (34571060, 'GANANCIA', 104.50, TIMESTAMP '2024-08-28 23:00:00', 'Ganancia apuesta Bologna ganó', 1483693, 34571210)

-- DEPÓSITOS ADICIONALES (RECARGAS)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001061, 'DEPOSITO', 500.00, TIMESTAMP '2024-04-15 12:00:00', 'Recarga de saldo', 1847293, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001062, 'DEPOSITO', 1000.00, TIMESTAMP '2024-05-01 15:30:00', 'Recarga de saldo', 2958174, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001063, 'DEPOSITO', 750.00, TIMESTAMP '2024-05-10 09:15:00', 'Recarga de saldo', 3619485, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001064, 'DEPOSITO', 300.00, TIMESTAMP '2024-06-05 14:45:00', 'Recarga de saldo', 4728596, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001065, 'DEPOSITO', 1200.00, TIMESTAMP '2024-06-15 11:20:00', 'Recarga de saldo', 5837147, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001066, 'DEPOSITO', 800.00, TIMESTAMP '2024-07-01 16:30:00', 'Recarga de saldo', 6948258, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001067, 'DEPOSITO', 600.00, TIMESTAMP '2024-07-10 13:45:00', 'Recarga de saldo', 7159369, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001068, 'DEPOSITO', 1500.00, TIMESTAMP '2024-08-01 10:15:00', 'Recarga de saldo', 8261471, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001069, 'DEPOSITO', 900.00, TIMESTAMP '2024-08-05 15:00:00', 'Recarga de saldo', 9372582, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99001070, 'DEPOSITO', 400.00, TIMESTAMP '2024-08-10 12:30:00', 'Recarga de saldo', 1483693, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (41298077, 'GANANCIA', 138.75, TIMESTAMP '2024-08-24 21:45:00', 'Ganancia apuesta RB Leipzig ganó', 3615825, 41298202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (41298078, 'GANANCIA', 150.00, TIMESTAMP '2024-08-25 22:00:00', 'Ganancia apuesta empate', 4726936, 41298203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (41298079, 'GANANCIA', 153.00, TIMESTAMP '2024-08-25 21:45:00', 'Ganancia apuesta Wolfsburg ganó', 5837148, 41298204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (41298080, 'GANANCIA', 87.50, TIMESTAMP '2024-08-26 22:00:00', 'Ganancia apuesta Freiburg ganó', 6948259, 41298205)

-- APUESTAS LIGUE 1
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629081, 'APUESTA', -150.00, TIMESTAMP '2024-08-15 20:15:00', 'Apuesta PSG vs Marseille', 1847293, 57629201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629082, 'APUESTA', -60.00, TIMESTAMP '2024-08-16 16:30:00', 'Apuesta Monaco vs Lyon', 2958174, 57629202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629083, 'APUESTA', -85.00, TIMESTAMP '2024-08-17 14:15:00', 'Apuesta Lille vs Nice', 3619485, 57629203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629084, 'APUESTA', -40.00, TIMESTAMP '2024-08-18 20:15:00', 'Apuesta Rennais vs Lens', 4728596, 57629204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629085, 'APUESTA', -70.00, TIMESTAMP '2024-08-19 16:30:00', 'Apuesta Montpellier vs Nantes', 5837147, 57629205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629086, 'GANANCIA', 217.50, TIMESTAMP '2024-08-16 23:00:00', 'Ganancia apuesta PSG ganó', 1847293, 57629201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629087, 'GANANCIA', 141.00, TIMESTAMP '2024-08-17 22:45:00', 'Ganancia apuesta Lyon ganó', 2958174, 57629202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629088, 'GANANCIA', 153.00, TIMESTAMP '2024-08-18 23:00:00', 'Ganancia apuesta Lille ganó', 3619485, 57629203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629089, 'GANANCIA', 106.00, TIMESTAMP '2024-08-18 22:30:00', 'Ganancia apuesta Lens ganó', 4728596, 57629204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (57629090, 'GANANCIA', 136.50, TIMESTAMP '2024-08-19 23:00:00', 'Ganancia apuesta Montpellier ganó', 5837147, 57629205)

-- APUESTAS BRASILEIRÃO
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532091, 'APUESTA', -80.00, TIMESTAMP '2024-04-13 15:30:00', 'Apuesta Flamengo vs Palmeiras', 2594714, 86532201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532092, 'APUESTA', -65.00, TIMESTAMP '2024-04-14 17:45:00', 'Apuesta Corinthians vs São Paulo', 3615825, 86532202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532093, 'APUESTA', -50.00, TIMESTAMP '2024-04-15 19:15:00', 'Apuesta Atlético MG vs Fluminense', 4726936, 86532203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532094, 'APUESTA', -35.00, TIMESTAMP '2024-04-15 15:30:00', 'Apuesta Botafogo vs Internacional', 5837148, 86532204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532095, 'APUESTA', -90.00, TIMESTAMP '2024-04-16 17:45:00', 'Apuesta Grêmio vs Santos', 6948259, 86532205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532096, 'GANANCIA', 140.00, TIMESTAMP '2024-04-14 22:00:00', 'Ganancia apuesta Flamengo ganó', 2594714, 86532201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532097, 'GANANCIA', 149.50, TIMESTAMP '2024-04-14 21:45:00', 'Ganancia apuesta São Paulo ganó', 3615825, 86532202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532098, 'GANANCIA', 102.50, TIMESTAMP '2024-04-15 22:00:00', 'Ganancia apuesta Atlético MG ganó', 4726936, 86532203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532099, 'GANANCIA', 108.50, TIMESTAMP '2024-04-15 21:30:00', 'Ganancia apuesta empate', 5837148, 86532204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (86532100, 'GANANCIA', 171.00, TIMESTAMP '2024-04-16 22:00:00', 'Ganancia apuesta Grêmio ganó', 6948259, 86532205)

-- APUESTAS LIGA ARGENTINA
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847101, 'APUESTA', -120.00, TIMESTAMP '2024-01-26 20:45:00', 'Apuesta Boca vs River', 1847293, 92847201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847102, 'APUESTA', -85.00, TIMESTAMP '2024-01-27 18:30:00', 'Apuesta Racing vs Independiente', 2958174, 92847202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847103, 'APUESTA', -55.00, TIMESTAMP '2024-01-28 20:45:00', 'Apuesta San Lorenzo vs Estudiantes', 3619485, 92847203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847104, 'APUESTA', -70.00, TIMESTAMP '2024-01-29 18:30:00', 'Apuesta Vélez vs Talleres', 4728596, 92847204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847105, 'APUESTA', -40.00, TIMESTAMP '2024-01-30 20:45:00', 'Apuesta Lanús vs Rosario Central', 5837147, 92847205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847106, 'GANANCIA', 246.00, TIMESTAMP '2024-01-27 23:00:00', 'Ganancia apuesta River ganó', 1847293, 92847201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847107, 'GANANCIA', 153.00, TIMESTAMP '2024-01-28 22:30:00', 'Ganancia apuesta Racing ganó', 2958174, 92847202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847108, 'GANANCIA', 129.25, TIMESTAMP '2024-01-29 23:00:00', 'Ganancia apuesta Estudiantes ganó', 3619485, 92847203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847109, 'GANANCIA', 136.50, TIMESTAMP '2024-01-29 22:45:00', 'Ganancia apuesta Vélez ganó', 4728596, 92847204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (92847110, 'GANANCIA', 126.00, TIMESTAMP '2024-01-30 23:00:00', 'Ganancia apuesta empate', 5837147, 92847205)

-- APUESTAS MLS
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396111, 'APUESTA', -200.00, TIMESTAMP '2024-02-24 18:45:00', 'Apuesta Inter Miami vs LA Galaxy', 2594714, 17396201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396112, 'APUESTA', -75.00, TIMESTAMP '2024-02-25 21:15:00', 'Apuesta LAFC vs Atlanta United', 3615825, 17396202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396113, 'APUESTA', -90.00, TIMESTAMP '2024-02-26 16:30:00', 'Apuesta Seattle vs NYC FC', 4726936, 17396203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396114, 'APUESTA', -60.00, TIMESTAMP '2024-02-26 19:45:00', 'Apuesta Portland vs Toronto FC', 5837148, 17396204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396115, 'APUESTA', -35.00, TIMESTAMP '2024-02-27 18:15:00', 'Apuesta Vancouver vs CF Montréal', 6948259, 17396205)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396116, 'GANANCIA', 300.00, TIMESTAMP '2024-02-25 22:00:00', 'Ganancia apuesta Inter Miami ganó (Messi efecto)', 2594714, 17396201)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396117, 'GANANCIA', 165.00, TIMESTAMP '2024-02-25 23:00:00', 'Ganancia apuesta Atlanta United ganó', 3615825, 17396202)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396118, 'GANANCIA', 166.50, TIMESTAMP '2024-02-26 22:00:00', 'Ganancia apuesta Seattle ganó', 4726936, 17396203)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396119, 'GANANCIA', 147.00, TIMESTAMP '2024-02-26 21:45:00', 'Ganancia apuesta Toronto FC ganó', 5837148, 17396204)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (17396120, 'GANANCIA', 108.50, TIMESTAMP '2024-02-27 23:00:00', 'Ganancia apuesta empate', 6948259, 17396205)

-- RETIROS DE USUARIOS
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002121, 'RETIRO', -500.00, TIMESTAMP '2024-05-15 14:20:00', 'Retiro a cuenta bancaria', 1847293, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002122, 'RETIRO', -300.00, TIMESTAMP '2024-06-01 10:45:00', 'Retiro a cuenta bancaria', 2958174, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002123, 'RETIRO', -800.00, TIMESTAMP '2024-06-10 16:30:00', 'Retiro a cuenta bancaria', 3619485, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002124, 'RETIRO', -400.00, TIMESTAMP '2024-07-05 11:15:00', 'Retiro a cuenta bancaria', 4728596, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002125, 'RETIRO', -1000.00, TIMESTAMP '2024-07-20 13:45:00', 'Retiro a cuenta bancaria', 5837147, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002126, 'RETIRO', -600.00, TIMESTAMP '2024-08-05 15:20:00', 'Retiro a cuenta bancaria', 6948258, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002127, 'RETIRO', -350.00, TIMESTAMP '2024-08-15 12:10:00', 'Retiro a cuenta bancaria', 7159369, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002128, 'RETIRO', -700.00, TIMESTAMP '2024-09-01 14:30:00', 'Retiro a cuenta bancaria', 8261471, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002129, 'RETIRO', -450.00, TIMESTAMP '2024-09-10 16:45:00', 'Retiro a cuenta bancaria', 9372582, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99002130, 'RETIRO', -250.00, TIMESTAMP '2024-09-20 11:30:00', 'Retiro a cuenta bancaria', 1483693, NULL)

-- COMISIONES DEL SISTEMA
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003131, 'COMISION', -5.00, TIMESTAMP '2024-05-15 14:25:00', 'Comisión por retiro', 1847293, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003132, 'COMISION', -3.00, TIMESTAMP '2024-06-01 10:50:00', 'Comisión por retiro', 2958174, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003133, 'COMISION', -8.00, TIMESTAMP '2024-06-10 16:35:00', 'Comisión por retiro', 3619485, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003134, 'COMISION', -4.00, TIMESTAMP '2024-07-05 11:20:00', 'Comisión por retiro', 4728596, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003135, 'COMISION', -10.00, TIMESTAMP '2024-07-20 13:50:00', 'Comisión por retiro', 5837147, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003136, 'COMISION', -6.00, TIMESTAMP '2024-08-05 15:25:00', 'Comisión por retiro', 6948258, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003137, 'COMISION', -3.50, TIMESTAMP '2024-08-15 12:15:00', 'Comisión por retiro', 7159369, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003138, 'COMISION', -7.00, TIMESTAMP '2024-09-01 14:35:00', 'Comisión por retiro', 8261471, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003139, 'COMISION', -4.50, TIMESTAMP '2024-09-10 16:50:00', 'Comisión por retiro', 9372582, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99003140, 'COMISION', -2.50, TIMESTAMP '2024-09-20 11:35:00', 'Comisión por retiro', 1483693, NULL)

-- BONOS PROMOCIONALES
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004141, 'BONO', 100.00, TIMESTAMP '2024-07-01 12:00:00', 'Bono bienvenida julio', 1847293, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004142, 'BONO', 50.00, TIMESTAMP '2024-07-01 12:00:00', 'Bono bienvenida julio', 2958174, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004143, 'BONO', 75.00, TIMESTAMP '2024-07-01 12:00:00', 'Bono bienvenida julio', 3619485, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004144, 'BONO', 30.00, TIMESTAMP '2024-08-01 12:00:00', 'Bono fidelidad agosto', 4728596, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004145, 'BONO', 120.00, TIMESTAMP '2024-08-01 12:00:00', 'Bono VIP agosto', 5837147, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004146, 'BONO', 80.00, TIMESTAMP '2024-08-15 12:00:00', 'Bono recarga agosto', 6948258, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004147, 'BONO', 60.00, TIMESTAMP '2024-09-01 12:00:00', 'Bono inicio septiembre', 7159369, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004148, 'BONO', 150.00, TIMESTAMP '2024-09-01 12:00:00', 'Bono premium septiembre', 8261471, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004149, 'BONO', 90.00, TIMESTAMP '2024-09-15 12:00:00', 'Bono actividad septiembre', 9372582, NULL)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99004150, 'BONO', 40.00, TIMESTAMP '2024-09-15 12:00:00', 'Bono lealtad septiembre', 1483693, NULL)

-- APUESTAS ACTIVAS (SIN RESULTADO AÚN)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99005151, 'APUESTA', -120.00, TIMESTAMP '2025-01-10 14:30:00', 'Apuesta futura Real Madrid vs Atlético', 8261471, 18745401)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99005152, 'APUESTA', -80.00, TIMESTAMP '2025-01-12 16:15:00', 'Apuesta futura más goles', 9372582, 18745402)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99005153, 'APUESTA', -95.00, TIMESTAMP '2025-01-15 18:30:00', 'Apuesta futura empate Atlético', 1483693, 18745403)
INTO Transacciones (ID_Transaccion, Tipo_Transac, Monto_Transac, Fecha_Hora, Descripcion, ID_Usuario, ID_Apuesta) VALUES (99005154, 'APUESTA', -65.00, TIMESTAMP '2025-01-17 17:45:00', 'Apuesta futura Barcelona gana', 2594714, 18745404)
SELECT * FROM DUAL;
























