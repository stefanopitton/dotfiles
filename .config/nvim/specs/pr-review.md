# PR Review

Review pull requests inside Neovim, both as a whole and commit by commit.

## Problem

Diffview's pinned revision dates from June 2024, and reviewing a PR with it
takes long commands typed by hand.
`<leader>gd` diffs against local `main` rather than the merge base.

## Decided Approach

Replace `diffview.nvim` with `esmuellert/codediff.nvim`, then add PR keymaps.

## Implementation Order

### Step 1: Migrate to codediff

Same keymaps as before. One change in behavior: `<leader>gd` picks the ref
from a list of local and remote branches (`vim.g.ref_branch` first) instead
of asking to type it.
It diffs the merge base of that ref (`<ref>...`) against the working tree.

| Key          | Before                             | After                  |
| ------------ | ---------------------------------- | ---------------------- |
| `<leader>gd` | `DiffviewOpen <ref>`               | `CodeDiff <ref>...`    |
| `<leader>gh` | `DiffviewFileHistory`              | `CodeDiff history`     |
| `<leader>gf` | `DiffviewFileHistory % --follow`   | `CodeDiff history %`   |
| `<leader>gc` | `DiffviewClose`                    | close the CodeDiff tab |

### Step 2: PR keymaps

- `<leader>pd`: whole PR, `CodeDiff origin/<base>...` (merge base vs working
  tree, so LSP works on the new side).
- `<leader>pc`: commit by commit,
  `CodeDiff history origin/<base>..HEAD --reverse`.
- `<base>` comes from `gh pr view --json baseRefName`; fetch it first.
- Both assume the PR is checked out (`gh pr checkout <n>`).
- Not included for now: `CodeDiff pr <n>`, which needs no checkout.

### Step 3: PR picker

`<leader>pl` lists the open PRs of the current repository, to discover what
is available to review.

- A small `fzf-lua` picker over `gh pr list --json`, no new plugin.
- Each row: number, title, author, draft and review status.
- Preview: `gh pr view <n>` (description, checks, reviewers).
- `<CR>`: `gh pr checkout <n>`, then open the whole PR diff (step 2).
  Stop with a message if the working tree has uncommitted changes.
  If a worktree already has the PR branch, skip the checkout and open the diff
  of that worktree. If that worktree is in the middle of a rebase, open
  `CodeDiff pr <n>` instead.
- `<C-o>`: open the PR in the browser.
- The list shows all open PRs of the repository, not only those awaiting my
  review. Pass a high `--limit`, since `gh pr list` stops at 30 by default.

### Step 4: Review comments (optional)

Inline comments from Neovim. Candidates: `octo.nvim`, or a CodeDiff companion
such as `atlas.nvim`. Not evaluated yet.
