# TallerMora Desktop

Aplicación de escritorio WinForms en C# (.NET 8) para administrar cuatro módulos:

* Clientes
* Motocicletas
* Repuestos
* Insumos

## Requisitos

* Windows 10/11
* Visual Studio 2022 con la carga de trabajo **Desarrollo de escritorio de .NET**
* .NET 8 SDK
* SQL Server y la base de datos `TallerMora`

## 1\. Preparar SQL Server

1. Ejecuta primero `Script\\\_Completo\\\_TallerMora\\\_GO.sql` en SSMS si todavía no has creado la base de datos.
2. Ejecuta después `Sql/Procedimientos\\\_Insumos.sql` en SSMS. El script principal ya incluye los procedimientos para Clientes, Motocicletas y Repuestos; este archivo agrega los seis procedimientos del módulo Insumos.
3. Confirma que la base de datos se llame `TallerMora`.

> Importante: el script principal está pensado para una base de datos nueva. Si ya existe una versión anterior de las tablas, verifica que tenga las columnas y restricciones esperadas antes de volver a ejecutarlo.

## 2\. Configurar la conexión

Abre `appsettings.json`. La configuración inicial usa autenticación integrada de Windows:

Ejemplo para una instancia local:
`Server=localhost;Database=TallerMora;Integrated Security=True;TrustServerCertificate=True;`

Si usas SQL Express:
`Server=.\\\\SQLEXPRESS;Database=TallerMora;Integrated Security=True;TrustServerCertificate=True;`

Si tu instancia tiene otro nombre, reemplaza únicamente el valor de `Server`.

## 3\. Abrir y ejecutar

1. Descomprime el ZIP.
2. Abre `TallerMoraDesktop.csproj` en Visual Studio 2022.
3. Espera la restauración de paquetes NuGet.
4. Ejecuta con F5.

## Funcionalidades

* Listar, registrar, buscar, editar y activar/desactivar registros.
* Motocicletas asociadas a clientes activos.
* Búsqueda de clientes por documento y repuestos por código original.
* Búsqueda de motocicletas por placa, marca o modelo.
* Búsqueda de insumos por nombre.
* Los campos de stock se capturan al registrar. La edición de repuestos e insumos no modifica stock, porque el control de existencias debe hacerse mediante movimientos de inventario, fuera del alcance de estos cuatro módulos.

## Procedimientos utilizados

Existentes en el script principal:

* Clientes: `usp\\\_RegistrarCliente`, `usp\\\_ListarClientes`, `usp\\\_BuscarCliente`, `usp\\\_ActualizarCliente`, `usp\\\_DesactivarCliente`, `usp\\\_ActivarCliente`.
* Motocicletas: `usp\\\_RegistrarMotocicleta`, `usp\\\_ListarMotocicletas`, `usp\\\_ListarMotocicletasPorCliente`, `usp\\\_ActualizarMotocicleta`, `usp\\\_DesactivarMotocicleta`, `usp\\\_ActivarMotocicleta`.
* Repuestos: `usp\\\_RegistrarRepuesto`, `usp\\\_ListarRepuestos`, `usp\\\_BuscarRepuesto`, `usp\\\_ActualizarRepuesto`, `usp\\\_DesactivarRepuesto`, `usp\\\_ActivarRepuesto`.

Agregados por `Sql/Procedimientos\\\_Insumos.sql`:

* Insumos: `usp\\\_RegistrarInsumo`, `usp\\\_ListarInsumos`, `usp\\\_BuscarInsumo`, `usp\\\_ActualizarInsumo`, `usp\\\_DesactivarInsumo`, `usp\\\_ActivarInsumo`.

## Notas

* El proyecto no incluye módulo de inicio de sesión ni roles de aplicación; el alcance acordado son cuatro módulos.
* Se utiliza ADO.NET con `Microsoft.Data.SqlClient`.
* Todas las operaciones de escritura usan procedimientos almacenados y parámetros SQL.

