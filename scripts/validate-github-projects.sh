#!/usr/bin/env bash
# Validate GitHub Projects V2 read/write with reversible draft item.
# Requires: gh CLI + token with project scope (GH_TOKEN / GH_PROJECTS_TOKEN).
set -euo pipefail

OWNER="GabrielDBConsultoria"
PROJECT="29"
REPO="GabrielDBConsultoria/hq-mentoria"
ISSUE=""
READ_ONLY=0
SKIP_ISSUE_ADD=0
KEEP_DRAFT=0
EVIDENCE_DIR="docs/evidence"

usage() {
  cat <<'USAGE'
Usage: validate-github-projects.sh [options]

  --owner LOGIN           Project owner (default: GabrielDBConsultoria)
  --project N             Project number (default: 29)
  --repo OWNER/NAME       Repo for issue association
  --issue N               Issue number to add to the project
  --read-only             Only list project/fields/items
  --skip-issue-add        Do not add --issue to the project
  --keep-draft            Keep temporary draft item
  --evidence-dir PATH     Where to write the evidence markdown
  -h, --help              Show help
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --owner) OWNER="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    --repo) REPO="$2"; shift 2 ;;
    --issue) ISSUE="$2"; shift 2 ;;
    --read-only) READ_ONLY=1; shift ;;
    --skip-issue-add) SKIP_ISSUE_ADD=1; shift ;;
    --keep-draft) KEEP_DRAFT=1; shift ;;
    --evidence-dir) EVIDENCE_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ -n "${GH_PROJECTS_TOKEN:-}" && -z "${GH_TOKEN:-}" && -z "${GITHUB_TOKEN:-}" ]]; then
  export GH_TOKEN="$GH_PROJECTS_TOKEN"
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: gh CLI not found" >&2
  exit 1
fi

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$EVIDENCE_DIR"
EVIDENCE_FILE="${EVIDENCE_DIR}/${STAMP}-github-projects-validation.md"
TMP_JSON="$(mktemp)"
trap 'rm -f "$TMP_JSON"' EXIT

log() { printf '%s\n' "$*" | tee -a "$EVIDENCE_FILE" >/dev/null; echo "$*"; }

{
  echo "# GitHub Projects validation — ${STAMP}"
  echo
  echo "- Owner: \`${OWNER}\`"
  echo "- Project: \`#${PROJECT}\`"
  echo "- Repo: \`${REPO}\`"
  echo "- Issue: \`${ISSUE:-none}\`"
  echo "- Mode: $([[ $READ_ONLY -eq 1 ]] && echo read-only || echo read-write)"
  echo "- Viewer: \`$(gh api graphql -f query='query { viewer { login } }' --jq '.data.viewer.login' 2>/dev/null || echo unknown)\`"
  echo
  echo "## Steps"
  echo
} > "$EVIDENCE_FILE"

fail() {
  log "- **FAIL:** $*"
  echo "FAIL: $*" >&2
  exit 1
}

log "### 1. View project"
if ! gh project view "$PROJECT" --owner "$OWNER" --format json >"$TMP_JSON" 2>"${TMP_JSON}.err"; then
  fail "cannot view project #${PROJECT}: $(tr '\n' ' ' <"${TMP_JSON}.err")"
fi
PROJECT_TITLE="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("title",""))' "$TMP_JSON")"
PROJECT_ID="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("id",""))' "$TMP_JSON")"
log "- OK title=\`${PROJECT_TITLE}\` id=\`${PROJECT_ID}\`"

log "### 2. List fields"
if ! gh project field-list "$PROJECT" --owner "$OWNER" --format json >"$TMP_JSON" 2>"${TMP_JSON}.err"; then
  fail "cannot list fields: $(tr '\n' ' ' <"${TMP_JSON}.err")"
fi
FIELD_COUNT="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(len(d.get("fields", d if isinstance(d,list) else [])))' "$TMP_JSON")"
log "- OK fields=${FIELD_COUNT}"
cp "$TMP_JSON" "${EVIDENCE_DIR}/${STAMP}-fields.json"

# Resolve Status field + first option if present
STATUS_FIELD_ID=""
STATUS_OPTION_ID=""
PRIORITY_FIELD_ID=""
PRIORITY_OPTION_ID=""
eval "$(python3 - "$TMP_JSON" <<'PY'
import json,sys
raw=json.load(open(sys.argv[1]))
fields=raw.get("fields", raw if isinstance(raw,list) else [])
def pick(name):
    for f in fields:
        if str(f.get("name","")).lower()==name.lower():
            opts=f.get("options") or []
            oid=opts[0]["id"] if opts else ""
            return f.get("id",""), oid
    return "",""
sf,so=pick("Status")
pf,po=pick("Priority")
print(f'STATUS_FIELD_ID="{sf}"')
print(f'STATUS_OPTION_ID="{so}"')
print(f'PRIORITY_FIELD_ID="{pf}"')
print(f'PRIORITY_OPTION_ID="{po}"')
PY
)"

log "### 3. List items (sample)"
if ! gh project item-list "$PROJECT" --owner "$OWNER" --limit 20 --format json >"$TMP_JSON" 2>"${TMP_JSON}.err"; then
  fail "cannot list items: $(tr '\n' ' ' <"${TMP_JSON}.err")"
fi
ITEM_COUNT="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(len(d.get("items", d if isinstance(d,list) else [])))' "$TMP_JSON")"
log "- OK listed=${ITEM_COUNT} (limit 20)"

if [[ "$READ_ONLY" -eq 1 ]]; then
  log "### 4. Read-only mode — skipping writes"
  log
  log "## Result: PASS (read-only)"
  exit 0
fi

DRAFT_TITLE="tmp-validate-${STAMP}"
log "### 4. Create draft item \`${DRAFT_TITLE}\`"
if ! gh project item-create "$PROJECT" --owner "$OWNER" --title "$DRAFT_TITLE" --format json >"$TMP_JSON" 2>"${TMP_JSON}.err"; then
  fail "cannot create draft: $(tr '\n' ' ' <"${TMP_JSON}.err")"
fi
DRAFT_ID="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("id",""))' "$TMP_JSON")"
[[ -n "$DRAFT_ID" ]] || fail "draft id empty"
log "- OK draft_id=\`${DRAFT_ID}\`"

if [[ -n "$STATUS_FIELD_ID" && -n "$STATUS_OPTION_ID" && -n "$PROJECT_ID" ]]; then
  log "### 5. Update Status on draft"
  if gh project item-edit --id "$DRAFT_ID" --project-id "$PROJECT_ID" \
      --field-id "$STATUS_FIELD_ID" --single-select-option-id "$STATUS_OPTION_ID" >/dev/null 2>"${TMP_JSON}.err"; then
    log "- OK Status updated"
  else
    log "- WARN Status update failed: $(tr '\n' ' ' <"${TMP_JSON}.err")"
  fi
else
  log "### 5. Skip Status update (field/option/project id missing)"
fi

if [[ -n "$PRIORITY_FIELD_ID" && -n "$PRIORITY_OPTION_ID" && -n "$PROJECT_ID" ]]; then
  log "### 6. Update Priority on draft"
  if gh project item-edit --id "$DRAFT_ID" --project-id "$PROJECT_ID" \
      --field-id "$PRIORITY_FIELD_ID" --single-select-option-id "$PRIORITY_OPTION_ID" >/dev/null 2>"${TMP_JSON}.err"; then
    log "- OK Priority updated"
  else
    log "- WARN Priority update failed: $(tr '\n' ' ' <"${TMP_JSON}.err")"
  fi
else
  log "### 6. Skip Priority update (field/option missing)"
fi

if [[ -n "$ISSUE" && "$SKIP_ISSUE_ADD" -eq 0 ]]; then
  log "### 7. Add issue #${ISSUE} to project"
  ISSUE_URL="https://github.com/${REPO}/issues/${ISSUE}"
  if gh project item-add "$PROJECT" --owner "$OWNER" --url "$ISSUE_URL" --format json >"$TMP_JSON" 2>"${TMP_JSON}.err"; then
    ADDED_ID="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("id",""))' "$TMP_JSON")"
    log "- OK issue item_id=\`${ADDED_ID}\` url=${ISSUE_URL}"
  else
    # Idempotent-ish: already present often errors; record and continue
    log "- WARN item-add: $(tr '\n' ' ' <"${TMP_JSON}.err")"
  fi
else
  log "### 7. Skip issue association"
fi

if [[ "$KEEP_DRAFT" -eq 0 ]]; then
  log "### 8. Delete draft \`${DRAFT_ID}\`"
  # Note: gh project item-delete has no --yes flag (gh >= 2.x); deletion is non-interactive.
  if gh project item-delete "$PROJECT" --owner "$OWNER" --id "$DRAFT_ID" >/dev/null 2>"${TMP_JSON}.err"; then
    log "- OK draft deleted"
  else
    fail "could not delete draft ${DRAFT_ID}: $(tr '\n' ' ' <"${TMP_JSON}.err")"
  fi
else
  log "### 8. Keeping draft \`${DRAFT_ID}\` (--keep-draft)"
fi

log
log "## Result: PASS"
log
log "Evidence file: \`${EVIDENCE_FILE}\`"
echo "Evidence: $EVIDENCE_FILE"
