# HealthCheck Log Collector (`hc`)

## 1. Descargar y ejecutar el recolector de logs (PowerShell Administrador)

```powershell
cd $HOME\Desktop
curl.exe -L is.gd/lelexhc -o hc.ps1
Set-ExecutionPolicy Bypass -Scope Process -Force
.\hc.ps1
```

*(Después de ejecutarlo, abre el archivo `.txt` dentro de `Logs_Salud_<EQUIPO>` si deseas rellenar la sección 9 de desperfectos físicos y guárdalo).*

---

## 2. Comprimir y subir los logs (sin iniciar sesión)

Opción A — Copiar y pegar directo en PowerShell:

```powershell
Compress-Archive .\Logs_Salud_$env:COMPUTERNAME .\Logs_$env:COMPUTERNAME.zip -Force
curl.exe -F "reqtype=fileupload" -F "time=72h" -F "fileToUpload=@Logs_$env:COMPUTERNAME.zip" https://litterbox.catbox.moe/resources/internals/api.php
```

Opción B — Descargar y correr el script `subir.ps1`:

```powershell
curl.exe -L lelexander1.github.io/hc/subir.ps1 -o subir.ps1
.\subir.ps1
```