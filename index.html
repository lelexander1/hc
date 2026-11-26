#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Script de Inventario, Salud de Hardware, Usuarios y Privilegios (Solo Lectura / Logs).
.DESCRIPTION
    Ejecutar como Administrador. Recolecta hardware detallado, SMART completo, sensores termicos,
    auditoria de usuarios locales, miembros de grupos privilegiados (por SID), perfiles en disco,
    dispositivos con error y eventos criticos. Genera salida en TXT y JSON para HealthCheck.
#>

$ErrorActionPreference = "SilentlyContinue"

# 1. Configuracion de rutas de salida
$Fecha = Get-Date -Format "yyyyMMdd_HHmm"
$Equipo = $env:COMPUTERNAME
$BaseDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$CarpetaSalida = "$BaseDir\Logs_Salud_$Equipo"
if (-not (Test-Path $CarpetaSalida)) { New-Item -ItemType Directory -Path $CarpetaSalida | Out-Null }

$ArchivoTXT  = "$CarpetaSalida\Salud_Hardware_${Equipo}_${Fecha}.txt"
$ArchivoJSON = "$CarpetaSalida\Salud_Hardware_${Equipo}_${Fecha}.json"
$ArchivoBat  = "$CarpetaSalida\Reporte_Bateria_${Equipo}.html"

Write-Host "[1/7] Recolectando Sistema, BIOS, Placa Base y Sensores Termicos..." -ForegroundColor Cyan
$CS   = Get-CimInstance Win32_ComputerSystem
$OS   = Get-CimInstance Win32_OperatingSystem
$BIOS = Get-CimInstance Win32_BIOS
$Base = Get-CimInstance Win32_BaseBoard

# Lectura termica ACPI (Requiere Admin)
$ZonasTermicas = Get-CimInstance -Namespace "root/wmi" -ClassName MSAcpi_ThermalZoneTemperature | ForEach-Object {
    [PSCustomObject]@{
        Sensor        = $_.InstanceName
        Temp_Celsius  = [math]::Round(($_.CurrentTemperature - 2732) / 10.0, 1)
    }
}

Write-Host "[2/7] Recolectando Procesador, Memoria RAM y Video..." -ForegroundColor Cyan
$CPU  = Get-CimInstance Win32_Processor
$RAM  = Get-CimInstance Win32_PhysicalMemory
$GPU  = Get-CimInstance Win32_VideoController

Write-Host "[3/7] Recolectando Almacenamiento (Salud SMART completa y Volumenes)..." -ForegroundColor Cyan
$DiscosFisicos = Get-PhysicalDisk
$Volumenes     = Get-Volume | Where-Object { $_.DriveLetter -ne $null }

Write-Host "[4/7] Recolectando Usuarios Locales, Grupos, Privilegios y Perfiles..." -ForegroundColor Cyan
# Grupos locales y sus miembros (usando cmdlets nativos, sin net.exe)
$TodosLosGrupos = Get-LocalGroup
$MapaUsuarioGrupos = @{}

$ResumenGruposPrivilegiados = foreach ($Grupo in $TodosLosGrupos) {
    $Miembros = Get-LocalGroupMember -Group $Grupo
    foreach ($M in $Miembros) {
        if (-not $MapaUsuarioGrupos.ContainsKey($M.Name)) {
            $MapaUsuarioGrupos[$M.Name] = New-Object System.Collections.Generic.List[string]
        }
        $MapaUsuarioGrupos[$M.Name].Add($Grupo.Name)
    }

    # Filtrar grupos criticos por SID universal:
    # S-1-5-32-544 = Administradores | 545 = Usuarios | 555 = Escritorio Remoto (RDP) | 547 = Usuarios Avanzados
    if ($Grupo.SID.Value -in @('S-1-5-32-544', 'S-1-5-32-555', 'S-1-5-32-547', 'S-1-5-32-580')) {
        [PSCustomObject]@{
            Grupo       = $Grupo.Name
            SID         = $Grupo.SID.Value
            Descripcion = $Grupo.Description
            Miembros    = @($Miembros | ForEach-Object {
                @{
                    Nombre      = $_.Name
                    TipoObjeto  = $_.ObjectClass
                    Origen      = $_.PrincipalSource.ToString()
                    SID         = $_.SID.Value
                }
            })
        }
    }
}

# Usuarios locales detallados
$UsuariosLocales = Get-LocalUser | ForEach-Object {
    $NombreCompletoCuenta = "$Equipo\$($_.Name)"
    $GruposCuenta = if ($MapaUsuarioGrupos.ContainsKey($NombreCompletoCuenta)) { $MapaUsuarioGrupos[$NombreCompletoCuenta] -join ", " } else { "Ninguno" }
    $EsAdmin = $false
    $GrupoAdmin = $ResumenGruposPrivilegiados | Where-Object { $_.SID -eq 'S-1-5-32-544' }
    if ($GrupoAdmin.Miembros.SID -contains $_.SID.Value) { $EsAdmin = $true }

    [PSCustomObject]@{
        Usuario             = $_.Name
        NombreCompleto      = $_.FullName
        Habilitado          = $_.Enabled
        EsAdministrador     = $EsAdmin
        Grupos              = $GruposCuenta
        UltimoLogon         = if ($_.LastLogon) { $_.LastLogon.ToString("yyyy-MM-dd HH:mm:ss") } else { "Nunca / Sin registro" }
        ClaveExpira         = if ($_.PasswordExpires) { $_.PasswordExpires.ToString("yyyy-MM-dd") } else { "No expira" }
        ClaveCambiada       = if ($_.PasswordLastSet) { $_.PasswordLastSet.ToString("yyyy-MM-dd") } else { "N/A" }
        UsuarioPuedeCambiar = $_.UserMayChangePassword
        SID                 = $_.SID.Value
        Descripcion         = $_.Description
    }
}

# Perfiles de usuario que existen fisicamente en el equipo (Locales, Dominio o AzureAD)
$PerfilesDisco = Get-CimInstance Win32_UserProfile | Where-Object { -not $_.Special } | ForEach-Object {
    [PSCustomObject]@{
        SID           = $_.SID
        RutaPerfil    = $_.LocalPath
        CargadoActivo = $_.Loaded
        UltimoUso     = if ($_.LastUseTime) { $_.LastUseTime.ToString("yyyy-MM-dd HH:mm:ss") } else { "Desconocido" }
    }
}

Write-Host "[5/7] Recolectando Red, Perifericos con Error y Bateria..." -ForegroundColor Cyan
$DispositivosConError = Get-PnpDevice | Where-Object { $_.Status -in @('Error', 'Degraded', 'Unknown') -and $_.Present -eq $true }
$Bateria = Get-CimInstance Win32_Battery
if ($Bateria) {
    powercfg /batteryreport /output "$ArchivoBat" | Out-Null
}

Write-Host "[6/7] Consultando Eventos Criticos de Hardware (ultimos 30 dias)..." -ForegroundColor Cyan
$FechaInicio = (Get-Date).AddDays(-30)
$EventosCriticos = Get-WinEvent -FilterHashtable @{
    LogName   = 'System'
    Level     = @(1, 2, 3)
    StartTime = $FechaInicio
} | Where-Object {
    $_.ProviderName -match "Kernel-Power|WHEA-Logger|disk|Ntfs|storahci|nvme|BugCheck"
} | Select-Object -First 40 TimeCreated, Id, LevelDisplayName, ProviderName, Message

Write-Host "[7/7] Escribiendo archivos de Log (TXT y JSON)..." -ForegroundColor Cyan

# Estructura de datos para JSON (Futura automatizacion HealthCheck)
$DatosHealthCheck = [ordered]@{
    Metadata = @{
        FechaCaptura      = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        Equipo            = $Equipo
        Dominio_Workgroup = $CS.Domain
        EnDominio         = $CS.PartOfDomain
        UsuarioEjecutor   = $env:USERNAME
    }
    Sistema = @{
        Fabricante        = $CS.Manufacturer
        Modelo            = $CS.Model
        TipoSistema       = $CS.SystemType
        NumeroSerie       = $BIOS.SerialNumber
        VersionBIOS       = $BIOS.SMBIOSBIOSVersion
        FechaBIOS         = if ($BIOS.ReleaseDate) { $BIOS.ReleaseDate.ToString("yyyy-MM-dd") } else { "N/A" }
        PlacaBase         = "$($Base.Manufacturer) - $($Base.Product)"
        SO                = $OS.Caption
        VersionSO         = $OS.Version
        BuildSO           = $OS.BuildNumber
        UltimoBoot        = $OS.LastBootUpTime.ToString("yyyy-MM-dd HH:mm:ss")
        RAMTotal_GB       = [math]::Round($CS.TotalPhysicalMemory / 1GB, 2)
        SensoresTermicos  = @($ZonasTermicas)
    }
    CPU = @($CPU | ForEach-Object {
        @{
            Nombre            = $_.Name
            Nucleos           = $_.NumberOfCores
            HilosLogicos      = $_.NumberOfLogicalProcessors
            VelocidadMax_MHz  = $_.MaxClockSpeed
            Estado            = $_.Status
        }
    })
    RAM_Modulos = @($RAM | ForEach-Object {
        @{
            Slot          = $_.DeviceLocator
            Fabricante    = $_.Manufacturer
            PartNumber    = if ($_.PartNumber) { ($_.PartNumber).Trim() } else { "N/A" }
            Serie         = $_.SerialNumber
            Capacidad_GB  = [math]::Round($_.Capacity / 1GB, 2)
            Velocidad_MHz = $_.ConfiguredClockSpeed
        }
    })
    GPU = @($GPU | ForEach-Object {
        @{
            Nombre        = $_.Name
            VRAM_GB       = [math]::Round($_.AdapterRAM / 1GB, 2)
            VersionDriver = $_.DriverVersion
            Estado        = $_.Status
        }
    })
    Discos_Fisicos = @($DiscosFisicos | ForEach-Object {
        $rel = $_ | Get-StorageReliabilityCounter
        @{
            Id               = $_.DeviceId
            Modelo           = $_.FriendlyName
            NumeroSerie      = ($_.SerialNumber).Trim()
            TipoMedia        = $_.MediaType.ToString()
            Bus              = $_.BusType.ToString()
            Tamano_GB        = [math]::Round($_.Size / 1GB, 2)
            EstadoSalud      = $_.HealthStatus.ToString()
            EstadoOperativo  = $_.OperationalStatus.ToString()
            Temperatura_C    = $rel.Temperature
            TempMax_C        = $rel.TemperatureMax
            HorasEncendido   = $rel.PowerOnHours
            Desgaste_Pct     = $rel.Wear
            ErroresLectura   = $rel.ReadErrorsTotal
            ErroresEscritura = $rel.WriteErrorsTotal
            LatenciaMaxLect_ms = $rel.ReadLatencyMax
            LatenciaMaxEscr_ms = $rel.WriteLatencyMax
        }
    })
    Particiones = @($Volumenes | ForEach-Object {
        @{
            Letra        = $_.DriveLetter
            Etiqueta     = $_.FileSystemLabel
            SistemaArch  = $_.FileSystem
            Salud        = $_.HealthStatus.ToString()
            Total_GB     = [math]::Round($_.Size / 1GB, 2)
            Libre_GB     = [math]::Round($_.SizeRemaining / 1GB, 2)
            Libre_Pct    = if ($_.Size -gt 0) { [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1) } else { 0 }
        }
    })
    Usuarios_Y_Privilegios = @{
        UsuariosLocales       = @($UsuariosLocales)
        GruposPrivilegiados   = @($ResumenGruposPrivilegiados)
        PerfilesEnDisco       = @($PerfilesDisco)
    }
    Bateria = if ($Bateria) {
        @{
            TieneBateria      = $true
            Estado            = $Bateria.Status
            CargaActual_Pct   = $Bateria.EstimatedChargeRemaining
            ReporteHTML       = $ArchivoBat
        }
    } else {
        @{ TieneBateria = $false }
    }
    Dispositivos_Con_Problema = @($DispositivosConError | ForEach-Object {
        @{
            Clase       = $_.Class
            Nombre      = $_.FriendlyName
            Estado      = $_.Status
            CodigoError = $_.Problem
            InstanceId  = $_.InstanceId
        }
    })
    Eventos_Hardware_30d = @($EventosCriticos | ForEach-Object {
        @{
            Fecha     = $_.TimeCreated.ToString("yyyy-MM-dd HH:mm:ss")
            ID        = $_.Id
            Nivel     = $_.LevelDisplayName
            Origen    = $_.ProviderName
            Mensaje   = ($_.Message -replace "\r\n", " " -replace "\s+", " ")
        }
    })
    Desperfectos_Manuales = @{
        EstadoFisicoChasis     = "PENDIENTE_LLENAR"
        Pantalla_Bisagras      = "PENDIENTE_LLENAR"
        Teclado_Touchpad       = "PENDIENTE_LLENAR"
        Puertos_Conectores     = "PENDIENTE_LLENAR"
        RuidoCooler_TempFisica = "PENDIENTE_LLENAR"
        Cargador_Cables        = "PENDIENTE_LLENAR"
        ObservacionesGenerales = "PENDIENTE_LLENAR"
    }
}

# Guardar JSON para futuro HealthCheck
$DatosHealthCheck | ConvertTo-Json -Depth 6 | Out-File -FilePath $ArchivoJSON -Encoding UTF8

# Construir Reporte TXT legible
$ReporteTXT = @"
================================================================================
         REPORTE DE SALUD DE HARDWARE, USUARIOS Y PRIVILEGIOS (LOG)
================================================================================
Fecha de Captura    : $($DatosHealthCheck.Metadata.FechaCaptura)
Nombre de Equipo    : $($DatosHealthCheck.Metadata.Equipo)
Dominio / Workgroup : $($DatosHealthCheck.Metadata.Dominio_Workgroup) (En Dominio: $($DatosHealthCheck.Metadata.EnDominio))
Ejecutado por       : $($DatosHealthCheck.Metadata.UsuarioEjecutor) (Modo Administrador)

--------------------------------------------------------------------------------
1. SISTEMA, PLACA BASE, BIOS Y TEMPERATURA ACPI
--------------------------------------------------------------------------------
Fabricante / Modelo : $($CS.Manufacturer) / $($CS.Model)
Numero de Serie     : $($BIOS.SerialNumber)
Placa Base          : $($Base.Manufacturer) - $($Base.Product) (Serie: $($Base.SerialNumber))
Version BIOS        : $($BIOS.SMBIOSBIOSVersion) (Fecha: $($DatosHealthCheck.Sistema.FechaBIOS))
Sistema Operativo   : $($OS.Caption) ($($OS.Version) - Build $($OS.BuildNumber))
Ultimo Encendido    : $($DatosHealthCheck.Sistema.UltimoBoot)
Sensores Termicos   : $(if ($ZonasTermicas) { ($ZonasTermicas | ForEach-Object { "$($_.Sensor): $($_.Temp_Celsius) C" }) -join " | " } else { "No expuestos por ACPI" })

--------------------------------------------------------------------------------
2. PROCESADOR (CPU) Y GRAFICOS (GPU)
--------------------------------------------------------------------------------
$($DatosHealthCheck.CPU | ForEach-Object { "CPU : $($_.Nombre) | Nucleos: $($_.Nucleos) | Hilos: $($_.HilosLogicos) | Max: $($_.VelocidadMax_MHz) MHz | Estado: $($_.Estado)" } | Out-String)
$($DatosHealthCheck.GPU | ForEach-Object { "GPU : $($_.Nombre) | Driver: $($_.VersionDriver) | Estado: $($_.Estado)" } | Out-String)

--------------------------------------------------------------------------------
3. MEMORIA RAM (Total: $($DatosHealthCheck.Sistema.RAMTotal_GB) GB)
--------------------------------------------------------------------------------
$($DatosHealthCheck.RAM_Modulos | ForEach-Object { "Slot: $($_.Slot) | $($_.Capacidad_GB) GB @ $($_.Velocidad_MHz) MHz | Fab: $($_.Fabricante) | Parte: $($_.PartNumber) | S/N: $($_.Serie)" } | Out-String)

--------------------------------------------------------------------------------
4. ALMACENAMIENTO FISICO (SALUD Y CONTADORES SMART)
--------------------------------------------------------------------------------
$($DatosHealthCheck.Discos_Fisicos | ForEach-Object {
"Disco [$($_.Id)] : $($_.Modelo) ($($_.TipoMedia) - $($_.Bus))
  - Tamano / Serie   : $($_.Tamano_GB) GB | S/N: $($_.NumeroSerie)
  - Salud / Estado   : Salud: $($_.EstadoSalud) | Operativo: $($_.EstadoOperativo)
  - SMART Termico    : Temp Actual: $($_.Temperatura_C) C | Temp Pico Max: $($_.TempMax_C) C
  - SMART Vida Util  : Horas Uso: $($_.HorasEncendido) h | Desgaste (Wear): $($_.Desgaste_Pct)%
  - SMART Errores    : Errores Lectura: $($_.ErroresLectura) | Errores Escritura: $($_.ErroresEscritura)
  - Latencia Maxima  : Lectura: $($_.LatenciaMaxLect_ms) ms | Escritura: $($_.LatenciaMaxEscr_ms) ms
" } | Out-String)

--------------------------------------------------------------------------------
5. PARTICIONES Y ESPACIO LIBRE
--------------------------------------------------------------------------------
$($DatosHealthCheck.Particiones | ForEach-Object { "Unidad $($_.Letra): [$($_.Etiqueta)] ($($_.SistemaArch)) | Total: $($_.Total_GB) GB | Libre: $($_.Libre_GB) GB ($($_.Libre_Pct)%) | Salud: $($_.Salud)" } | Out-String)

--------------------------------------------------------------------------------
6. AUDITORIA DE USUARIOS LOCALES Y PRIVILEGIOS
--------------------------------------------------------------------------------
[A] CUENTAS LOCALES EN EL EQUIPO:
$($UsuariosLocales | ForEach-Object {
"  * Usuario: $($_.Usuario) ($($_.NombreCompleto))
    - Habilitado : $($_.Habilitado) | Es Admin Local: $($_.EsAdministrador)
    - Grupos     : $($_.Grupos)
    - Ult. Logon : $($_.UltimoLogon) | Expira Clave: $($_.ClaveExpira) | Ult. Cambio Clave: $($_.ClaveCambiada)"
} | Out-String)
[B] MIEMBROS DE GRUPOS PRIVILEGIADOS (Administradores / RDP / Usuarios Avanzados):
$($ResumenGruposPrivilegiados | ForEach-Object {
    $ListaMiembros = ($_.Miembros | ForEach-Object { "$($_.Nombre) [$($_.Origen) - $($_.TipoObjeto)]" }) -join ", "
    if (-not $ListaMiembros) { $ListaMiembros = "(Sin miembros)" }
    "  * Grupo: $($_.Grupo) ($($_.SID))`n    Miembros: $ListaMiembros"
} | Out-String)
[C] PERFILES DE USUARIO EN DISCO (C:\Users):
$($PerfilesDisco | ForEach-Object { "  * Ruta: $($_.RutaPerfil) | Activo/Cargado: $($_.CargadoActivo) | Ultimo Uso: $($_.UltimoUso) | SID: $($_.SID)" } | Out-String)

--------------------------------------------------------------------------------
7. DISPOSITIVOS CON ERRORES EN ADMINISTRADOR DE DISPOSITIVOS (PnP)
--------------------------------------------------------------------------------
$(if ($DatosHealthCheck.Dispositivos_Con_Problema.Count -eq 0) { "Ningun dispositivo reporta errores de driver o hardware." } else {
    $DatosHealthCheck.Dispositivos_Con_Problema | ForEach-Object { "ALERTA -> [$($_.Clase)] $($_.Nombre) | Estado: $($_.Estado) | Cod. Problema: $($_.CodigoError)" } | Out-String
})

--------------------------------------------------------------------------------
8. EVENTOS CRITICOS DE HARDWARE (ULTIMOS 30 DIAS - DISCO / ENERGIA / WHEA / BSOD)
--------------------------------------------------------------------------------
$(if ($DatosHealthCheck.Eventos_Hardware_30d.Count -eq 0) { "Sin eventos criticos de hardware en los ultimos 30 dias." } else {
    $DatosHealthCheck.Eventos_Hardware_30d | ForEach-Object { "[$($_.Fecha)] [$($_.Nivel)] ($($_.Origen) - ID $($_.ID)): $($_.Mensaje)" } | Out-String
})

================================================================================
9. APARTADO DE DESPERFECTOS FISICOS / INSPECCION MANUAL (PARA LLENAR)
================================================================================
Instrucciones: Marque con [X] o describa el detalle del desperfecto encontrado.

[ ] Chasis / Carcasa (Golpes, rajaduras, tornillos faltantes):
    Detalle: ___________________________________________________________________

[ ] Pantalla / Bisagras (Pixeles muertos, manchas, bisagra dura/rota):
    Detalle: ___________________________________________________________________

[ ] Teclado / Touchpad (Teclas borradas, no responden, clic trabado):
    Detalle: ___________________________________________________________________

[ ] Puertos y Conectores (USB, HDMI, Jack Audio, RJ45, Puerto de Carga flojos):
    Detalle: ___________________________________________________________________

[ ] Sistema Termico / Ventilacion (Ruido en cooler, sobrecalentamiento al tacto):
    Detalle: ___________________________________________________________________

[ ] Bateria / Cargador (Cable pelado, bateria hinchada, no retiene carga):
    Detalle: ___________________________________________________________________

[ ] Observaciones adicionales / Diagnostico del tecnico:
    Detalle: ___________________________________________________________________
    ____________________________________________________________________________
================================================================================
"@

$ReporteTXT | Out-File -FilePath $ArchivoTXT -Encoding UTF8

Write-Host "`n[OK] Recoleccion completada exitosamente." -ForegroundColor Green
Write-Host " -> Log TXT (para lectura y llenado): $ArchivoTXT"
Write-Host " -> Log JSON (para tu HealthCheck)  : $ArchivoJSON"
if ($Bateria) { Write-Host " -> Reporte de Bateria HTML         : $ArchivoBat" }
