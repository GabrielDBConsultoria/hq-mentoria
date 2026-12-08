# Harnesses × GitHub Projects — matriz de homologação

Contrato canônico: [`docs/github-projects-integration.md`](../github-projects-integration.md).  
Piloto: [Project #29](https://github.com/users/GabrielDBConsultoria/projects/29). Secret: nome `GH_PROJECTS_TOKEN` (valor nunca versionado).

## Status (08/12/2026)

| Harness | Config | Secret nativo (preferido) | Homologação R/W #29 |
|---|---|---|---|
| **Cursor Cloud Agent** | `cursor-mcp.github-projects.json` | Secrets do Environment Cloud (`GH_PROJECTS_TOKEN` injetado) | **Homologado** — evidência `docs/evidence/2026-12-08-github-projects-rw-pass.md` |
| Claude Code | `claude-code.github-projects.md` + `claude-code.settings.allowlist.json` | Env do processo / Cloud Environment secrets / `settings.local.json` **sem** valor commitado | **Pendente** — provisionar + smoke |
| Codex | `codex.github-projects.md` | Env do host + `shell_environment_policy` (não gravar valor em `config.toml`) | **Pendente** |
| Antigravity CLI | `antigravity.github-projects.md` | Env do shell; Remote: Environment variables (não Network secrets para `gh`) | **Pendente** |
| OpenCode | `opencode.github-projects.md` | Env do service/processo **sem** valor em argv | **Pendente** |
| Hermes | `hermes.github-projects.md` | Secret store / env do worker Hermes | **Pendente** |
| Traycer | `traycer.github-projects.md` | Env da sessão/worktree | **Pendente** (fora da lista Orion desta expansão; mesmo contrato) |

**Homologado** = secret confirmado no runtime + `scripts/validate-github-projects.sh` PASS no #29.  
**Pendente** = runbook/config prontos; falta provisionar secret no store nativo e repetir o smoke naquele harness.

## Regras anti-exposição (obrigatórias)

Incidente recente: PAT apareceu em `auth.log` da VPS. Evitar recorrência:

1. **Nunca** passar o valor do token em argumentos de comando (`cmd KEY value`), URLs, flags `-H "Authorization: …"`, ou prompts Discord/Slack.
2. **Nunca** `echo` / `printenv` / `set` do valor; só checagem de presença (`[[ -n "${GH_PROJECTS_TOKEN:-}" ]] && echo SET`).
3. **Nunca** gravar o valor em arquivos versionados, issues, PRs, evidências ou conversas.
4. Preferir UI/store nativo do harness, `EnvironmentFile` systemd (mode `0600`), ou injeção do Cloud — não colar PAT no histórico de shell.
5. Ferramenta: `gh` lê `GH_TOKEN`/`GITHUB_TOKEN` do ambiente; o script do repo mapeia `GH_PROJECTS_TOKEN` → `GH_TOKEN` se necessário.

## Smoke comum (após provisionar)

```bash
# presença apenas — sem imprimir valor
[[ -n "${GH_PROJECTS_TOKEN:-}" ]] && echo GH_PROJECTS_TOKEN=SET || echo GH_PROJECTS_TOKEN=UNSET
./scripts/validate-github-projects.sh --read-only
# R/W controlado (draft + cleanup), com issue da sessão se aplicável:
# ./scripts/validate-github-projects.sh --issue <n>
```
