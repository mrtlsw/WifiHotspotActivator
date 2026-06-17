@echo off
:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: Run the embedded PowerShell code directly from this batch file
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ps = (Get-Content -LiteralPath '%~f0' -Raw) -replace '(?s)^.*#---BEGIN_PS---', ''; Invoke-Command -ScriptBlock ([scriptblock]::Create($ps))"
exit /b

#---BEGIN_PS---
# Load the required Windows Runtime network classes
$NetInfo = [Windows.Networking.Connectivity.NetworkInformation, Windows.Networking.Connectivity, ContentType=WindowsRuntime]
$TetherType = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager, Windows.Networking.NetworkOperators, ContentType=WindowsRuntime]

function Show-Menu {
    Clear-Host
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "      Windows 11 Force Hotspot Menu      " -ForegroundColor White
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "1. Turn Hotspot ON"
    Write-Host "2. Turn Hotspot OFF"
    Write-Host "3. Check Hotspot Status"
    Write-Host "4. Exit"
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "                              Dev@mrtlsw " -ForegroundColor Cyan
    Write-Host ""
}

while ($true) {
    Show-Menu
    $Choice = Read-Host "Select an option (1-4)"
    
    # Grab the active profile and manager on each loop so it stays up to date
    $Profile = $NetInfo::GetConnectionProfiles() | Where-Object { $_.GetNetworkConnectivityLevel() -ne 'None' } | Select-Object -First 1
    
    if (-not $Profile -and $Choice -ne '4') {
        Write-Host "`nError: No active network adapter found to anchor the hotspot." -ForegroundColor Red
        Pause
        continue
    }

    if ($Choice -ne '4') {
        $Manager = $TetherType::CreateFromConnectionProfile($Profile)
    }

    switch ($Choice) {
        '1' {
            Write-Host "`nStarting Mobile Hotspot..." -ForegroundColor Yellow
            [void]$Manager.StartTetheringAsync()
            Start-Sleep -Seconds 2
            Write-Host "Hotspot is ON." -ForegroundColor Green
            Pause
        }
        '2' {
            Write-Host "`nStopping Mobile Hotspot..." -ForegroundColor Yellow
            [void]$Manager.StopTetheringAsync()
            Start-Sleep -Seconds 2
            Write-Host "Hotspot is OFF." -ForegroundColor Green
            Pause
        }
        '3' {
            Write-Host "`nChecking status..." -ForegroundColor Yellow
            $State = $Manager.TetheringOperationalState
            
            if ($State -eq 'On') {
                $Clients = $Manager.GetTetheringClients()
                Write-Host "Status: ON" -ForegroundColor Green
                Write-Host "Connected Devices: $($Clients.Count)" -ForegroundColor Cyan
            } else {
                Write-Host "Status: $State" -ForegroundColor DarkGray
            }
            Pause
        }
        '4' {
            Exit
        }
        default {
            Write-Host "`nInvalid option. Please enter 1, 2, 3, or 4." -ForegroundColor Red
            Pause
        }
    }
}