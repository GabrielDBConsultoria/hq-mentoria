# Antigravity CLI — GitHub Projects

**Homologação:** pendente (provisionar secret + smoke).

## Secret nativo (prioridade)

### Local (`agy`)

1. Exportar `GH_PROJECTS_TOKEN` (e opcionalmente `GH_TOKEN`) no ambiente do shell **antes** de `agy` — perfil do usuário, systemd user env, ou secret manager do host.
2. **Não** colocar o PAT em `.env` do repositório (o agente pode ler o workspace). Preferir env fora do project tree.
3. Endurecer permissões: negar `command(printenv)` / leitura de arquivos de credencial quando fizer sentido no modelo de permissions do Antigravity.

### Remote Agents

1. **Environment variables** em Settings → Environment (global ou do projeto): `GH_PROJECTS_TOKEN`.  
   Necessário porque `gh` lê o token do ambiente do processo.
2. **Network secrets** sozinhas **não** bastam para `gh project` (CLI/GraphQL no container precisa da var).
3. **Não** hardcodar secrets em `.agents/environment.json` nem no setup script.

## Preferência

`gh project` + `scripts/validate-github-projects.sh` na worktree. MCP opcional com o mesmo env.

## Smoke

```bash
[[ -n "${GH_PROJECTS_TOKEN:-}${GH_TOKEN:-}" ]] && echo token_env=SET || echo token_env=UNSET
gh project view 29 --owner GabrielDBConsultoria --format json >/dev/null && echo view=OK
./scripts/validate-github-projects.sh --read-only
```
