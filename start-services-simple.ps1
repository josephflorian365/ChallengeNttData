# Script simple para iniciar servicios de manera secuencial
# Uso: .\start-services-simple.ps1

$baseDir = "C:\Users\jflorifl\OneDrive - NTT DATA EMEAL\Documentos\Ntt data\bootcamp\ChallengeNttData"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Banking System - Inicio Secuencial" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANTE: Este script ejecuta todos los servicios en la misma ventana." -ForegroundColor Yellow
Write-Host "Presione Ctrl+C para detener todos los servicios." -ForegroundColor Yellow
Write-Host ""

# Función para verificar si un puerto está disponible
function Test-PortFree {
    param([int]$Port)
    try {
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $tcpClient.Connect("localhost", $Port)
        $tcpClient.Close()
        return $false  # Puerto ocupado
    } catch {
        return $true   # Puerto libre
    }
}

# Verificar MongoDB
Write-Host "Verificando MongoDB..." -ForegroundColor Yellow
if (Test-PortFree -Port 27017) {
    Write-Host "❌ MongoDB no está ejecutándose en puerto 27017" -ForegroundColor Red
    Write-Host "Por favor inicie MongoDB primero:" -ForegroundColor Yellow
    Write-Host "  docker run -d -p 27017:27017 mongo:latest" -ForegroundColor White
    Write-Host "  o mongod (si está instalado localmente)" -ForegroundColor White
    exit 1
} else {
    Write-Host "✅ MongoDB está ejecutándose" -ForegroundColor Green
}

Write-Host ""

# Función para iniciar servicio
function Start-ServiceSequential {
    param(
        [string]$ServiceName,
        [string]$ServicePath,
        [string]$Port
    )

    Write-Host "======================================" -ForegroundColor Magenta
    Write-Host "INICIANDO: $ServiceName (Puerto $Port)" -ForegroundColor Magenta
    Write-Host "======================================" -ForegroundColor Magenta

    try {
        Set-Location "$baseDir\$ServicePath"
        Write-Host "Directorio: $(Get-Location)" -ForegroundColor Cyan

        # Ejecutar Maven
        Write-Host "Ejecutando: mvn spring-boot:run" -ForegroundColor Green
        & mvn spring-boot:run

    } catch {
        Write-Host "Error iniciando $ServiceName : $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Iniciar servicios en orden
try {
    Start-ServiceSequential -ServiceName "Config Server" -ServicePath "config-server" -Port "8888"
} catch {
    Write-Host "Error en Config Server. Abortando..." -ForegroundColor Red
    exit 1
}

Start-Sleep -Seconds 5

try {
    Start-ServiceSequential -ServiceName "Eureka Server" -ServicePath "eureka-server" -Port "8761"
} catch {
    Write-Host "Error en Eureka Server. Abortando..." -ForegroundColor Red
    exit 1
}

Start-Sleep -Seconds 3

try {
    Start-ServiceSequential -ServiceName "Client Service" -ServicePath "client-service" -Port "8081"
} catch {
    Write-Host "Error en Client Service. Abortando..." -ForegroundColor Red
    exit 1
}

Start-Sleep -Seconds 3

try {
    Start-ServiceSequential -ServiceName "Product Service" -ServicePath "product-service" -Port "8082"
} catch {
    Write-Host "Error en Product Service. Abortando..." -ForegroundColor Red
    exit 1
}

Start-Sleep -Seconds 3

try {
    Start-ServiceSequential -ServiceName "API Gateway" -ServicePath "gateway" -Port "8080"
} catch {
    Write-Host "Error en API Gateway. Abortando..." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "TODOS LOS SERVICIOS INICIADOS EXITOSAMENTE" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "Accesos disponibles:" -ForegroundColor Yellow
Write-Host "  - Config Server: http://localhost:8888" -ForegroundColor White
Write-Host "  - Eureka Dashboard: http://localhost:8761" -ForegroundColor White
Write-Host "  - Client Service Swagger: http://localhost:8081/swagger-ui.html" -ForegroundColor White
Write-Host "  - Product Service Swagger: http://localhost:8082/swagger-ui.html" -ForegroundColor White
Write-Host "  - API Gateway: http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "Para verificar estado: .\check-services.ps1" -ForegroundColor Cyan
Write-Host ""
