# Claude Code — GitHub Projects

**Homologação:** pendente (provisionar secret + smoke).  
**Allowlist versionável:** [`claude-code.settings.allowlist.json`](./claude-code.settings.allowlist.json).

## Secret nativo (prioridade)

1. **Claude Code Cloud Environments** — adicionar variável de ambiente/secret `GH_PROJECTS_TOKEN` na UI do environment (não no setup script versionado). O proxy GitHub padrão **não** cobre Projects V2; use o PAT dedicado.
2. **Host / VPS** — injetar via systemd `EnvironmentFile=` (mode `0600`) ou secret manager do host → processo `claude`. Não colocar o valor em unit files versionados.
3. **Máquina local** — exportar no ambiente do usuário **antes** de iniciar o Claude Code. Alternativa: `~/.claude/settings.json` ou `.claude/settings.local.json` com bloco `env` — **somente se o arquivo não for commitado**; preferir referência já resolvida pelo OS, não PAT em plaintext no repo.

Claude Code copia `env` dos settings **literalmente** (sem expansão de `$VAR`). Não use `"GH_TOKEN": "${GH_PROJECTS_TOKEN}"` nos JSON versionados — isso grava a string literal e falha.

O scrub de subprocessos do Claude Code **preserva** `GH_TOKEN` / `GITHUB_TOKEN` para o `gh` continuar funcionando.

## Config versionável (sem segredo)

Mesclar `permissions.allow` de `claude-code.settings.allowlist.json` em `.claude/settings.json` (ou allowlist do usuário). Manter `git push` / merge de PR em ask|deny.

## Preferência de ferramenta

1. `gh project` + `scripts/validate-github-projects.sh`
2. MCP oficial `github-mcp-server` com `--toolsets default,projects` só se o runtime carregar MCP stdio **e** `GITHUB_PERSONAL_ACCESS_TOKEN` vier do mesmo secret store (não de argv).

## Smoke

```bash
[[ -n "${GH_PROJECTS_TOKEN:-}${GH_TOKEN:-}" ]] && echo token_env=SET || echo token_env=UNSET
gh project view 29 --owner GabrielDBConsultoria --format json >/dev/null && echo view=OK
./scripts/validate-github-projects.sh --read-only
```
