# Lista todos os compartilhamentos SMB
$shares = Get-SmbShare | Where-Object { $_.Name -ne "ADMIN$" -and $_.Name -ne "IPC$" }

# Para cada compartilhamento, identifica o volume correspondente
foreach ($share in $shares) {
    $path = $share.Path
    $volume = Get-Volume | Where-Object { $path.StartsWith($_.Path) }

    if ($volume) {
        $disk = Get-Disk | Where-Object { $_.Number -eq $volume.DriveLetter }
        
        [PSCustomObject]@{
            ShareName   = $share.Name
            SharePath   = $share.Path
            DriveLetter = $volume.DriveLetter
            Label       = $volume.FileSystemLabel
            SizeGB      = [math]::Round($volume.Size/1GB,2)
            FreeGB      = [math]::Round($volume.SizeRemaining/1GB,2)
            UsoPercent  = "{0:N2}" -f ((($volume.Size - $volume.SizeRemaining)/$volume.Size)*100)
            DiskStatus  = $disk.OperationalStatus
            Health      = $disk.HealthStatus
        }
    }
}

