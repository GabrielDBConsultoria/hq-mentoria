# Integração harnesses × GitHub Projects V2

Runbook canônico para leitura e escrita em GitHub Projects (Projects V2), com piloto no [Project #29 — HQ Mentoria — Execução](https://github.com/users/GabrielDBConsultoria/projects/29).

## Diagnóstico (Cursor Cloud, 08/12/2026)

| Camada | Resultado | Evidência |
|---|---|---|
| Identidade | `cursor[bot]` via token `ghs_` (GitHub App installation) | GraphQL `viewer.login` |
| `gh project view 29` | Falha | `Could not resolve to a ProjectV2 with the number 29` |
| GraphQL `user.projectsV2` | Lista vazia | Owner `GabrielDBConsultoria` |
| MCP oficial `projects_get` | **403** | `Resource not accessible by integration` em `GET /users/.../projectsV2/29` |
| MCP Cursor `cursor-github` | Sem tools de Projects | Catálogo do namespace |
| Issues | Create OK; comment/close **403** | Issues #56 (probe) e #57 (missão) |

**Causa raiz:** tokens de GitHub App de instalação (Cursor Cloud Agent, Codex Connector e similares) **não têm permissão Projects** no user owner. Projects V2 privados do user exigem escopo OAuth `project` / `read:project` (PAT) ou App com permission `Projects` + autorização no user — o token padrão dos harnesses cloud não atende.

**Não é** falha do `gh project`, nem ausência do toolset no MCP oficial: ambos funcionam quando o token tem escopo Projects. O MCP oficial até filtra tools por scope (`list-scopes` exige `read:project` / `project`).

## Solução nativa (prioridade)

Ordem preferida:

1. **GitHub CLI (`gh project`)** — nativo, estável, scriptável.
2. **GitHub MCP Server oficial** (`github/github-mcp-server`) com toolset `projects`.
3. **GraphQL ProjectsV2** — fallback pontual (mesmas permissões).

Evitar wrappers customizados enquanto `gh` + MCP cobrirem o fluxo.

### Credencial mínima

Escolher **uma**:

| Tipo | Escopos / permissões | Uso |
|---|---|---|
| Classic PAT | `repo` + `project` (escrita) ou `read:project` (só leitura) | Local, VPS, secrets de harness |
| Fine-grained PAT | Repository access aos repos da mesa + **Projects** Read/Write no user `GabrielDBConsultoria` | Preferível para least privilege |
| GitHub App | Permission **Projects** (R/W) + instalação/autorização no user | Só se o harness usar App própria |

Nome sugerido do secret (todos os harnesses): `GH_PROJECTS_TOKEN`.

### Segurança do secret (anti-exposição)

Incidente recente: PAT vazou em `auth.log` da VPS. Regras:

- Provisionar só via **store/UI nativa** do harness ou `EnvironmentFile` `0600` — nunca colar o valor em argv, issue, PR, Discord ou evidência.
- Checagem: presença/ausência do **nome** da variável; nunca imprimir o valor.
- Não versionar o valor. Não reutilizar PATs com escopos além de `repo` + `project`.
- Detalhe por harness: [`docs/harness-configs/README.md`](./harness-configs/README.md).

### Variável de ambiente

No runtime (já injetado pelo store nativo):

```bash
# Só se GH_TOKEN ainda não estiver setado pelo ambiente:
export GH_TOKEN="${GH_PROJECTS_TOKEN}"
# MCP local (stdio), se usado:
export GITHUB_PERSONAL_ACCESS_TOKEN="${GH_PROJECTS_TOKEN}"
```

`gh` lê `GH_TOKEN` / `GITHUB_TOKEN`. O MCP oficial lê `GITHUB_PERSONAL_ACCESS_TOKEN`.  
O script `validate-github-projects.sh` faz o map `GH_PROJECTS_TOKEN` → `GH_TOKEN` quando necessário.

## Validação controlada (reversível)

Script: [`scripts/validate-github-projects.sh`](../scripts/validate-github-projects.sh).

```bash
export GH_TOKEN="$GH_PROJECTS_TOKEN"
./scripts/validate-github-projects.sh \
  --owner GabrielDBConsultoria \
  --project 29 \
  --repo GabrielDBConsultoria/hq-mentoria \
  --issue 57
```

O script, em modo padrão:

1. Lista o project e os fields.
2. Cria um **draft issue** temporário no Project.
3. Atualiza Status (e Priority se existir) no draft.
4. Associa a issue informada (se ainda não estiver).
5. Remove o draft (`item-delete`).
6. Grava evidência em `docs/evidence/` (sem tokens).

Flags:

- `--read-only` — só leitura.
- `--skip-issue-add` — não associa issue.
- `--keep-draft` — não apaga o draft (debug).

## Operações de referência (`gh`)

```bash
OWNER=GabrielDBConsultoria
PROJECT=29

gh project view "$PROJECT" --owner "$OWNER" --format json
gh project field-list "$PROJECT" --owner "$OWNER" --format json
gh project item-list "$PROJECT" --owner "$OWNER" --limit 50 --format json

# Draft
DRAFT_ID=$(gh project item-create "$PROJECT" --owner "$OWNER" \
  --title "tmp-validate-$(date -u +%Y%m%dT%H%M%SZ)" \
  --format json --jq '.id')

# Add issue existente
gh project item-add "$PROJECT" --owner "$OWNER" \
  --url "https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57"

# Edit field (Status) — IDs vêm de field-list
gh project item-edit --id "$ITEM_ID" --project-id "$PROJECT_NODE_ID" \
  --field-id "$STATUS_FIELD_ID" --single-select-option-id "$OPTION_ID"

# Cleanup draft (sem --yes: o flag não existe no gh project item-delete)
gh project item-delete "$PROJECT" --owner "$OWNER" --id "$DRAFT_ID"
```

## MCP oficial (toolset `projects`)

Tools: `projects_list`, `projects_get`, `projects_write` (v2.3+).

Scopes: `read:project` (get/list), `project` (write).

### Remote (OAuth / Copilot)

```json
{
  "mcpServers": {
    "github-projects": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "X-MCP-Toolsets": "default,projects"
      }
    }
  }
}
```

Ou URL dedicada: `https://api.githubcopilot.com/mcp/x/projects`.

### Local (stdio + PAT)

```json
{
  "mcpServers": {
    "github-projects": {
      "command": "github-mcp-server",
      "args": ["stdio", "--toolsets", "default,projects"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "${GH_PROJECTS_TOKEN}"
      }
    }
  }
}
```

Binary: [github/github-mcp-server releases](https://github.com/github/github-mcp-server/releases).

## Config por harness

Índice e **matriz homologado vs pendente:** [`docs/harness-configs/README.md`](./harness-configs/README.md).

| Harness | Arquivo | Secret nativo | Homologação #29 |
|---|---|---|---|
| Cursor Cloud | `cursor-mcp.github-projects.json` | Environment secrets Cloud | **Homologado** (R/W PASS) |
| Claude Code | `claude-code.github-projects.md` + allowlist JSON | Cloud/host env; sem PAT em settings commitados | Pendente |
| Codex | `codex.github-projects.md` | Env do host + `shell_environment_policy` | Pendente |
| Antigravity CLI | `antigravity.github-projects.md` | Shell/Remote Environment variables | Pendente |
| OpenCode | `opencode.github-projects.md` | Env do service **sem** valor em argv | Pendente |
| Hermes | `hermes.github-projects.md` | Secret store / env do worker | Pendente |
| Traycer | `traycer.github-projects.md` | Env da sessão | Pendente |

## Permissões GitHub App (referência)

Se no futuro um App próprio do HQ for usada:

- **Projects: Read and write** (account/user projects).
- Repos da mesa: Contents/Issues/PRs conforme necessário.
- Não conceder Admin org/user sem necessidade.

Enquanto Apps de terceiros (Cursor, Codex Connector) não expuserem Projects, o caminho suportado é **PAT dedicado** via secret.

## Critério de aceite

### Piloto (Cursor Cloud × Project #29) — aprovado Orion

- [x] Leitura: `gh project view/field-list/item-list` no #29.
- [x] Escrita: draft create → field update → delete.
- [x] Issue da missão associada ao #29.
- [x] Sem credenciais em git; evidências só com metadados.
- [x] Evidência: [`docs/evidence/2026-12-08-github-projects-rw-pass.md`](./evidence/2026-12-08-github-projects-rw-pass.md).

### Expansão multi-harness (docs)

- [x] Contrato + secrets nativos documentados: Claude Code, Codex, Antigravity CLI, OpenCode, Hermes.
- [x] Matriz **homologado vs pendente** em [`harness-configs/README.md`](./harness-configs/README.md).
- [ ] Smoke R/W em cada harness pendente (bloqueado em provisionamento do secret no store nativo de cada um).

## Relacionados

- Missão: issue [#57](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57)
- Project piloto: [#29](https://github.com/users/GabrielDBConsultoria/projects/29)
- Histórico Mentoria: [#22](https://github.com/users/GabrielDBConsultoria/projects/22)
- Diagnóstico (App token 403): [`docs/evidence/2026-12-08-github-projects-diagnosis.md`](./evidence/2026-12-08-github-projects-diagnosis.md)
- Validação R/W (PAT): [`docs/evidence/2026-12-08-github-projects-rw-pass.md`](./evidence/2026-12-08-github-projects-rw-pass.md)
