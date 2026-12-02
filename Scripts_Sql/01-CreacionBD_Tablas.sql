/*
PROYECTO: TALLER DE MOTOCICLETAS - MULTISERVICIOS E INVERSIONES MORA E.I.R.L.
*/


IF DB_ID(N'TallerMora') IS NULL
BEGIN
    CREATE DATABASE TallerMora;
END;

USE TallerMora


ALTER DATABASE TallerMora SET RECOVERY FULL


/* =========================================================
   1. TABLAS
   ========================================================= */

IF OBJECT_ID(N'dbo.Cliente', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Cliente
    (
        IdCliente INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Cliente PRIMARY KEY,
        Nombres VARCHAR(80) NOT NULL,
        Apellidos VARCHAR(100) NOT NULL,
        DocumentoIdentidad VARCHAR(15) NOT NULL,
        Telefono VARCHAR(20) NULL,
        Direccion VARCHAR(180) NULL,
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Cliente_EstadoActivo DEFAULT (1),
        CONSTRAINT UQ_Cliente_Documento UNIQUE (DocumentoIdentidad)
    );
END;


IF OBJECT_ID(N'dbo.Motocicleta', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Motocicleta
    (
        IdMotocicleta INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Motocicleta PRIMARY KEY,
        Placa VARCHAR(15) NOT NULL,
        Marca VARCHAR(50) NOT NULL,
        Modelo VARCHAR(60) NOT NULL,
        Anio SMALLINT NULL,
        Color VARCHAR(30) NULL,
        IdCliente INT NOT NULL,
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Motocicleta_EstadoActivo DEFAULT (1),
        CONSTRAINT UQ_Motocicleta_Placa UNIQUE (Placa),
        CONSTRAINT FK_Motocicleta_Cliente FOREIGN KEY (IdCliente) REFERENCES dbo.Cliente(IdCliente),
        CONSTRAINT CK_Motocicleta_Anio CHECK (Anio IS NULL OR Anio BETWEEN 1950 AND 2100)
    );
END;


IF OBJECT_ID(N'dbo.Mecanico', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Mecanico
    (
        IdMecanico INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Mecanico PRIMARY KEY,
        Nombres VARCHAR(80) NOT NULL,
        Apellidos VARCHAR(100) NOT NULL,
        Telefono VARCHAR(20) NULL,
        Especialidad VARCHAR(100) NULL,
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Mecanico_EstadoActivo DEFAULT (1)
    );
END;


IF OBJECT_ID(N'dbo.Servicio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Servicio
    (
        IdServicio INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Servicio PRIMARY KEY,
        NombreServicio VARCHAR(100) NOT NULL,
        Descripcion VARCHAR(250) NULL,
        PrecioReferencial DECIMAL(12,2) NOT NULL,
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Servicio_EstadoActivo DEFAULT (1),
        CONSTRAINT CK_Servicio_Precio CHECK (PrecioReferencial >= 0)
    );
END;


IF OBJECT_ID(N'dbo.OrdenTrabajo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrdenTrabajo
    (
        IdOrden INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrdenTrabajo PRIMARY KEY,
        FechaIngreso DATETIME2(0) NOT NULL CONSTRAINT DF_OrdenTrabajo_Fecha DEFAULT (SYSDATETIME()),
        MotivoIngreso VARCHAR(250) NOT NULL,
        Estado VARCHAR(20) NOT NULL CONSTRAINT DF_OrdenTrabajo_Estado DEFAULT ('Registrada'),
        EstadoPago VARCHAR(20) NOT NULL CONSTRAINT DF_OrdenTrabajo_EstadoPago DEFAULT ('Pendiente'),
        Observaciones VARCHAR(500) NULL,
        IdMotocicleta INT NOT NULL,
        CONSTRAINT FK_OrdenTrabajo_Motocicleta FOREIGN KEY (IdMotocicleta) REFERENCES dbo.Motocicleta(IdMotocicleta),
        CONSTRAINT CK_OrdenTrabajo_Estado CHECK (Estado IN ('Registrada','En proceso','Finalizada','Entregada','Cancelada')),
        CONSTRAINT CK_OrdenTrabajo_EstadoPago CHECK (EstadoPago IN ('Pendiente','Parcial','Pagado'))
    );
END;



IF OBJECT_ID(N'dbo.DetalleOrdenServicio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetalleOrdenServicio
    (
        IdDetalle INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetalleOrdenServicio PRIMARY KEY,
        IdOrden INT NOT NULL,
        IdServicio INT NOT NULL,
        IdMecanico INT NOT NULL,
        PrecioAplicado DECIMAL(12,2) NOT NULL,
        Observaciones VARCHAR(250) NULL,
        CONSTRAINT FK_DetalleOrdenServicio_Orden FOREIGN KEY (IdOrden) REFERENCES dbo.OrdenTrabajo(IdOrden),
        CONSTRAINT FK_DetalleOrdenServicio_Servicio FOREIGN KEY (IdServicio) REFERENCES dbo.Servicio(IdServicio),
        CONSTRAINT FK_DetalleOrdenServicio_Mecanico FOREIGN KEY (IdMecanico) REFERENCES dbo.Mecanico(IdMecanico),
        CONSTRAINT CK_DetalleOrdenServicio_Precio CHECK (PrecioAplicado >= 0)
    );
END;


IF OBJECT_ID(N'dbo.Repuesto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Repuesto
    (
        IdRepuesto INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Repuesto PRIMARY KEY,
        CodigoOriginal VARCHAR(40) NOT NULL,
        Nombre VARCHAR(100) NOT NULL,
        Descripcion VARCHAR(250) NULL,
        Precio DECIMAL(12,2) NOT NULL,
        Stock DECIMAL(10,2) NOT NULL CONSTRAINT DF_Repuesto_Stock DEFAULT (0),
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Repuesto_EstadoActivo DEFAULT (1),
        CONSTRAINT UQ_Repuesto_CodigoOriginal UNIQUE (CodigoOriginal),
        CONSTRAINT CK_Repuesto_Precio CHECK (Precio >= 0),
        CONSTRAINT CK_Repuesto_Stock CHECK (Stock >= 0)
    );
END;


IF OBJECT_ID(N'dbo.Insumo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Insumo
    (
        IdInsumo INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Insumo PRIMARY KEY,
        Nombre VARCHAR(100) NOT NULL,
        Descripcion VARCHAR(250) NULL,
        UnidadMedida VARCHAR(30) NOT NULL,
        Precio DECIMAL(12,2) NOT NULL,
        Stock DECIMAL(10,2) NOT NULL CONSTRAINT DF_Insumo_Stock DEFAULT (0),
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Insumo_EstadoActivo DEFAULT (1),
        CONSTRAINT CK_Insumo_Precio CHECK (Precio >= 0),
        CONSTRAINT CK_Insumo_Stock CHECK (Stock >= 0)
    );
END;


IF OBJECT_ID(N'dbo.Proveedor', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Proveedor
    (
        IdProveedor INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Proveedor PRIMARY KEY,
        RazonSocial VARCHAR(150) NOT NULL,
        RUC CHAR(11) NOT NULL,
        Telefono VARCHAR(20) NULL,
        Direccion VARCHAR(180) NULL,
        EstadoActivo BIT NOT NULL CONSTRAINT DF_Proveedor_EstadoActivo DEFAULT (1),
        CONSTRAINT UQ_Proveedor_RUC UNIQUE (RUC)
    );
END;


IF OBJECT_ID(N'dbo.Compra', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Compra
    (
        IdCompra INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Compra PRIMARY KEY,
        FechaCompra DATETIME2(0) NOT NULL CONSTRAINT DF_Compra_Fecha DEFAULT (SYSDATETIME()),
        NumeroDocumento VARCHAR(40) NULL,
        TotalCompra DECIMAL(12,2) NOT NULL,
        IdProveedor INT NOT NULL,
        CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (IdProveedor) REFERENCES dbo.Proveedor(IdProveedor),
        CONSTRAINT CK_Compra_Total CHECK (TotalCompra >= 0)
    );
END;


IF OBJECT_ID(N'dbo.DetalleCompra', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetalleCompra
    (
        IdDetalleCompra INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetalleCompra PRIMARY KEY,
        IdCompra INT NOT NULL,
        IdInsumo INT NOT NULL,
        Cantidad DECIMAL(10,2) NOT NULL,
        PrecioUnitario DECIMAL(12,2) NOT NULL,
        Subtotal DECIMAL(12,2) NOT NULL,
        CONSTRAINT FK_DetalleCompra_Compra FOREIGN KEY (IdCompra) REFERENCES dbo.Compra(IdCompra),
        CONSTRAINT FK_DetalleCompra_Insumo FOREIGN KEY (IdInsumo) REFERENCES dbo.Insumo(IdInsumo),
        CONSTRAINT CK_DetalleCompra_Cantidad CHECK (Cantidad > 0),
        CONSTRAINT CK_DetalleCompra_Precio CHECK (PrecioUnitario >= 0 AND Subtotal >= 0)
    );
END;


IF OBJECT_ID(N'dbo.Pago', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Pago
    (
        IdPago INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Pago PRIMARY KEY,
        FechaPago DATETIME2(0) NOT NULL CONSTRAINT DF_Pago_Fecha DEFAULT (SYSDATETIME()),
        Monto DECIMAL(12,2) NOT NULL,
        MetodoPago VARCHAR(30) NOT NULL,
        IdOrden INT NOT NULL,
        CONSTRAINT FK_Pago_Orden FOREIGN KEY (IdOrden) REFERENCES dbo.OrdenTrabajo(IdOrden),
        CONSTRAINT CK_Pago_Monto CHECK (Monto > 0)
    );
END;


IF OBJECT_ID(N'dbo.DetalleUsoMaterial', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetalleUsoMaterial
    (
        IdDetalleUso INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetalleUsoMaterial PRIMARY KEY,
        IdOrden INT NOT NULL,
        IdRepuesto INT NULL,
        IdInsumo INT NULL,
        CantidadSolicitada DECIMAL(10,2) NOT NULL,
        CantidadUtilizada DECIMAL(10,2) NOT NULL CONSTRAINT DF_DetalleUso_Utilizada DEFAULT (0),
        CantidadDevuelta DECIMAL(10,2) NOT NULL CONSTRAINT DF_DetalleUso_Devuelta DEFAULT (0),
        EstadoMaterial VARCHAR(20) NOT NULL CONSTRAINT DF_DetalleUso_Estado DEFAULT ('Solicitado'),
        CONSTRAINT FK_DetalleUso_Orden FOREIGN KEY (IdOrden) REFERENCES dbo.OrdenTrabajo(IdOrden),
        CONSTRAINT FK_DetalleUso_Repuesto FOREIGN KEY (IdRepuesto) REFERENCES dbo.Repuesto(IdRepuesto),
        CONSTRAINT FK_DetalleUso_Insumo FOREIGN KEY (IdInsumo) REFERENCES dbo.Insumo(IdInsumo),
        CONSTRAINT CK_DetalleUso_UnSoloMaterial CHECK (
            (IdRepuesto IS NOT NULL AND IdInsumo IS NULL) OR
            (IdRepuesto IS NULL AND IdInsumo IS NOT NULL)
        ),
        CONSTRAINT CK_DetalleUso_Cantidades CHECK (
            CantidadSolicitada > 0 AND CantidadUtilizada >= 0 AND CantidadDevuelta >= 0
            AND CantidadUtilizada + CantidadDevuelta <= CantidadSolicitada
        ),
        CONSTRAINT CK_DetalleUso_Estado CHECK (
            EstadoMaterial IN ('Solicitado','En uso','Utilizado','Devuelto','Parcial')
        )
    );
END;


IF OBJECT_ID(N'dbo.MovimientoInventario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MovimientoInventario
    (
        IdMovimiento INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MovimientoInventario PRIMARY KEY,
        FechaMovimiento DATETIME2(0) NOT NULL CONSTRAINT DF_Movimiento_Fecha DEFAULT (SYSDATETIME()),
        TipoMovimiento VARCHAR(20) NOT NULL,
        Observacion VARCHAR(250) NULL,
        IdCompra INT NULL,
        IdOrden INT NULL,
        CONSTRAINT FK_Movimiento_Compra FOREIGN KEY (IdCompra) REFERENCES dbo.Compra(IdCompra),
        CONSTRAINT FK_Movimiento_Orden FOREIGN KEY (IdOrden) REFERENCES dbo.OrdenTrabajo(IdOrden),
        CONSTRAINT CK_Movimiento_Tipo CHECK (TipoMovimiento IN ('Entrada','Salida','Ajuste','Devolucion')),
        CONSTRAINT CK_Movimiento_Origen CHECK (NOT (IdCompra IS NOT NULL AND IdOrden IS NOT NULL))
    );
END;


IF OBJECT_ID(N'dbo.DetalleMovimientoInventario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetalleMovimientoInventario
    (
        IdDetalleMovimiento INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetalleMovimientoInventario PRIMARY KEY,
        IdMovimiento INT NOT NULL,
        IdRepuesto INT NULL,
        IdInsumo INT NULL,
        Cantidad DECIMAL(10,2) NOT NULL,
        CONSTRAINT FK_DetalleMovimiento_Movimiento FOREIGN KEY (IdMovimiento) REFERENCES dbo.MovimientoInventario(IdMovimiento),
        CONSTRAINT FK_DetalleMovimiento_Repuesto FOREIGN KEY (IdRepuesto) REFERENCES dbo.Repuesto(IdRepuesto),
        CONSTRAINT FK_DetalleMovimiento_Insumo FOREIGN KEY (IdInsumo) REFERENCES dbo.Insumo(IdInsumo),
        CONSTRAINT CK_DetalleMovimiento_UnSoloMaterial CHECK (
            (IdRepuesto IS NOT NULL AND IdInsumo IS NULL) OR
            (IdRepuesto IS NULL AND IdInsumo IS NOT NULL)
        ),
        CONSTRAINT CK_DetalleMovimiento_Cantidad CHECK (Cantidad > 0)
    );
END;



-- Verificar tablas:
SELECT TABLE_NAME AS TABLAS_BD
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


/* INSERTS DE CLIENTES */
INSERT INTO dbo.Cliente
    (Nombres, Apellidos, DocumentoIdentidad, Telefono, Direccion)
SELECT
    V.Nombres,
    V.Apellidos,
    V.DocumentoIdentidad,
    V.Telefono,
    V.Direccion
FROM (VALUES
    ('PAOLA', 'RAMIREZ CASTILLO', 'DEMO0001', '900111001', 'TRUJILLO'),
    ('CARLOS', 'MENDOZA TORRES', 'DEMO0002', '900111002', 'LA ESPERANZA'),
    ('MARIA', 'GONZALES PEREZ', 'DEMO0003', '900111003', 'EL PORVENIR'),
    ('JOSE', 'FERNANDEZ LOPEZ', 'DEMO0004', '900111004', 'FLORENCIA DE MORA'),
    ('LUIS', 'RODRIGUEZ SANCHEZ', 'DEMO0005', '900111005', 'VICTOR LARCO'),
    ('ANA', 'CASTILLO RAMIREZ', 'DEMO0006', '900111006', 'TRUJILLO'),
    ('MIGUEL', 'VASQUEZ DIAZ', 'DEMO0007', '900111007', 'MOCHE'),
    ('ROSA', 'GARCIA FLORES', 'DEMO0008', '900111008', 'LA ESPERANZA'),
    ('JORGE', 'SANCHEZ MORENO', 'DEMO0009', '900111009', 'EL PORVENIR'),
    ('ELENA', 'TORRES CRUZ', 'DEMO0010', '900111010', 'HUANCHACO'),

    ('PEDRO', 'LOPEZ MORALES', 'DEMO0011', '900111011', 'TRUJILLO'),
    ('LUCIA', 'DIAZ CAMPOS', 'DEMO0012', '900111012', 'MOCHE'),
    ('ANDRES', 'FLORES VEGA', 'DEMO0013', '900111013', 'LA ESPERANZA'),
    ('CARMEN', 'MORALES REYES', 'DEMO0014', '900111014', 'EL PORVENIR'),
    ('RICARDO', 'CRUZ PAREDES', 'DEMO0015', '900111015', 'VICTOR LARCO'),
    ('SOFIA', 'RAMOS GUTIERREZ', 'DEMO0016', '900111016', 'TRUJILLO'),
    ('DIEGO', 'PAREDES SILVA', 'DEMO0017', '900111017', 'HUANCHACO'),
    ('VALERIA', 'REYES AGUILAR', 'DEMO0018', '900111018', 'MOCHE'),
    ('FERNANDO', 'GUTIERREZ RUIZ', 'DEMO0019', '900111019', 'LA ESPERANZA'),
    ('ANDREA', 'SILVA CAMPOS', 'DEMO0020', '900111020', 'EL PORVENIR'),

    ('MANUEL', 'AGUILAR CASTRO', 'DEMO0021', '900111021', 'TRUJILLO'),
    ('GABRIELA', 'RUIZ MENDOZA', 'DEMO0022', '900111022', 'FLORENCIA DE MORA'),
    ('OSCAR', 'CASTRO VARGAS', 'DEMO0023', '900111023', 'VICTOR LARCO'),
    ('NATALIA', 'VARGAS ORTIZ', 'DEMO0024', '900111024', 'MOCHE'),
    ('ALBERTO', 'ORTIZ NAVARRO', 'DEMO0025', '900111025', 'TRUJILLO'),
    ('DANIELA', 'NAVARRO PONCE', 'DEMO0026', '900111026', 'HUANCHACO'),
    ('EDUARDO', 'PONCE RIVERA', 'DEMO0027', '900111027', 'LA ESPERANZA'),
    ('MARTINA', 'RIVERA LEON', 'DEMO0028', '900111028', 'EL PORVENIR'),
    ('FRANCISCO', 'LEON ESPINOZA', 'DEMO0029', '900111029', 'TRUJILLO'),
    ('CAMILA', 'ESPINOZA SALAZAR', 'DEMO0030', '900111030', 'MOCHE'),

    ('VICTOR', 'SALAZAR MEDINA', 'DEMO0031', '900111031', 'VICTOR LARCO'),
    ('JULIANA', 'MEDINA SOTO', 'DEMO0032', '900111032', 'HUANCHACO'),
    ('MARIO', 'SOTO HERRERA', 'DEMO0033', '900111033', 'TRUJILLO'),
    ('DANIEL', 'HERRERA NUÑEZ', 'DEMO0034', '900111034', 'LA ESPERANZA'),
    ('PATRICIA', 'NUÑEZ CAMPOS', 'DEMO0035', '900111035', 'EL PORVENIR'),
    ('SEBASTIAN', 'CAMPOS VALDEZ', 'DEMO0036', '900111036', 'MOCHE'),
    ('FABIOLA', 'VALDEZ PEREZ', 'DEMO0037', '900111037', 'TRUJILLO'),
    ('RENATO', 'PEREZ AGUILAR', 'DEMO0038', '900111038', 'FLORENCIA DE MORA'),
    ('MELISSA', 'AGUILAR TORRES', 'DEMO0039', '900111039', 'HUANCHACO'),
    ('ALONSO', 'TORRES RAMOS', 'DEMO0040', '900111040', 'VICTOR LARCO'),

    ('KAREN', 'RAMOS FLORES', 'DEMO0041', '900111041', 'TRUJILLO'),
    ('HECTOR', 'FLORES GARCIA', 'DEMO0042', '900111042', 'MOCHE'),
    ('MONICA', 'GARCIA CASTILLO', 'DEMO0043', '900111043', 'LA ESPERANZA'),
    ('JAVIER', 'CASTILLO VEGA', 'DEMO0044', '900111044', 'EL PORVENIR'),
    ('DANNA', 'VEGA MORALES', 'DEMO0045', '900111045', 'TRUJILLO'),
    ('GUSTAVO', 'MORALES LOPEZ', 'DEMO0046', '900111046', 'HUANCHACO'),
    ('CLAUDIA', 'LOPEZ RUIZ', 'DEMO0047', '900111047', 'MOCHE'),
    ('RODRIGO', 'RUIZ SANCHEZ', 'DEMO0048', '900111048', 'VICTOR LARCO'),
    ('VERONICA', 'SANCHEZ DIAZ', 'DEMO0049', '900111049', 'TRUJILLO'),
    ('ALEXANDER', 'DIAZ RAMIREZ', 'DEMO0050', '900111050', 'LA ESPERANZA')
) AS V(Nombres, Apellidos, DocumentoIdentidad, Telefono, Direccion)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Cliente C
    WHERE C.DocumentoIdentidad = V.DocumentoIdentidad
);

/* INSERTS DE MOTOCICLETAS */

INSERT INTO dbo.Motocicleta
(
    Placa,
    Marca,
    Modelo,
    Anio,
    Color,
    IdCliente
)
SELECT
    V.Placa,
    V.Marca,
    V.Modelo,
    V.Anio,
    V.Color,
    C.IdCliente
FROM (VALUES
    ('TMR001', 'HONDA', 'CB125F', 2022, 'ROJO', 'DEMO0001'),
    ('TMR002', 'YAMAHA', 'FZ25', 2023, 'NEGRO', 'DEMO0002'),
    ('TMR003', 'BAJAJ', 'PULSAR 150', 2021, 'AZUL', 'DEMO0003'),
    ('TMR004', 'RONCO', 'TIGER 200', 2022, 'NEGRO', 'DEMO0004'),
    ('TMR005', 'HONDA', 'GL125', 2020, 'ROJO', 'DEMO0005'),
    ('TMR006', 'YAMAHA', 'SZ150', 2021, 'AZUL', 'DEMO0006'),
    ('TMR007', 'BAJAJ', 'BOXER 150', 2023, 'NEGRO', 'DEMO0007'),
    ('TMR008', 'ZONGSHEN', 'ZS150', 2022, 'BLANCO', 'DEMO0008'),
    ('TMR009', 'HONDA', 'CB190R', 2024, 'NEGRO', 'DEMO0009'),
    ('TMR010', 'YAMAHA', 'FZ16', 2020, 'AZUL', 'DEMO0010'),

    ('TMR011', 'BAJAJ', 'PULSAR NS200', 2023, 'ROJO', 'DEMO0011'),
    ('TMR012', 'RONCO', 'DEMOLITION 150', 2021, 'NEGRO', 'DEMO0012'),
    ('TMR013', 'HONDA', 'XR150L', 2022, 'BLANCO', 'DEMO0013'),
    ('TMR014', 'YAMAHA', 'YBR125', 2019, 'ROJO', 'DEMO0014'),
    ('TMR015', 'BAJAJ', 'DISCOVER 125', 2020, 'AZUL', 'DEMO0015'),
    ('TMR016', 'ZONGSHEN', 'ZS200', 2023, 'NEGRO', 'DEMO0016'),
    ('TMR017', 'HONDA', 'CB160F', 2021, 'BLANCO', 'DEMO0017'),
    ('TMR018', 'YAMAHA', 'FZ25', 2024, 'GRIS', 'DEMO0018'),
    ('TMR019', 'BAJAJ', 'BOXER 150', 2022, 'ROJO', 'DEMO0019'),
    ('TMR020', 'RONCO', 'RALLY 200', 2023, 'AZUL', 'DEMO0020'),

    ('TMR021', 'HONDA', 'GL125', 2019, 'NEGRO', 'DEMO0021'),
    ('TMR022', 'YAMAHA', 'SZ150', 2022, 'BLANCO', 'DEMO0022'),
    ('TMR023', 'BAJAJ', 'PULSAR 180', 2021, 'ROJO', 'DEMO0023'),
    ('TMR024', 'ZONGSHEN', 'ZS150', 2020, 'AZUL', 'DEMO0024'),
    ('TMR025', 'HONDA', 'CB125F', 2023, 'GRIS', 'DEMO0025'),
    ('TMR026', 'YAMAHA', 'FZ16', 2021, 'NEGRO', 'DEMO0026'),
    ('TMR027', 'BAJAJ', 'DISCOVER 125', 2022, 'BLANCO', 'DEMO0027'),
    ('TMR028', 'RONCO', 'TIGER 200', 2024, 'ROJO', 'DEMO0028'),
    ('TMR029', 'HONDA', 'XR150L', 2020, 'NEGRO', 'DEMO0029'),
    ('TMR030', 'YAMAHA', 'YBR125', 2023, 'AZUL', 'DEMO0030'),

    ('TMR031', 'BAJAJ', 'PULSAR NS200', 2024, 'NEGRO', 'DEMO0031'),
    ('TMR032', 'ZONGSHEN', 'ZS200', 2021, 'ROJO', 'DEMO0032'),
    ('TMR033', 'HONDA', 'CB190R', 2022, 'AZUL', 'DEMO0033'),
    ('TMR034', 'YAMAHA', 'FZ25', 2021, 'GRIS', 'DEMO0034'),
    ('TMR035', 'BAJAJ', 'BOXER 150', 2020, 'NEGRO', 'DEMO0035'),
    ('TMR036', 'RONCO', 'RALLY 200', 2022, 'BLANCO', 'DEMO0036'),
    ('TMR037', 'HONDA', 'CB125F', 2024, 'ROJO', 'DEMO0037'),
    ('TMR038', 'YAMAHA', 'SZ150', 2023, 'AZUL', 'DEMO0038'),
    ('TMR039', 'BAJAJ', 'PULSAR 150', 2022, 'NEGRO', 'DEMO0039'),
    ('TMR040', 'ZONGSHEN', 'ZS150', 2024, 'GRIS', 'DEMO0040'),

    ('TMR041', 'HONDA', 'GL125', 2021, 'AZUL', 'DEMO0041'),
    ('TMR042', 'YAMAHA', 'FZ16', 2022, 'ROJO', 'DEMO0042'),
    ('TMR043', 'BAJAJ', 'DISCOVER 125', 2023, 'NEGRO', 'DEMO0043'),
    ('TMR044', 'RONCO', 'TIGER 200', 2020, 'BLANCO', 'DEMO0044'),
    ('TMR045', 'HONDA', 'XR150L', 2023, 'ROJO', 'DEMO0045'),
    ('TMR046', 'YAMAHA', 'YBR125', 2021, 'NEGRO', 'DEMO0046'),
    ('TMR047', 'BAJAJ', 'PULSAR 180', 2024, 'AZUL', 'DEMO0047'),
    ('TMR048', 'ZONGSHEN', 'ZS200', 2022, 'BLANCO', 'DEMO0048'),
    ('TMR049', 'HONDA', 'CB160F', 2020, 'GRIS', 'DEMO0049'),
    ('TMR050', 'YAMAHA', 'FZ25', 2023, 'ROJO', 'DEMO0050')
) AS V(Placa, Marca, Modelo, Anio, Color, DocumentoCliente)
INNER JOIN dbo.Cliente C
    ON C.DocumentoIdentidad = V.DocumentoCliente
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Motocicleta M
    WHERE M.Placa = V.Placa
);


/* INSERTS DE REPUESTOS */

INSERT INTO dbo.Repuesto
(
    CodigoOriginal,
    Nombre,
    Descripcion,
    Precio,
    Stock
)
SELECT
    V.CodigoOriginal,
    V.Nombre,
    V.Descripcion,
    V.Precio,
    V.Stock
FROM (VALUES
    ('REP0001', 'BUJIA NGK', 'Bujia para motocicleta', 18.50, 25),
    ('REP0002', 'FILTRO DE AIRE', 'Filtro de aire para motor', 25.00, 18),
    ('REP0003', 'FILTRO DE ACEITE', 'Filtro de aceite para motor', 22.00, 30),
    ('REP0004', 'PASTILLAS DE FRENO', 'Pastillas de freno delanteras', 35.00, 12),
    ('REP0005', 'ZAPATAS DE FRENO', 'Zapatas de freno posteriores', 28.00, 20),
    ('REP0006', 'CADENA DE TRANSMISION', 'Cadena para motocicleta', 65.00, 10),
    ('REP0007', 'KIT DE ARRASTRE', 'Kit de transmision completo', 120.00, 8),
    ('REP0008', 'CORONA', 'Corona de transmision', 45.00, 15),
    ('REP0009', 'PINON DE ATAQUE', 'Piñon de transmision', 30.00, 17),
    ('REP0010', 'CABLE DE ACELERADOR', 'Cable de aceleracion', 20.00, 22),

    ('REP0011', 'CABLE DE EMBRAGUE', 'Cable de embrague', 18.00, 14),
    ('REP0012', 'MANIJA DE FRENO', 'Manija de freno delantero', 25.00, 16),
    ('REP0013', 'MANIJA DE EMBRAGUE', 'Manija de embrague', 23.00, 19),
    ('REP0014', 'ESPEJO RETROVISOR', 'Espejo retrovisor universal', 30.00, 20),
    ('REP0015', 'FOCO DELANTERO', 'Foco para faro delantero', 15.00, 35),
    ('REP0016', 'FOCO POSTERIOR', 'Foco para luz posterior', 12.00, 28),
    ('REP0017', 'DIRECCIONAL', 'Luz direccional para motocicleta', 18.00, 24),
    ('REP0018', 'BATERIA 12V', 'Bateria para motocicleta', 145.00, 7),
    ('REP0019', 'REGULADOR DE VOLTAJE', 'Regulador del sistema electrico', 55.00, 9),
    ('REP0020', 'BOBINA DE ENCENDIDO', 'Bobina de encendido', 48.00, 11),

    ('REP0021', 'LLANTA DELANTERA', 'Neumatico delantero', 110.00, 6),
    ('REP0022', 'LLANTA POSTERIOR', 'Neumatico posterior', 135.00, 5),
    ('REP0023', 'CAMARA DELANTERA', 'Camara de aire delantera', 28.00, 18),
    ('REP0024', 'CAMARA POSTERIOR', 'Camara de aire posterior', 32.00, 14),
    ('REP0025', 'RODAMIENTO', 'Rodamiento para rueda', 22.00, 25),
    ('REP0026', 'RETEN DE HORQUILLA', 'Reten para suspension delantera', 18.00, 16),
    ('REP0027', 'AMORTIGUADOR POSTERIOR', 'Amortiguador trasero', 180.00, 4),
    ('REP0028', 'RESORTE DE VALVULA', 'Resorte para valvula de motor', 15.00, 20),
    ('REP0029', 'PISTON', 'Piston para motor', 95.00, 7),
    ('REP0030', 'ANILLOS DE PISTON', 'Juego de anillos de piston', 38.00, 13),

    ('REP0031', 'EMPAQUETADURA', 'Juego de empaquetaduras de motor', 42.00, 12),
    ('REP0032', 'VALVULA DE ADMISION', 'Valvula de admision', 25.00, 10),
    ('REP0033', 'VALVULA DE ESCAPE', 'Valvula de escape', 27.00, 10),
    ('REP0034', 'DISCO DE FRENO', 'Disco de freno delantero', 95.00, 6),
    ('REP0035', 'TAMBOR DE FRENO', 'Tambor de freno posterior', 85.00, 5),
    ('REP0036', 'EJE DE RUEDA', 'Eje para rueda delantera o posterior', 40.00, 9),
    ('REP0037', 'PEDAL DE CAMBIO', 'Pedal de cambios de marcha', 32.00, 13),
    ('REP0038', 'PEDAL DE FRENO', 'Pedal de freno posterior', 35.00, 11),
    ('REP0039', 'PUÑO DE ACELERADOR', 'Puño de acelerador', 20.00, 21),
    ('REP0040', 'PUÑOS DE MANUBRIO', 'Juego de puños de manubrio', 18.00, 26),

    ('REP0041', 'CARBURADOR', 'Carburador para motocicleta', 160.00, 3),
    ('REP0042', 'INYECTOR', 'Inyector de combustible', 125.00, 4),
    ('REP0043', 'BOMBA DE COMBUSTIBLE', 'Bomba de alimentacion', 90.00, 5),
    ('REP0044', 'MOTOR DE ARRANQUE', 'Motor electrico de arranque', 115.00, 4),
    ('REP0045', 'RELE DE ARRANQUE', 'Rele del sistema de arranque', 28.00, 12),
    ('REP0046', 'INTERRUPTOR DE FRENO', 'Interruptor de luz de freno', 16.00, 18),
    ('REP0047', 'SENSOR DE VELOCIDAD', 'Sensor de velocidad', 65.00, 6),
    ('REP0048', 'TAPA DE TANQUE', 'Tapa para tanque de combustible', 35.00, 8),
    ('REP0049', 'PEDAL DE ARRANQUE', 'Pedal de arranque de motor', 45.00, 9),
    ('REP0050', 'KIT DE EMBRAGUE', 'Juego de discos de embrague', 105.00, 5)

) AS V(CodigoOriginal, Nombre, Descripcion, Precio, Stock)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Repuesto R
    WHERE R.CodigoOriginal = V.CodigoOriginal
);

/* INSERTS DE INSUMOS */

INSERT INTO dbo.Insumo
(
    Nombre,
    Descripcion,
    UnidadMedida,
    Precio,
    Stock
)
SELECT
    V.Nombre,
    V.Descripcion,
    V.UnidadMedida,
    V.Precio,
    V.Stock
FROM (VALUES
    ('ACEITE 20W50', 'Aceite para motor de motocicleta', 'LITRO', 35.00, 20),
    ('ACEITE 10W40', 'Aceite sintetico para motor', 'LITRO', 48.00, 15),
    ('LIQUIDO DE FRENOS DOT3', 'Liquido para sistema de frenos', 'BOTELLA', 18.00, 12),
    ('LIQUIDO DE FRENOS DOT4', 'Liquido de frenos de alto rendimiento', 'BOTELLA', 25.00, 10),
    ('GRASA MULTIUSOS', 'Grasa lubricante para piezas mecanicas', 'KILOGRAMO', 22.00, 8),
    ('GRASA PARA RODAMIENTOS', 'Grasa para lubricacion de rodamientos', 'KILOGRAMO', 28.00, 7),
    ('LIMPIADOR DE CARBURADOR', 'Producto para limpieza de carburadores', 'LATA', 25.00, 10),
    ('LIMPIADOR DE CONTACTOS', 'Limpiador para componentes electricos', 'LATA', 30.00, 8),
    ('DESENGRASANTE', 'Producto para limpieza de piezas mecanicas', 'LITRO', 15.00, 18),
    ('AFLOJATODO', 'Lubricante para aflojar piezas oxidadas', 'LATA', 20.00, 12),

    ('REFRIGERANTE', 'Liquido refrigerante para motor', 'LITRO', 25.00, 14),
    ('AGUA DESTILADA', 'Agua destilada para mantenimiento', 'LITRO', 8.00, 20),
    ('THINNER', 'Solvente para limpieza de superficies', 'LITRO', 12.00, 10),
    ('ALCOHOL ISOPROPILICO', 'Alcohol para limpieza de componentes', 'LITRO', 28.00, 6),
    ('QUEROSENO', 'Liquido para limpieza de piezas', 'LITRO', 14.00, 8),
    ('SILICONA LIQUIDA', 'Producto para proteccion de superficies', 'LITRO', 18.00, 10),
    ('SELLADOR DE JUNTAS', 'Sellador para uniones mecanicas', 'TUBO', 16.00, 12),
    ('PEGAMENTO EPOXICO', 'Adhesivo para reparaciones', 'UNIDAD', 14.00, 9),
    ('CINTA AISLANTE', 'Cinta para aislamiento electrico', 'ROLLO', 5.00, 30),
    ('CINTA TEFLON', 'Cinta selladora para conexiones', 'ROLLO', 3.50, 25),

    ('LIJA DE AGUA', 'Lija para trabajos de acabado', 'UNIDAD', 2.50, 40),
    ('LIJA PARA METAL', 'Lija para superficies metalicas', 'UNIDAD', 3.00, 35),
    ('LIJA PARA MADERA', 'Lija para trabajos diversos', 'UNIDAD', 2.00, 20),
    ('PAÑO MICROFIBRA', 'Paño para limpieza de motocicletas', 'UNIDAD', 6.00, 25),
    ('TRAPO INDUSTRIAL', 'Trapo para limpieza de piezas', 'KILOGRAMO', 8.00, 15),
    ('GUANTES DE NITRILO', 'Guantes para trabajos mecanicos', 'CAJA', 28.00, 8),
    ('GUANTES DE SEGURIDAD', 'Guantes de proteccion mecanica', 'PAR', 15.00, 12),
    ('MASCARILLA', 'Mascarilla de proteccion', 'UNIDAD', 2.00, 50),
    ('LENTES DE SEGURIDAD', 'Lentes de proteccion ocular', 'UNIDAD', 12.00, 10),
    ('OVEROL DE TRABAJO', 'Vestimenta de proteccion para mecanicos', 'UNIDAD', 65.00, 4),

    ('ESCOBILLA DE LIMPIEZA', 'Cepillo para limpieza de piezas', 'UNIDAD', 7.00, 12),
    ('CEPILLO DE ALAMBRE', 'Cepillo para limpieza de superficies metalicas', 'UNIDAD', 9.00, 10),
    ('ESPONJA', 'Esponja para limpieza', 'UNIDAD', 3.00, 20),
    ('PAPEL INDUSTRIAL', 'Papel para limpieza de piezas', 'ROLLO', 18.00, 8),
    ('JABON DESENGRASANTE', 'Jabon para limpieza de manos', 'LITRO', 16.00, 10),
    ('LIMPIADOR MULTIUSOS', 'Producto para limpieza general', 'LITRO', 12.00, 15),
    ('BOLSA PARA RESIDUOS', 'Bolsa para desechos del taller', 'PAQUETE', 10.00, 12),
    ('ENVASE PLASTICO', 'Envase para almacenar liquidos', 'UNIDAD', 4.00, 20),
    ('EMBUDO', 'Embudo para transferencia de liquidos', 'UNIDAD', 8.00, 6),
    ('JERINGA PARA ACEITE', 'Herramienta auxiliar para lubricacion', 'UNIDAD', 12.00, 5),

    ('ALAMBRE', 'Alambre para trabajos auxiliares', 'METRO', 2.00, 30),
    ('CABLE ELECTRICO', 'Cable para conexiones electricas', 'METRO', 4.50, 40),
    ('TERMINAL ELECTRICO', 'Terminal para conexiones electricas', 'UNIDAD', 1.50, 50),
    ('CONECTOR ELECTRICO', 'Conector para instalaciones electricas', 'UNIDAD', 2.50, 30),
    ('FUSIBLE', 'Fusible para sistema electrico', 'UNIDAD', 3.00, 25),
    ('ABRAZADERA', 'Abrazadera para sujecion de componentes', 'UNIDAD', 1.50, 40),
    ('PRECINTO PLASTICO', 'Precinto para sujecion de cables', 'PAQUETE', 5.00, 15),
    ('TORNILLO', 'Tornillo para trabajos de montaje', 'UNIDAD', 0.80, 100),
    ('TUERCA', 'Tuerca para fijacion de componentes', 'UNIDAD', 0.50, 100),
    ('ARANDELA', 'Arandela para fijacion mecanica', 'UNIDAD', 0.30, 100)

) AS V(Nombre, Descripcion, UnidadMedida, Precio, Stock)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Insumo I
    WHERE I.Nombre = V.Nombre
);


