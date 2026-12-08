# Traycer — GitHub Projects

## Contrato

- Secret: `GH_PROJECTS_TOKEN` (PAT com Projects R/W no user owner).
- Ferramenta: `gh project` na worktree da mesa.
- Validação: `scripts/validate-github-projects.sh`.

## Sessão

```bash
export GH_TOKEN="$GH_PROJECTS_TOKEN"
cd <worktree-da-frente>
gh project view 29 --owner GabrielDBConsultoria
./scripts/validate-github-projects.sh --read-only
```

Não depender do token do GitHub App do editor/host. Projects privados do user exigem PAT (ou App com permission Projects autorizada no user).
