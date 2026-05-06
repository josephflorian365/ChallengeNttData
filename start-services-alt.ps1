# Script alternativo para iniciar servicios usando Start-Job
# Uso: .\start-services-alt.ps1

$baseDir = "C:\Users\jflorifl\OneDrive - NTT DATA EMEAL\Documentos\Ntt data\bootcamp\ChallengeNttData"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Banking System - Iniciando Servicios (Método Alternativo)" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Función para iniciar servicio usando Start-Job
function Start-ServiceJob {
    param(
        [string]$ServiceName,
        [string]$ServicePath,
        [string]$Port
    )

    Write-Host "Iniciando $ServiceName en puerto $Port..." -ForegroundColor Yellow

    $jobName = "$ServiceName-Job"

    # Crear script block para el job
    $scriptBlock = {
        param($baseDir, $servicePath, $serviceName, $port)

        try {
            Set-Location $baseDir
            Set-Location $servicePath

            Write-Host "[$serviceName] Cambiando a directorio: $(Get-Location)" -ForegroundColor Green
            Write-Host "[$serviceName] Ejecutando mvn spring-boot:run..." -ForegroundColor Green

            # Ejecutar Maven
            & mvn spring-boot:run

        } catch {
            Write-Host "[$serviceName] Error: $($_.Exception.Message)" -ForegroundColor Red
        }
    }

    # Iniciar job
    Start-Job -Name $jobName -ScriptBlock $scriptBlock -ArgumentList $baseDir, $ServicePath, $ServiceName, $Port

    Write-Host "[$ServiceName] Job iniciado: $jobName" -ForegroundColor Green
    Start-Sleep -Seconds 3
}

# Inicia los servicios en orden
Write-Host "1. Iniciando Config Server (Puerto 8888)..." -ForegroundColor Yellow
Start-ServiceJob -ServiceName "Config Server" -ServicePath "config-server" -Port "8888"

Start-Sleep -Seconds 15
Write-Host "2. Iniciando Eureka Server (Puerto 8761)..." -ForegroundColor Yellow
Start-ServiceJob -ServiceName "Eureka Server" -ServicePath "eureka-server" -Port "8761"

Start-Sleep -Seconds 10
Write-Host "3. Iniciando Client Service (Puerto 8081)..." -ForegroundColor Yellow
Start-ServiceJob -ServiceName "Client Service" -ServicePath "client-service" -Port "8081"

Start-Sleep -Seconds 10
Write-Host "4. Iniciando Product Service (Puerto 8082)..." -ForegroundColor Yellow
Start-ServiceJob -ServiceName "Product Service" -ServicePath "product-service" -Port "8082"

Start-Sleep -Seconds 10
Write-Host "5. Iniciando API Gateway (Puerto 8080)..." -ForegroundColor Yellow
Start-ServiceJob -ServiceName "API Gateway" -ServicePath "gateway" -Port "8080"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Estado de Jobs:" -ForegroundColor Yellow
Get-Job | Format-Table -Property Id, Name, State, HasMoreData
Write-Host "======================================" -ForegroundColor Cyan

Write-Host ""
Write-Host "Accesos disponibles:" -ForegroundColor Yellow
Write-Host "  - Config Server: http://localhost:8888" -ForegroundColor White
Write-Host "  - Eureka Dashboard: http://localhost:8761" -ForegroundColor White
Write-Host "  - Client Service Swagger: http://localhost:8081/swagger-ui.html" -ForegroundColor White
Write-Host "  - Product Service Swagger: http://localhost:8082/swagger-ui.html" -ForegroundColor White
Write-Host "  - API Gateway: http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "Nota: Los servicios están ejecutándose en background jobs." -ForegroundColor Yellow
Write-Host "Para ver logs: Get-Job | Receive-Job" -ForegroundColor Yellow
Write-Host "Para detener: Get-Job | Stop-Job; Get-Job | Remove-Job" -ForegroundColor Yellow
Write-Host ""
