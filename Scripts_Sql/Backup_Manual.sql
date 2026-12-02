/* Crear Backup manualmente */

BACKUP DATABASE TallerMora
TO DISK = N'D:\SQLBackups\TallerMora_Inicial.bak'
WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;
GO