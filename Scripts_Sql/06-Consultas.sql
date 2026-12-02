USE TallerMora

/* ============================================================
   1. CONSULTAS BÁSICAS
   ============================================================ */

-- 1.1 Listar todos los clientes activos.
SELECT *
FROM dbo.Cliente
WHERE EstadoActivo = 1
ORDER BY Apellidos, Nombres;


-- 1.2 Mostrar las motocicletas activas.
SELECT *
FROM dbo.Motocicleta
WHERE EstadoActivo = 1;


-- 1.3 Buscar repuestos cuyo precio sea mayor a 50 soles.
SELECT CodigoOriginal, Nombre, Precio, Stock
FROM dbo.Repuesto
WHERE Precio > 50
ORDER BY Precio DESC;


-- 1.4 Buscar insumos por nombre.
SELECT *
FROM dbo.Insumo
WHERE Nombre LIKE '%aceite%';


-- 1.5 Mostrar las órdenes pendientes.
SELECT *
FROM dbo.OrdenTrabajo
WHERE Estado = 'Registrada';


/* ============================================================
   2. CONSULTAS MULTITABLA (JOIN)
   ============================================================ */

-- 2.1 Mostrar los clientes y sus motocicletas.
SELECT
    C.IdCliente,
    C.Nombres,
    C.Apellidos,
    M.Placa,
    M.Marca,
    M.Modelo
FROM dbo.Cliente C
INNER JOIN dbo.Motocicleta M
    ON C.IdCliente = M.IdCliente;


-- 2.2 Mostrar las órdenes de trabajo con los datos
-- del cliente y su motocicleta.
SELECT
    O.IdOrden,
    O.FechaIngreso,
    C.Nombres + ' ' + C.Apellidos AS Cliente,
    M.Placa,
    M.Marca,
    M.Modelo,
    O.MotivoIngreso,
    O.Estado
FROM dbo.OrdenTrabajo O
INNER JOIN dbo.Motocicleta M
    ON O.IdMotocicleta = M.IdMotocicleta
INNER JOIN dbo.Cliente C
    ON M.IdCliente = C.IdCliente;


-- 2.3 Mostrar los servicios realizados y los mecánicos asignados.
SELECT
    O.IdOrden,
    S.NombreServicio,
    MEC.Nombres + ' ' + MEC.Apellidos AS Mecanico,
    D.PrecioAplicado
FROM dbo.DetalleOrdenServicio D
INNER JOIN dbo.OrdenTrabajo O
    ON D.IdOrden = O.IdOrden
INNER JOIN dbo.Servicio S
    ON D.IdServicio = S.IdServicio
INNER JOIN dbo.Mecanico MEC
    ON D.IdMecanico = MEC.IdMecanico;


-- 2.4 Mostrar las compras realizadas a cada proveedor.
SELECT
    C.IdCompra,
    C.FechaCompra,
    P.RazonSocial AS Proveedor,
    C.NumeroDocumento,
    C.TotalCompra
FROM dbo.Compra C
INNER JOIN dbo.Proveedor P
    ON C.IdProveedor = P.IdProveedor;


/* ============================================================
   3. FUNCIONES DE AGREGACIÓN
   ============================================================ */

-- 3.1 Contar la cantidad de clientes registrados.
SELECT COUNT(*) AS TotalClientes
FROM dbo.Cliente;


-- 3.2 Calcular el precio promedio de los repuestos.
SELECT AVG(Precio) AS PrecioPromedio
FROM dbo.Repuesto;


-- 3.3 Mostrar el precio más alto y más bajo de los insumos.
SELECT
    MAX(Precio) AS PrecioMaximo,
    MIN(Precio) AS PrecioMinimo
FROM dbo.Insumo;


-- 3.4 Calcular el total de las compras registradas.
SELECT SUM(TotalCompra) AS TotalCompras
FROM dbo.Compra;


/* ============================================================
   4. AGRUPAMIENTO (GROUP BY Y HAVING)
   ============================================================ */

-- 4.1 Contar cuántas motocicletas tiene cada cliente.
SELECT
    C.IdCliente,
    C.Nombres,
    C.Apellidos,
    COUNT(M.IdMotocicleta) AS TotalMotocicletas
FROM dbo.Cliente C
LEFT JOIN dbo.Motocicleta M
    ON C.IdCliente = M.IdCliente
GROUP BY
    C.IdCliente,
    C.Nombres,
    C.Apellidos;


-- 4.2 Mostrar los proveedores que tienen más de una compra.
SELECT
    P.RazonSocial,
    COUNT(C.IdCompra) AS TotalCompras
FROM dbo.Proveedor P
INNER JOIN dbo.Compra C
    ON P.IdProveedor = C.IdProveedor
GROUP BY P.RazonSocial
HAVING COUNT(C.IdCompra) > 1;


-- 4.3 Calcular el total comprado a cada proveedor.
SELECT
    P.RazonSocial,
    SUM(C.TotalCompra) AS TotalAdquirido
FROM dbo.Proveedor P
INNER JOIN dbo.Compra C
    ON P.IdProveedor = C.IdProveedor
GROUP BY P.RazonSocial
ORDER BY TotalAdquirido DESC;


/* ============================================================
   5. SUBCONSULTAS
   ============================================================ */

-- 5.1 Mostrar los repuestos cuyo precio es superior
-- al precio promedio de todos los repuestos.
SELECT
    Nombre,
    Precio
FROM dbo.Repuesto
WHERE Precio > (
    SELECT AVG(Precio)
    FROM dbo.Repuesto
);


-- 5.2 Mostrar los clientes que tienen al menos
-- una motocicleta registrada.
SELECT
    IdCliente,
    Nombres,
    Apellidos
FROM dbo.Cliente
WHERE IdCliente IN (
    SELECT IdCliente
    FROM dbo.Motocicleta
);


-- 5.3 Mostrar los servicios cuyo precio referencial
-- es superior al promedio de todos los servicios.
SELECT
    NombreServicio,
    PrecioReferencial
FROM dbo.Servicio
WHERE PrecioReferencial > (
    SELECT AVG(PrecioReferencial)
    FROM dbo.Servicio
);


/* ============================================================
   6. CONSULTAS DE NEGOCIO
   ============================================================ */

-- 6.1 Mostrar los repuestos con stock bajo.
-- Se considera stock bajo una cantidad menor o igual a 5.
SELECT
    CodigoOriginal,
    Nombre,
    Stock
FROM dbo.Repuesto
WHERE Stock <= 5
  AND EstadoActivo = 1
ORDER BY Stock ASC;


-- 6.2 Mostrar las órdenes que todavía tienen
-- pagos pendientes o parciales.
SELECT
    O.IdOrden,
    C.Nombres + ' ' + C.Apellidos AS Cliente,
    O.FechaIngreso,
    O.Estado,
    O.EstadoPago
FROM dbo.OrdenTrabajo O
INNER JOIN dbo.Motocicleta M
    ON O.IdMotocicleta = M.IdMotocicleta
INNER JOIN dbo.Cliente C
    ON M.IdCliente = C.IdCliente
WHERE O.EstadoPago IN ('Pendiente', 'Parcial');


-- 6.3 Mostrar los pagos realizados por cada orden.
SELECT
    O.IdOrden,
    P.IdPago,
    P.FechaPago,
    P.Monto,
    P.MetodoPago
FROM dbo.OrdenTrabajo O
INNER JOIN dbo.Pago P
    ON O.IdOrden = P.IdOrden
ORDER BY P.FechaPago DESC;


-- 6.4 Calcular cuánto dinero se ha recibido por cada orden.
SELECT
    O.IdOrden,
    COALESCE(SUM(P.Monto), 0) AS TotalPagado
FROM dbo.OrdenTrabajo O
LEFT JOIN dbo.Pago P
    ON O.IdOrden = P.IdOrden
GROUP BY O.IdOrden
ORDER BY O.IdOrden;


-- 6.5 Mostrar el historial de servicios de cada motocicleta.
SELECT
    M.Placa,
    M.Marca,
    M.Modelo,
    O.IdOrden,
    O.FechaIngreso,
    S.NombreServicio,
    D.PrecioAplicado
FROM dbo.Motocicleta M
INNER JOIN dbo.OrdenTrabajo O
    ON M.IdMotocicleta = O.IdMotocicleta
INNER JOIN dbo.DetalleOrdenServicio D
    ON O.IdOrden = D.IdOrden
INNER JOIN dbo.Servicio S
    ON D.IdServicio = S.IdServicio
ORDER BY M.Placa, O.FechaIngreso DESC;


/* ============================================================
   7. CONSULTAS SOBRE INVENTARIO
   ============================================================ */

-- 7.1 Mostrar los movimientos de inventario.
SELECT
    IdMovimiento,
    FechaMovimiento,
    TipoMovimiento,
    Observacion,
    IdCompra,
    IdOrden
FROM dbo.MovimientoInventario
ORDER BY FechaMovimiento DESC;


-- 7.2 Mostrar el detalle de los movimientos de inventario.
SELECT
    M.IdMovimiento,
    M.FechaMovimiento,
    M.TipoMovimiento,
    R.Nombre AS Repuesto,
    I.Nombre AS Insumo,
    D.Cantidad
FROM dbo.MovimientoInventario M
INNER JOIN dbo.DetalleMovimientoInventario D
    ON M.IdMovimiento = D.IdMovimiento
LEFT JOIN dbo.Repuesto R
    ON D.IdRepuesto = R.IdRepuesto
LEFT JOIN dbo.Insumo I
    ON D.IdInsumo = I.IdInsumo
ORDER BY M.FechaMovimiento DESC;


-- 7.3 Mostrar los materiales solicitados para cada orden.
SELECT
    D.IdOrden,
    R.Nombre AS Repuesto,
    I.Nombre AS Insumo,
    D.CantidadSolicitada,
    D.CantidadUtilizada,
    D.CantidadDevuelta,
    D.EstadoMaterial
FROM dbo.DetalleUsoMaterial D
LEFT JOIN dbo.Repuesto R
    ON D.IdRepuesto = R.IdRepuesto
LEFT JOIN dbo.Insumo I
    ON D.IdInsumo = I.IdInsumo
ORDER BY D.IdOrden;


