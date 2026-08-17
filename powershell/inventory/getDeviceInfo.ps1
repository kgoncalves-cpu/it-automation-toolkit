# Este Script Coleta informações de utilizador e do pc
# Definir o nome do arquivo com base no usuário (ou conforme sua preferência)
$csvPath = "$PSScriptRoot\Informacoes_Dispositivo.csv"

# Solicitar entradas manuais do utilizador
$inputUser = Read-Host "Digite o Nome do Utilizador"
$inputType = Read-Host "Digite o Tipo do Dispositivo (Ex: Laptop, Desktop, Workstation)"
$inputLocation = Read-Host "Digite a Localização/Departamento"

Write-Host "Coletando informações do sistema..." -ForegroundColor Cyan

# Coleta de dados via WMI/CIM
$os = Get-WmiObject Win32_OperatingSystem
$cs = Get-WmiObject Win32_ComputerSystem
$bios = Get-WmiObject Win32_BIOS
$disk = Get-WmiObject Win32_LogicalDisk -Filter "DeviceID='C:'"
$compSystemProduct = Get-WmiObject Win32_ComputerSystemProduct

# Processamento de dados específicos
$ramGB = [Math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
$hddGB = [Math]::Round($disk.Size / 1GB, 2)
$installDate = [Management.ManagementDateTimeConverter]::ToDateTime($bios.ReleaseDate).ToString("dd/MM/yyyy")

# Criar objeto com todas as informações
$report = [PSCustomObject]@{
    Hostname            = $env:COMPUTERNAME
    Location            = $inputLocation
    User                = $inputUser
    OSVersion           = $os.Version
    OSDescription       = $os.Caption
    RAM                 = "$ramGB GB"
    Type                = $inputType
    HDD                 = "$hddGB GB"
    Manufacturer        = $cs.Manufacturer
    Model               = $cs.Model
    "Serial Number"     = $bios.SerialNumber
    "BIOS Version"      = $bios.SMBIOSBIOSVersion
    "Date of Manufacture" = $installDate
}

# Exportar para CSV
# Usamos -Append caso queira rodar em várias máquinas e concentrar no mesmo arquivo em rede
$report | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8 -Append

Write-Host "Relatório salvo com sucesso em: $csvPath" -ForegroundColor Green