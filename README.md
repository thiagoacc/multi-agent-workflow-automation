<div align="center">

# ⚡ Multi-Agent Workflow Automation

**Orquestração de modelos, subagentes, economia de contexto e instalação automática em 1 pedido para Antigravity e Claude Code (Windows).**

![Platform](https://img.shields.io/badge/OS-Windows%2010%2F11-0078D6?style=flat-square&logo=windows)
![Antigravity](https://img.shields.io/badge/Antigravity-Gemini%204%20Pipeline-4285F4?style=flat-square&logo=google)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Haiku%20%E2%86%92%20Opus%20%E2%86%92%20Sonnet-D97757?style=flat-square&logo=anthropic)
![fastsh](https://img.shields.io/badge/fastsh-v1.6.0-111827?style=flat-square)
![context--mode](https://img.shields.io/badge/context--mode-v2.2.23-10B981?style=flat-square)
![superpowers](https://img.shields.io/badge/superpowers-v7.0.2-6366F1?style=flat-square)

[Instalação Automática](#-instalação-automática-em-1-pedido) · [Arquitetura](#-painel-da-arquitetura) · [Comparativo](#-o-que-muda-na-prática) · [Ferramentas](#-stack-de-otimização) · [Estrutura](#-estrutura-do-repositório)

</div>

---

## 🚀 Instalação Automática em 1 Pedido

Cole este comando em **qualquer agente** (Claude Code, Antigravity ou Codex) em um PC Windows novo:

```text
Clone https://github.com/thiagoacc/multi-agent-workflow-automation.git e rode .\install.ps1 -DryRun para conferir. Em seguida execute .\install.ps1 (instala regras do Antigravity e Claude Code, baixa a release oficial do fastsh com validação SHA256, instala o context-mode via npm e mescla os MCPs com backup automático). Não altere .env, credenciais nem permissions.allow. Ao terminar, liste o que foi instalado e avise para reiniciar os apps.
```

<details>
<summary><b>Ou rodar direto no PowerShell</b></summary>

```powershell
git clone https://github.com/thiagoacc/multi-agent-workflow-automation.git
cd multi-agent-workflow-automation
.\install.ps1
```

| Flag | O que faz |
|---|---|
| *(nenhuma)* | Instala Antigravity + Claude Code + `fastsh` (SHA256) + `context-mode` + merge de MCPs |
| `-DryRun` | Simula tudo sem alterar nenhum arquivo |
| `-Target antigravity` | Instala somente as regras e MCPs do Antigravity |
| `-Target claude` | Instala somente regras, agentes, `/estruturar`, estilo e `context-mode` do Claude |
| `-SkipTools` | Copia apenas os arquivos `.md` (pula `fastsh` e `context-mode`) |

</details>

---

## 🧭 Painel da Arquitetura

```mermaid
flowchart TB
    subgraph AGY["🟦 Antigravity — Esteira Local"]
        direction LR
        A1["⚡ Principal / Execução\nGemini Helium (Medium)"]
        A2["🔎 Pesquisa / Leitura\nGemini Hydrogen (Medium)"]
        A3["🧠 Planejamento\nGemini Neon (Medium)"]
        A4["🛡️ Anti-loop / Revisão\nGemini Carbon (Medium)"]
        A5["🌐 Navegador\nflash"]

        A1 -->|"Busca ampla"| A2
        A1 -->|"3+ arquivos"| A3
        A3 -->|"Plano em etapas"| A1
        A1 -->|"Falhou 2x"| A3
        A3 -->|"Ainda travou"| A4
        A4 -->|"Causa raiz + plano"| A1
        A1 -->|"Web UI"| A5
    end

    subgraph CC["🟧 Claude Code — Esteira Local"]
        direction LR
        C1["⚡ Principal / Execução\nSonnet (Médio / Alto)"]
        C2["🔎 Pesquisador\nHaiku (leitura + web)"]
        C3["🧠 Arquiteto\nOpus (somente leitura)"]

        C1 -->|"Busca / docs"| C2
        C2 -->|"Dossiê curto"| C3
        C3 -->|"Plano cirúrgico"| C1
        C1 -->|"Erro 2x seguidas"| C3
    end
```

---

## 📊 O que muda na prática

| Camada | Antigravity | Claude Code | Impacto real |
|---|---|---|---|
| **Pesquisa / leitura bruta** | `Gemini Hydrogen (Medium)` (`research`) | `pesquisador` (`Haiku`) | Tira logs e varreduras do contexto principal |
| **Execução diária** | `Gemini Helium (Medium)` | `Sonnet` | Menor consumo de cota, etapa por etapa |
| **Planejamento complexo** | `Gemini Neon (Medium)` | `arquiteto` (`Opus`) | Separa arquitetura da execução |
| **Anti-loop (2x mesmo erro)** | `Helium` → `Neon` → `Carbon (Medium)` | `Sonnet` → `Opus` (briefing limpo) | Corta tentativa e erro cega |
| **Revisão opcional Anthropic** | Troca manual no seletor (`Opus / Sonnet 5.5`) | Nativo no `/estruturar` | Mantém todo o histórico da conversa |
| **Skills sob demanda** | `selecao-automatica-skills.md` (busca TSV) | `skillOverrides` + `otimizar-contexto.md` | Evita carregar centenas de skills sempre |

> **⚠️ Tradeoff real (latência vs. economia):** esta arquitetura **aumenta o tempo de resposta** em tarefas maiores porque divide o trabalho entre subagentes, filtra saídas e valida cada etapa antes de seguir. Em troca, economiza tokens, reduz retrabalho e evita loops infinitos em sessões longas.

---

## 🧰 Stack de Otimização

| Ferramenta | Papel | Como o `install.ps1` trata |
|---|---|---|
| **[`QwinkleTee/fastsh`](https://github.com/QwinkleTee/fastsh)** `v1.6.0` | Executor rápido no Windows (MCP + hook `PreToolUse`), elimina overhead de shell e pipes travados | Baixa release oficial, valida **SHA256** e instala |
| **[`mksglu/context-mode`](https://github.com/mksglu/context-mode)** `v2.2.23` | Execução em sandbox + índice SQLite FTS5; mantém saídas grandes fora da janela de contexto | `npm install -g` + `context-mode setup` + merge MCP |
| **[`obra/superpowers`](https://github.com/obra/superpowers)** `v7.0.2` | Fluxo disciplinado de engenharia (`brainstorming`, `writing-plans`, `TDD`, `debugging`, `verification`) | Ativação via marketplace / plugin |
| **`claude-mem`** | Memória persistente entre sessões via MCP | Referenciado em `mcp_config.example.json` |
| **`otimizar-contexto.md`** | Auditoria em 3 fases (auditar → aprovar → backup fora das pastas monitoradas + `CONTEXTO_ATUAL.md`) | Instalado direto em `~/.claude/agents/` |

> **Extras recomendados (opcional):** se quiser ir além sem quebrar o contexto, o único complemento que realmente compensa é um **índice estrutural de código por AST/símbolos** (ex.: `MikeRecognex/mcp-codebase-index` ou `AzozzALFiras/claude-context-optimizer`). Evite compressores automáticos agressivos de prompt/regras — eles cortam detalhe técnico e quebram o fluxo.

---

## 📁 Estrutura do Repositório

```text
multi-agent-workflow-automation/
├── install.ps1                                 # Instalador automático (configs + fastsh SHA256 + context-mode + merge MCP)
├── antigravity/
│   ├── rules/
│   │   ├── orquestracao-modelos.md             # Esteira Helium / Hydrogen / Neon / Carbon + anti-loop
│   │   └── selecao-automatica-skills.md        # Busca sob demanda no catálogo local TSV
│   └── mcp_config.example.json                 # Template de referência de MCPs
└── claude/
    ├── CLAUDE.md                               # Esteira Haiku → Opus → Sonnet + economia de skills
    ├── agents/
    │   ├── pesquisador.md                      # Subagente Haiku (somente leitura + web)
    │   ├── arquiteto.md                        # Subagente Opus (somente leitura + plano cirúrgico)
    │   └── otimizar-contexto.md                # Auditoria e limpeza segura em 3 fases
    ├── commands/
    │   └── estruturar.md                       # Comando /estruturar (obriga as 3 etapas)
    ├── output-styles/
    │   └── comandante.md                       # Estilo direto, verificado e zero lixo
    ├── settings.example.json                   # Modelo global seguro (sem segredos/permissões pessoais)
    └── workspace-settings.local.example.json   # skillOverrides + 13 plugins ociosos desligados
```

---

## 🔒 Segurança

- **Zero segredos:** sem `.env`, tokens, cookies, credenciais ou backups pessoais.
- **Não destrutivo:** `install.ps1` nunca apaga arquivos — cria cópia `.bak-YYYYMMDD-HHmmss` antes de sobrescrever/mesclar e não altera `permissions.allow`, `defaultMode` nem `autoMode`.
- **Sem `curl | sh`:** o download do `fastsh` valida o hash `SHA256SUMS.txt` antes de executar.
