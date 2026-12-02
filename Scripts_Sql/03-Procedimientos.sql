USE TallerMora

/* =========================================================
   2. PROCEDIMIENTOS: CLIENTES
   ========================================================= */


CREATE OR ALTER PROCEDURE dbo.usp_RegistrarCliente
    @Nombres VARCHAR(80),
    @Apellidos VARCHAR(100),
    @DocumentoIdentidad VARCHAR(15),
    @Telefono VARCHAR(20) = NULL,
    @Direccion VARCHAR(180) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.Cliente WHERE DocumentoIdentidad = @DocumentoIdentidad)
    BEGIN
        RAISERROR('Ya existe un cliente con ese documento.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Cliente (Nombres, Apellidos, DocumentoIdentidad, Telefono, Direccion)
    VALUES (@Nombres, @Apellidos, @DocumentoIdentidad, @Telefono, @Direccion);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdClienteRegistrado;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ListarClientes
    @IncluirInactivos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdCliente, Nombres, Apellidos, DocumentoIdentidad, Telefono, Direccion, EstadoActivo
    FROM dbo.Cliente
    WHERE (@IncluirInactivos = 1 OR EstadoActivo = 1)
    ORDER BY Apellidos, Nombres;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BuscarCliente
    @Termino VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdCliente, Nombres, Apellidos, DocumentoIdentidad, Telefono, Direccion, EstadoActivo
    FROM dbo.Cliente
    WHERE DocumentoIdentidad LIKE '%' + @Termino + '%'
       OR Nombres LIKE '%' + @Termino + '%'
       OR Apellidos LIKE '%' + @Termino + '%'
    ORDER BY Apellidos, Nombres;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActualizarCliente
    @IdCliente INT,
    @Nombres VARCHAR(80),
    @Apellidos VARCHAR(100),
    @DocumentoIdentidad VARCHAR(15),
    @Telefono VARCHAR(20) = NULL,
    @Direccion VARCHAR(180) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE IdCliente = @IdCliente)
    BEGIN
        RAISERROR('El cliente no existe.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Cliente WHERE DocumentoIdentidad = @DocumentoIdentidad AND IdCliente <> @IdCliente)
    BEGIN
        RAISERROR('El documento ya pertenece a otro cliente.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Cliente
    SET Nombres = @Nombres, Apellidos = @Apellidos,
        DocumentoIdentidad = @DocumentoIdentidad, Telefono = @Telefono,
        Direccion = @Direccion
    WHERE IdCliente = @IdCliente;

    SELECT * FROM dbo.Cliente WHERE IdCliente = @IdCliente;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_DesactivarCliente
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Cliente SET EstadoActivo = 0 WHERE IdCliente = @IdCliente;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El cliente no existe.', 16, 1);
        RETURN;
    END;

    SELECT 'Cliente desactivado correctamente.' AS Mensaje;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActivarCliente
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Cliente SET EstadoActivo = 1 WHERE IdCliente = @IdCliente;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El cliente no existe.', 16, 1);
        RETURN;
    END;

    SELECT 'Cliente activado correctamente.' AS Mensaje;
END;
GO

/* =========================================================
   3. PROCEDIMIENTOS: REPUESTOS
   ========================================================= */

CREATE OR ALTER PROCEDURE dbo.usp_RegistrarRepuesto
    @CodigoOriginal VARCHAR(40),
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(250) = NULL,
    @Precio DECIMAL(12,2),
    @Stock DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @Precio < 0 OR @Stock < 0
    BEGIN
        RAISERROR('Precio y stock no pueden ser negativos.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Repuesto WHERE CodigoOriginal = @CodigoOriginal)
    BEGIN
        RAISERROR('Ya existe un repuesto con ese codigo original.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Repuesto (CodigoOriginal, Nombre, Descripcion, Precio, Stock)
    VALUES (@CodigoOriginal, @Nombre, @Descripcion, @Precio, @Stock);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdRepuestoRegistrado;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ListarRepuestos
    @IncluirInactivos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdRepuesto, CodigoOriginal, Nombre, Descripcion, Precio, Stock, EstadoActivo
    FROM dbo.Repuesto
    WHERE (@IncluirInactivos = 1 OR EstadoActivo = 1)
    ORDER BY Nombre;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BuscarRepuesto
    @Termino VARCHAR(100),
    @IncluirInactivos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        IdRepuesto,
        CodigoOriginal,
        Nombre,
        Descripcion,
        Precio,
        Stock,
        EstadoActivo
    FROM dbo.Repuesto
    WHERE
        (@IncluirInactivos = 1 OR EstadoActivo = 1)
        AND (
            CodigoOriginal LIKE '%' + @Termino + '%'
            OR Nombre LIKE '%' + @Termino + '%'
            OR Descripcion LIKE '%' + @Termino + '%'
        )
    ORDER BY Nombre, CodigoOriginal;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActualizarRepuesto
    @IdRepuesto INT,
    @CodigoOriginal VARCHAR(40),
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(250) = NULL,
    @Precio DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE IdRepuesto = @IdRepuesto)
    BEGIN
        RAISERROR('El repuesto no existe.', 16, 1);
        RETURN;
    END;

    IF @Precio < 0
    BEGIN
        RAISERROR('El precio no puede ser negativo.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Repuesto WHERE CodigoOriginal = @CodigoOriginal AND IdRepuesto <> @IdRepuesto)
    BEGIN
        RAISERROR('El codigo original ya pertenece a otro repuesto.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Repuesto
    SET CodigoOriginal = @CodigoOriginal, Nombre = @Nombre,
        Descripcion = @Descripcion, Precio = @Precio
    WHERE IdRepuesto = @IdRepuesto;

    SELECT * FROM dbo.Repuesto WHERE IdRepuesto = @IdRepuesto;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_DesactivarRepuesto
    @IdRepuesto INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Repuesto SET EstadoActivo = 0 WHERE IdRepuesto = @IdRepuesto;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El repuesto no existe.', 16, 1);
        RETURN;
    END;

    SELECT 'Repuesto desactivado correctamente.' AS Mensaje;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActivarRepuesto
    @IdRepuesto INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Repuesto SET EstadoActivo = 1 WHERE IdRepuesto = @IdRepuesto;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El repuesto no existe.', 16, 1);
        RETURN;
    END;

    SELECT 'Repuesto activado correctamente.' AS Mensaje;
END;
GO

/* =========================================================
   4. PROCEDIMIENTOS: MOTOCICLETAS
   ========================================================= */

CREATE OR ALTER PROCEDURE dbo.usp_RegistrarMotocicleta
    @Placa VARCHAR(15),
    @Marca VARCHAR(50),
    @Modelo VARCHAR(60),
    @Anio SMALLINT = NULL,
    @Color VARCHAR(30) = NULL,
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE IdCliente = @IdCliente AND EstadoActivo = 1)
    BEGIN
        RAISERROR('El cliente no existe o se encuentra inactivo.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Motocicleta WHERE Placa = @Placa)
    BEGIN
        RAISERROR('Ya existe una motocicleta con esa placa.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Motocicleta (Placa, Marca, Modelo, Anio, Color, IdCliente)
    VALUES (@Placa, @Marca, @Modelo, @Anio, @Color, @IdCliente);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdMotocicletaRegistrada;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ListarMotocicletas
    @IncluirInactivas BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT M.IdMotocicleta, M.Placa, M.Marca, M.Modelo, M.Anio, M.Color,
           M.IdCliente, C.Nombres, C.Apellidos, M.EstadoActivo
    FROM dbo.Motocicleta AS M
    INNER JOIN dbo.Cliente AS C ON C.IdCliente = M.IdCliente
    WHERE (@IncluirInactivas = 1 OR M.EstadoActivo = 1)
    ORDER BY M.Placa;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ListarMotocicletasPorCliente
    @IdCliente INT,
    @IncluirInactivas BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdMotocicleta, Placa, Marca, Modelo, Anio, Color, EstadoActivo
    FROM dbo.Motocicleta
    WHERE IdCliente = @IdCliente
      AND (@IncluirInactivas = 1 OR EstadoActivo = 1)
    ORDER BY Placa;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActualizarMotocicleta
    @IdMotocicleta INT,
    @Placa VARCHAR(15),
    @Marca VARCHAR(50),
    @Modelo VARCHAR(60),
    @Anio SMALLINT = NULL,
    @Color VARCHAR(30) = NULL,
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Motocicleta WHERE IdMotocicleta = @IdMotocicleta)
    BEGIN
        RAISERROR('La motocicleta no existe.', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE IdCliente = @IdCliente AND EstadoActivo = 1)
    BEGIN
        RAISERROR('El cliente no existe o se encuentra inactivo.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Motocicleta WHERE Placa = @Placa AND IdMotocicleta <> @IdMotocicleta)
    BEGIN
        RAISERROR('La placa ya pertenece a otra motocicleta.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Motocicleta
    SET Placa = @Placa, Marca = @Marca, Modelo = @Modelo,
        Anio = @Anio, Color = @Color, IdCliente = @IdCliente
    WHERE IdMotocicleta = @IdMotocicleta;

    SELECT * FROM dbo.Motocicleta WHERE IdMotocicleta = @IdMotocicleta;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_DesactivarMotocicleta
    @IdMotocicleta INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Motocicleta SET EstadoActivo = 0 WHERE IdMotocicleta = @IdMotocicleta;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('La motocicleta no existe.', 16, 1);
        RETURN;
    END;

    SELECT 'Motocicleta desactivada correctamente.' AS Mensaje;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActivarMotocicleta
    @IdMotocicleta INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Motocicleta M
        INNER JOIN dbo.Cliente C ON C.IdCliente = M.IdCliente
        WHERE M.IdMotocicleta = @IdMotocicleta AND C.EstadoActivo = 1
    )
    BEGIN
        RAISERROR('No se puede activar: el cliente asociado no existe o esta inactivo.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Motocicleta SET EstadoActivo = 1 WHERE IdMotocicleta = @IdMotocicleta;

    SELECT 'Motocicleta activada correctamente.' AS Mensaje;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ConsultarHistorialMotocicleta
    @IdMotocicleta INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT O.IdOrden, O.FechaIngreso, O.MotivoIngreso,
           O.Estado, O.EstadoPago, O.Observaciones
    FROM dbo.OrdenTrabajo AS O
    WHERE O.IdMotocicleta = @IdMotocicleta
    ORDER BY O.FechaIngreso DESC;
END;
GO

/* =========================================================
   5. PROCEDIMIENTOS COMPLEMENTARIOS: PAGOS
   ========================================================= */

CREATE OR ALTER PROCEDURE dbo.usp_RegistrarPago
    @IdOrden INT,
    @Monto DECIMAL(12,2),
    @MetodoPago VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE IdOrden = @IdOrden)
    BEGIN
        RAISERROR('La orden de trabajo no existe.', 16, 1);
        RETURN;
    END;

    IF @Monto <= 0
    BEGIN
        RAISERROR('El monto debe ser mayor que cero.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Pago (IdOrden, Monto, MetodoPago)
    VALUES (@IdOrden, @Monto, @MetodoPago);

    SELECT IdPago, FechaPago, Monto, MetodoPago, IdOrden
    FROM dbo.Pago
    WHERE IdPago = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ConsultarPagosPorOrden
    @IdOrden INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdPago, FechaPago, Monto, MetodoPago
    FROM dbo.Pago
    WHERE IdOrden = @IdOrden
    ORDER BY FechaPago;
END;
GO

/* =========================================================
   6. PROCEDIMIENTOS: INSUMOS
   ========================================================= */

   CREATE OR ALTER PROCEDURE dbo.usp_RegistrarInsumo
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(250) = NULL,
    @UnidadMedida VARCHAR(30),
    @Precio DECIMAL(12,2),
    @Stock DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @Precio < 0 OR @Stock < 0
    BEGIN
        RAISERROR('El precio y el stock no pueden ser negativos.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Insumo (Nombre, Descripcion, UnidadMedida, Precio, Stock)
    VALUES (@Nombre, @Descripcion, @UnidadMedida, @Precio, @Stock);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdInsumoRegistrado;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ListarInsumos
    @IncluirInactivos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdInsumo, Nombre, Descripcion, UnidadMedida, Precio, Stock, EstadoActivo
    FROM dbo.Insumo
    WHERE (@IncluirInactivos = 1 OR EstadoActivo = 1)
    ORDER BY Nombre;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BuscarInsumo
    @Nombre VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdInsumo, Nombre, Descripcion, UnidadMedida, Precio, Stock, EstadoActivo
    FROM dbo.Insumo
    WHERE Nombre LIKE '%' + @Nombre + '%'
    ORDER BY Nombre;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActualizarInsumo
    @IdInsumo INT,
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(250) = NULL,
    @UnidadMedida VARCHAR(30),
    @Precio DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Insumo WHERE IdInsumo = @IdInsumo)
    BEGIN
        RAISERROR('El insumo no existe.', 16, 1);
        RETURN;
    END;

    IF @Precio < 0
    BEGIN
        RAISERROR('El precio no puede ser negativo.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Insumo
    SET Nombre = @Nombre,
        Descripcion = @Descripcion,
        UnidadMedida = @UnidadMedida,
        Precio = @Precio
    WHERE IdInsumo = @IdInsumo;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_DesactivarInsumo
    @IdInsumo INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Insumo SET EstadoActivo = 0 WHERE IdInsumo = @IdInsumo;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El insumo no existe.', 16, 1);
        RETURN;
    END;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ActivarInsumo
    @IdInsumo INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Insumo SET EstadoActivo = 1 WHERE IdInsumo = @IdInsumo;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('El insumo no existe.', 16, 1);
        RETURN;
    END;
END;
GO






/*-- Verificar procedimientos:*/
SELECT name AS Procedimiento
FROM sys.procedures
WHERE is_ms_shipped = 0
ORDER BY name;
