# Evidência — expansão multi-harness (docs)

**Agente:** sem persona | **Harness:** Cursor | **Superfície:** Cloud Agent  
**Missão:** [#57](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57)  
**Orion:** piloto funcional aprovado; Delivery + Economy Mode — expansão documental.

## Escopo desta entrega

Documentar secrets **nativos** e smoke para:

- Claude Code
- Codex
- Antigravity CLI
- OpenCode
- Hermes

Sem executar provisionamento nos outros runtimes nesta sessão (Economy Mode). Sem merge.

## Homologação

| Harness | R/W #29 |
|---|---|
| Cursor Cloud | Homologado (evidência `2026-12-08-github-projects-rw-pass.md`) |
| Demais listados | Pendente de secret no store nativo + smoke |

Fonte da matriz: `docs/harness-configs/README.md`.

## Segurança

Reforçado: sem token em argv, logs, git ou conversas (contexto: incidente PAT em `auth.log` na VPS).  
Allowlist Claude Code: removido bloco `env` enganoso (`${GH_PROJECTS_TOKEN}` não é expandido pelo Claude Code).
