# tflint for tf/bootstrap and tf/org (CI: .github/workflows/tofu.yml). The bundled
# terraform ruleset, recommended rules; the `all` preset's file layout rules are not
# used, files here are grouped by topic.
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
