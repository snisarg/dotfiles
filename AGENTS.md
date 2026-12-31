# AGENTS.md

## Synced dotfile workflow

For any configuration managed by `sync_in.sh` and `sync_out.sh`:

1. Before editing, run `./sync_in.sh <target>` and check the repository diff. If syncing in produces any changes, the computer and repository did not match: stop without making further changes and tell the user what differs.
2. If syncing in leaves the repository unchanged, make the requested changes in this dotfiles repository.
3. Review the diff, then run `./sync_out.sh <target>` to copy the repository changes to the computer.

## Global agent skills

`skills/` contains the source files. `./sync_out.sh skills` creates per-skill
links in the harnesses' user directories; there is no live copy to sync in.
Edit shared skills here, and rerun the installer when adding a new skill. See
[`skills/README.md`](skills/README.md) for discovery and setup details.

## Karabiner

Config lives in two places:

- `.config/karabiner/assets/complex_modifications/*.json` — source-of-truth rule definitions, one file per logical rule set (`caps_layer.json`, `tab_layer.json`, `space_mouse_layer.json`, `home_row_mods.json`, `char_tap_hold.json`, `number_row_f_keys.json`). These are importable templates for the Karabiner-Elements GUI and tolerate `//` and `/* */` comments.
- `.config/karabiner/karabiner.json` — the actual active profile that Karabiner-Elements reads and runs. **Never hand-edit this file.** The running app owns it and can rewrite/reload it at any time, so manual edits can be silently clobbered (this is almost certainly what caused `karabiner.json` to revert mid-session in the past — the app overwrote a hand-edited version it didn't know about). The only supported way to get a rule into this file is importing it through the Karabiner-Elements UI.

### Naming convention

Each rule set has one short canonical name (e.g. `Caps Layer`), used in all three places Karabiner exposes:

- **Filename**: snake_case slug of the name → `caps_layer.json`.
- **`title`**: exactly the name → `"Caps Layer"`. This is the group heading in the import screen. Keep it short; no key lists.
- **`description`**: prefixed with the name → `"Caps Layer: tap Caps=Esc, hold=layer. …"`. The enabled-rules list in the app shows *only* the description, so the prefix is what links an active rule back to its file.

Keep one rule per file so each rule set is a single toggle. Changing a `description` makes Karabiner treat it as a new rule: re-import it and remove the old entry in the UI.

### Process for making a change

1. Run `./sync_in.sh karabiner` first to pull any local/live changes into the repo (including anything changed via the Karabiner-Elements UI directly), so they aren't lost in step 3.
2. Edit **only** the relevant asset file(s) under `assets/complex_modifications/`. Do not touch `karabiner.json`.
3. Validate the asset file's JSON (strip comments first since it isn't strict JSON):
   `python3 -c "import json, re; s=open(path).read(); s=re.sub(r'/\*.*?\*/','',s,flags=re.S); s=re.sub(r'^\s*//.*$','',s,flags=re.M); json.loads(s)"`
   This only strips full-line `//` comments. Files with trailing comments (e.g. `{ // Hyper-A …` in `tab_layer.json`) will fail it even though Karabiner accepts them — strip trailing `//` comments outside strings before concluding the JSON is broken.
4. Sanity-check the diff (`git diff --stat`) to confirm only the intended change landed.
5. Run `./sync_out.sh karabiner` — this `rsync`s the `assets/` dir (and the repo's current `karabiner.json`) into `~/.config/karabiner/`, so the updated asset file is available to import.
6. **Ask the user to manually import the changed rule via the Karabiner-Elements UI** (Preferences → Complex Modifications → Add rule → pick it from the updated asset file). This is what formally regenerates `karabiner.json` with the new rule, written by the app itself.
7. Once the user confirms the import is done, run `./sync_in.sh karabiner` again to pull the app-written `karabiner.json` back into the repo, so it can be reviewed/committed.

### Timing/threshold notes

- The active profile sets a global default hold threshold via `complex_modifications.parameters.basic.to_if_held_down_threshold_milliseconds` (currently 200ms). This applies to every manipulator that doesn't override it — including `home_row_mods.json`'s dual-role letters (a/s/d/f/j/k/l/;).
- Per-manipulator overrides are possible by adding a `"parameters"` object directly on that manipulator, e.g. `{ "basic.to_if_held_down_threshold_milliseconds": 400 }`. This is the only way to give a subset of keys a different threshold — there's no rule-level or file-level scope, only global (profile) or per-manipulator.
- Don't bump the global default to change one file's feel — it silently changes every other rule that relies on the default, including home row mods.

## App preferences (AltTab, Thaw, MeetingBar, Shortcat)

Plists live in `preferences/<App>.plist`, synced via `defaults export`/`defaults import` (see `copy_*`/`sync_*` functions in `sync_in.sh`/`sync_out.sh`).

- Thaw (`com.stonerl.Thaw`) replaced Ice (`com.jordanbaird.Ice`) in Sep 2026 — Ice had an unfixed upstream crash tied to its "Use Ice Bar" setting plus a blank Menu Bar Layout editor on macOS 26 Tahoe, both stalled with no maintainer fix. Thaw is the actively-maintained fork. The old `preferences/Ice.plist` was deleted; do not re-add an Ice sync target.
- AltTab also has `com.lwouis.alt-tab-macos.license` and `.usage` domains — these hold machine-specific license activation state, not preferences, and are intentionally **not** synced.
- Shortcat is a paid app: syncing `preferences/Shortcat.plist` brings over settings, but license activation is tied to the machine and won't transfer.

## FluidVoice

FluidVoice has no real preferences plist. Only `~/Library/Application Support/FluidVoice/parakeet_custom_vocabulary.json` is synced, as a plain file copy (`preferences/FluidVoice/parakeet_custom_vocabulary.json`) — same pattern as Karabiner's JSON config, no `defaults` involved.

## iTerm2

iTerm2 is **not** wired into `sync_in.sh`/`sync_out.sh`. Instead it uses its own native "Preferences > General > Load/Save Settings to Folder" feature, pointed at `preferences/iterm2/` in this repo, so the app reads/writes its plist there directly — avoiding a raw `defaults export`, which would bake in machine-specific window-position keys.

To set this up on a new machine: iTerm2 → Preferences → General → Preferences, check "Load preferences from a custom folder or URL" and "Save changes to folder when iTerm2 quits", and browse to this repo's `preferences/iterm2/` directory. This is a one-time manual GUI step (like the Karabiner import step above) — it can't be scripted.
