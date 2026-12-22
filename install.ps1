param(
    [ValidateSet("all", "antigravity", "claude")]
    [string]$Target = "all",
    [switch]$DryRun,
    [switch]$InstallTools
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"

function Copy-WithBackup {
    param(
        [string]$Source,
        [string]$Destination
    )

    if (-not (Test-Path $Source)) {
        Write-Warning "Origem ausente: $Source"
        return
    }

    $DestDir = Split-Path -Parent $Destination
    if ($DryRun) {
        if (Test-Path $Destination) {
            Write-Output "[DRY-RUN] Backup: $Destination -> $Destination.bak-$Stamp"
        }
        Write-Output "[DRY-RUN] Copiar: $Source -> $Destination"
        return
    }

    if (-not (Test-Path $DestDir)) {
        New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
    }

    if (Test-Path $Destination) {
        Copy-Item -Path $Destination -Destination "$Destination.bak-$Stamp" -Force
        Write-Output "Backup criado: $Destination.bak-$Stamp"
    }

    Copy-Item -Path $Source -Destination $Destination -Force
    Write-Output "Instalado: $Destination"
}

if ($Target -in @("all", "antigravity")) {
    Write-Output "=== Antigravity ==="
    $AgyRulesDest = Join-Path $env:USERPROFILE ".gemini\config\rules"
    Copy-WithBackup "$RepoRoot\antigravity\rules\orquestracao-modelos.md" (Join-Path $AgyRulesDest "orquestracao-modelos.md")
    Copy-WithBackup "$RepoRoot\antigravity\rules\selecao-automatica-skills.md" (Join-Path $AgyRulesDest "selecao-automatica-skills.md")
    Write-Output "Referencia MCP (nao sobrescrita automaticamente): $RepoRoot\antigravity\mcp_config.example.json"
}

if ($Target -in @("all", "claude")) {
    Write-Output "=== Claude Code ==="
    $ClaudeRoot = Join-Path $env:USERPROFILE ".claude"
    Copy-WithBackup "$RepoRoot\claude\CLAUDE.md" (Join-Path $ClaudeRoot "CLAUDE.md")
    Copy-WithBackup "$RepoRoot\claude\agents\pesquisador.md" (Join-Path $ClaudeRoot "agents\pesquisador.md")
    Copy-WithBackup "$RepoRoot\claude\agents\arquiteto.md" (Join-Path $ClaudeRoot "agents\arquiteto.md")
    Copy-WithBackup "$RepoRoot\claude\agents\otimizar-contexto.md" (Join-Path $ClaudeRoot "agents\otimizar-contexto.md")
    Copy-WithBackup "$RepoRoot\claude\commands\estruturar.md" (Join-Path $ClaudeRoot "commands\estruturar.md")
    Copy-WithBackup "$RepoRoot\claude\output-styles\comandante.md" (Join-Path $ClaudeRoot "output-styles\comandante.md")
    Write-Output "Referencia settings global: $RepoRoot\claude\settings.example.json"
    Write-Output "Referencia settings projeto: $RepoRoot\claude\workspace-settings.local.example.json"
}

if ($InstallTools) {
    Write-Output ""
    Write-Output "=== Ferramentas de otimizacao (context-mode) ==="
    if ($DryRun) {
        Write-Output "[DRY-RUN] npm install -g context-mode"
        if ($Target -in @("all", "claude")) {
            Write-Output "[DRY-RUN] context-mode setup --yes --agents claude-code"
        }
    } else {
        npm install -g context-mode
        if ($Target -in @("all", "claude")) {
            node (Join-Path (npm root -g) "context-mode\cli.mjs") setup --yes --agents claude-code --no-color
        }
    }
}

Write-Output ""
Write-Output "Proximos passos manuais (com verificacao de seguranca):"
Write-Output "1. fastsh: baixe fastsh-windows-x86_64.exe e SHA256SUMS.txt em https://github.com/QwinkleTee/fastsh/releases, valide com Get-FileHash -Algorithm SHA256 e rode '.\fastsh-windows-x86_64.exe install'."
if (-not $InstallTools) {
    Write-Output "2. context-mode: rode '.\install.ps1 -InstallTools' (ou 'npm install -g context-mode' + 'context-mode setup --yes --agents claude-code')."
}
Write-Output "3. Antigravity MCP: mescle 'antigravity\mcp_config.example.json' em %USERPROFILE%\.gemini\config\mcp_config.json."
Write-Output "4. Reinicie o Antigravity e o Claude Code."
