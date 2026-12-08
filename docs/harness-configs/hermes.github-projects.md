# Hermes — GitHub Projects

## Contrato

- Worker recebe `GH_PROJECTS_TOKEN` via secret store do Hermes (não no prompt).
- Preferir CLI: `gh project` + script `scripts/validate-github-projects.sh`.
- MCP oficial opcional se o runtime Hermes carregar MCP stdio.

## Checklist do worker

1. `gh auth status` (ou `GH_TOKEN` setado) com escopo project.
2. `gh project view 29 --owner GabrielDBConsultoria`.
3. Operações pedidas (item-add / item-edit) com IDs de `field-list`.
4. Evidência anexada à issue/handoff (sem token).

## Anti-padrões

- Pedir a Gabriel para “abrir o Project no browser” como substituto de API quando o secret existe.
- Usar REST Projects clássico (v1) — o piloto é Projects V2.
