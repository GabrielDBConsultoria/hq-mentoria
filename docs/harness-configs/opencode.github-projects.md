# OpenCode — GitHub Projects

**Homologação:** pendente (provisionar secret + smoke).

## Secret nativo (prioridade)

OpenCode separa credenciais de **provider LLM** (`opencode auth` / SQLite) de variáveis de ambiente do **service** usadas por ferramentas de shell (`gh`).

1. Preferir injetar `GH_PROJECTS_TOKEN` no ambiente do processo/service **sem argv**:
   - systemd / supervisor `EnvironmentFile=` (mode `0600`), ou
   - secret store do host que exporta para o service antes do start, ou
   - env já presente no parent (Cloud/VPS) herdado pelo `opencode --standalone` / service.
2. **Evitar** `opencode service set env GH_PROJECTS_TOKEN <valor-literal>`: o valor entra em **argv**, histórico de shell e potencialmente `auth.log` / auditd (incidente VPS).
3. Não gravar o PAT em `opencode.json` / `opencode.jsonc` versionado.

Se a única API disponível for `service set env`, use um fluxo em que o valor **não** apareça na linha de comando (ex.: ler de fd/arquivo 0600 no script de bootstrap do host — fora do git). Documente o bootstrap na mesa; não versionar o arquivo do secret.

## Preferência

1. `gh project` + `scripts/validate-github-projects.sh`
2. MCP oficial só com token via env do service

## Smoke

```bash
[[ -n "${GH_PROJECTS_TOKEN:-}${GH_TOKEN:-}" ]] && echo token_env=SET || echo token_env=UNSET
gh project view 29 --owner GabrielDBConsultoria --format json >/dev/null && echo view=OK
./scripts/validate-github-projects.sh --read-only
```
