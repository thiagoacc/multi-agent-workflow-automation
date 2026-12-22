Execute esta tarefa usando obrigatoriamente a esteira em 3 etapas, sem pular nenhuma fase:

Tarefa: $ARGUMENTS

### Etapa 1 — Levantamento (Haiku)
Acione o subagente `pesquisador` para mapear os arquivos envolvidos, ler eventuais links/documentações citados e levantar o estado atual do código.

### Etapa 2 — Arquitetura (Opus)
Acione o subagente `arquiteto` passando apenas:
- O objetivo exato da tarefa;
- O dossiê factual devolvido pelo `pesquisador`;
- Mensagens de erro literais ou restrições críticas (se houver).

### Etapa 3 — Validação e Execução (Você / Sonnet)
1. Mostre um resumo curto do plano do `arquiteto` (etapas, arquivos afetados, riscos e a recomendação de esforço: manter no Médio ou subir para Alto/Ultracode) e aguarde meu "OK" antes de editar qualquer arquivo.
2. Após o "OK", execute uma etapa por vez, testando cada uma antes de seguir.
3. Se o mesmo erro acontecer 2 vezes seguidas, pare e consulte o `arquiteto` novamente levando apenas o erro literal e o trecho alterado.
