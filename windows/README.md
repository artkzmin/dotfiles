# Windows

## Запуск скрипта
Запускать с правами администратора из PowerShell:
```ps1
$tmp=Join-Path $env:TEMP ("dotfiles-" + [guid]::NewGuid().ToString("N")); $zip="$tmp.zip"; Invoke-WebRequest -Uri "https://github.com/artkzmin/dotfiles/archive/refs/heads/main.zip" -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $tmp; powershell -ExecutionPolicy Bypass -File (Join-Path $tmp "dotfiles-main\windows\setup.ps1")
```

Скрипт устанавливает базовый набор программ через `winget`

## Установка Windows 11 без интернета

1. `Shift + F11`
2. Ввести:
  ```
  OOBE\BYPASSNRO
  ```
