#!/usr/bin/env pwsh
# Start the TodoMcp SSE Server for Claude Desktop

#Requires -Version 7.0

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Change to script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

Write-Host '🔍 Checking if server is already running on port 5555...' -ForegroundColor Cyan

function Get-ProcessOnPort {
    param([int]$Port)
    
    try {
        if ($IsWindows) {
            # Windows: Use Get-NetTCPConnection
            $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
            if ($connection) {
                return $connection.OwningProcess | Select-Object -First 1
            }
        } else {
            # macOS/Linux: Use lsof
            $lsofCmd = Get-Command lsof -ErrorAction SilentlyContinue
            if ($lsofCmd) {
                $output = & lsof -ti ":$Port" 2>$null
                if ($output) {
                    return [int]$output
                }
            } else {
                # Fallback: Use netstat
                $netstatOutput = & netstat -tulpn 2>$null | Select-String ":$Port"
                if ($netstatOutput) {
                    if ($netstatOutput -match '(\d+)/') {
                        return [int]$Matches[1]
                    }
                }
            }
        }
    }
    catch {
        # Port not in use or command failed
    }
    
    return $null
}

# Check if port 5555 is in use
$processId = Get-ProcessOnPort -Port 5555

if ($processId) {
    Write-Host "⚠️  Port 5555 is already in use by process $processId. Stopping..." -ForegroundColor Yellow
    
    try {
        if ($IsWindows) {
            Stop-Process -Id $processId -Force -ErrorAction Stop
        } else {
            # Use kill command on Unix-like systems
            & kill -9 $processId 2>$null
        }
        
        Start-Sleep -Seconds 1
        Write-Host '✓ Existing process stopped successfully' -ForegroundColor Green
    }
    catch {
        Write-Warning "Failed to stop process: $_"
        Write-Host 'You may need to manually stop the process or use a different port.' -ForegroundColor Yellow
        exit 1
    }
}

# Check if dotnet is available
$dotnetCmd = Get-Command dotnet -ErrorAction SilentlyContinue
if (-not $dotnetCmd) {
    Write-Error @"
dotnet CLI not found. Please install .NET SDK:
  • macOS: brew install dotnet
  • Linux: https://dotnet.microsoft.com/download
  • Windows: https://dotnet.microsoft.com/download
"@
    exit 1
}

# Verify .NET version
$dotnetVersion = & dotnet --version
Write-Host "📦 Using .NET SDK version: $dotnetVersion" -ForegroundColor Gray

# Check if TodoApi project exists
$todoApiPath = Join-Path $scriptDir 'src' 'TodoApi'
if (-not (Test-Path $todoApiPath)) {
    Write-Error "TodoApi project not found at: $todoApiPath"
    Write-Host 'Current directory structure:' -ForegroundColor Gray
    Get-ChildItem -Directory | ForEach-Object { Write-Host "  • $($_.Name)" -ForegroundColor Gray }
    exit 1
}

# Verify TodoApi.csproj exists
$csprojPath = Join-Path $todoApiPath 'TodoApi.csproj'
if (-not (Test-Path $csprojPath)) {
    Write-Error "TodoApi.csproj not found at: $csprojPath"
    exit 1
}

Write-Host '🚀 Starting TodoMcp SSE Server on port 5555...' -ForegroundColor Green
Write-Host "📁 Project path: $todoApiPath" -ForegroundColor Gray
Write-Host ''
Write-Host 'Press Ctrl+C to stop the server' -ForegroundColor Yellow
Write-Host ('─' * 60) -ForegroundColor DarkGray
Write-Host ''

# Start the .NET application
try {
    & dotnet run --project $csprojPath
}
catch {
    Write-Error "Failed to start server: $_"
    exit 1
}
finally {
    Write-Host ''
    Write-Host '👋 Server stopped' -ForegroundColor Yellow
}