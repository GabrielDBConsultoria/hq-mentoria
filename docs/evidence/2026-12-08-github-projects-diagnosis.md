# Evidência — diagnóstico GitHub Projects (08/12/2026)

**Agente:** sem persona | **Harness:** Cursor | **Superfície:** Cloud Agent  
**Missão:** issue [#57](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57)  
**Piloto:** [Project #29 — HQ Mentoria — Execução](https://github.com/users/GabrielDBConsultoria/projects/29)

## Fatos verificados

1. Autenticação da sessão: `viewer.login = cursor[bot]` (token installation `ghs_`).
2. `gh project view 29 --owner GabrielDBConsultoria` → `Could not resolve to a ProjectV2 with the number 29`.
3. `gh project view 22` → mesmo erro (não é ausência só do #29).
4. GraphQL `user(login: GabrielDBConsultoria).projectsV2` → `nodes: []`.
5. MCP oficial `github-mcp-server` v2.3.0 com `--toolsets projects` expõe `projects_list`, `projects_get`, `projects_write`.
6. `projects_get` method `get_project` owner `GabrielDBConsultoria` number `29` →  
   `403 Resource not accessible by integration` em `GET /users/GabrielDBConsultoria/projectsV2/29`.
7. `list-scopes --toolsets projects` declara: `read:project` / `project`.
8. Namespace MCP `cursor-github` desta sessão **não** lista tools de Projects.
9. `gh issue create` funcionou (#56 probe acidental; #57 missão).  
   `gh issue comment` / `gh issue close` → `403 Resource not accessible by integration`.
10. Notion confirma existência e configuração do Project #29 (Kai, 20/11/2026): Status (6), Priority P0–P2, Iteration 2 dias, vistas board/backlog/Human Action.

## Inferências

- O bloqueio é de **autorização do token App**, não de bug do `gh` nem do MCP oficial.
- Harnesses cloud que herdam GitHub App connectors (Cursor, Codex Connector) repetirão o mesmo 403 até receberem PAT/App com Projects.
- Issue `projectItems` vazia via GraphQL com o App token **não prova** que o item não está no Project — a associação pode ser invisível sem permissão Projects.

## Bloqueio humano (único)

Provisionar secret `GH_PROJECTS_TOKEN`:

- Classic PAT: scopes `repo` + `project`, **ou**
- Fine-grained: acesso aos repos da mesa + **Projects Read and write** no user `GabrielDBConsultoria`.

Depois, no harness:

```bash
export GH_TOKEN="$GH_PROJECTS_TOKEN"
./scripts/validate-github-projects.sh --issue 57
```

E fechar/apagar a issue probe [#56](https://github.com/GabrielDBConsultoria/hq-mentoria/issues/56) (create OK, close 403 para este token).

## O que esta entrega já resolve

- Causa raiz documentada com evidências.
- Runbook nativo (`gh` → MCP → GraphQL).
- Config reutilizável por harness.
- Script de validação R/W reversível pronto para o secret.

## O que falta para o critério de aceite pleno

- Secret disponível neste (ou próximo) ambiente.
- Execução PASS do script (leitura + draft write + cleanup + associação da #57 ao #29).
