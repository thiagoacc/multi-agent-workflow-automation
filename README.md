<div align="center">

<img src="assets/banner.svg" alt="Multi-Agent Workflow Automation" width="100%" />

<br/>

**[Instalar em 1 Pedido](#-instalar-em-1-pedido)** &nbsp;·&nbsp; **[Esteiras](#-esteiras-de-execução)** &nbsp;·&nbsp; **[Métricas](#-métricas-reais)** &nbsp;·&nbsp; **[Stack](#-stack-de-otimização)** &nbsp;·&nbsp; **[Estrutura](#-estrutura)**

</div>

---

## Instalar em 1 Pedido

Cole este bloco no **Claude Code**, **Antigravity** ou **Codex** em qualquer Windows novo:

```text
Clone https://github.com/thiagoacc/multi-agent-workflow-automation.git e rode .\install.ps1 -DryRun para conferir. Em seguida execute .\install.ps1 (instala regras do Antigravity e Claude Code, baixa a release oficial do fastsh com validação SHA256, instala o context-mode via npm e mescla os MCPs com backup automático). Não altere .env, credenciais nem permissions.allow. Ao terminar, liste o que foi instalado e avise para reiniciar os apps.
```

<details>
<summary><b>Ou rodar manual no PowerShell</b></summary>

```powershell
git clone https://github.com/thiagoacc/multi-agent-workflow-automation.git
cd multi-agent-workflow-automation
.\install.ps1
```

| Flag | O que faz |
|---|---|
| *(nenhuma)* | Instala Antigravity + Claude Code + `fastsh` (SHA256) + `context-mode` + merge MCP |
| `-DryRun` | Simula tudo sem tocar em nenhum arquivo |
| `-Target antigravity` | Só regras e MCPs do Antigravity |
| `-Target claude` | Só regras, agentes, `/estruturar`, estilo e `context-mode` do Claude |
| `-SkipTools` | Só arquivos `.md` (pula `fastsh` e `context-mode`) |

</details>

---

## Esteiras de Execução

<img src="assets/dashboard.svg" alt="Esteiras de Execução — Antigravity e Claude Code" width="100%" />

> **Tradeoff real:** dividir entre subagentes e validar cada etapa **aumenta o tempo de resposta** em tarefas maiores. Em troca, corta desperdício de tokens, evita loops e mantém o contexto limpo em sessões longas.

---

## Métricas Reais

<img src="assets/metrics.svg" alt="Métricas Reais de Otimização" width="100%" />

---

## Stack de Otimização

| Ferramenta | Função | Instalação |
|---|---|---|
| **[`QwinkleTee/fastsh`](https://github.com/QwinkleTee/fastsh)** `v1.6.0` | Runner Windows (MCP + hook `PreToolUse`), sem overhead de shell | Release oficial + **SHA256** automático |
| **[`mksglu/context-mode`](https://github.com/mksglu/context-mode)** `v2.2.23` | Sandbox + SQLite FTS5; mantém logs grandes fora da janela | `npm install -g` + `setup` + merge MCP |
| **[`obra/superpowers`](https://github.com/obra/superpowers)** `v7.0.2` | Skills de engenharia (planos, TDD, debug sistemático, verificação) | Plugin / marketplace |
| **`claude-mem`** | Memória persistente entre sessões via MCP | `mcp_config.example.json` |
| **`otimizar-contexto.md`** | Limpeza em 3 fases com backup fora das pastas monitoradas | Instalado em `~/.claude/agents/` |

> **Não vale a pena:** compressores agressivos automáticos de prompt/regras (cortam detalhe técnico e quebram o fluxo) e excesso de MCPs (cada servidor adiciona schema em toda mensagem).

---

## Estrutura

```text
multi-agent-workflow-automation/
├── install.ps1                                 # Instalador automático completo
├── assets/                                     # banner.svg · dashboard.svg · metrics.svg
├── antigravity/
│   ├── rules/
│   │   ├── orquestracao-modelos.md             # Hydrogen → Helium → Neon → Carbon + anti-loop
│   │   └── selecao-automatica-skills.md        # Busca sob demanda no catálogo TSV
│   └── mcp_config.example.json
└── claude/
    ├── CLAUDE.md                               # Haiku → Opus → Sonnet + economia de skills
    ├── agents/                                 # pesquisador.md · arquiteto.md · otimizar-contexto.md
    ├── commands/estruturar.md                  # /estruturar (obriga as 3 etapas)
    ├── output-styles/comandante.md
    ├── settings.example.json
    └── workspace-settings.local.example.json
```

**Segurança:** zero segredos/credenciais, backups `.bak-DATA` automáticos antes de sobrescrever, e sem `curl | sh`.
