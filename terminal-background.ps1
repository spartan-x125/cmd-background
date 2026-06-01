[CmdletBinding()]
param(
    [ValidateSet('Install', 'Run', 'Once', 'Stop', 'Uninstall')]
    [string]$Action = 'Install',
    [string]$ImageDirectory = 'C:\img',
    [int]$IntervalSeconds = 600
)

$ErrorActionPreference = 'Stop'

$settingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$startupShortcut = Join-Path ([Environment]::GetFolderPath('Startup')) 'Terminal Background Carousel.lnk'
$legacyStartupShortcut = Join-Path ([Environment]::GetFolderPath('Startup')) 'CMD Background Carousel.lnk'
$legacyCarouselScript = Join-Path $PSScriptRoot 'cmd-background-carousel.ps1'
$cmdProfileGuid = '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}'
$powershellProfileGuid = '{61c54bbd-c2c6-5271-96e7-009a87ff44bf}'
$legacyProfileGuids = @(
    '{a72f18c1-e6e4-4b29-a680-fd87333ed780}',
    '{4c0fc122-24c8-47e8-bf3e-89d352e92bf0}'
)
$supportedExtensions = @('.jpg', '.jpeg', '.png', '.bmp', '.gif', '.tif', '.tiff')

function Add-OrSetProperty {
    param(
        [Parameter(Mandatory)]$Object,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)]$Value
    )

    if ($Object.PSObject.Properties.Name -contains $Name) {
        $Object.$Name = $Value
    }
    else {
        $Object | Add-Member -NotePropertyName $Name -NotePropertyValue $Value
    }
}

function Get-Settings {
    if (-not (Test-Path -LiteralPath $settingsPath)) {
        throw "Windows Terminal settings were not found: $settingsPath"
    }

    Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json
}

function Save-Settings {
    param([Parameter(Mandatory)]$Settings)

    $temporaryPath = "$settingsPath.$PID.tmp"
    $Settings | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $temporaryPath -Encoding utf8
    Move-Item -LiteralPath $temporaryPath -Destination $settingsPath -Force
}

function Set-RandomBackground {
    $images = @(Get-ChildItem -LiteralPath $ImageDirectory -File |
        Where-Object { $supportedExtensions -contains $_.Extension.ToLowerInvariant() } |
        Sort-Object -Property FullName)

    if ($images.Count -eq 0) {
        throw "No supported images were found in $ImageDirectory"
    }

    $settings = Get-Settings
    if (-not $settings.profiles.defaults) {
        Add-OrSetProperty -Object $settings.profiles -Name 'defaults' -Value ([PSCustomObject]@{})
    }

    $currentImage = $settings.profiles.defaults.backgroundImage
    $choices = @($images | Where-Object { $_.FullName -ne $currentImage })
    if ($choices.Count -eq 0) {
        $choices = $images
    }

    $image = $choices | Get-Random
    $appearance = @{
        backgroundImage            = $image.FullName
        backgroundImageOpacity     = 0.6
        backgroundImageStretchMode = 'uniformToFill'
        foreground                 = '#CCCCCC'
        opacity                    = 100
        useAcrylic                 = $false
    }

    foreach ($property in $appearance.GetEnumerator()) {
        Add-OrSetProperty -Object $settings.profiles.defaults -Name $property.Key -Value $property.Value
    }

    $settings.profiles.list = @($settings.profiles.list |
        Where-Object { $_.guid -notin $legacyProfileGuids })

    foreach ($profile in $settings.profiles.list) {
        foreach ($propertyName in $appearance.Keys) {
            $profile.PSObject.Properties.Remove($propertyName)
        }

        if ($profile.guid -eq $cmdProfileGuid) {
            Add-OrSetProperty -Object $profile -Name 'commandline' -Value '%SystemRoot%\System32\cmd.exe'
            Add-OrSetProperty -Object $profile -Name 'hidden' -Value $false
        }
        elseif ($profile.guid -eq $powershellProfileGuid) {
            Add-OrSetProperty -Object $profile -Name 'commandline' -Value '%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe'
            Add-OrSetProperty -Object $profile -Name 'hidden' -Value $false
        }
    }

    Save-Settings -Settings $settings
}

function Set-TerminalDelegation {
    $registryPath = 'HKCU:\Console\%%Startup'
    if (-not (Test-Path -LiteralPath $registryPath)) {
        New-Item -Path $registryPath -Force | Out-Null
    }

    Set-ItemProperty -LiteralPath $registryPath -Name DelegationConsole -Value '{2EACA947-7F5F-4CFA-BA87-8F7FBEEFBE69}'
    Set-ItemProperty -LiteralPath $registryPath -Name DelegationTerminal -Value '{E12CFF52-A866-4C77-9A90-F570A7AA2C6B}'
}

function Remove-LegacyHooks {
    $cmdKey = 'HKCU:\Software\Microsoft\Command Processor'
    $autoRun = (Get-ItemProperty -Path $cmdKey -Name AutoRun -ErrorAction SilentlyContinue).AutoRun
    if ($autoRun -and ($autoRun -like '*cmd-background-carousel.ps1*' -or $autoRun -like '*terminal-background.ps1*')) {
        Remove-ItemProperty -Path $cmdKey -Name AutoRun -ErrorAction SilentlyContinue
    }

    $powershellProfile = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsPowerShell\profile.ps1'
    if (Test-Path -LiteralPath $powershellProfile) {
        $content = Get-Content -LiteralPath $powershellProfile -Raw
        $patterns = @(
            '(?s)\s*# CMD-BACKGROUND-RANDOMIZER START.*?# CMD-BACKGROUND-RANDOMIZER END\s*',
            '(?s)\s*# TERMINAL-BACKGROUND START.*?# TERMINAL-BACKGROUND END\s*'
        )

        foreach ($pattern in $patterns) {
            $content = [regex]::Replace($content, $pattern, '')
        }

        if ([string]::IsNullOrWhiteSpace($content)) {
            Remove-Item -LiteralPath $powershellProfile -Force
        }
        else {
            Set-Content -LiteralPath $powershellProfile -Value $content.Trim() -Encoding utf8
        }
    }
}

function Install-StartupShortcut {
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($startupShortcut)
    $shortcut.TargetPath = 'powershell.exe'
    $shortcut.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Action Run"
    $shortcut.WorkingDirectory = $PSScriptRoot
    $shortcut.WindowStyle = 7
    $shortcut.Save()
}

function Start-Carousel {
    $startupDirectory = [Environment]::GetFolderPath('Startup')
    $logPath = Join-Path $startupDirectory 'Terminal Background Carousel.log'
    $errorLogPath = Join-Path $startupDirectory 'Terminal Background Carousel.error.log'

    Start-Process -FilePath 'powershell.exe' `
        -ArgumentList @('-NoProfile', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Action', 'Run') `
        -WindowStyle Hidden `
        -RedirectStandardOutput $logPath `
        -RedirectStandardError $errorLogPath
}

function Stop-Carousel {
    $scriptPattern = [regex]::Escape($PSCommandPath)
    $legacyPattern = [regex]::Escape($legacyCarouselScript)
    $runPattern = "(?i)^\s*`"?[^`"]*powershell\.exe`"?\s+-NoProfile\s+-WindowStyle\s+Hidden\s+-ExecutionPolicy\s+Bypass\s+-File\s+`"?$scriptPattern`"?\s+-Action\s+Run\s*$"

    Get-CimInstance Win32_Process |
        Where-Object {
            $_.ProcessId -ne $PID -and
            $_.Name -eq 'powershell.exe' -and
            (
                $_.CommandLine -match $legacyPattern -or
                $_.CommandLine -match $runPattern
            )
        } |
        ForEach-Object {
            Stop-Process -Id $_.ProcessId -Force
        }
}

switch ($Action) {
    'Install' {
        Stop-Carousel
        Remove-LegacyHooks
        Set-TerminalDelegation
        Set-RandomBackground
        Install-StartupShortcut
        Remove-Item -LiteralPath $legacyStartupShortcut -Force -ErrorAction SilentlyContinue

        Start-Carousel

        Write-Host 'Installed Windows Terminal background carousel.'
    }
    'Run' {
        $createdNew = $false
        $mutex = New-Object System.Threading.Mutex($true, 'Local\TerminalBackgroundCarousel', [ref]$createdNew)
        if (-not $createdNew) {
            exit 0
        }

        try {
            while ($true) {
                Set-RandomBackground
                Start-Sleep -Seconds $IntervalSeconds
            }
        }
        finally {
            $mutex.ReleaseMutex()
            $mutex.Dispose()
        }
    }
    'Once' {
        Set-RandomBackground
    }
    'Stop' {
        Stop-Carousel
    }
    'Uninstall' {
        Stop-Carousel
        Remove-LegacyHooks
        Remove-Item -LiteralPath $startupShortcut,$legacyStartupShortcut -Force -ErrorAction SilentlyContinue
        Write-Host 'Stopped the carousel and removed its startup shortcut.'
    }
}
