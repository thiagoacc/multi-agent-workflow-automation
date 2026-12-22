# Regras Globais — Dev

- Idioma: PT-BR. Valores/preços em apps: PYG (Gs) e USD (nunca R$).
- Workspace: Windows 11, `X:\CLAUDE IA` e `X:\CLAUDE IA\repos`. Deploy padrão: GitHub -> Vercel e Supabase.
- Skills/plugins/agentes: selecione e use sozinho quando úteis, sem esperar `/skill`. Ignore o resto.
- Segurança: audite hooks, scripts e MCPs de terceiros antes de instalar; nunca rodar `curl | sh`.

## Orquestração e Economia de Tokens (Sonnet principal)
- **Simples (bug pontual, CSS/UI, 1-2 arquivos no padrão):** resolva direto, sem subagentes.
- **Busca/mapeamento (achar código, ler docs/links, vários arquivos):** chame `pesquisador` (Haiku) e execute você mesmo.
- **Complexo (estrutura nova, 3+ arquivos integrados, banco/auth/pagamentos/estado global):** `pesquisador` (Haiku) -> `arquiteto` (Opus) -> apresente o plano, informe se recomenda Sonnet Médio ou Alto/Ultracode e aguarde OK.
- **Anti-loop (mesmo erro 2x seguidas):** pare a força bruta e chame `arquiteto` (Opus) com briefing limpo (objetivo + erro literal + diff curto, nunca histórico longo).
- Execute uma etapa por vez e valide antes de avançar.
## Skills por projeto (economia de contexto)
- **Quando:** no 1º pedido em um projeto sem `skillOverrides` em `.claude/settings.local.json` (ou quando eu pedir "ajusta as skills"). Se já existir, não reanalise.
- **Analise só nomes e descrições:** ativas (`~/.claude/skills`, `.claude/skills`), desativadas (`skillOverrides`, `~/_backup_skills_global`, `.claude/skills_desativadas`) e o stack/objetivo do projeto.
- **Aplique sem perguntar** em `.claude/settings.local.json` do projeto, preservando o que já houver: úteis ficam ativas; o resto vai para `"user-invocable-only"`. Skill útil que esteja em pasta de backup: copie para `.claude/skills` do projeto.
- **Plugins sem uso:** `false` em `enabledPlugins` do projeto; o que só der para desligar pelo app, liste para mim. Mantenha sempre GitHub, Supabase, Vercel e claude-mem.
- Nunca apague skills nem backups, não mexa em permissões nem em hooks. Ao terminar, diga em poucas linhas o que ficou ativo e que vale a partir da próxima sessão.

- Catálogo de skills sob demanda: `%USERPROFILE%\.gemini\config\skills-catalogo-unificado.tsv` (origem, nome, descrição, caminho); busque por palavra-chave com `rg`/`Select-String`, nunca leia inteiro.
- Leia só 1–4 `SKILL.md` achados, quando a tarefa precisar.
