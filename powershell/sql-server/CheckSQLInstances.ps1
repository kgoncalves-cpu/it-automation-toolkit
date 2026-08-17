# Check both 32-bit and 64-bit registry paths for SQL Server instances
$regPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Microsoft SQL Server\Instance Names\SQL"
)

$instances = @()
foreach ($path in $regPaths) {
    if (Test-Path $path) {
        $instances += Get-ItemProperty $path | Select-Object -ExpandProperty PSChildName
    }
}

if (-not $instances -or $instances.Count -eq 0) {
    Write-Host "No SQL Server instances found."
    exit
}

foreach ($instance in $instances | Sort-Object -Unique) {
    $serverName = if ($instance -eq "MSSQLSERVER") { "$env:COMPUTERNAME" } else { "$env:COMPUTERNAME\$instance" }
    Write-Host "Checking instance: $serverName"

    try {
        $query = @"
SELECT 
    d.name AS DatabaseName,
    MAX(b.backup_finish_date) AS LastBackupDate,
    b.type AS BackupType
FROM 
    sys.databases d
LEFT JOIN 
    msdb.dbo.backupset b ON b.database_name = d.name
GROUP BY 
    d.name, b.type
ORDER BY 
    d.name, b.type
"@
        $results = Invoke-Sqlcmd -ServerInstance $serverName -Query $query -ErrorAction Stop
        $results | Format-Table DatabaseName, BackupType, LastBackupDate
    } catch {
        Write-Host "Could not connect to $serverName or retrieve backup info."
    }
}