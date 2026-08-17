/* ==========================================================
   Backup Full com nome dinâmico
   Banco: PRIEMPRE
   ========================================================== */

DECLARE @DatabaseName SYSNAME = 'PRIEMPRE';
DECLARE @BackupFolder NVARCHAR(512);
DECLARE @Timestamp VARCHAR(20);
DECLARE @FileName NVARCHAR(1024);
DECLARE @BackupName NVARCHAR(255);
DECLARE @SQL NVARCHAR(MAX);

-- Obtém o diretório padrão de backup da instância
SELECT @BackupFolder =
    CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(512));

-- Validação
IF @BackupFolder IS NULL
BEGIN
    RAISERROR(
        'Não foi possível obter o diretório padrão de backup da instância.',
        16,
        1
    );
    RETURN;
END;

-- Garante que o caminho termine com "\"
IF RIGHT(@BackupFolder, 1) <> '\'
    SET @BackupFolder = @BackupFolder + '\';

-- Gera timestamp
SET @Timestamp =
    CONVERT(VARCHAR(8), GETDATE(), 112) + '_' +
    REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '');

-- Monta nome do arquivo
SET @FileName =
    @BackupFolder + @DatabaseName + '_' + @Timestamp + '.bak';

SET @BackupName =
    'Full Backup of ' + @DatabaseName;

-- Comando BACKUP
SET @SQL = N'
BACKUP DATABASE [' + @DatabaseName + N']
TO DISK = N''' + @FileName + N'''
WITH INIT,
     COMPRESSION,
     CHECKSUM,
     STATS = 10,
     NAME = N''' + @BackupName + N''';


PRINT @SQL;

EXEC (@SQL);

-- Resultado
SELECT
    @DatabaseName AS DatabaseName,
    @FileName AS BackupFile,
    GETDATE() AS BackupDate;

/*


*/

-- 1. Variáveis para o caminho dinâmico
DECLARE @DefaultDataPath NVARCHAR(512);
DECLARE @BackupFolder NVARCHAR(512);
DECLARE @DatabaseName NVARCHAR(100) = 'PRIEMPRE'; -- <--- Altere aqui
DECLARE @Timestamp NVARCHAR(20);
DECLARE @FileName NVARCHAR(512);
DECLARE @BackupName NVARCHAR(255);

-- 2. Busca o caminho de instalação/dados no Registro do Windows
EXEC master.dbo.xp_instance_regread
    N'HKEY_LOCAL_MACHINE',
    N'Software\Microsoft\MSSQLServer\MSSQLServer',
    N'DefaultData', 
    @DefaultDataPath OUTPUT;

-- Caso o 'DefaultData' não esteja setado, busca o caminho base da instância
IF @DefaultDataPath IS NULL
BEGIN
    EXEC master.dbo.xp_instance_regread
        N'HKEY_LOCAL_MACHINE',
        N'Software\Microsoft\MSSQLServer\Setup',
        N'SQLDataRoot', 
        @DefaultDataPath OUTPUT;
END

-- 3. Concatena para chegar na pasta \Backup
-- O SQLDataRoot geralmente aponta para algo como ...\MSSQL15.MSSQLSERVER\MSSQL
SET @BackupFolder = @DefaultDataPath + '\Backup\';

-- 4. Gera o Timestamp e nomes de arquivo
SET @Timestamp = CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + 
                 REPLACE(CONVERT(NVARCHAR(20), GETDATE(), 108), ':', '');

SET @FileName = @BackupFolder + @DatabaseName + '_' + @Timestamp + '.bak';
SET @BackupName = 'Full Backup of ' + @DatabaseName;

-- 5. Execução do Backup
BACKUP DATABASE @DatabaseName
TO DISK = @FileName
WITH FORMAT, 
     NAME = @BackupName,
     STATS = 10;

-- 6. Resultado
SELECT 'Backup salvo em: ' + @FileName AS Status;