#!/usr/bin/env pwsh
# Ensures correct Node.js environment is used

#Requires -Version 7.0

param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$RemainingArgs
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Find-NpxExecutable {
    # Try to find npx in PATH
    $npxCmd = Get-Command npx -CommandType Application -ErrorAction SilentlyContinue
    if ($npxCmd) {
        return $npxCmd.Source
    }

    # Platform-specific search paths
    $searchPaths = switch ($true) {
        $IsMacOS {
            @(
                '/opt/homebrew/bin/npx',
                '/usr/local/bin/npx',
                "$env:HOME/.nvm/versions/node/*/bin/npx"
            )
        }
        $IsLinux {
            @(
                '/usr/bin/npx',
                '/usr/local/bin/npx',
                "$env:HOME/.nvm/versions/node/*/bin/npx",
                "$env:HOME/.local/bin/npx"
            )
        }
        $IsWindows {
            @(
                "$env:ProgramFiles\nodejs\npx.cmd",
                "$env:ProgramFiles(x86)\nodejs\npx.cmd",
                "$env:LOCALAPPDATA\Programs\nodejs\npx.cmd",
                "$env:APPDATA\npm\npx.cmd",
                "$env:USERPROFILE\.nvm\*\npx.cmd"
            )
        }
        default {
            @()
        }
    }

    # Expand wildcards and check each path
    foreach ($pattern in $searchPaths) {
        $expandedPaths = if ($pattern -match '\*') {
            Get-Item $pattern -ErrorAction SilentlyContinue | Sort-Object -Descending | Select-Object -First 1
        } else {
            Get-Item $pattern -ErrorAction SilentlyContinue
        }

        if ($expandedPaths) {
            return $expandedPaths.FullName
        }
    }

    return $null
}

# Find npx
$npxPath = Find-NpxExecutable

if (-not $npxPath) {
    Write-Error @"
npx not found in PATH or common locations.
Please install Node.js:
  • macOS: brew install node
  • Linux: Use your package manager or https://nodejs.org/
  • Windows: https://nodejs.org/
"@
    exit 1
}

# On macOS/Linux, ensure Homebrew paths take precedence
if ($IsMacOS -or $IsLinux) {
    $homebrewPaths = @('/opt/homebrew/bin', '/usr/local/bin')
    foreach ($path in $homebrewPaths) {
        if ((Test-Path $path) -and ($env:PATH -notlike "$path*")) {
            $env:PATH = "$path`:$env:PATH"
        }
    }
}

# Execute npx with all arguments
try {
    if ($RemainingArgs) {
        & $npxPath @RemainingArgs
    } else {
        & $npxPath
    }
    exit $LASTEXITCODE
}
catch {
    Write-Error "Failed to execute npx: $_"
    exit 1
}