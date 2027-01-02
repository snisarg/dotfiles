---
name: this-looks-good
description: Use only when explicitly asked to land an approved change from a linked Git worktree onto the default branch of a personal project and clean up that worktree.
---

# This Looks Good

Treat an explicit invocation as the user's review sign-off on their personal
project, not as permission to bypass protection or claim independent review.
Do not infer sign-off from casual praise. If ownership or the intended change
is unclear, ask. This workflow lands locally by default; pushing, deleting a
branch, and archiving a thread are separate actions.

## Identify the source and destination

1. Run `git worktree list --porcelain`. From a linked feature worktree, use that
   checkout as the source unless the user names another. From the primary
   checkout, use the named branch/worktree or the single unambiguous linked
   feature worktree. If several qualify, ask. Never treat the primary checkout,
   the destination checkout, or a detached HEAD as the source to remove.
2. Use the target branch the user names, otherwise resolve the default from
   `refs/remotes/origin/HEAD`. If unavailable, use the sole existing local
   branch named `main` or `master`; if both or neither exist, ask. Require an
   existing local target branch. If it is checked out, merge in that checkout,
   not where the request originated. If it is not checked out, switch to it in
   the primary checkout only if that checkout is clean and not in the middle
   of something else. Never switch or move the feature worktree to land it.
3. Require both checkouts to be clean, including untracked files, and free of
   in-progress Git operations. Stop on dirty state; don't stash, discard, or
   commit unrelated changes. Record the exact source branch, absolute worktree
   path, and source HEAD SHA, along with the target branch, absolute target
   checkout path, and target HEAD SHA. Inspect the commits and diff against the
   target and verify the change and relevant checks before merging. If work
   remains uncommitted or required checks have failed, stop rather than stamping
   it.

## Land the recorded commit

First check `git -C "$target_path" merge-base --is-ancestor "$source_sha" "$target_sha"`;
if the SHA is already an ancestor of the target, no merge is needed. Otherwise
try `git -C "$target_path" merge --ff-only "$source_sha"`. If the histories have
both advanced, check with
`git -C "$target_path" merge-tree --write-tree "$target_sha" "$source_sha"`
first. For a clean result, make a normal merge with
`git -C "$target_path" merge --no-ff -m "Merge branch '$source_branch'" "$source_sha"`. If the preflight
conflicts or is unavailable, stop and report; don't guess at resolutions. Stop
on any merge error and leave the source intact. Before removing anything,
verify `git merge-base --is-ancestor "$source_sha" "refs/heads/$target"` in the
target checkout and run the relevant checks on the integrated result. Never
force-push, reset the target, or bypass policy. If a push was explicitly
requested, verify the remote update before cleanup; stop if the push is rejected.

## Clear only the merged worktree

- Quote the exact cleanup action and absolute path and get confirmation unless
  the user has already explicitly authorized removal of that specific worktree.
  The skill name alone isn't confirmation of a particular path. If confirmation
  is outstanding, report the merge and leave the worktree intact.
- Immediately before removal, recheck the worktree registration, branch, HEAD,
  and cleanliness, including ignored files. Stop if anything changed or there
  are local files that would be lost. Do not remove a locked worktree or one
  another session still uses. If the current session is attached to it, finish
  cleanup from the primary checkout in a different session. In T3 Code, check
  worktree attachment when the tool is available; don't assume that settling
  or archiving a thread detaches it or removes its checkout.
- From the target checkout, run `git -C "$target_path" worktree remove "$source_path"`
  without `--force`. Verify `git worktree list --porcelain` no longer lists it
  and the path is gone. Keep the feature branch unless its deletion was separately
  authorized. If removal fails, report what still exists rather than forcing it.

Report the landed SHA, target branch, verification result, whether anything was
pushed, and whether the worktree was removed or why it remains.
