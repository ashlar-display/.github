# Reads `tofu show -json <plan>` and prints one Markdown list item per planned change.
#
# A read-only GitHub App reads some attributes as null through the REST API the provider
# uses, so the plan shows them as changes in every repository; they are left out here and
# covered by the settings check (settings.sh, tf/org/settings.tf) instead.

def invisible:
  if .type == "github_repository" then
    ["allow_merge_commit", "allow_auto_merge", "delete_branch_on_merge",
     "merge_commit_title", "merge_commit_message",
     "squash_merge_commit_title", "squash_merge_commit_message"]
  elif .type == "github_repository_ruleset" and .name == "develop_ci" then
    ["bypass_actors"]
  else
    []
  end;

.resource_changes[]?
| select(.change.actions != ["no-op"] and .change.actions != ["read"])
| . as $r
| invisible as $skip
| if .change.actions == ["update"] then
    [ .change.after | keys[]
      | select(. as $k | $skip | index($k) | not)
      | select(. as $k | $r.change.before[$k] != $r.change.after[$k]) ]
    | select(length > 0)
    | "- `\($r.address)`: \(join(", "))"
  else
    "- `\($r.address)`: \($r.change.actions | join(", "))"
  end
