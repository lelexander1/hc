$Equipo = $env:COMPUTERNAME
$BaseDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Carpeta = "$BaseDir\Logs_Salud_$Equipo"
$ZipFile = "$BaseDir\Logs_$Equipo.zip"

if (-not (Test-Path $Carpeta)) {
    Write-Host "[ERROR] No se encontro la carpeta $Carpeta" -ForegroundColor Red
    exit
}

Write-Host "[1/2] Comprimiendo carpeta $Carpeta ..." -ForegroundColor Cyan
Compress-Archive -Path $Carpeta -DestinationPath $ZipFile -Force

Write-Host "[2/2] Subiendo archivo $ZipFile ..." -ForegroundColor Cyan
$url = curl.exe -s -F "reqtype=fileupload" -F "time=72h" -F "fileToUpload=@$ZipFile" https://litterbox.catbox.moe/resources/internals/api.php

Write-Host "`n========================================================" -ForegroundColor Green
Write-Host " ENLACE DE DESCARGA (Valido por 72 horas):" -ForegroundColor Green
Write-Host " $url" -ForegroundColor Yellow
Write-Host "========================================================`n" -ForegroundColor Green