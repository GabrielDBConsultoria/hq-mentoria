# Codex — GitHub Projects

## Auth

1. Create fine-grained PAT (ou classic `repo` + `project`) no user `GabrielDBConsultoria`.
2. Expor como secret do ambiente Codex: `GH_PROJECTS_TOKEN`.
3. No shell da sessão:

```bash
export GH_TOKEN="$GH_PROJECTS_TOKEN"
export GITHUB_PERSONAL_ACCESS_TOKEN="$GH_PROJECTS_TOKEN"
```

O connector `chatgpt-codex-connector` (GitHub App) **não** cobre Projects — mesmo bloqueio `Resource not accessible by integration`.

## Preferência

1. `gh project` (validar com `scripts/validate-github-projects.sh`)
2. MCP oficial local com `--toolsets default,projects` se o harness carregar MCP

## Smoke

```bash
gh project view 29 --owner GabrielDBConsultoria
./scripts/validate-github-projects.sh --issue 57
```
