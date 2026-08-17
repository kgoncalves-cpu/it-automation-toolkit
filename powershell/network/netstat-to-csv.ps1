
netstat -ano | ForEach-Object {
    $parts = ($_ -split '\s+') | Where-Object { $_ -ne '' }
    if ($parts.Count -ge 5) {
        [PSCustomObject]@{
            Proto     = $parts[0]
            LocalAddr = $parts[1]
            ForeignAddr = $parts[2]
            State     = $parts[3]
            PID       = $parts[4]
        }
    }
} | Export-Csv -Path "./netstat.csv" -NoTypeInformatio
