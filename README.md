# multi-agent-workflow-automation

Configuração unificada de **orquestração de modelos**, **subagentes**, **otimização de contexto**, **limpeza segura** e **seleção automática de skills** para **Antigravity** e **Claude Code** no Windows.

## Painel da Arquitetura

```mermaid
flowchart LR
    subgraph AGY["Antigravity (Local)"]
        A1["Principal / Execução\nGemini Helium (Medium)"]
        A2["Pesquisa / Leitura\nGemini Hydrogen (Medium)"]
        A3["Planejamento Complexo\nGemini Neon (Medium)"]
        A4["Revisão / Anti-loop (2x erro)\nGemini Carbon (Medium)"]
        A5["Navegador\nflash"]
        A1 -->|"Busca ampla"| A2
        A1 -->|"3+ arquivos"| A3
        A3 -->|"Plano em etapas"| A1
        A1 -->|"Falhou 2x"| A3
        A3 -->|"Ainda travou"| A4
        A4 -->|"Causa raiz + plano"| A1
        A1 -->|"Web UI"| A5
    end

    subgraph CC["Claude Code (Local)"]
        C1["Principal / Execução\nSonnet (Médio/Alto)"]
        C2["Pesquisador\nHaiku (leitura + web)"]
        C3["Arquiteto\nOpus (somente leitura)"]
        C1 -->|"Busca/docs"| C2
        C2 -->|"Dossiê curto"| C3
        C3 -->|"Plano cirúrgico"| C1
        C1 -->|"Erro 2x seguidas"| C3
    end
```

## O que muda na prática

| Camada | Antigravity | Claude Code | Ganho real |
|---|---|---|---|
| **Pesquisa / leitura bruta** | `Gemini Hydrogen (Medium)` (`research`) | `pesquisador` (`Haiku`) | Tira logs/buscas do contexto principal |
| **Execução diária** | `Gemini Helium (Medium)` | `Sonnet` | Baixo consumo, entrega etapa por etapa |
| **Planejamento complexo** | `Gemini Neon (Medium)` | `arquiteto` (`Opus`) | Separa arquitetura da execução |
| **Anti-loop (2x mesmo erro)** | `Helium` → `Neon` → `Carbon (Medium)` | `Sonnet` → `Opus` (briefing limpo) | Para tentativa e erro cega |
| **Revisão opcional Anthropic** | Troca manual no seletor (`Opus/Sonnet 5.5`) | Nativo no `/estruturar` | Mantém histórico na mesma conversa |
| **Skills sob demanda** | `selecao-automatica-skills.md` (busca no TSV) | `skillOverrides` + `otimizar-contexto.md` | Evita centenas de skills carregadas sempre |

> **Aviso de latência (tradeoff real):** essa estrutura **aumenta o tempo de resposta** em tarefas maiores porque divide o trabalho entre subagentes, lê apenas trechos filtrados e valida cada etapa antes de avançar. Em troca, reduz drasticamente o desperdício de tokens, evita loops de tentativa e erro e mantém a janela de contexto limpa em sessões longas.

## Ferramentas e plugins de otimização ativos

- **[`QwinkleTee/fastsh`](https://github.com/QwinkleTee/fastsh) (v1.6.0):** executor rápido para Windows (MCP + hook `PreToolUse`). Evita overhead de shell e pipes travados, com saída mais limpa.
- **[`mksglu/context-mode`](https://github.com/mksglu/context-mode) (v2.2.23):** sandbox + índice SQLite FTS5 (MCP nos dois agentes + hook no Claude Code). Mantém saídas grandes fora da janela de contexto e devolve apenas o necessário.
- **[`obra/superpowers`](https://github.com/obra/superpowers) (v7.0.2):** framework de skills de engenharia (`brainstorming`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`).
- **`claude-mem`:** memória persistente entre sessões via MCP.
- **Limpeza segura (`claude/agents/otimizar-contexto.md`):** auditoria em 3 fases (auditoria → relatório/aprovação → backup fora das pastas monitoradas + `CONTEXTO_ATUAL.md`). Nunca apaga arquivos nem toca em GitHub, Supabase ou Vercel.

## Estrutura do repositório

```text
multi-agent-workflow-automation/
├── install.ps1                                 # Instalador único (-Target all|antigravity|claude, -DryRun, -InstallTools)
├── antigravity/
│   ├── rules/
│   │   ├── orquestracao-modelos.md             # Esteira Helium / Hydrogen / Neon / Carbon + anti-loop
│   │   └── selecao-automatica-skills.md        # Busca sob demanda no catálogo local TSV
│   └── mcp_config.example.json                 # Modelo de MCPs (fastsh, context-mode, claude-mem)
└── claude/
    ├── CLAUDE.md                               # Esteira Haiku -> Opus -> Sonnet + economia de skills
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

## Como replicar em outro PC (Windows / PowerShell)

```powershell
# 1. Clonar
git clone https://github.com/<SEU-USUARIO>/multi-agent-workflow-automation.git
cd multi-agent-workflow-automation

# 2. Simular (não altera nenhum arquivo)
.\install.ps1 -DryRun

# 3. Instalar configs (cria backup automático .bak-DATA antes de sobrescrever)
.\install.ps1

# Opcional: instalar só um ambiente
.\install.ps1 -Target antigravity
.\install.ps1 -Target claude

# Opcional: também rodar npm install -g context-mode + setup do Claude Code
.\install.ps1 -InstallTools
```

### Ferramentas externas (com verificação)

1. **`fastsh`:** baixe `fastsh-windows-x86_64.exe` e `SHA256SUMS.txt` em `https://github.com/QwinkleTee/fastsh/releases`, confira o hash com `Get-FileHash -Algorithm SHA256` e rode `.\fastsh-windows-x86_64.exe install`.
2. **`context-mode`:** `npm install -g context-mode` e `context-mode setup --yes --agents claude-code` (ou use `.\install.ps1 -InstallTools`).
3. **Antigravity MCP:** copie os blocos de `antigravity/mcp_config.example.json` para `%USERPROFILE%\.gemini\config\mcp_config.json` (e `%USERPROFILE%\.gemini\antigravity\mcp_config.json` se usar o IDE), ajustando `<USERPROFILE>`, `<LOCALAPPDATA>` e `<APPDATA>`.
4. **`superpowers` (Claude):** ative no marketplace/plugins se ainda não estiver instalado no novo PC.
5. Reinicie o **Antigravity** e o **Claude Code** para carregar tudo.

## Segurança

- **Zero segredos:** não contém `.env`, tokens, cookies, credenciais nem backups pessoais.
- **Não destrutivo:** `install.ps1` nunca apaga arquivos; salva cópia `.bak-YYYYMMDD-HHmmss` antes de sobrescrever e não altera `permissions.allow`, `defaultMode` nem `autoMode`.
