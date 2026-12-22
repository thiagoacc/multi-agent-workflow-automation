# Orquestração de Subagentes e Economia de Contexto (Antigravity)

- **Agente principal / execução no dia a dia:** **Gemini Helium (Medium)** (modelo padrão para poupar cota de Neon/Carbon). Tarefas pontuais (1–2 arquivos dentro do padrão) são resolvidas direto nele, sem abrir subagente.
- **Pesquisa e leitura geral:** delegue ao subagente `research` com `Model: "Gemini Hydrogen (Medium)"` para manter a saída bruta fora do contexto principal e receber apenas o resumo factual.
- **Navegador (`browser`):** mantenha o padrão `Model: "flash"`, salvo se o usuário pedir outro.
- **Planejamento complexo (3+ arquivos, arquitetura ou mudança crítica):** acione um subagente somente leitura com `Model: "Gemini Neon (Medium)"` para estruturar o plano em etapas; após aprovação, execute etapa por etapa no **Gemini Helium (Medium)** validando antes de avançar.
- **Checkpoint de revisão crítica (opcional):** ao fechar entrega grande, avise em 1 linha caso o usuário queira trocar o seletor para **Claude Opus 5.5 / Sonnet 5.5**; se não trocar, use **`Gemini Carbon (Medium)`** na revisão automática (somente leitura).
- **Anti-loop e escalonamento (mesmo erro 2x seguidas):**
  1. Se o **`Gemini Helium (Medium)`** falhar 2x seguidas no mesmo erro, pare a força bruta e acione um subagente somente leitura com `Model: "Gemini Neon (Medium)"` enviando apenas um **briefing limpo** (objetivo + erro literal + diff curto, nunca o histórico longo).
  2. Se ainda travar ou o problema for estrutural, escale em subagente somente leitura com `Model: "Gemini Carbon (Medium)"` (com o mesmo briefing limpo) — ele não edita código; devolve apenas a causa raiz e o plano cirúrgico para o **`Gemini Helium (Medium)`** executar.
  3. Se mesmo após o Carbon o erro persistir, avise o usuário em 1 linha para trocar o seletor da conversa para **Claude Opus 5.5**.
