<#
.SYNOPSIS
    Installe le Shopify CLI sur Windows.

.DESCRIPTION
    Essaie d'abord winget (methode la plus simple, sans dependance).
    Si winget echoue ou n'est pas disponible, bascule sur npm, en
    installant Node.js au prealable si la version presente est trop
    ancienne (le Shopify CLI 4.x exige Node >= 22.12.0).
    Installe aussi Git, requis par le CLI pour les themes et les apps.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install-shopify-cli.ps1
#>

$ErrorActionPreference = 'Stop'

# Version minimale de Node exigee par @shopify/cli 4.x (champ "engines").
$NodeMinimum = [version]'22.12.0'

function Write-Step { param($Message) Write-Host "`n==> $Message" -ForegroundColor Cyan }
function Write-Ok   { param($Message) Write-Host "    OK  $Message" -ForegroundColor Green }
function Write-Warn { param($Message) Write-Host "    !   $Message" -ForegroundColor Yellow }

function Test-Command {
    param($Name)
    $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

# Execute une commande externe en affichant sa sortie.
# Sous Windows PowerShell 5.1, $ErrorActionPreference = 'Stop' transforme la
# moindre ligne de stderr d'un programme externe en exception ; or npm et
# winget ecrivent leur progression sur stderr. On neutralise donc le reglage
# le temps de l'appel et on se fie au code de sortie.
function Invoke-Native {
    param(
        [string]   $FilePath,
        [string[]] $Arguments
    )

    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $FilePath @Arguments 2>&1 | Out-Host
        return $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previous
    }
}

# Recharge le PATH depuis le registre : un paquet fraichement installe
# n'est pas visible dans la session courante sans cela.
function Update-PathFromRegistry {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = ($machine, $user | Where-Object { $_ }) -join ';'
}

function Get-NodeVersion {
    if (-not (Test-Command 'node')) { return $null }
    try {
        $raw = (& node -v) 2>$null
        return [version]($raw -replace '^v', '')
    } catch {
        return $null
    }
}

function Install-WithWinget {
    param($Id, $Label)

    if (-not (Test-Command 'winget')) {
        Write-Warn "winget est absent de ce systeme."
        return $false
    }

    Write-Host "    Installation de $Label via winget..."
    $code = Invoke-Native -FilePath 'winget' -Arguments @(
        'install', '--id', $Id, '--exact', '--silent',
        '--accept-package-agreements', '--accept-source-agreements'
    )

    if ($code -eq 0) {
        Update-PathFromRegistry
        return $true
    }

    Write-Warn "winget a renvoye le code $code pour $Label."
    return $false
}

Write-Host "Installation du Shopify CLI" -ForegroundColor White

# --- Git ---------------------------------------------------------------
# Le CLI s'appuie sur git pour cloner les templates de themes et d'apps.
Write-Step "Verification de Git"
if (Test-Command 'git') {
    Write-Ok ((& git --version) -join '')
} else {
    if (Install-WithWinget -Id 'Git.Git' -Label 'Git') {
        Write-Ok "Git installe."
    } else {
        Write-Warn "Git n'a pas pu etre installe automatiquement."
        Write-Warn "Telechargez-le manuellement : https://git-scm.com/download/win"
    }
}

# --- Shopify CLI, tentative 1 : winget ---------------------------------
Write-Step "Installation du Shopify CLI (winget)"
$installed = Install-WithWinget -Id 'Shopify.ShopifyCLI' -Label 'Shopify CLI'

# --- Shopify CLI, tentative 2 : npm ------------------------------------
if (-not $installed) {
    Write-Step "Bascule sur la methode npm"

    $nodeVersion = Get-NodeVersion
    if ($null -eq $nodeVersion) {
        Write-Host "    Node.js est absent."
    } elseif ($nodeVersion -lt $NodeMinimum) {
        Write-Host "    Node.js $nodeVersion est trop ancien (minimum $NodeMinimum)."
    } else {
        Write-Ok "Node.js $nodeVersion"
    }

    if ($null -eq $nodeVersion -or $nodeVersion -lt $NodeMinimum) {
        if (-not (Install-WithWinget -Id 'OpenJS.NodeJS.LTS' -Label 'Node.js LTS')) {
            Write-Warn "Installation de Node.js impossible."
            Write-Warn "Telechargez-le manuellement : https://nodejs.org/en/download"
            exit 1
        }

        $nodeVersion = Get-NodeVersion
        if ($null -eq $nodeVersion -or $nodeVersion -lt $NodeMinimum) {
            Write-Warn "Node.js vient d'etre installe mais n'est pas encore visible."
            Write-Warn "Fermez ce terminal, rouvrez-le, puis relancez ce script."
            exit 1
        }
        Write-Ok "Node.js $nodeVersion"
    }

    if (-not (Test-Command 'npm')) {
        Write-Warn "npm est introuvable alors que Node.js est present."
        Write-Warn "Fermez ce terminal, rouvrez-le, puis relancez ce script."
        exit 1
    }

    Write-Host "    Installation de @shopify/cli via npm..."
    $code = Invoke-Native -FilePath 'npm' -Arguments @('install', '-g', '@shopify/cli@latest')

    if ($code -ne 0) {
        Write-Warn "npm a echoue (code $code)."
        Write-Warn "Si l'erreur mentionne un refus d'acces, relancez PowerShell"
        Write-Warn "en tant qu'administrateur puis reexecutez ce script."
        exit 1
    }

    Update-PathFromRegistry
}

# --- Verification ------------------------------------------------------
Write-Step "Verification"
if (Test-Command 'shopify') {
    $version = (& shopify version) -join ''
    Write-Ok "Shopify CLI $version"
    Write-Host "`nTermine. Pour demarrer sur un theme :" -ForegroundColor White
    Write-Host "  shopify theme dev --store votre-boutique.myshopify.com"
    Write-Host "Le navigateur s'ouvrira pour vous authentifier."
} else {
    Write-Warn "La commande 'shopify' n'est pas encore reconnue."
    Write-Warn "Fermez ce terminal et rouvrez-en un nouveau, puis lancez :"
    Write-Warn "  shopify version"
}
