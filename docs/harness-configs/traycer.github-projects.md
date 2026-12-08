# Traycer — GitHub Projects

**Homologação:** pendente (mesmo contrato; fora do foco Orion desta expansão).

## Secret nativo (prioridade)

1. Env da sessão/worktree injetado pelo host Traycer / mesa (`GH_PROJECTS_TOKEN`).
2. Não depender do token GitHub App do editor.
3. Sem valor em argumentos, `.env` versionado ou handoff.

## Sessão

```bash
[[ -n "${GH_PROJECTS_TOKEN:-}${GH_TOKEN:-}" ]] && echo token_env=SET || echo token_env=UNSET
cd <worktree-da-frente>
gh project view 29 --owner GabrielDBConsultoria --format json >/dev/null && echo view=OK
./scripts/validate-github-projects.sh --read-only
```
