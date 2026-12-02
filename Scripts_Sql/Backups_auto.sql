/* =========================================================
   8. COPIA DE SEGURIDAD MANUAL DE PRUEBA
   =========================================================
   Ajustar la ruta. La carpeta debe existir y la cuenta del servicio
   de SQL Server debe tener permiso de escritura.
*/

-- BACKUP DATABASE TallerMora
-- TO DISK = N'D:\SQLBackups\TallerMora_Full.bak'
-- WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;

/* =========================================================
   9. CONFIGURACION OPCIONAL DE BACKUPS AUTOMATICOS
   =========================================================
   Requiere SQL Server Agent iniciado y permisos sysadmin.
   Este bloque crea:
   - Backup completo: domingos 02:00.
   - Backup diferencial: lunes a sabado 02:00.
   - Backup de log: cada 4 horas.
   - Retencion: no se automatiza aqui; establecer politica de limpieza
     y copia externa de forma controlada.
*/

USE msdb

/* =====================================================
   1. BACKUP COMPLETO: DOMINGOS A LAS 02:00
   ===================================================== */

IF EXISTS (
    SELECT 1 FROM msdb.dbo.sysjobs
    WHERE name = N'TallerMora_Backup_Completo_Semanal'
)
    EXEC msdb.dbo.sp_delete_job
        @job_name = N'TallerMora_Backup_Completo_Semanal',
        @delete_unused_schedule = 1;
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'TallerMora_Backup_Completo_Semanal',
    @enabled = 1,
    @description = N'Copia completa semanal de TallerMora.';

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'TallerMora_Backup_Completo_Semanal',
    @step_name = N'Backup FULL',
    @subsystem = N'TSQL',
    @database_name = N'master',
    @command = N'
DECLARE @f NVARCHAR(4000);

SET @f = N''D:\SQLBackups\TallerMora_FULL_''
    + CONVERT(VARCHAR(8), GETDATE(), 112)
    + N''_''
    + REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), '':'', N''-'')
    + N''.bak'';

BACKUP DATABASE TallerMora
TO DISK = @f
WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;
';

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'TallerMora_Domingo_0200',
    @freq_type = 8,
    @freq_interval = 1,
    @freq_recurrence_factor = 1,
    @active_start_time = 020000;

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'TallerMora_Backup_Completo_Semanal',
    @schedule_name = N'TallerMora_Domingo_0200';

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'TallerMora_Backup_Completo_Semanal';
GO


/* =====================================================
   2. BACKUP DIFERENCIAL: LUNES A SÁBADO A LAS 02:00
   ===================================================== */

IF EXISTS (
    SELECT 1 FROM msdb.dbo.sysjobs
    WHERE name = N'TallerMora_Backup_Diferencial_Diario'
)
    EXEC msdb.dbo.sp_delete_job
        @job_name = N'TallerMora_Backup_Diferencial_Diario',
        @delete_unused_schedule = 1;
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'TallerMora_Backup_Diferencial_Diario',
    @enabled = 1,
    @description = N'Copia diferencial de lunes a sabado de TallerMora.';

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'TallerMora_Backup_Diferencial_Diario',
    @step_name = N'Backup diferencial',
    @subsystem = N'TSQL',
    @database_name = N'master',
    @command = N'
DECLARE @f NVARCHAR(4000);

SET @f = N''D:\SQLBackups\TallerMora_DIFF_''
    + CONVERT(VARCHAR(8), GETDATE(), 112)
    + N''_''
    + REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), '':'', N''-'')
    + N''.bak'';

BACKUP DATABASE TallerMora
TO DISK = @f
WITH DIFFERENTIAL, INIT, COMPRESSION, CHECKSUM, STATS = 10;
';

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'TallerMora_Lunes_Sabado_0200',
    @freq_type = 8,
    @freq_interval = 126,
    @freq_recurrence_factor = 1,
    @active_start_time = 020000;

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'TallerMora_Backup_Diferencial_Diario',
    @schedule_name = N'TallerMora_Lunes_Sabado_0200';

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'TallerMora_Backup_Diferencial_Diario';
GO


/* =====================================================
   3. BACKUP DEL LOG: CADA 4 HORAS
   ===================================================== */

IF EXISTS (
    SELECT 1 FROM msdb.dbo.sysjobs
    WHERE name = N'TallerMora_Backup_Log_4h'
)
    EXEC msdb.dbo.sp_delete_job
        @job_name = N'TallerMora_Backup_Log_4h',
        @delete_unused_schedule = 1;
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'TallerMora_Backup_Log_4h',
    @enabled = 1,
    @description = N'Copia del log de transacciones cada cuatro horas.';

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'TallerMora_Backup_Log_4h',
    @step_name = N'Backup del log',
    @subsystem = N'TSQL',
    @database_name = N'master',
    @command = N'
DECLARE @f NVARCHAR(4000);

SET @f = N''D:\SQLBackups\TallerMora_LOG_''
    + CONVERT(VARCHAR(8), GETDATE(), 112)
    + N''_''
    + REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), '':'', N''-'')
    + N''.trn'';

BACKUP LOG TallerMora
TO DISK = @f
WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;
';

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'TallerMora_Cada_4_Horas',
    @freq_type = 4,
    @freq_interval = 1,
    @freq_subday_type = 8,
    @freq_subday_interval = 4,
    @active_start_time = 000000;

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'TallerMora_Backup_Log_4h',
    @schedule_name = N'TallerMora_Cada_4_Horas';

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'TallerMora_Backup_Log_4h';
GO
