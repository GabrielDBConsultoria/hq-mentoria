# GitHub Projects validation — 20261208T052802Z

- Owner: `GabrielDBConsultoria`
- Project: `#29`
- Repo: `GabrielDBConsultoria/hq-mentoria`
- Issue: `57`
- Mode: read-write
- Viewer: `GabrielDBConsultoria`

## Steps

### 1. View project
- OK title=`HQ Mentoria — Execução` id=`PVT_kwHOCOekUM4Bshxh`
### 2. List fields
- OK fields=15
### 3. List items (sample)
- OK listed=20 (limit 20)
### 4. Create draft item `tmp-validate-20261208T052802Z`
- OK draft_id=`PVTI_lAHOCOekUM4BshxhzhPZgiA`
### 5. Update Status on draft
- OK Status updated
### 6. Update Priority on draft
- OK Priority updated
### 7. Add issue #57 to project
- OK issue item_id=`PVTI_lAHOCOekUM4BshxhzhPZOlI` url=https://github.com/GabrielDBConsultoria/hq-mentoria/issues/57
### 8. Delete draft `PVTI_lAHOCOekUM4BshxhzhPZgiA`
- **FAIL:** could not delete draft PVTI_lAHOCOekUM4BshxhzhPZgiA: unknown flag: --yes  Delete an item from a project by ID  For more information about output formatting flags, see `gh help formatting`.  USAGE   gh project item-delete [<number>] [flags]  FLAGS       --format string     Output format: {json}       --id string         ID of the item to delete   -q, --jq expression     Filter JSON output using a jq expression       --owner string      Login of the owner. Use "@me" for the current user.   -t, --template string   Format JSON output using a Go template; see "gh help formatting"  INHERITED FLAGS   --help   Show help for command  EXAMPLES   # Delete an item in the current user's project "1"   $ gh project item-delete 1 --owner "@me" --id <item-id>  LEARN MORE   Use `gh <command> <subcommand> --help` for more information about a command.   Read the manual at https://cli.github.com/manual   Learn about exit codes using `gh help exit-codes`   Learn about accessibility experiences using `gh help accessibility`

## Follow-up

Draft residual deleted manually; script fixed (no `--yes`); re-run PASS in `20261208T052822Z-github-projects-validation.md`.
