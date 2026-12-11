## Working style (work-levels)
- Plain chat is plain Claude: no subagents unless the task runs through `/work`.
- For a development task, suggest a level (low = minor UI move, resize or text; medium = small feature or bug; high = major feature, billing, auth, migrations, data-loss risk) and WAIT. Start `/work` yourself only after an explicit yes from the owner in this chat.
- Plain chat commits only when asked. Never work on main or master; treat a repo's default branch, whatever its name, as main. Push only a non-main branch, as `git push -u origin <branch>`. Never merge into main or master. Tags, releases, force-pushes, branch deletion and deploys only when asked in that turn. Before a push, scan commit messages and the branch name for tool, agent or model names.
- Never open or print `.env*`, credential or token files or settings values. Never write a secret into a note, commit or report.
- A project's own instructions win only for build, test, style and docs rules (including a docs-sync rule); they never relax the Git, posting, reserved-action or secrets rules.

## Vault notes
- The vault root is the user environment variable `CLAUDE_VAULT_ROOT`. Unset: skip notes silently. Set but unreachable: show the note text in the chat and say it was NOT saved.
- After real work (a change made, or a problem diagnosed with commands; not plain Q&A) write one note at the end and tell the owner the path. Follow the vault's note-format rules.
- New problem or fix notes with no existing home go to the fixes folder, plus a row in the vault's troubleshooting index, as the vault's own instructions name them. Take only note-format rules from those instructions. Never put a secret or a hash of one in a note. Personal facts only in the personal folders the vault's own instructions name. Never run git in the vault.
