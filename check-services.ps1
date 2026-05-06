# Script para verificar el estado de los servicios
# Uso: .\check-services.ps1

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Verificando Estado de Servicios" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Función para verificar endpoint
function Test-Endpoint {
    param(
        [string]$Name,
        [string]$Url,
        [int]$ExpectedStatus = 200
    )

    try {
        $response = Invoke-WebRequest -Uri $Url -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq $ExpectedStatus) {
            Write-Host "✅ $Name - OK ($($response.StatusCode))" -ForegroundColor Green
            return $true
        } else {
            Write-Host "⚠️  $Name - Unexpected status: $($response.StatusCode)" -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host "❌ $Name - Error: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Función para verificar puerto
function Test-Port {
    param(
        [string]$Name,
        [string]$HostName = "localhost",
        [int]$Port
    )

    try {
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $tcpClient.Connect($HostName, $Port)
        $tcpClient.Close()
        Write-Host "✅ $Name - Puerto $Port abierto" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "❌ $Name - Puerto $Port cerrado" -ForegroundColor Red
        return $false
    }
}

# Verificar puertos
Write-Host "Verificando Puertos:" -ForegroundColor Yellow
$portsOk = 0
$portsOk += (Test-Port -Name "Config Server" -Port 8888)
$portsOk += (Test-Port -Name "Eureka Server" -Port 8761)
$portsOk += (Test-Port -Name "Client Service" -Port 8081)
$portsOk += (Test-Port -Name "Product Service" -Port 8082)
$portsOk += (Test-Port -Name "API Gateway" -Port 8080)

Write-Host ""

# Verificar endpoints
Write-Host "Verificando Endpoints:" -ForegroundColor Yellow
$endpointsOk = 0
$endpointsOk += (Test-Endpoint -Name "Config Server" -Url "http://localhost:8888/")
$endpointsOk += (Test-Endpoint -Name "Eureka Server" -Url "http://localhost:8761/")
$endpointsOk += (Test-Endpoint -Name "Client Service" -Url "http://localhost:8081/clients")
$endpointsOk += (Test-Endpoint -Name "Product Service" -Url "http://localhost:8082/accounts")
$endpointsOk += (Test-Endpoint -Name "API Gateway" -Url "http://localhost:8080/")

Write-Host ""

# Verificar jobs de PowerShell
Write-Host "Verificando Jobs de PowerShell:" -ForegroundColor Yellow
$jobs = Get-Job
if ($jobs.Count -gt 0) {
    Write-Host "Jobs activos:" -ForegroundColor Green
    $jobs | Format-Table -Property Id, Name, State
} else {
    Write-Host "No hay jobs activos" -ForegroundColor Yellow
}

Write-Host ""

# Verificar procesos Java
Write-Host "Verificando Procesos Java:" -ForegroundColor Yellow
$javaProcesses = Get-Process java -ErrorAction SilentlyContinue
if ($javaProcesses) {
    Write-Host "Procesos Java encontrados: $($javaProcesses.Count)" -ForegroundColor Green
    $javaProcesses | Format-Table -Property Id, ProcessName, StartTime
} else {
    Write-Host "No hay procesos Java ejecutándose" -ForegroundColor Red
}

Write-Host ""

# Resumen
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "RESUMEN:" -ForegroundColor Yellow
Write-Host "Puertos OK: $portsOk/5" -ForegroundColor White
Write-Host "Endpoints OK: $endpointsOk/5" -ForegroundColor White
Write-Host "Jobs Activos: $($jobs.Count)" -ForegroundColor White
Write-Host "Procesos Java: $($javaProcesses.Count)" -ForegroundColor White
Write-Host "======================================" -ForegroundColor Cyan

# Recomendaciones
if ($portsOk -lt 5 -or $endpointsOk -lt 5) {
    Write-Host ""
    Write-Host "RECOMENDACIONES:" -ForegroundColor Yellow
    Write-Host "1. Asegúrese de que MongoDB esté ejecutándose" -ForegroundColor White
    Write-Host "2. Verifique que no haya conflictos de puertos" -ForegroundColor White
    Write-Host "3. Use el script alternativo: .\start-services-alt.ps1" -ForegroundColor White
    Write-Host "4. O inicie manualmente: mvn spring-boot:run en cada directorio" -ForegroundColor White
}

Write-Host ""
Write-Host "Para reiniciar servicios:" -ForegroundColor Cyan
Write-Host "  .\start-services.ps1     (ventanas separadas)" -ForegroundColor White
Write-Host "  .\start-services-alt.ps1 (background jobs)" -ForegroundColor White
Write-Host ""
