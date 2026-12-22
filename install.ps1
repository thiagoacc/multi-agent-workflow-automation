param(
    [ValidateSet("all", "antigravity", "claude")]
    [string]$Target = "all",
    [switch]$DryRun,
    [switch]$SkipTools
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

function Merge-AntigravityMcp {
    param([string]$ConfigPath)

    if ($DryRun) {
        Write-Output "[DRY-RUN] Mesclar fastsh e context-mode em: $ConfigPath"
        return
    }

    $ConfigDir = Split-Path -Parent $ConfigPath
    if (-not (Test-Path $ConfigDir)) {
        New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
    }

    if (Test-Path $ConfigPath) {
        Copy-Item -Path $ConfigPath -Destination "$ConfigPath.bak-$Stamp" -Force
        $Json = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json
    } else {
        $Json = [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
    }

    if (-not $Json.PSObject.Properties["mcpServers"]) {
        $Json | Add-Member -MemberType NoteProperty -Name "mcpServers" -Value ([PSCustomObject]@{})
    }

    $FastshExe = Join-Path $env:LOCALAPPDATA "fastsh\fastsh.exe"
    $ContextModeServer = Join-Path (npm root -g) "context-mode\server.mjs"

    if (Test-Path $FastshExe) {
        $FastshEntry = [PSCustomObject]@{
            command = $FastshExe
            args    = @("mcp")
            tools   = [PSCustomObject]@{
                run       = [PSCustomObject]@{ eager = $true }
                run_batch = [PSCustomObject]@{ eager = $true }
                session   = [PSCustomObject]@{ eager = $true }
            }
        }
        if ($Json.mcpServers.PSObject.Properties["fastsh"]) {
            $Json.mcpServers.fastsh = $FastshEntry
        } else {
            $Json.mcpServers | Add-Member -MemberType NoteProperty -Name "fastsh" -Value $FastshEntry
        }
    }

    if (Test-Path $ContextModeServer) {
        $ContextEntry = [PSCustomObject]@{
            command = "C:\Program Files\nodejs\node.exe"
            args    = @($ContextModeServer, "--agent", "gemini")
        }
        if ($Json.mcpServers.PSObject.Properties["context-mode"]) {
            $Json.mcpServers."context-mode" = $ContextEntry
        } else {
            $Json.mcpServers | Add-Member -MemberType NoteProperty -Name "context-mode" -Value $ContextEntry
        }
    }

    $Json | ConvertTo-Json -Depth 8 | Set-Content -Path $ConfigPath -Encoding UTF8
    Write-Output "MCP mesclado com sucesso: $ConfigPath"
}

function Install-Fastsh {
    $FastshExe = Join-Path $env:LOCALAPPDATA "fastsh\fastsh.exe"
    if (Test-Path $FastshExe) {
        Write-Output "fastsh ja instalado em: $FastshExe"
        return
    }

    if ($DryRun) {
        Write-Output "[DRY-RUN] Baixar release mais recente QwinkleTee/fastsh (windows-x86_64), validar SHA256 e rodar 'install'"
        return
    }

    Write-Output "=== Instalando fastsh (release oficial + SHA256) ==="
    $TmpDir = Join-Path $env:TEMP "fastsh-install-$Stamp"
    New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null

    try {
        $Rel = Invoke-RestMethod -Uri "https://api.github.com/repos/QwinkleTee/fastsh/releases/latest" -Headers @{ "User-Agent" = "multi-agent-workflow-automation" }
        $BinAsset = $Rel.assets | Where-Object { $_.name -eq "fastsh-windows-x86_64.exe" } | Select-Object -First 1
        $SumAsset = $Rel.assets | Where-Object { $_.name -eq "SHA256SUMS.txt" } | Select-Object -First 1

        if (-not $BinAsset -or -not $SumAsset) {
            throw "Assets windows-x86_64.exe ou SHA256SUMS.txt nao encontrados na release $($Rel.tag_name)."
        }

        $BinPath = Join-Path $TmpDir $BinAsset.name
        $SumPath = Join-Path $TmpDir $SumAsset.name

        Invoke-WebRequest -Uri $BinAsset.browser_download_url -OutFile $BinPath
        Invoke-WebRequest -Uri $SumAsset.browser_download_url -OutFile $SumPath

        $ExpectedLine = Get-Content $SumPath | Select-String "fastsh-windows-x86_64.exe" | Select-Object -First 1
        $ExpectedHash = $ExpectedLine.ToString().Split(" ", [StringSplitOptions]::RemoveEmptyEntries)[0].ToUpper()
        $ActualHash = (Get-FileHash $BinPath -Algorithm SHA256).Hash.ToUpper()

        if ($ExpectedHash -ne $ActualHash) {
            throw "SHA256 divergente para fastsh! Esperado: $ExpectedHash / Obtido: $ActualHash"
        }

        Write-Output "SHA256 validado ($($Rel.tag_name)): $ActualHash"
        & $BinPath install
    } finally {
        Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Install-ContextMode {
    if ($DryRun) {
        Write-Output "[DRY-RUN] npm install -g context-mode"
        if ($Target -in @("all", "claude")) {
            Write-Output "[DRY-RUN] context-mode setup --yes --agents claude-code --no-color"
        }
        return
    }

    Write-Output "=== Instalando context-mode ==="
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Warning "npm nao encontrado no PATH. Instale Node.js antes para ativar o context-mode."
        return
    }

    npm install -g context-mode
    $CliPath = Join-Path (npm root -g) "context-mode\cli.mjs"
    if (($Target -in @("all", "claude")) -and (Test-Path $CliPath)) {
        node $CliPath setup --yes --agents claude-code --no-color
    }
}

if ($Target -in @("all", "antigravity")) {
    Write-Output "=== Regras Antigravity ==="
    $AgyRulesDest = Join-Path $env:USERPROFILE ".gemini\config\rules"
    Copy-WithBackup "$RepoRoot\antigravity\rules\orquestracao-modelos.md" (Join-Path $AgyRulesDest "orquestracao-modelos.md")
    Copy-WithBackup "$RepoRoot\antigravity\rules\selecao-automatica-skills.md" (Join-Path $AgyRulesDest "selecao-automatica-skills.md")
}

if ($Target -in @("all", "claude")) {
    Write-Output "=== Regras e Agentes Claude Code ==="
    $ClaudeRoot = Join-Path $env:USERPROFILE ".claude"
    Copy-WithBackup "$RepoRoot\claude\CLAUDE.md" (Join-Path $ClaudeRoot "CLAUDE.md")
    Copy-WithBackup "$RepoRoot\claude\agents\pesquisador.md" (Join-Path $ClaudeRoot "agents\pesquisador.md")
    Copy-WithBackup "$RepoRoot\claude\agents\arquiteto.md" (Join-Path $ClaudeRoot "agents\arquiteto.md")
    Copy-WithBackup "$RepoRoot\claude\agents\otimizar-contexto.md" (Join-Path $ClaudeRoot "agents\otimizar-contexto.md")
    Copy-WithBackup "$RepoRoot\claude\commands\estruturar.md" (Join-Path $ClaudeRoot "commands\estruturar.md")
    Copy-WithBackup "$RepoRoot\claude\output-styles\comandante.md" (Join-Path $ClaudeRoot "output-styles\comandante.md")
}

if (-not $SkipTools) {
    Install-Fastsh
    Install-ContextMode

    if ($Target -in @("all", "antigravity")) {
        Merge-AntigravityMcp (Join-Path $env:USERPROFILE ".gemini\config\mcp_config.json")
        $IdeMcp = Join-Path $env:USERPROFILE ".gemini\antigravity\mcp_config.json"
        if (Test-Path (Split-Path -Parent $IdeMcp)) {
            Merge-AntigravityMcp $IdeMcp
        }
    }
}

Write-Output ""
Write-Output "=== Concluido ==="
Write-Output "1. Reinicie o Antigravity e o Claude Code para carregar as novas regras, agentes e MCPs."
Write-Output "2. (Opcional) Referencia de settings do Claude: $RepoRoot\claude\settings.example.json e workspace-settings.local.example.json"
Write-Output "3. (Opcional) Plugin superpowers no Claude: /plugin marketplace add obra/superpowers"
