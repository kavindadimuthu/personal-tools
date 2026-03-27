<#
.SYNOPSIS
    Kill processes listening on specified ports
.DESCRIPTION
    This script kills processes that are listening on specified ports.
    Supports single ports, multiple ports, port ranges, and combinations.
.PARAMETER Ports
    Ports to kill processes on. Can be specified as:
    - Single port: 5173
    - Multiple ports: 5173,5174,5175
    - Port range: 5173-5176
    - Multiple ranges: 5173-5176,5180-5185
    - Any combination of the above
.EXAMPLE
    .\Kill-Ports.ps1 -Ports 5173
    .\Kill-Ports.ps1 -Ports 5173,5174,5175
    .\Kill-Ports.ps1 -Ports "5173-5176"
    .\Kill-Ports.ps1 -Ports "5173-5176,5180-5185,5190"
#>

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string[]]$Ports
)

function Expand-PortSpec {
    param([string[]]$PortSpecs)
    
    $expandedPorts = @()
    
    foreach ($spec in $PortSpecs) {
        # Split by comma for multiple specifications
        $parts = $spec -split ','
        
        foreach ($part in $parts) {
            $part = $part.Trim()
            
            if ($part -match '^(\d+)-(\d+)$') {
                # It's a range
                $start = [int]$matches[1]
                $end = [int]$matches[2]
                
                if ($start -le $end) {
                    $expandedPorts += $start..$end
                } else {
                    Write-Warning "Invalid range: $part (start > end)"
                }
            }
            elseif ($part -match '^\d+$') {
                # It's a single port
                $expandedPorts += [int]$part
            }
            elseif ($part -ne '') {
                Write-Warning "Invalid port specification: $part"
            }
        }
    }
    
    return $expandedPorts | Sort-Object -Unique
}

function Show-Usage {
    Write-Host @"
Usage: .\Kill-Ports.ps1 -Ports <port_specification>

Examples:
  Single port:     .\Kill-Ports.ps1 -Ports 5173
  Multiple ports:  .\Kill-Ports.ps1 -Ports 5173,5174,5175
  Port range:      .\Kill-Ports.ps1 -Ports "5173-5176"
  Multiple ranges: .\Kill-Ports.ps1 -Ports "5173-5176,5180-5185,5190"
  Combinations:    .\Kill-Ports.ps1 -Ports "5173,5174-5176,5180"
"@
}

# Main script execution
try {
    # Check if ports were provided
    if ($Ports.Count -eq 0 -or ($Ports.Count -eq 1 -and [string]::IsNullOrWhiteSpace($Ports[0]))) {
        Show-Usage
        exit 1
    }
    
    Write-Host "Processing port specifications: $($Ports -join ', ')" -ForegroundColor Cyan
    
    # Expand all port specifications
    $portsToKill = Expand-PortSpec -PortSpecs $Ports
    
    if ($portsToKill.Count -eq 0) {
        Write-Host "No valid ports specified to kill." -ForegroundColor Red
        exit 1
    }
    
    Write-Host "Ports to check: $($portsToKill -join ', ')" -ForegroundColor Cyan
    Write-Host "Total unique ports: $($portsToKill.Count)" -ForegroundColor Cyan
    Write-Host ""
    
    # Get all listening TCP connections
    $tcpConnections = Get-NetTCPConnection -ErrorAction SilentlyContinue | 
                      Where-Object {$_.State -eq "Listen"}
    
    if (-not $tcpConnections) {
        Write-Host "No listening TCP connections found." -ForegroundColor Yellow
        exit 0
    }
    
    # Filter connections for our ports
    $processesToKill = $tcpConnections | 
                       Where-Object {$_.LocalPort -in $portsToKill} |
                       Select-Object LocalPort, OwningProcess -Unique
    
    if ($processesToKill.Count -eq 0) {
        Write-Host "No processes found listening on specified ports." -ForegroundColor Green
        exit 0
    }
    
    # Show what will be killed
    Write-Host "Found processes listening on specified ports:" -ForegroundColor Yellow
    $processesToKill | ForEach-Object {
        try {
            $process = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
            $processName = if ($process) { $process.ProcessName } else { "Unknown" }
            Write-Host "  Port $($_.LocalPort) -> PID: $($_.OwningProcess) ($processName)" -ForegroundColor Yellow
        }
        catch {
            Write-Host "  Port $($_.LocalPort) -> PID: $($_.OwningProcess)" -ForegroundColor Yellow
        }
    }
    
    # Ask for confirmation (optional - remove if you want automatic killing)
    $confirmation = Read-Host "`nKill these processes? (y/N)"
    if ($confirmation -ne 'y' -and $confirmation -ne 'Y') {
        Write-Host "Operation cancelled." -ForegroundColor Cyan
        exit 0
    }
    
    # Kill the processes
    $killedCount = 0
    $failedCount = 0
    
    $processesToKill | ForEach-Object {
        $port = $_.LocalPort
        $processId = $_.OwningProcess
        
        try {
            Stop-Process -Id $processId -Force -ErrorAction Stop
            Write-Host "✓ Killed process on port $port (PID: $processId)" -ForegroundColor Green
            $killedCount++
        }
        catch {
            Write-Host "✗ Failed to kill process on port $port (PID: $processId): $($_.Exception.Message)" -ForegroundColor Red
            $failedCount++
        }
    }
    
    # Summary
    Write-Host "`n=== Summary ===" -ForegroundColor Cyan
    Write-Host "Successfully killed: $killedCount" -ForegroundColor Green
    if ($failedCount -gt 0) {
        Write-Host "Failed to kill: $failedCount" -ForegroundColor Red
    }
}
catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}