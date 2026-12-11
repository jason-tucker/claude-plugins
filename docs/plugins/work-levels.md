# work-levels

Three ways to run a development task, from a quick edit to a reviewed, tested feature: `/work low`, `/work medium` and `/work high`. Plain chat stays plain. The plugin adds the `/work` command, a task manager agent, slim worker agents (author, tester, reviewers, committer), a 30-card persona panel and a capped fix loop.

## Install

```
/plugin marketplace add jason-tucker/claude-plugins
/plugin install work-levels@jason-tucker-plugins
```

Restart Claude Code afterwards. Then follow "Switching to it" below; installing alone adds the short always-on rules (see "Always-on rules") but does not change your default agent.

## Requirements

Windows with Windows PowerShell (`powershell.exe`). The persona picker and the tree fingerprint are local PowerShell scripts, so your execution policy must allow local scripts (for example `RemoteSigned` for the current user; check with `Get-ExecutionPolicy -List`). If it does not, a run fails with "... cannot be loaded because running scripts is disabled on this system"; `/work` then stops and tells you so rather than going on without a fingerprint. The plugin never changes or bypasses the policy for you.

## What each level does

| Level | For | Does | Skips |
|---|---|---|---|
| low | Minor UI move, resize or text | You edit directly (or one author agent for more than 3 files), run the build and focused tests, one reviewer on the diff, local commit | Manager, tester agent, fingerprint, personas, architect, security reviewer |
| medium | Small feature or bug | Manager runs: author, then a gate in one message (tester, senior reviewer, 5 personas when the change is user-visible, security reviewer only for auth, credentials, payments, uploads, dependencies or CI), a triaged fix loop, then the committer | Architect, parallel worktrees |
| high | Major feature, billing, auth, migrations, data-loss risk | Scouts, then architect checkpoints. Per checkpoint: author, gate (tester, senior reviewer, security reviewer where it applies), fix loop, commit. 15 personas once, after the first user-visible checkpoint | Nothing |

If you type `/work` without a level, or the level does not fit the task, Claude suggests one and waits. In a plain chat it suggests a level for a development task and starts `/work` only after your explicit yes.

## Fix loop

- One round: every gate agent runs in parallel and the manager merges one de-duplicated list. Must-fix: BLOCKER and HIGH findings, failing checks, actionable Codex findings. MEDIUM only if cheap; LOW is recorded.
- Round caps: low 1, medium 2, high 3 (per checkpoint). Then the task stops and asks you, with the ledger.
- Loop breakers (any one stops the loop and asks you): a finding id comes back after it was marked resolved; the same id survives two repairs; a repair diff is larger than the original change; the cap is reached.
- Re-review covers only the repair diff. The tester reruns the whole gate after every repair.

## Persona panel

Medium uses 5 and high uses 15 separate, independent personas, drawn from 30 cards (end users of every kind, buyer, sales, support, billing and admin roles, and technical roles). Each is a small cheap-model agent that reviews as one person would experience the change, in at most 150 words. The picker prints its seed, rotates through all 30 cards before repeating, and keeps its rotation state in the plugin's per-user data folder. Persona notes are advisory: they never start a round or block a commit.

## Codex pull request step

A pull request is opened (medium and high only) where the repo already shows Codex review activity, or when you ask for one. After the gate passes and the branch is pushed, the committer agent opens it for the task branch (never merging it). The Codex check itself is skipped when the repo shows no Codex activity. Where it runs, the main chat checks for Codex after 5 minutes and every 5 minutes after that, at most 6 checks in total. Findings go into the next round, inside the caps. No findings for the pushed commit ends the loop. No sign, or still running after the last check, ends the task as "Codex pending on PR #n"; re-enter with `/work <level> codex #n` (medium or high). The new manager carries the last ledger and the rounds already used, so the caps do not restart; without a ledger Claude asks you first.

What was observed (on a small sample of pull requests): the Codex bot is `chatgpt-codex-connector[bot]`; it posts one "Codex Review Summary" comment, edited in place (status words seen: Running, Completed), whose Commit column stays at the commit it reviewed; suggestions come as reviews and inline comments that carry a `commit_id`; a thumbs-up reaction by the bot on the pull request means no findings; later pushes did not start a new review by themselves, so after a repair push the committer posts exactly one `@codex review` comment (nothing else is ever posted). Not observed, so unverified: the "eyes" running reaction and how an `@codex review` trigger shows in the summary table.

Merging a pull request happens only on your explicit command in that chat, and never into main or master. Tags, releases, force-pushes, branch deletion and deploys happen only when you ask in that turn.

## Agent names

Plugin agents are namespaced: they are launched as `work-levels:manager`, `work-levels:implementer`, `work-levels:investigator`, `work-levels:verifier`, `work-levels:senior-reviewer`, `work-levels:security-reviewer`, `work-levels:persona-reviewer`, `work-levels:integrator` and `work-levels:architect`. Verified with `claude -p --plugin-dir`: both the prefixed names and any user-level agents with the bare names (`implementer`, `manager`, and so on) are listed side by side, so a user-level agent does not shadow a plugin agent; the skill and manager always use the prefixed names. The old agents can stay, but they are clutter and a source of mix-ups, so retire them in step 6 below. Not verified: what happens with an unprefixed name when only the plugin agent of that name exists.

## Always-on rules

A `SessionStart` hook in the plugin is the one mechanism: at the start of every session it prints `snippets/claude-md-snippet.md` (under 2 KB), and Claude Code adds that text to the session's context (verified: a session started with the plugin showed the text in its context). The snippet holds the short rules: plain chat by default, suggest a level and wait, commit only when asked, the Git limits, the secrets rule, and the vault-note habit. Do not paste it into your `CLAUDE.md` as well.

The hook runs Windows PowerShell, so it works on Windows only. Its cost per session: one `powershell.exe` start (about 0.2 seconds measured on one Windows 11 machine) and about 2 KB of text in the context. It reads a file, not a script, so the execution policy does not affect it, and it prints nothing when the plugin's root folder variable is empty.

## Switching to it

Run these yourself, in order. Each step can be undone by copying the backup back.

1. Back up. Copy your user config folder (`~\.claude`: `CLAUDE.md`, `settings.json`, `agents\`, `skills\`, `tools\`, `output-styles\`) to a new folder outside it, for example `~\claude-config-backup-<date>`, and write a hash manifest (`Get-FileHash` per file). Do not print `settings.json`.
2. Install the plugin with the two commands above and restart.
3. In your user `settings.json`, remove the top-level `agent` key (and nothing else) so new chats start as plain Claude. Doing it by hand in an editor is the simpler choice. Or run this PowerShell one-liner, which prints only the key names that remain, never a value. It keeps every other key and value but rewrites the file's layout, and first saves the original beside it as `settings.json.bak`. If the file does not parse (for example it has a comment) or has no `agent` key, it changes nothing and prints one "not changed" line:
   `& { $ErrorActionPreference = 'Stop'; $f = Join-Path $env:USERPROFILE '.claude\settings.json'; try { $j = Get-Content -Raw -Encoding UTF8 -LiteralPath $f | ConvertFrom-Json } catch { $j = $null }; if (-not ($j -is [Management.Automation.PSCustomObject])) { 'not changed: settings.json did not parse' } elseif ($null -eq $j.PSObject.Properties['agent']) { 'not changed: no agent key' } else { Copy-Item -LiteralPath $f -Destination ($f + '.bak'); $j.PSObject.Properties.Remove('agent'); [IO.File]::WriteAllText($f, ($j | ConvertTo-Json -Depth 100)); $j.PSObject.Properties.Name } }`
4. In your user `CLAUDE.md`, remove the old team protocol section, and nothing else. Do not paste the snippet: the hook supplies it.
5. On the machine that has the vault only, set the vault root once (replace the placeholder path):
   `[Environment]::SetEnvironmentVariable('CLAUDE_VAULT_ROOT','<path to your vault root>','User')`
   Open a new terminal afterwards. A machine without the vault: do not set it.
6. Move the old user-level agents and skills aside (into the backup folder, not deleted): the agents and task skills of your old team setup that this plugin replaces (lead, manager, author, committer, tester and reviewer agents, and the matching task skills). Leave other skills alone.
7. Rehearse: in a scratch git repo, in an interactive chat, run `/work low change one line of text`. Expect: a level check, a branch off main, a one-line edit, one reviewer, a local commit, and a note about the vault (or silence when the variable is unset).

### Rehearsal

A rehearsal only works after the old default `agent` setting is removed (step 3): a headless test on an unswitched config started the old manager instead. Headless runs (`claude -p`) also deny the subagents' shell commands, so rehearse in an interactive chat.

To go back: restore the backup copies, remove the plugin (`/plugin uninstall work-levels@jason-tucker-plugins`).

## A second machine without the vault

Do not set `CLAUDE_VAULT_ROOT`; the plugin then skips vault notes silently. Documentation rules come from each project's own instruction file, which the plugin always follows first. Check `gh auth status`. Paste this as the first message of a new plain chat on that machine:

```
I want to install the work-levels plugin on this machine. Work step by step and ask me before anything you are unsure of.
Never read or print the values in settings.json, and never print secrets or tokens.
1. Inventory my user config folder (~/.claude): list CLAUDE.md, settings.json (key names only), agents, skills, tools. Show me the list.
2. Back it up outside the folder with a SHA256 manifest, and verify every hash. Stop if one differs.
3. Install: /plugin marketplace add jason-tucker/claude-plugins, then /plugin install work-levels@jason-tucker-plugins.
4. Show me each change before making it: (a) the top-level "agent" key in user settings.json must go, nothing else: I remove it by hand, or you run the one-liner from the plugin's docs page that prints key names only; (b) remove the old team protocol section from my user CLAUDE.md and nothing else (do not paste the snippet; the plugin's hook supplies it); (c) move the old team agents and task skills that this plugin replaces into the backup folder.
5. Do not set CLAUDE_VAULT_ROOT here.
6. Look through my repos folder: list which repos have no instruction file (CLAUDE.md) with a docs or docs-sync rule, and which use Codex pull-request review (a "Codex Review Summary" comment on recent PRs). Report only; change nothing.
7. Check gh auth status.
8. Tell me to rehearse /work low myself in a new scratch git repo, in an interactive chat, after the restart.
```

## Privacy

The plugin runs local scripts only and makes no network calls itself; the optional Codex step uses your own `gh` sign-in. It writes only to your project, the vault you configure, and its per-user data folder.
