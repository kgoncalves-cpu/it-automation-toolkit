# =====================================================================
# Diagnostico SMTP Avancado - STARTTLS / SSL Implicito / AUTH LOGIN
# Contexto: Primavera / Envio de documentos por email
# Objetivo:
#   - Testar resolucao DNS
#   - Testar conectividade TCP
#   - Recolher banner SMTP
#   - Recolher resposta EHLO
#   - Validar STARTTLS na porta 587
#   - Validar SSL implicito na porta 465
#   - Registar detalhes TLS e certificado
#   - Testar autenticacao SMTP AUTH LOGIN
#   - Enviar uma unica mensagem de teste
#   - Gerar log detalhado
# =====================================================================

$ErrorActionPreference = "Stop"

Clear-Host

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " DIAGNOSTICO SMTP AVANCADO - ENVIO DE EMAIL" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

# ---------------------------------------------------------------------
# FUNCOES AUXILIARES
# ---------------------------------------------------------------------

function Test-Blank {
    param(
        [string]$Value
    )

    if ($null -eq $Value) {
        return $true
    }

    if ($Value.Trim().Length -eq 0) {
        return $true
    }

    return $false
}

function Convert-SecureStringToPlainText {
    param(
        [System.Security.SecureString]$SecureString
    )

    $Ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureString)

    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($Ptr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Ptr)
    }
}

# ---------------------------------------------------------------------
# CONFIGURACAO
# ---------------------------------------------------------------------

$DefaultSmtpServer = "smtp.gmail.com"

$SmtpServer = Read-Host "Servidor SMTP [$DefaultSmtpServer]"
if (Test-Blank $SmtpServer) {
    $SmtpServer = $DefaultSmtpServer
}

$SmtpPortInput = Read-Host "Porta SMTP [587]"
if (Test-Blank $SmtpPortInput) {
    [int]$SmtpPort = 587
}
else {
    [int]$SmtpPort = [int]$SmtpPortInput
}

$SmtpUser = Read-Host "Usuario SMTP / Remetente"
$To       = Read-Host "Destinatario para teste"

if ((Test-Blank $SmtpUser) -or (Test-Blank $To)) {
    Write-Host "Usuario SMTP e destinatario sao obrigatorios." -ForegroundColor Red
    exit 1
}

$SmtpPassSecure = Read-Host "Introduza a senha SMTP para $SmtpUser" -AsSecureString

# ---------------------------------------------------------------------
# LOG
# ---------------------------------------------------------------------

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = Join-Path $env:TEMP "Diagnostico_SMTP_Avancado_$Timestamp.log"

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )

    $Line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff') [$Level] $Message"
    Add-Content -Path $LogFile -Value $Line -Encoding UTF8

    switch ($Level) {
        "OK"    { Write-Host $Message -ForegroundColor Green }
        "WARN"  { Write-Host $Message -ForegroundColor Yellow }
        "ERROR" { Write-Host $Message -ForegroundColor Red }
        "SMTP"  { Write-Host $Message -ForegroundColor Magenta }
        "SEND"  { Write-Host $Message -ForegroundColor Cyan }
        default { Write-Host $Message -ForegroundColor White }
    }
}

function Read-SmtpResponse {
    param(
        [System.IO.StreamReader]$Reader
    )

    $Lines = New-Object System.Collections.Generic.List[string]

    while ($true) {
        $Line = $Reader.ReadLine()

        if ($null -eq $Line) {
            break
        }

        $Lines.Add([string]$Line)
        Write-Log "S: $Line" "SMTP"

        # Resposta SMTP multiline:
        # 250-Primeira linha
        # 250 Ultima linha
        if ($Line.Length -ge 4) {
            if ($Line.Substring(3, 1) -eq " ") {
                break
            }
        }
        else {
            break
        }
    }

    return ,$Lines
}

function Send-SmtpCommand {
    param(
        [System.IO.StreamWriter]$Writer,
        [System.IO.StreamReader]$Reader,
        [string]$Command,
        [string]$LogCommand
    )

    if (Test-Blank $LogCommand) {
        $LogCommand = $Command
    }

    Write-Log "C: $LogCommand" "SEND"

    $Writer.WriteLine($Command)
    $Writer.Flush()

    return Read-SmtpResponse -Reader $Reader
}

function Get-ResponseCode {
    param(
        $Response
    )

    if ($null -eq $Response) {
        return $null
    }

    $FirstLine = $null

    if ($Response -is [string]) {
        $FirstLine = $Response
    }
    elseif ($Response -is [System.Collections.IEnumerable]) {
        foreach ($Item in $Response) {
            if ($null -ne $Item) {
                $FirstLine = [string]$Item
                break
            }
        }
    }
    else {
        $FirstLine = [string]$Response
    }

    if (Test-Blank $FirstLine) {
        return $null
    }

    if ($FirstLine.Length -ge 3) {
        return $FirstLine.Substring(0, 3)
    }

    return $null
}

function Write-CertificateInfo {
    param(
        [System.Net.Security.SslStream]$SslStream
    )

    try {
        if ($null -ne $SslStream.RemoteCertificate) {
            $Cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($SslStream.RemoteCertificate)

            Write-Log "Certificado TLS - Subject: $($Cert.Subject)"
            Write-Log "Certificado TLS - Issuer: $($Cert.Issuer)"
            Write-Log "Certificado TLS - Valido desde: $($Cert.NotBefore)"
            Write-Log "Certificado TLS - Valido ate: $($Cert.NotAfter)"
            Write-Log "Certificado TLS - Thumbprint: $($Cert.Thumbprint)"
        }
        else {
            Write-Log "Certificado TLS remoto nao disponivel." "WARN"
        }
    }
    catch {
        Write-Log "Nao foi possivel obter detalhes do certificado TLS: $($_.Exception.Message)" "WARN"
    }
}

function New-SmtpStreamObjects {
    param(
        [System.IO.Stream]$Stream
    )

    $Reader = New-Object System.IO.StreamReader($Stream, [System.Text.Encoding]::ASCII)
    $Writer = New-Object System.IO.StreamWriter($Stream, [System.Text.Encoding]::ASCII)

    $Writer.NewLine = "`r`n"
    $Writer.AutoFlush = $true

    return @{
        Reader = $Reader
        Writer = $Writer
    }
}

# ---------------------------------------------------------------------
# INICIO DO DIAGNOSTICO
# ---------------------------------------------------------------------

Write-Log "Inicio do diagnostico SMTP avancado."
Write-Log "Servidor SMTP: $SmtpServer"
Write-Log "Porta SMTP: $SmtpPort"
Write-Log "Usuario SMTP: $SmtpUser"
Write-Log "Destinatario: $To"
Write-Log "Log local: $LogFile"
Write-Log "PowerShell: $($PSVersionTable.PSVersion)"
Write-Log "Sistema Operativo: $([System.Environment]::OSVersion.VersionString)"
Write-Log "Nome do computador: $env:COMPUTERNAME"
Write-Log "Usuario Windows: $env:USERNAME"

# ---------------------------------------------------------------------
# TLS
# ---------------------------------------------------------------------

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Write-Log "TLS 1.2 definido como protocolo preferencial." "OK"
}
catch {
    Write-Log "Nao foi possivel definir TLS 1.2: $($_.Exception.Message)" "WARN"
}

# ---------------------------------------------------------------------
# DNS
# ---------------------------------------------------------------------

Write-Log "A validar resolucao DNS..."

try {
    $DnsResult = Resolve-DnsName -Name $SmtpServer -ErrorAction Stop

    foreach ($Entry in $DnsResult) {
        if ($Entry.IPAddress) {
            Write-Log "DNS: $SmtpServer -> $($Entry.IPAddress)" "OK"
        }
    }
}
catch {
    Write-Log "Falha na resolucao DNS: $($_.Exception.Message)" "ERROR"
}

# ---------------------------------------------------------------------
# TCP
# ---------------------------------------------------------------------

Write-Log "A validar conectividade TCP para $SmtpServer na porta $SmtpPort..."

$TcpOk = $false

try {
    $TcpResult = Test-NetConnection -ComputerName $SmtpServer -Port $SmtpPort -WarningAction SilentlyContinue

    Write-Log "ComputerName: $($TcpResult.ComputerName)"
    Write-Log "RemoteAddress: $($TcpResult.RemoteAddress)"
    Write-Log "RemotePort: $($TcpResult.RemotePort)"
    Write-Log "InterfaceAlias: $($TcpResult.InterfaceAlias)"
    Write-Log "SourceAddress: $($TcpResult.SourceAddress)"
    Write-Log "PingSucceeded: $($TcpResult.PingSucceeded)"
    Write-Log "TcpTestSucceeded: $($TcpResult.TcpTestSucceeded)"

    if ($TcpResult.TcpTestSucceeded -eq $true) {
        $TcpOk = $true
        Write-Log "Conectividade TCP estabelecida com sucesso." "OK"
    }
    else {
        Write-Log "Falha na conectividade TCP. Nao sera possivel obter respostas SMTP se a porta estiver bloqueada." "ERROR"
    }
}
catch {
    Write-Log "Erro no teste TCP: $($_.Exception.Message)" "ERROR"
}

if (-not $TcpOk) {
    Write-Log "Diagnostico interrompido por falha TCP." "ERROR"
    Write-Log "Validar firewall, proxy, antivirus, rota de Internet, DNS e bloqueio da porta $SmtpPort." "WARN"

    Write-Host ""
    Write-Host "Log gerado em: $LogFile" -ForegroundColor Yellow
    exit 1
}

# ---------------------------------------------------------------------
# SESSAO SMTP
# ---------------------------------------------------------------------

$TcpClient = $null
$NetworkStream = $null
$SslStream = $null
$Reader = $null
$Writer = $null
$PlainPassword = $null
$PassBase64 = $null
$UserBase64 = $null

try {
    Write-Log "A iniciar ligacao TCP ao servidor SMTP..."

    $TcpClient = New-Object System.Net.Sockets.TcpClient
    $TcpClient.ReceiveTimeout = 30000
    $TcpClient.SendTimeout = 30000
    $TcpClient.Connect($SmtpServer, $SmtpPort)

    $NetworkStream = $TcpClient.GetStream()

    # -----------------------------------------------------------------
    # PORTA 465 - SSL IMPLICITO
    # -----------------------------------------------------------------

    if ($SmtpPort -eq 465) {
        Write-Log "Porta 465 detetada. A iniciar SSL implicito antes do EHLO."

        $SslStream = New-Object System.Net.Security.SslStream($NetworkStream, $false)

        try {
            $SslStream.AuthenticateAsClient(
                $SmtpServer,
                $null,
                [System.Security.Authentication.SslProtocols]::Tls12,
                $false
            )

            Write-Log "SSL/TLS estabelecido." "OK"
            Write-Log "TLS Protocol: $($SslStream.SslProtocol)"
            Write-Log "TLS Cipher: $($SslStream.CipherAlgorithm), Strength: $($SslStream.CipherStrength)"
            Write-Log "TLS Hash: $($SslStream.HashAlgorithm), Strength: $($SslStream.HashStrength)"
            Write-Log "TLS KeyExchange: $($SslStream.KeyExchangeAlgorithm), Strength: $($SslStream.KeyExchangeStrength)"
            Write-CertificateInfo -SslStream $SslStream
        }
        catch {
            Write-Log "Falha na negociacao SSL implicita na porta 465: $($_.Exception.Message)" "ERROR"

            if ($_.Exception.InnerException) {
                Write-Log "InnerException: $($_.Exception.InnerException.Message)" "ERROR"
            }

            throw
        }

        $StreamObjects = New-SmtpStreamObjects -Stream $SslStream
        $Reader = $StreamObjects.Reader
        $Writer = $StreamObjects.Writer

        Write-Log "A ler banner inicial do servidor SMTP sobre SSL..."
        $Banner = Read-SmtpResponse -Reader $Reader

        $EhloHost = $env:COMPUTERNAME
        $EhloResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "EHLO $EhloHost"
    }

    # -----------------------------------------------------------------
    # PORTA DIFERENTE DE 465 - TEXTO INICIAL, STARTTLS SE FOR 587
    # -----------------------------------------------------------------

    else {
        $StreamObjects = New-SmtpStreamObjects -Stream $NetworkStream
        $Reader = $StreamObjects.Reader
        $Writer = $StreamObjects.Writer

        Write-Log "A ler banner inicial do servidor SMTP..."
        $Banner = Read-SmtpResponse -Reader $Reader

        $EhloHost = $env:COMPUTERNAME
        $EhloResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "EHLO $EhloHost"

        if ($SmtpPort -eq 587) {
            Write-Log "A solicitar STARTTLS..."

            $StartTlsResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "STARTTLS"
            $StartTlsCode = Get-ResponseCode -Response $StartTlsResponse

            Write-Log "Codigo de resposta STARTTLS: $StartTlsCode"

            if ($StartTlsCode -ne "220") {
                throw "STARTTLS rejeitado pelo servidor. Codigo: $StartTlsCode"
            }

            Write-Log "STARTTLS aceite. A iniciar negociacao TLS..." "OK"

            $SslStream = New-Object System.Net.Security.SslStream($NetworkStream, $false)

            try {
                $SslStream.AuthenticateAsClient(
                    $SmtpServer,
                    $null,
                    [System.Security.Authentication.SslProtocols]::Tls12,
                    $false
                )

                Write-Log "TLS estabelecido com sucesso." "OK"
                Write-Log "TLS Protocol: $($SslStream.SslProtocol)"
                Write-Log "TLS Cipher: $($SslStream.CipherAlgorithm), Strength: $($SslStream.CipherStrength)"
                Write-Log "TLS Hash: $($SslStream.HashAlgorithm), Strength: $($SslStream.HashStrength)"
                Write-Log "TLS KeyExchange: $($SslStream.KeyExchangeAlgorithm), Strength: $($SslStream.KeyExchangeStrength)"
                Write-CertificateInfo -SslStream $SslStream
            }
            catch {
                Write-Log "Falha na negociacao TLS apos STARTTLS: $($_.Exception.Message)" "ERROR"

                if ($_.Exception.InnerException) {
                    Write-Log "InnerException: $($_.Exception.InnerException.Message)" "ERROR"
                }

                throw
            }

            $StreamObjects = New-SmtpStreamObjects -Stream $SslStream
            $Reader = $StreamObjects.Reader
            $Writer = $StreamObjects.Writer

            $EhloTlsResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "EHLO $EhloHost"
        }
    }

    # -----------------------------------------------------------------
    # AUTENTICACAO SMTP AUTH LOGIN
    # -----------------------------------------------------------------

    Write-Log "A iniciar autenticacao SMTP AUTH LOGIN..."

    $AuthResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "AUTH LOGIN"
    $AuthCode = Get-ResponseCode -Response $AuthResponse

    Write-Log "Codigo de resposta AUTH LOGIN: $AuthCode"

    if ($AuthCode -ne "334") {
        throw "Servidor nao iniciou AUTH LOGIN. Codigo: $AuthCode"
    }

    $PlainPassword = Convert-SecureStringToPlainText -SecureString $SmtpPassSecure

    $UserBytes = [System.Text.Encoding]::ASCII.GetBytes($SmtpUser)
    $PassBytes = [System.Text.Encoding]::ASCII.GetBytes($PlainPassword)

    $UserBase64 = [System.Convert]::ToBase64String($UserBytes)
    $PassBase64 = [System.Convert]::ToBase64String($PassBytes)

    $UserResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command $UserBase64 -LogCommand "<USERNAME_BASE64_REDACTED>"
    $UserCode = Get-ResponseCode -Response $UserResponse

    Write-Log "Codigo de resposta do usuario SMTP: $UserCode"

    if ($UserCode -ne "334") {
        throw "Servidor rejeitou o usuario SMTP. Codigo: $UserCode"
    }

    $PassResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command $PassBase64 -LogCommand "<PASSWORD_BASE64_REDACTED>"
    $PassCode = Get-ResponseCode -Response $PassResponse

    Write-Log "Codigo de resposta da senha SMTP: $PassCode"

    if ($PassCode -ne "235") {
        throw "Autenticacao SMTP rejeitada. Codigo: $PassCode"
    }

    Write-Log "Autenticacao SMTP aceite pelo servidor." "OK"

    # -----------------------------------------------------------------
    # ENVIO DE MENSAGEM
    # -----------------------------------------------------------------

    $NowRfc = (Get-Date).ToUniversalTime().ToString("r")
    $GeneratedGuid = [System.Guid]::NewGuid().ToString()
    $MessageId = "<$GeneratedGuid@$env:COMPUTERNAME>"
    $Subject = "Teste SMTP Primavera - Diagnostico - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

    $Headers = @(
        "From: <$SmtpUser>",
        "To: <$To>",
        "Subject: $Subject",
        "Date: $NowRfc",
        "Message-ID: $MessageId",
        "MIME-Version: 1.0",
        "Content-Type: text/plain; charset=utf-8",
        "Content-Transfer-Encoding: 8bit"
    )

    Write-Log "Cabecalhos da mensagem de email:"
    foreach ($Header in $Headers) {
        Write-Log "HEADER: $Header"
    }

    $MailFromResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "MAIL FROM:<$SmtpUser>"
    $MailFromCode = Get-ResponseCode -Response $MailFromResponse

    Write-Log "Codigo de resposta MAIL FROM: $MailFromCode"

    if ($MailFromCode -ne "250") {
        throw "MAIL FROM rejeitado. Codigo: $MailFromCode"
    }

    $RcptToResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "RCPT TO:<$To>"
    $RcptToCode = Get-ResponseCode -Response $RcptToResponse

    Write-Log "Codigo de resposta RCPT TO: $RcptToCode"

    if (($RcptToCode -ne "250") -and ($RcptToCode -ne "251")) {
        throw "RCPT TO rejeitado. Codigo: $RcptToCode"
    }

    $DataResponse = Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "DATA"
    $DataCode = Get-ResponseCode -Response $DataResponse

    Write-Log "Codigo de resposta DATA: $DataCode"

    if ($DataCode -ne "354") {
        throw "Comando DATA rejeitado. Codigo: $DataCode"
    }

    $Body = @"
Diagnostico SMTP - Primavera

Servidor SMTP: $SmtpServer
Porta: $SmtpPort
Remetente: $SmtpUser
Destinatario: $To
Data/Hora: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

Objetivo:
Validar se o servidor SMTP aceita autenticacao e envio de mensagem fora do Primavera.

Se esta mensagem foi recebida, a autenticacao SMTP e o envio basico foram aceites pelo servidor.
"@

    Write-Log "A enviar cabecalhos e corpo da mensagem..."

    foreach ($Header in $Headers) {
        $Writer.WriteLine($Header)
    }

    $Writer.WriteLine("")
    $Writer.WriteLine($Body)
    $Writer.WriteLine(".")
    $Writer.Flush()

    $FinalDataResponse = Read-SmtpResponse -Reader $Reader
    $FinalDataCode = Get-ResponseCode -Response $FinalDataResponse

    Write-Log "Codigo de resposta apos DATA: $FinalDataCode"

    if ($FinalDataCode -ne "250") {
        throw "Mensagem nao aceite apos DATA. Codigo: $FinalDataCode"
    }

    Write-Log "Mensagem aceite pelo servidor SMTP." "OK"

    Send-SmtpCommand -Writer $Writer -Reader $Reader -Command "QUIT" | Out-Null

    Write-Log "Sessao SMTP concluida com sucesso." "OK"
}
catch {
    Write-Log "Erro no diagnostico SMTP: $($_.Exception.Message)" "ERROR"

    if ($_.Exception.InnerException) {
        Write-Log "Detalhe interno: $($_.Exception.InnerException.Message)" "ERROR"
    }

    Write-Log "Interpretacao preliminar:" "WARN"
    Write-Log "Falha antes do banner SMTP: validar firewall, DNS, rota ou bloqueio da porta." "WARN"
    Write-Log "Falha na negociacao TLS/SSL: validar certificado, TLS, ciphers, antivirus/proxy ou inspecao SSL." "WARN"
    Write-Log "Falha no AUTH: validar usuario, senha de aplicacao, 2FA, bloqueio Google ou politica da conta." "WARN"
    Write-Log "Falha no RCPT/DATA: validar destinatario, politica anti-spam, permissao de envio ou limite da conta." "WARN"
}
finally {
    if ($Writer) { $Writer.Dispose() }
    if ($Reader) { $Reader.Dispose() }
    if ($SslStream) { $SslStream.Dispose() }
    if ($NetworkStream) { $NetworkStream.Dispose() }
    if ($TcpClient) { $TcpClient.Close() }

    Remove-Variable PlainPassword -ErrorAction SilentlyContinue
    Remove-Variable PassBase64 -ErrorAction SilentlyContinue
    Remove-Variable UserBase64 -ErrorAction SilentlyContinue
    Remove-Variable UserBytes -ErrorAction SilentlyContinue
    Remove-Variable PassBytes -ErrorAction SilentlyContinue

    Write-Log "Fim do diagnostico SMTP."
}

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " RESUMO" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Servidor SMTP: $SmtpServer"
Write-Host "Porta: $SmtpPort"
Write-Host "Usuario SMTP: $SmtpUser"
Write-Host "Destinatario: $To"
Write-Host "Log gerado em: $LogFile" -ForegroundColor Yellow