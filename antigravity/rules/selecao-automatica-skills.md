---
trigger: always_on
description: "Descoberta ativa e econômica de skills no catálogo local."
---

- Em novo projeto ou tarefa não trivial, busque palavras-chave (PT/EN) em `%USERPROFILE%\.gemini\config\skills-catalogo-unificado.tsv` (fallback: `skills-catalogo.tsv`) via `Select-String`/`rg`/Python; nunca leia inteiro.
- Considere skills ativas e desativadas; leia só 1–4 `SKILL.md` realmente úteis ao projeto (se nenhuma servir ou faltar ferramenta/API, siga sem skill e nunca peça `/nome-da-skill`).
- Mantenha plugins fora do escopo desativados para economizar tokens; se um projeto exigir outro plugin/skill, proponha ativar só durante o projeto (ou usar `.agents/skills.json` local para não afetar sessões paralelas).
- Adapte `CLAUDE_PLUGIN_ROOT` e comandos Bash/macOS para o caminho local da skill e PowerShell/ferramentas nativas.
