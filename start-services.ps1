# Script para iniciar todos los servicios del Banking System
# Uso: ./start-services.ps1

$baseDir = "C:\Users\jflorifl\OneDrive - NTT DATA EMEAL\Documentos\Ntt data\bootcamp\ChallengeNttData"
$stateFile = Join-Path $baseDir ".start-services-state.json"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Banking System - Iniciando Servicios" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

function Get-DescendantProcessIds {
    param(
        [int]$ParentId
    )

    $children = Get-CimInstance Win32_Process -Filter "ParentProcessId = $ParentId" -ErrorAction SilentlyContinue
    $descendants = @()

    foreach ($child in $children) {
        $descendants += $child.ProcessId
        $descendants += Get-DescendantProcessIds -ParentId $child.ProcessId
    }

    return $descendants
}

function Stop-TrackedServices {
    if (-not (Test-Path $stateFile)) {
        return
    }

    Write-Host "Deteniendo microservicios iniciados en la ejecucion anterior..." -ForegroundColor Yellow

    $trackedServices = Get-Content $stateFile -Raw | ConvertFrom-Json

    foreach ($service in $trackedServices) {
        $process = Get-Process -Id $service.ProcessId -ErrorAction SilentlyContinue

        if (-not $process) {
            continue
        }

        Write-Host "Deteniendo $($service.ServiceName) (PID $($service.ProcessId))..." -ForegroundColor Yellow
        $processTree = @(Get-DescendantProcessIds -ParentId $service.ProcessId)
        $processTree += $service.ProcessId
        $processTree = $processTree | Sort-Object -Descending -Unique

        foreach ($processId in $processTree) {
            Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
        }
    }

    Remove-Item $stateFile -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

function Save-TrackedServices {
    param(
        [array]$TrackedServices
    )

    $TrackedServices | ConvertTo-Json | Set-Content -Path $stateFile
}

function Start-Service {
    param(
        [string]$ServiceName,
        [string]$ServicePath,
        [int]$Port
    )

    Write-Host "Iniciando $ServiceName en puerto $Port..." -ForegroundColor Yellow

    $command = "cd '$baseDir'; cd '$ServicePath'; Write-Host 'Ejecutando mvn spring-boot:run para $ServiceName...' -ForegroundColor Green; mvn spring-boot:run"
    $process = Start-Process powershell -ArgumentList "-NoExit", "-Command", $command -PassThru

    Start-Sleep -Seconds 5

    return [PSCustomObject]@{
        ServiceName = $ServiceName
        ServicePath = $ServicePath
        Port = $Port
        ProcessId = $process.Id
    }
}

Stop-TrackedServices
$startedServices = @()

Write-Host "1. Iniciando Config Server (Puerto 8888)..." -ForegroundColor Yellow
$startedServices += Start-Service -ServiceName "Config Server" -ServicePath "config-server" -Port 8888
Save-TrackedServices -TrackedServices $startedServices

Start-Sleep -Seconds 15
Write-Host "2. Iniciando Eureka Server (Puerto 8761)..." -ForegroundColor Yellow
$startedServices += Start-Service -ServiceName "Eureka Server" -ServicePath "eureka-server" -Port 8761
Save-TrackedServices -TrackedServices $startedServices

Start-Sleep -Seconds 10
Write-Host "3. Iniciando Client Service (Puerto 8081)..." -ForegroundColor Yellow
$startedServices += Start-Service -ServiceName "Client Service" -ServicePath "client-service" -Port 8081
Save-TrackedServices -TrackedServices $startedServices

Start-Sleep -Seconds 10
Write-Host "4. Iniciando Product Service (Puerto 8082)..." -ForegroundColor Yellow
$startedServices += Start-Service -ServiceName "Product Service" -ServicePath "product-service" -Port 8082
Save-TrackedServices -TrackedServices $startedServices

Start-Sleep -Seconds 10
Write-Host "5. Iniciando API Gateway (Puerto 8080)..." -ForegroundColor Yellow
$startedServices += Start-Service -ServiceName "API Gateway" -ServicePath "gateway" -Port 8080
Save-TrackedServices -TrackedServices $startedServices

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Todos los servicios han sido iniciados" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Accesos disponibles:" -ForegroundColor Yellow
Write-Host "  - Config Server: http://localhost:8888" -ForegroundColor White
Write-Host "  - Eureka Dashboard: http://localhost:8761" -ForegroundColor White
Write-Host "  - Client Service Swagger: http://localhost:8081/swagger-ui.html" -ForegroundColor White
Write-Host "  - Product Service Swagger: http://localhost:8082/swagger-ui.html" -ForegroundColor White
Write-Host "  - API Gateway: http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "Nota: Cada servicio se abre en una ventana separada de PowerShell." -ForegroundColor Yellow
Write-Host "Al volver a ejecutar este script, primero se cerraran las instancias que el mismo inicio." -ForegroundColor Yellow
Write-Host ""
