USE TallerMora

/* =====================================================
   VISTA 1: CLIENTES Y MOTOCICLETAS
   Muestra los clientes y sus motocicletas registradas.
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_ClientesMotocicletas
AS
SELECT
    C.IdCliente,
    C.Nombres,
    C.Apellidos,
    C.DocumentoIdentidad,
    C.Telefono,
    M.IdMotocicleta,
    M.Placa,
    M.Marca,
    M.Modelo,
    M.Anio
FROM dbo.Cliente C
LEFT JOIN dbo.Motocicleta M
    ON C.IdCliente = M.IdCliente
    AND M.EstadoActivo = 1
WHERE C.EstadoActivo = 1;
GO


/* =====================================================
   VISTA 2: HISTORIAL DE MOTOCICLETAS
   Muestra las órdenes de trabajo de cada motocicleta.
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_HistorialMotocicletas
AS
SELECT
    O.IdOrden,
    O.FechaIngreso,
    C.IdCliente,
    C.Nombres,
    C.Apellidos,
    M.Placa,
    M.Marca,
    M.Modelo,
    O.MotivoIngreso,
    O.Estado,
    O.EstadoPago,
    O.Observaciones
FROM dbo.OrdenTrabajo O
INNER JOIN dbo.Motocicleta M
    ON O.IdMotocicleta = M.IdMotocicleta
INNER JOIN dbo.Cliente C
    ON M.IdCliente = C.IdCliente;
GO


/* =====================================================
   VISTA 3: DETALLE DE SERVICIOS POR ORDEN
   Muestra los servicios y mecánicos asignados.
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_DetalleOrdenes
AS
SELECT
    O.IdOrden,
    O.FechaIngreso,
    M.Placa,
    C.Nombres + ' ' + C.Apellidos AS Cliente,
    S.NombreServicio,
    D.PrecioAplicado,
    MEC.Nombres + ' ' + MEC.Apellidos AS Mecanico,
    D.Observaciones
FROM dbo.OrdenTrabajo O
INNER JOIN dbo.Motocicleta M
    ON O.IdMotocicleta = M.IdMotocicleta
INNER JOIN dbo.Cliente C
    ON M.IdCliente = C.IdCliente
INNER JOIN dbo.DetalleOrdenServicio D
    ON O.IdOrden = D.IdOrden
INNER JOIN dbo.Servicio S
    ON D.IdServicio = S.IdServicio
INNER JOIN dbo.Mecanico MEC
    ON D.IdMecanico = MEC.IdMecanico;
GO


/* =====================================================
   VISTA 4: REPUESTOS DISPONIBLES
   Muestra los repuestos activos con stock disponible.
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_RepuestosDisponibles
AS
SELECT
    IdRepuesto,
    CodigoOriginal,
    Nombre,
    Descripcion,
    Precio,
    Stock
FROM dbo.Repuesto
WHERE EstadoActivo = 1
    AND Stock > 0;
GO


/* =====================================================
   VISTA 5: COMPRAS DE INSUMOS
   Muestra las compras, proveedores e insumos adquiridos.
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_ComprasInsumos
AS
SELECT
    C.IdCompra,
    C.FechaCompra,
    C.NumeroDocumento,
    P.RazonSocial AS Proveedor,
    I.Nombre AS Insumo,
    DC.Cantidad,
    DC.PrecioUnitario,
    DC.Subtotal,
    C.TotalCompra
FROM dbo.Compra C
INNER JOIN dbo.Proveedor P
    ON C.IdProveedor = P.IdProveedor
INNER JOIN dbo.DetalleCompra DC
    ON C.IdCompra = DC.IdCompra
INNER JOIN dbo.Insumo I
    ON DC.IdInsumo = I.IdInsumo;
GO


/* =====================================================
   VERIFICACIÓN: VISTAS CREADAS
   ===================================================== */

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion
FROM sys.views
WHERE name LIKE 'vw_%'
ORDER BY name;
GO


/* COnsulta de Vistas */
SELECT * FROM dbo.vw_ClientesMotocicletas;

SELECT * FROM dbo.vw_HistorialMotocicletas;

SELECT * FROM dbo.vw_DetalleOrdenes;

SELECT * FROM dbo.vw_RepuestosDisponibles;

SELECT * FROM dbo.vw_ComprasInsumos;
