# AI tools by profile

Chezmoi applies [Codex guidance](../../home/dot_codex/AGENTS.md.tmpl) and skills to personal profiles. The work Mac ignores the entire Codex tree and Claude settings. Every profile receives Claude guidance, agents, rules and reusable skills. Local settings, authentication, transcripts and evaluation workspaces stay outside the managed tree.

Use `pb install codex` or `pb install claude` after mise has made npm available. Authenticate interactively. Run `ai` to use the profile default. Set `export AI_CLI=claude` in `~/.zshrc.local` for a personal override.

Review profile exclusions before switching machines. An ignore rule cannot remove existing settings. Keep approvals and local safety rules under direct user control.
