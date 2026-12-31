# Global agent skills

Create one directory per skill and copy `SKILL.template.md` to `<skill-name>/SKILL.md`.
Use the same lowercase, hyphenated name in the directory and frontmatter. Write a
description that says what the skill does and when to use it. Keep instructions
portable; put any supporting files in the same skill directory and refer to them
by relative path. The template itself is not installed.

```text
skills/
  <skill-name>/
    SKILL.md
    references/  (optional)
    scripts/     (optional)
```

From the primary dotfiles checkout, run `./sync_out.sh --dry-run skills` to preview
and `./sync_out.sh skills` to install. Run it again when adding a skill. Edits to
already linked files are live on disk; reload the harness if its list is stale.
The installer refuses unrelated entries with the same name and leaves existing
local skills alone. It does not prune links, so remove obsolete links yourself
when renaming or deleting a skill. If you move this checkout, remove its old links
before reinstalling from the new location.

| Harness | Personal skill location | How to find or run a skill |
| --- | --- | --- |
| [Codex](https://learn.chatgpt.com/docs/build-skills) | `~/.agents/skills/<name>/SKILL.md` | `/skills` to list, `$<name>` to invoke |
| [Claude Code](https://code.claude.com/docs/en/skills) | `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/<name>/SKILL.md` | `/skills` to list, `/<name>` to invoke |
| [T3 Code](https://t3code.org/guides/skills) | Uses the selected provider's skill locations on the machine running the agent | Type `$` in the composer; restart the agent session if needed |

If a T3 Claude provider uses a separate config directory, pass that directory as
`CLAUDE_CONFIG_DIR` when installing. For a remote T3 environment, install there
as well. No project settings, global instruction file, or separate T3 skills
folder is required. For skills that should apply only to a particular repo, use
that repo's `.agents/skills/` for Codex and `.claude/skills/` for Claude Code.
