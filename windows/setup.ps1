Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Общий флаг тихой установки для winget-пакетов
$WingetSilent = $false

# Код winget для сценария когда пакет уже установлен и обновление не требуется
$WingetNoAvailableUpgradeExitCode = -1978335189

# Пакеты, которые ставим через winget
$WingetPackages = @(
    @{ Id = "7zip.7zip"; Name = "7-Zip"; Silent = $WingetSilent },
    @{ Id = "OBSProject.OBSStudio"; Name = "OBS Studio"; Silent = $WingetSilent; SkipIfInstalled = $true },
    @{ Id = "ONLYOFFICE.DesktopEditors"; Name = "ONLYOFFICE Desktop Editors"; Silent = $WingetSilent },
    @{ Id = "qBittorrent.qBittorrent"; Name = "qBittorrent"; Silent = $WingetSilent },
    @{ Id = "SumatraPDF.SumatraPDF"; Name = "SumatraPDF"; Silent = $WingetSilent },
    @{ Id = "VideoLAN.VLC"; Name = "VLC media player"; Silent = $WingetSilent },
    @{ Id = "Zen-Team.Zen-Browser"; Name = "Zen Browser"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2008.x86"; Name = "Microsoft Visual C++ 2008 Redistributable (x86)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2008.x64"; Name = "Microsoft Visual C++ 2008 Redistributable (x64)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2010.x86"; Name = "Microsoft Visual C++ 2010 Redistributable (x86)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2010.x64"; Name = "Microsoft Visual C++ 2010 Redistributable (x64)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2012.x86"; Name = "Microsoft Visual C++ 2012 Redistributable (x86)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2012.x64"; Name = "Microsoft Visual C++ 2012 Redistributable (x64)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2013.x86"; Name = "Microsoft Visual C++ 2013 Redistributable (x86)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2013.x64"; Name = "Microsoft Visual C++ 2013 Redistributable (x64)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2015+.x86"; Name = "Microsoft Visual C++ 2015-2022 Redistributable (x86)"; Silent = $WingetSilent },
    @{ Id = "Microsoft.VCRedist.2015+.x64"; Name = "Microsoft Visual C++ 2015-2022 Redistributable (x64)"; Silent = $WingetSilent }
)

# Небольшой форматированный заголовок для вывода в консоль
function Write-Section {
    param([string]$Message)
    Write-Host ""
    Write-Host "== $Message ==" -ForegroundColor Cyan
}

# Завершает скрипт, если внешняя команда вернула неожиданный код
function Assert-LastExitCode {
    param(
        [string]$CommandName,
        [int[]]$SuccessCodes = @(0)
    )

    if ($LASTEXITCODE -notin $SuccessCodes) {
        throw "$CommandName завершился с кодом $LASTEXITCODE"
    }
}

# Проверяет, установлен ли пакет через winget
function Test-WingetPackageInstalled {
    param([string]$PackageId)

    $Output = (& winget list --exact --id $PackageId --accept-source-agreements 2>$null | Out-String)
    return $LASTEXITCODE -eq 0 -and $Output -match [regex]::Escape($PackageId)
}

# Устанавливает один пакет из списка winget
function Install-WingetPackage {
    param([hashtable]$Package)

    if ($Package.Id -match "\s") {
        throw "Некорректный winget id '$($Package.Id)' для пакета '$($Package.Name)'"
    }

    $WasInstalled = Test-WingetPackageInstalled -PackageId $Package.Id

    if ($WasInstalled -and $Package.ContainsKey("SkipIfInstalled") -and $Package.SkipIfInstalled) {
        Write-Host "Пакет уже установлен, пропускаю: $($Package.Name)"
        return
    }

    $Arguments = @(
        "install",
        "--exact",
        "--id", $Package.Id,
        "--accept-package-agreements",
        "--accept-source-agreements"
    )

    if ($Package.ContainsKey("Silent") -and $Package.Silent) {
        $Arguments += "--silent"
    }

    if ($Package.ContainsKey("Source") -and $Package.Source) {
        $Arguments += @("--source", [string]$Package.Source)
    }

    if ($Package.ContainsKey("Override") -and $Package.Override) {
        $Arguments += @("--override", [string]$Package.Override)
    }

    Write-Host "Устанавливаю через winget: $($Package.Name)"
    & winget @Arguments

    if ($LASTEXITCODE -in @(0, $WingetNoAvailableUpgradeExitCode)) {
        return
    }

    if ($WasInstalled) {
        Write-Warning "Не удалось обновить уже установленный пакет '$($Package.Name)'. Скрипт продолжит работу. Код winget: $LASTEXITCODE"
        return
    }

    Assert-LastExitCode -CommandName "winget install --id $($Package.Id)"
}

# Проверяем, доступен ли winget в системе
$CanUseWinget = $null -ne (Get-Command winget -ErrorAction SilentlyContinue)
if (-not $CanUseWinget) {
    throw "winget не найден"
}

# Ставим пакеты через winget
Write-Section "Установка пакетов через winget"

foreach ($Package in $WingetPackages) {
    Install-WingetPackage -Package $Package
}

# Копируем обои из репозитория
Write-Section "Копирование обоев"
$WallpapersSource = Join-Path (Split-Path -Parent $PSScriptRoot) "pictures"
$WallpaperItems = @(
    if (Test-Path -LiteralPath $WallpapersSource -PathType Container) {
        Get-ChildItem -LiteralPath $WallpapersSource -File
    }
)

if ($WallpaperItems.Count -eq 0) {
    Write-Warning "Папка с обоями отсутствует или пуста: $WallpapersSource"
} else {
    $PicturesDirectory = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyPictures)
    if (-not $PicturesDirectory) {
        throw "Не удалось определить системную папку изображений пользователя"
    }

    foreach ($Item in $WallpaperItems) {
        Copy-Item -LiteralPath $Item.FullName -Destination $PicturesDirectory -Force
    }

    Write-Host "Обои скопированы в папку изображений: $PicturesDirectory"
}

Write-Section "Готово"
Write-Host "Windows setup завершен."
