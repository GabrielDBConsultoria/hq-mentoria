# Evidência — validação R/W GitHub Projects (08/12/2026)

**Agente:** sem persona | **Harness:** Cursor | **Superfície:** Cloud Agent  
**Missão:** issue [#57](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57)  
**Piloto:** [Project #29 — HQ Mentoria — Execução](https://github.com/users/GabrielDBConsultoria/projects/29)  
**PR:** [#58](https://github.com/GabrielDBConsultoria/hq-mentoria/pull/58)

## Secret

| Checagem | Resultado |
|---|---|
| `GH_PROJECTS_TOKEN` | **SET** (injetado nesta sessão Cloud) |
| Prefixo (sem valor) | `ghp_` (classic PAT) |
| `CLOUD_AGENT_INJECTED_SECRET_NAMES` | contém `GH_PROJECTS_TOKEN` |
| Viewer com o token | `GabrielDBConsultoria` (User) |

Nenhum valor de token foi impresso ou commitado.

## Validação

Comando:

```bash
export GH_TOKEN="$GH_PROJECTS_TOKEN"
./scripts/validate-github-projects.sh \
  --owner GabrielDBConsultoria \
  --project 29 \
  --repo GabrielDBConsultoria/hq-mentoria \
  --issue 57
```

Log canônico: [`20261208T052822Z-github-projects-validation.md`](./20261208T052822Z-github-projects-validation.md)

| Passo | Resultado |
|---|---|
| View project #29 | OK — `HQ Mentoria — Execução` (`PVT_kwHOCOekUM4Bshxh`) |
| List fields | OK — 15 fields |
| List items | OK — 20 (limit) |
| Create draft | OK |
| Update Status | OK |
| Update Priority | OK |
| Add issue #57 | OK — `PVTI_lAHOCOekUM4BshxhzhPZOlI` |
| Delete draft | OK (após correção do flag `--yes`) |

**Resultado: PASS**

## Correção do script

A primeira execução R/W (timestamp `20261208T052802Z`) passou em leitura/escrita e falhou só no cleanup: `gh project item-delete` (CLI 2.103.0) **não** aceita `--yes`. O draft residual foi removido manualmente; o script foi corrigido e a reexecução passou limpa.

## Operações adicionais com o mesmo token

- Probe [#56](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/56) fechada (antes 403 com token App).
- Issue #57 no Project #29: Status → **In progress**, Priority → **P1**.
- Gate de governança: `READY_WRITE` (Project 29 + Issue #57), com ajuste local para URL de `origin` com `x-access-token` injetado pelo Cloud Agent.

## Critério de aceite da missão

1. Leitura Project #29 — **atendido**
2. Escrita reversível (draft + fields + delete) — **atendido**
3. Docs + configs por harness — **atendido** (PR #58)
4. Evidências — **atendido** (este arquivo + validation log)
