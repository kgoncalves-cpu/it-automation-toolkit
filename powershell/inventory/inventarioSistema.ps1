# Script: InventarioSistema.ps1
Write-Host "=== Inventário do Sistema ===`n"

# System Model
$model = (Get-CimInstance Win32_ComputerSystem).Model
Write-Host "System Model: $model"

# Serial Number (BIOS)
$serial = (Get-CimInstance Win32_BIOS).SerialNumber
if ([string]::IsNullOrWhiteSpace($serial)) { $serial = "N/A" }
Write-Host "Serial Number: $serial"

# OS Name
$os = (Get-CimInstance Win32_OperatingSystem).Caption
Write-Host "OS Name: $os"

# Processor(s)
$processors = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty Name
Write-Host "Processor(s):"
$processors | ForEach-Object { Write-Host " - $_" }

# Total Physical Memory (em GB)
$memoryBytes = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
$memoryGB = if ($memoryBytes) { [math]::Round($memoryBytes / 1GB, 2) } else { "N/A" }
Write-Host "Total Physical Memory: $memoryGB GB"

# Disk Space (todos os discos fixos)
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
if ($disks) {
    foreach ($disk in $disks) {
        $sizeGB = if ($disk.Size) { [math]::Round($disk.Size / 1GB, 2) } else { "N/A" }
        $freeGB = if ($disk.FreeSpace) { [math]::Round($disk.FreeSpace / 1GB, 2) } else { "N/A" }
        Write-Host "Disk $($disk.DeviceID): $freeGB GB livres de $sizeGB GB"
    }
} else {
    Write-Host "Disk: N/A"
}
