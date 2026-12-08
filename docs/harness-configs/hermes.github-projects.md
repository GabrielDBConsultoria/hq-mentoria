# Hermes — GitHub Projects

**Homologação:** pendente (provisionar secret + smoke no worker).

## Secret nativo (prioridade)

1. Provisionar `GH_PROJECTS_TOKEN` no **secret store / configuração de secrets do Hermes** (ou do host que sobe o worker), de modo que o worker receba a variável no ambiente do processo.
2. **Não** enviar o PAT pelo Discord, painel de chat, prompt do agente ou mensagem de handoff.
3. **Não** passar o valor como argumento de CLI no entrypoint do container/worker.
4. Rotação: trocar o secret no store; reiniciar worker; smoke `--read-only`.

## Contrato operacional

- Preferir CLI: `gh project` + `scripts/validate-github-projects.sh`.
- MCP oficial opcional se o runtime Hermes carregar MCP stdio com o mesmo env.
- Evidência na issue/handoff: só presença (`SET`/`UNSET`) e resultado PASS/FAIL — sem valor.

## Checklist do worker

1. Presença: `GH_PROJECTS_TOKEN` ou `GH_TOKEN` SET (sem imprimir valor).
2. `gh project view 29 --owner GabrielDBConsultoria`.
3. Operações pedidas (`item-add` / `item-edit`) com IDs de `field-list`.
4. Cleanup de drafts de teste.

## Anti-padrões

- Pedir a Gabriel para “abrir o Project no browser” como substituto de API quando o secret existe.
- Usar REST Projects clássico (v1) — o piloto é Projects V2.
- Colar PAT em canal Discord / issue / log de sessão.
