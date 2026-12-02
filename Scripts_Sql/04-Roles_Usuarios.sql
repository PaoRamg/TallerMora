USE TallerMora

/* =========================================================
   6. ROLES Y PERMISOS DE BASE DE DATOS
   ========================================================= */

IF DATABASE_PRINCIPAL_ID(N'RolAdministrador') IS NULL
    CREATE ROLE RolAdministrador;
GO
IF DATABASE_PRINCIPAL_ID(N'EncargadoRecepcion') IS NULL
    CREATE ROLE EncargadoRecepcion;
GO
IF DATABASE_PRINCIPAL_ID(N'RolMecanico') IS NULL
    CREATE ROLE RolMecanico;
GO
IF DATABASE_PRINCIPAL_ID(N'RolAlmacen') IS NULL
    CREATE ROLE RolAlmacen;
GO
IF DATABASE_PRINCIPAL_ID(N'RolConsulta') IS NULL
    CREATE ROLE RolConsulta;
GO

/* Usuarios SIN LOGIN: solo para pruebas de permisos dentro de la BD.
   No utilizar estos principals como credenciales de conexion de la aplicacion. */
IF DATABASE_PRINCIPAL_ID(N'UsuarioAdministrador') IS NULL
    CREATE USER UsuarioAdministrador WITHOUT LOGIN;
GO
IF DATABASE_PRINCIPAL_ID(N'UsuarioRecepcion') IS NULL
    CREATE USER UsuarioRecepcion WITHOUT LOGIN;
GO
IF DATABASE_PRINCIPAL_ID(N'UsuarioMecanico') IS NULL
    CREATE USER UsuarioMecanico WITHOUT LOGIN;
GO
IF DATABASE_PRINCIPAL_ID(N'UsuarioAlmacen') IS NULL
    CREATE USER UsuarioAlmacen WITHOUT LOGIN;
GO
IF DATABASE_PRINCIPAL_ID(N'UsuarioConsulta') IS NULL
    CREATE USER UsuarioConsulta WITHOUT LOGIN;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'RolAdministrador')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'UsuarioAdministrador')
)
    ALTER ROLE RolAdministrador ADD MEMBER UsuarioAdministrador;
GO
IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'EncargadoRecepcion')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'UsuarioRecepcion')
)
    ALTER ROLE EncargadoRecepcion ADD MEMBER UsuarioRecepcion;
GO
IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'RolMecanico')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'UsuarioMecanico')
)
    ALTER ROLE RolMecanico ADD MEMBER UsuarioMecanico;
GO
IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'RolAlmacen')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'UsuarioAlmacen')
)
    ALTER ROLE RolAlmacen ADD MEMBER UsuarioAlmacen;
GO
IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'RolConsulta')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'UsuarioConsulta')
)
    ALTER ROLE RolConsulta ADD MEMBER UsuarioConsulta;
GO

GRANT CONTROL ON DATABASE::TallerMora TO RolAdministrador;
GO

/* Recepcion: CRUD logico de clientes y motocicletas; consulta de catalogos y ordenes;
   registro y consulta de pagos. */
GRANT SELECT, INSERT, UPDATE ON dbo.Cliente TO EncargadoRecepcion;
GRANT SELECT, INSERT, UPDATE ON dbo.Motocicleta TO EncargadoRecepcion;
GRANT SELECT ON dbo.OrdenTrabajo TO EncargadoRecepcion;
GRANT SELECT, INSERT ON dbo.Pago TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_RegistrarCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ListarClientes TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_BuscarCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ActualizarCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_DesactivarCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ActivarCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_RegistrarMotocicleta TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ListarMotocicletas TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ListarMotocicletasPorCliente TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ActualizarMotocicleta TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_DesactivarMotocicleta TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ActivarMotocicleta TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ConsultarHistorialMotocicleta TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_RegistrarPago TO EncargadoRecepcion;
GRANT EXECUTE ON dbo.usp_ConsultarPagosPorOrden TO EncargadoRecepcion;
GO

/* Mecanico: consulta ordenes/catálogos y registra materiales solicitados/usados/devueltos. */
GRANT SELECT ON dbo.OrdenTrabajo TO RolMecanico;
GRANT SELECT ON dbo.DetalleOrdenServicio TO RolMecanico;
GRANT SELECT ON dbo.Servicio TO RolMecanico;
GRANT SELECT ON dbo.Repuesto TO RolMecanico;
GRANT SELECT ON dbo.Insumo TO RolMecanico;
GRANT SELECT, INSERT, UPDATE ON dbo.DetalleUsoMaterial TO RolMecanico;
GO

/* Almacen: consulta y mantiene existencias y movimientos. */
GRANT SELECT, INSERT, UPDATE ON dbo.Repuesto TO RolAlmacen;
GRANT SELECT, INSERT, UPDATE ON dbo.Insumo TO RolAlmacen;
GRANT SELECT, INSERT ON dbo.MovimientoInventario TO RolAlmacen;
GRANT SELECT, INSERT ON dbo.DetalleMovimientoInventario TO RolAlmacen;
GO

GRANT SELECT ON SCHEMA::dbo TO RolConsulta;
GO


/*-- Verificar roles:*/
SELECT dp.name AS Rol
FROM sys.database_principals AS dp
WHERE dp.type = 'R'
  AND dp.name IN ('RolAdministrador','EncargadoRecepcion','RolMecanico','RolAlmacen','RolConsulta');
GO

/*-- Verificar usuarios y roles:*/
SELECT
    U.name AS UsuarioBD,
    R.name AS RolAsignado
FROM sys.database_role_members AS DRM
INNER JOIN sys.database_principals AS R
    ON R.principal_id = DRM.role_principal_id
INNER JOIN sys.database_principals AS U
    ON U.principal_id = DRM.member_principal_id
ORDER BY R.name, U.name;

