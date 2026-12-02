USE TallerMora
-- =============================================
-- 1. INDICE PARA BUSQUEDA DE CLIENTES
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Cliente_DocumentoIdentidad'
    AND object_id = OBJECT_ID('dbo.Cliente')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Cliente_DocumentoIdentidad
    ON dbo.Cliente (DocumentoIdentidad);
END;
GO

-- =============================================
-- 2. INDICE PARA BUSQUEDA DE MOTOCICLETAS
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Motocicleta_Placa'
    AND object_id = OBJECT_ID('dbo.Motocicleta')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Motocicleta_Placa
    ON dbo.Motocicleta (Placa);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Motocicleta_IdCliente'
    AND object_id = OBJECT_ID('dbo.Motocicleta')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Motocicleta_IdCliente
    ON dbo.Motocicleta (IdCliente);
END;
GO

-- =============================================
-- 3. INDICES PARA ORDENES DE TRABAJO
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_OrdenTrabajo_IdMotocicleta'
    AND object_id = OBJECT_ID('dbo.OrdenTrabajo')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_OrdenTrabajo_IdMotocicleta
    ON dbo.OrdenTrabajo (IdMotocicleta);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_OrdenTrabajo_FechaIngreso'
    AND object_id = OBJECT_ID('dbo.OrdenTrabajo')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_OrdenTrabajo_FechaIngreso
    ON dbo.OrdenTrabajo (FechaIngreso);
END;
GO

-- =============================================
-- 4. INDICES PARA DETALLE DE ORDEN DE SERVICIO
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_DetalleOrdenServicio_IdOrden'
    AND object_id = OBJECT_ID('dbo.DetalleOrdenServicio')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_DetalleOrdenServicio_IdOrden
    ON dbo.DetalleOrdenServicio (IdOrden);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_DetalleOrdenServicio_IdMecanico'
    AND object_id = OBJECT_ID('dbo.DetalleOrdenServicio')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_DetalleOrdenServicio_IdMecanico
    ON dbo.DetalleOrdenServicio (IdMecanico);
END;
GO

-- =============================================
-- 5. INDICE PARA BUSQUEDA DE REPUESTOS
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Repuesto_CodigoOriginal'
    AND object_id = OBJECT_ID('dbo.Repuesto')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Repuesto_CodigoOriginal
    ON dbo.Repuesto (CodigoOriginal);
END;
GO

-- =============================================
-- 6. INDICE PARA COMPRAS
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Compra_IdProveedor'
    AND object_id = OBJECT_ID('dbo.Compra')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Compra_IdProveedor
    ON dbo.Compra (IdProveedor);
END;
GO

-- =============================================
-- 7. INDICES PARA DETALLE DE COMPRA
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_DetalleCompra_IdCompra'
    AND object_id = OBJECT_ID('dbo.DetalleCompra')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_DetalleCompra_IdCompra
    ON dbo.DetalleCompra (IdCompra);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_DetalleCompra_IdInsumo'
    AND object_id = OBJECT_ID('dbo.DetalleCompra')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_DetalleCompra_IdInsumo
    ON dbo.DetalleCompra (IdInsumo);
END;
GO

-- =============================================
-- 8. INDICE PARA PAGOS
-- =============================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Pago_IdOrden'
    AND object_id = OBJECT_ID('dbo.Pago')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Pago_IdOrden
    ON dbo.Pago (IdOrden);
END;
GO

-- =============================================
-- VERIFICACION DE LOS INDICES CREADOS
-- =============================================
SELECT
    t.name AS Tabla,
    i.name AS Indice,
    i.type_desc AS TipoIndice
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
WHERE i.name LIKE 'IX_%'
ORDER BY t.name, i.name;
