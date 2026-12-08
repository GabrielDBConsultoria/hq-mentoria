# Codex — GitHub Projects

**Homologação:** pendente (provisionar secret + smoke).

## Secret nativo (prioridade)

1. **Não** gravar PAT em `~/.codex/config.toml` nem em `.codex/config.toml` do repo. Codex trata secrets via **nome** de variável (`env_key`), não via valor no TOML.
2. Provisionar `GH_PROJECTS_TOKEN` no store/ambiente que alimenta o processo Codex (CI secrets, systemd `EnvironmentFile`, perfil do host, secrets do runtime Codex Cloud quando existir).
3. Garantir que o shell tool **receba** as variáveis. Em `shell_environment_policy`, nomes com `TOKEN`/`SECRET`/`KEY` podem ser filtrados conforme a política. Restaure explicitamente sem colocar o valor no TOML:

```toml
# ~/.codex/config.toml — só nomes / política; NUNCA o valor do PAT
[shell_environment_policy]
inherit = "all"
# Se excludes padrão removerem *TOKEN*, force a passagem do nome já existente no ambiente pai:
# (o valor continua vindo só do ambiente do processo — não do arquivo)
ignore_default_excludes = true
```

Ou, se a política for restritiva, use `include_only` / filtros para manter `GH_PROJECTS_TOKEN` e `GH_TOKEN` herdados do pai.

O connector `chatgpt-codex-connector` (GitHub App) **não** cobre Projects — mesmo 403 `Resource not accessible by integration`.

## Preferência

1. `gh project` + `scripts/validate-github-projects.sh`
2. MCP oficial local com `--toolsets default,projects` se o harness carregar MCP **e** o token estiver só em env

## Smoke

```bash
[[ -n "${GH_PROJECTS_TOKEN:-}${GH_TOKEN:-}" ]] && echo token_env=SET || echo token_env=UNSET
gh project view 29 --owner GabrielDBConsultoria --format json >/dev/null && echo view=OK
./scripts/validate-github-projects.sh --read-only
```
