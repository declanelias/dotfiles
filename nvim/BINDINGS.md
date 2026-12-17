# Neovim keybindings

This is the binding index for this configuration. `<leader>` is **Space**.

Leader groups use `x` for problems and lists, `u` for display toggles,
`f` for finding files and text, `w` for windows, and `h` for Git hunks.
Use `s` for symbols and search tools, `g` for Git interfaces, and `l` for call
hierarchy and Vale linting.

The main tables cover every explicit mapping in `nvim/`, including mappings
created on LSP attach or for a language/filetype. The final sections also index
the keyboard defaults selected by this configuration for Blink, Surround,
Obsidian, Harpoon, Trouble, CodeDiff, Atlas, and Snacks. Mouse-only
actions and stock Vim/Neovim commands are outside the index unless this
configuration remaps or deliberately re-registers them. Auto-pair typing behavior
is documented below as well.

Modes used below: **N** = Normal, **V** = Visual, **O** = operator-pending,
**I** = Insert. “Buffer” means the map exists only in the relevant attached or
plugin buffer.

## Core navigation and windows

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `H` | N | Global | Jump backward in the jump list (`<C-o>`) |
| `L` | N | Global | Jump forward in the jump list (`<C-i>`) |
| `<leader>wh` | N | Global | Focus window left |
| `<leader>wj` | N | Global | Focus window below |
| `<leader>wk` | N | Global | Focus window above |
| `<leader>wl` | N | Global | Focus window right |
| `<leader>ws` | N | Global | Split below |
| `<leader>wv` | N | Global | Split right |
| `<leader>wq` | N | Global | Close current window |
| `<leader>wo` | N | Global | Close all other windows |

The `<leader>w` family is retained as a convenient alias for Vim's native
`<C-w>` commands.

## Files, search, and Harpoon

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>e` | N | Global | Toggle Snacks Explorer |
| `<C-h>` | N | Global | Focus the open Explorer in this tab from an editing buffer. Otherwise move left as usual |
| `<leader>cR` | N | Global | Rename a saved file and notify supporting language servers |
| `<leader><Space>` | N | Global | Smart search across buffers, recent files and project files |
| `<leader>ff` | N | Global | Find files |
| `<leader>fg` | N | Global | Live grep with regular expressions |
| `<leader>fs` | N | Global | Live grep for literal text |
| `<leader>fb` | N | Global | Find open buffers |
| `<leader>fc` | N | Global | Browse Git changes with diff previews |
| `<leader>fr` | N | Global | Recent files |
| `<leader>fR` | N | Global | Git files, including untracked files |
| `<leader>fj` | N | Global | Browse jump history |
| `<leader>ss` / `<leader>sS` | N | Global | Document / workspace symbols via LSP |
| `<leader>sh` | N | Global | Search help tags |
| `<leader>sk` | N | Global | Search keymaps |
| `<leader>su` | N | Global | Browse undo history with diff previews |
| `<leader>z` | N | Global | Toggle Zen mode |
| `<leader>gg` | N | Global | Open Lazygit |
| `<leader>gp` / `<leader>gi` | N | Global | Browse GitHub pull requests / issues with Snacks |
| `<leader>a` | N | Global | Add current file to the Harpoon list |
| `<leader>m` | N | Global | Toggle the Harpoon quick menu |
| `<leader>1`, `<leader>2`, `<leader>3`, `<leader>4` | N | Global | Open Harpoon item 1 … 4 |

Use `<leader>cR` with an uppercase R to move or rename a saved file.
Choose an unused path. Review any import edits in other buffers before saving.
Use `grn` to rename a symbol instead.

## LSP and diagnostics

The configuration adds six buffer-local mappings when an LSP client attaches.
The global keys below are Neovim defaults. Symbol actions require an attached
server that supports the operation.

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `gd` | N | LSP buffer | Go to the definition, or list multiple definitions in quickfix |
| `]r` / `[r` | N | LSP buffer | Jump to the next / previous reference highlighted by Snacks Words |
| `<leader>li` | N | LSP buffer | Show incoming calls to this symbol |
| `<leader>lo` | N | LSP buffer | Show outgoing calls from this symbol |
| `<leader>uh` | N | LSP buffer | Toggle inlay hints in the current buffer |
| `gri` | N | Global | Find implementations |
| `grt` | N | Global | Find type definitions |
| `grr` | N | Global | List references |
| `grn` | N | Global | Rename the symbol |
| `gra` | N, V | Global | Show code actions |
| `grx` | N | Global | Run a code lens |
| `<C-w>d` | N | Global | Show diagnostic details in a float |

Inlay hints start enabled. Servers that support them display annotations
such as inferred types without changing the source.

Native `[d` and `]d` jump to the previous and next diagnostic without opening
a float. They work globally and accept a count.

Symbol rename updates buffers across files; it does not replace arbitrary
matching text or automatically save the edits. `:w` saves the current buffer;
`:wa` saves all modified buffers, including other files changed by rename.

### Rust-only

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>xr` | N | Rust buffer | Render the full `rustc` diagnostic |
| `<leader>xe` | N | Rust buffer | Explain the current error with `rustc --explain` |

## Git hunks

These maps are buffer-local and appear when Gitsigns attaches to a Git-backed
file.

| Keys | Mode | Action |
| --- | --- | --- |
| `]h` | N | Next hunk |
| `[h` | N | Previous hunk |
| `<leader>hs` | N | Stage or unstage the current hunk |
| `<leader>hr` | N | Reset the current hunk |
| `<leader>hs` | V | Stage or unstage the selected lines |
| `<leader>hr` | V | Reset the selected lines |
| `<leader>hp` | N | Preview current hunk |
| `<leader>hb` | N | Show full blame for the current line |
| `<leader>hd` | N | Diff the buffer against the index |

## Problems and lists

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>xx` | N | Global | Toggle current-buffer diagnostics in Trouble |
| `<leader>xX` | N | Global | Toggle all available diagnostics in Trouble |
| `<leader>xq` | N | Global | Toggle the quickfix list in Trouble |
| `<leader>xl` | N | Global | Toggle the location list in Trouble |

## Folds

Origami uses Neovim’s native fold commands. Files open unfolded. Use `za`
to toggle a fold, `zo` / `zc` to open or close it, `zm` / `zr` to change
fold depth and `zM` / `zR` to close or open everything. Origami pauses folding
during searches. Its optional overrides for `h`, `l`, `^` and `$` are disabled.

The custom `zf`, `zF`, `zq`, `zQ` and `zK` actions have been removed.
Use `:Trouble symbols toggle` for a navigable outline beside the current file.

## Treesitter text objects and movement

The selection maps use lookahead, so they can select the next matching object
when the cursor is not already inside one. Movement records jump-list entries.
`g:no_rust_maps` and `g:no_python_maps` stop Neovim's Rust and Python
filetype plugins from replacing these motions with buffer-local regex maps.

| Keys | Mode | Action |
| --- | --- | --- |
| `af` | V, O | Around function |
| `if` | V, O | Inside function |
| `ac` | V, O | Around class/type |
| `ic` | V, O | Inside class/type |
| `aa` | V, O | Around argument/parameter |
| `ia` | V, O | Inside argument/parameter |
| `]m` | N, V, O | Next function start |
| `[m` | N, V, O | Previous function start |
| `]M` | N, V, O | Next function end |
| `[M` | N, V, O | Previous function end |
| `]]` | N, V, O | Next class/type start |
| `[[` | N, V, O | Previous class/type start |

## Completion and snippets

Blink's built-in `default` preset supplies these Insert-mode maps. Each falls
back to normal Insert behavior when completion/snippet state does not apply.

| Keys | Action |
| --- | --- |
| `<C-Space>` | Show completion; then show/hide documentation |
| `<C-e>` | Cancel completion |
| `<C-y>` | Select and accept the highlighted item |
| `<Up>` / `<C-p>` | Select previous item |
| `<Down>` / `<C-n>` | Select next item |
| `<C-b>` | Scroll documentation up |
| `<C-f>` | Scroll documentation down |
| `<Tab>` | Jump forward through snippet placeholders |
| `<S-Tab>` | Jump backward through snippet placeholders |
| `<C-k>` | Show/hide signature help |

## Surround editing

### Automatic pairs while typing

`nvim-autopairs` loads on entering Insert mode. Its default rules pair `()`,
`[]`, `{}`, double quotes, single quotes, and backticks where applicable.
Rust single-quote rules avoid pairing after letters, `<`, or `&` so common
lifetime syntax remains natural.
Typing an existing closing delimiter skips over it. Backspace between an
empty pair removes both characters; Enter between `{}` opens an indented
line and moves the closing brace down. These are Insert-mode mappings;
Blink still uses Ctrl-Y to accept completion and Tab/Shift-Tab for snippet
placeholders. Rust templates from `friendly-snippets` include `fn`, `pfn`,
and `impl-trait`.

HTML, JSX, and TSX also use `nvim-ts-autotag` to close and rename tags as you
type. It adds no separate user keybindings; bracket/quote pairing remains
owned by `nvim-autopairs`.

### Editing existing surrounds

These are nvim-surround's defaults, enabled by `opts = {}`.

| Keys | Mode | Action |
| --- | --- | --- |
| `ys{motion}{char}` | N | Surround a motion; for example `ysiw"` |
| `yss{char}` | N | Surround the current line |
| `yS{motion}{char}` | N | Surround a motion with delimiters on new lines |
| `ySS{char}` | N | Surround the current line with delimiters on new lines |
| `ds{char}` | N | Delete the surrounding pair |
| `cs{old}{new}` | N | Change a surrounding pair |
| `cS{old}{new}` | N | Change it with the replacement on new lines |
| `S{char}` | V | Surround the selection |
| `gS{char}` | V | Surround the selection on new lines |
| `<C-g>s{char}` | I | Insert a surrounding pair around the cursor |
| `<C-g>S{char}` | I | Insert a surrounding pair on new lines |

Common `{char}` targets include `()`, `[]`, `{}`, quotes, `t` for an HTML tag,
and `f` for a function call. Opening brackets add inner spaces; closing brackets
do not.

## Markdown and Obsidian

Markdown wraps visually while editing. Saving runs Prettier with prose wrapping
at 80 columns. Single newlines within a paragraph can move. Use a blank line
to separate paragraphs or a Markdown hard break to force a line break.

Marksman supports Markdown and wiki links, including links to headings in
another file. Use `K` for a hover preview, `gd` to follow a definition and
`grr` for references.

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>um` | N | Markdown buffer | Toggle inline Markdown rendering for this buffer |
| `<leader>lv` | N | Markdown/text buffer | Toggle Vale linting and its diagnostics for this buffer |

`:RenderMarkdown buf_toggle` also toggles rendering for the current buffer.
The current line shows raw syntax; surrounding headings, links, and tables stay
rendered in Normal and Insert modes.

`:ValeToggle` and `<leader>lv` control Vale in the current buffer. When
`vale` is on PATH, checks run on open, after saving, and on leaving Insert
mode. Disabling Vale pauses checks and hides only its diagnostics. Enabling
it runs a check immediately.

Obsidian installs these Normal-mode maps in Markdown buffers:

| Keys | Action |
| --- | --- |
| `gf` | Follow the Markdown/wiki link under the cursor; fall back to normal `gf` |
| `<leader>ch` | Cycle the checkbox under the cursor |
| `<CR>` | Context action: follow a link or toggle a checkbox |

Neovim's Markdown runtime also provides `]]`/`[[` for next/previous section and
`gO` for the document outline. In Markdown buffers those runtime maps take
precedence over the same global Treesitter class/type movement keys.

## Snacks Explorer

`<leader>e` toggles the sidebar. In the tree, press `r` on a file, edit the
prefilled path and press Enter. The move takes effect immediately. Save changes
first and choose an unused path. For the safeguards on the current file,
use `<leader>cR` from its editing window.

| Keys | Normal-mode action in the tree |
| --- | --- |
| `<C-l>` | Return to the editor without opening the selected entry or closing Explorer |
| `<CR>` / `l` | Open a file or toggle a directory |
| `h` / `<BS>` / `Z` | Close directory / move up / collapse all |
| `.` / `<C-c>` | Focus a directory / set the tab’s working directory |
| `/`, `n` / `N` | Search visible tree rows without filtering, then jump to the next / previous match |
| `i` | Focus the Snacks filter to find entries beyond the visible rows |
| `<leader>/` | Grep in the selected directory |
| `H` / `I` | Toggle hidden / ignored entries. `H` overrides jump-back here |
| `P` / `u` / `o` | Toggle preview / refresh / open with the system application |
| `a` | Create a file, or end the name with `/` to create a directory |
| `r` | Rename an entry or change its path |
| `<Tab>` / `<S-Tab>` | Mark an entry and move down / up |
| `m` / `c` | Move / copy marked entries to the target directory, or prompt for a single entry |
| `y` / `p` | Yank paths / paste. Yank also accepts a Visual selection |
| `d` | Delete after confirmation. Uses system trash where available |
| `]g` / `[g` | Next / previous Git change |
| `]d` / `[d`, `]w` / `[w`, `]e` / `[e` | Diagnostic, warning and error motions. Explorer diagnostic badges are disabled |
| `<C-t>` | Open a terminal in the selected directory |
| `q` / `<Esc>` | Close Explorer |

The Snacks prompts for creating and copying entries use `<CR>` to confirm,
`<Up>` / `<Down>` for history, and `<Tab>` for completion. Escape leaves
Insert mode, then `q` or Escape cancels. The rename action uses Neovim's
input prompt.

## Plugin-window defaults

### Snacks picker

These defaults also apply to Atlas picker menus. Source-specific actions below
take precedence. Use `?` in Normal mode for pane-specific help.

| Keys | Mode | Action |
| --- | --- | --- |
| `<CR>` / `<S-CR>` | I, N | Confirm / pick a window and jump |
| `<C-j>` / `<C-k>`, `<C-n>` / `<C-p>`, `<Down>` / `<Up>` | I, N | Next / previous result |
| `j` / `k`, `gg` / `G` | N | Next / previous, first / last result |
| `<Tab>` / `<S-Tab>` | I, N | Toggle selection and advance / retreat. Also works in Visual mode in the list |
| `<C-a>` / `<C-q>` | I, N | Select all / send to quickfix |
| `<C-f>` / `<C-b>` | I, N | Scroll preview down / up |
| `<C-d>` / `<C-u>` | I, N | Scroll results down / up |
| `<C-s>` / `<C-v>` / `<C-t>` | I, N | Open in split / vertical split / tab |
| `<C-Up>` / `<C-Down>` | I, N | Previous / next input history |
| `<C-g>` | I, N | Toggle live mode in input. Print the path in the Normal-mode list |
| `<M-w>` / `<M-m>` / `<M-p>` | I, N | Cycle windows / maximize / toggle preview |
| `<M-h>` / `<M-i>` / `<M-f>` / `<M-d>` | I, N | Toggle hidden files / ignored files / following symlinks / inspect item |
| `<M-r>` | I, N | Toggle regular expressions in the input |
| `<C-w>H`, `<C-w>J`, `<C-w>K`, `<C-w>L` | N | Move layout left, down, up or right |
| `<C-r>#`, `<C-r>%`, `<C-r><C-p>` | I | Insert alternate, current or full file path |
| `<C-r><C-a>`, `<C-r><C-w>`, `<C-r><C-f>`, `<C-r><C-l>` | I | Insert WORD, word, file or line |
| `/` / `i` | N | Toggle input/list focus / focus input from list or preview |
| `zt` / `zz` / `zb` | N | Position selected row at top, center or bottom in the list |
| `<C-c>` | I | Cancel |
| `q` / `<Esc>` | N | Cancel. In Insert mode, Escape first returns to Normal mode |
| `<C-x>` / `dd` | I, N / N | Delete buffer from buffer picker input / list |
| `<M-g>` / `<M-b>` | I, N | Keymap picker input only. Toggle global / buffer mappings |
| `<Tab>` / `<C-r>` | I, N | Git status input only. Stage or unstage / restore changes |
| `<C-y>` / `<C-S-y>` | I, N | Undo picker input only. Yank added / deleted lines |

### Snacks GitHub and Lazygit

- GitHub picker input uses `<M-b>` to browse and `<C-y>` to copy the URL.
  In its list `y` copies the URL in Normal or Visual mode. Enter opens actions.
- In a GitHub issue or PR buffer, `<CR>` opens actions, `i` edits, `a` comments,
  `c` closes the issue or PR, and `o` reopens it, where available.
- In a PR diff preview, `a` comments and `<CR>` opens actions in Normal or
  Visual mode. In a GitHub editor, `<C-s>` submits in Normal or Insert mode.
  In Normal mode, `R` resets the draft to its template when available.
- Lazygit handles its own terminal keys. Press `?` for contextual help or
  `q` to quit. In the Snacks terminal, double Escape enters Normal mode,
  where `q` hides the terminal and `gf` opens the file under the cursor.

### Harpoon quick menu

| Keys | Action |
| --- | --- |
| `<CR>` | Open selected Harpoon item |
| `q` / `<Esc>` | Close the menu |
| `:write` | Save edited list and close the menu |

### Trouble window

Trouble keeps normal `j`/`k` movement and adds:

| Keys | Action |
| --- | --- |
| `?` | Show help |
| `q` | Close |
| `<CR>` | Jump to item |
| `o` | Jump and close Trouble |
| `<Esc>` | Cancel the current action |
| `<C-s>` / `<C-v>` | Jump in split / vertical split |
| `]]` / `}` | Next item |
| `[[` / `{` | Previous item |
| `p` / `P` | Preview / toggle preview |
| `r` / `R` | Refresh / toggle automatic refresh |
| `dd` | Delete item |
| `d` | Delete selected items in Visual mode |
| `i` | Inspect item |
| `gb` | Toggle current-buffer filter |
| `s` | Cycle the severity filter |
| `za`, `zo`, `zc`, `zA`, `zO`, `zC` | Toggle/open/close a group, optionally recursively |
| `zm`, `zM`, `zr`, `zR` | Reduce/close/reveal/open fold levels |
| `zx` / `zX` | Recompute current / all folds |
| `zn` / `zN` / `zi` | Disable / enable / toggle folding |

## CodeDiff views

`:CodeDiff` opens local changes; `:CodeDiff pr 24` opens a pull request;
`:CodeDiff --inline` opens a single-pane diff. No global shortcut is added.
`<leader>` is Space. Press `g?` for the mappings available in the current view.

These Normal-mode mappings apply within CodeDiff's tab and buffers and are
restored when leaving its views. A session scope includes both diff buffers
and the file or history panel. In CodeDiff, `<leader>e` focuses the file panel
instead of Snacks Explorer. Diff-buffer `<leader>hs` and `<leader>hr` use CodeDiff's hunk
operations instead of Gitsigns. `q`, `t`, `gf`, `do`, and `dp` also have the
CodeDiff meanings below rather than their normal editing meanings.

| Keys | Scope | Action |
| --- | --- | --- |
| `q` | CodeDiff view | Close the diff tab |
| `g?` | CodeDiff view | Show contextual key help |
| `t` | CodeDiff view | Toggle side-by-side / inline layout |
| `gc` | CodeDiff view | Toggle compact mode, folding unchanged regions |
| `]c` / `[c` | CodeDiff view | Next / previous changed hunk |
| `]f` / `[f` | Explorer/history session | Next / previous file; in single-file history, next / previous commit |
| `<leader>b` | Explorer session | Toggle file panel visibility |
| `<leader>e` | Explorer session | Focus the file panel |
| `gf` | CodeDiff view | Open current buffer in the previous tab, creating one if needed |
| `do` | Non-conflict diff | Get change from the other buffer; in inline mode, revert hunk to original |
| `dp` | Non-conflict diff | Put change into the other buffer; no-op in inline mode |
| `-` | Explorer session | Stage / unstage the current file |
| `gS` | Explorer session | Switch current file between staged / unstaged diff |
| `<leader>hs` | Diff buffer | Stage the current hunk |
| `<leader>hu` | Diff buffer | Unstage the current hunk |
| `<leader>hr` | Diff buffer | Discard the current working-tree hunk |

`ih` is the current-hunk text object in Visual and operator-pending modes
(for example, `vih` selects it). Stage/discard actions depend on the comparison
being shown; revision and PR views display Git snapshots. Moved-block alignment
(`gm`) is inactive because `compute_moves` is disabled by default.

### CodeDiff file and history panels

All mappings below use Normal mode. File panels start as lists; `i` toggles a
tree view. Ordinary `j`/`k` move the selection and Enter opens it.

| Keys | Scope | Action |
| --- | --- | --- |
| `<CR>` | File/history panel | Select a file or expand/collapse a group, directory, or commit |
| `i` | File/history panel | Toggle list / tree view |
| `R` | File/history panel | Refresh repository status / history |
| `K` | File panel | Show the full path |
| `S` | File panel | Stage all files |
| `U` | File panel | Unstage all files |
| `X` | File panel | Restore file, discarding changes |
| `gu` | File panel | Toggle unstaged Changes group visibility |
| `gs` | File panel | Toggle Staged Changes group visibility |
| `zo` / `zc` / `za` | File/history panel | Open / close / toggle directory fold |
| `zO` / `zC` / `zA` | File/history panel | Open / close / toggle directory fold recursively |
| `zR` / `zM` | File/history panel | Open / close all directory folds |

Panel fold keys act on the directory tree.
History fold keys apply to directory nodes, while Enter expands commits.

### CodeDiff merge conflicts

These Normal-mode mappings apply in a conflict view. Incoming is theirs;
current is ours. Whole-file actions use uppercase final letters.

| Keys | Action |
| --- | --- |
| `<leader>ct` / `<leader>co` | Accept incoming / current change |
| `<leader>cb` | Accept both changes |
| `<leader>cx` | Discard both changes and keep the base |
| `<leader>cT` / `<leader>cO` | Accept all incoming / current changes |
| `<leader>cB` | Accept both throughout the file |
| `<leader>cX` | Reset the whole file to base |
| `]x` / `[x` | Next / previous conflict |
| `2do` / `3do` | In result buffer, get incoming / current hunk |

## Atlas pull-request review

`:Atlas review` opens a pull request in AtlasDiff; `:Atlas pulls .` opens the
dashboard. No global shortcut is added. Press `g?` in any Atlas window for its
full contextual key list; the tables below cover the review flow with Atlas's
defaults, which this configuration does not change.

These mappings exist only in Atlas buffers, and Atlas registers them with
`nowait`, so a buffer-local key fires at once even where a longer global map
shares its prefix. In AtlasDiff windows:

- `c`, `C`, `s`, `S` (Normal and Visual), `x`, `i`, `t`, `r`, `R`, `A`, `-`,
  `dd`, `gc`, `gf`, `gx`, `za`/`zA`, and `q` have the Atlas meanings below
  instead of their usual editing actions; Visual `S` replaces
  nvim-surround's Visual `S{char}`, and the explorer's `gy` copies the pull
  request URL.
- `<leader>e` focuses the changed-file explorer instead of Snacks Explorer, `K` shows
  file/commit details instead of LSP hover, and `]h` / `[h` move between diff
  hunks instead of Gitsigns hunks.
- `<leader>f` runs Atlas’s changed-file finder immediately, so the global
  `<leader>f` shortcuts are unavailable there. `]r` and `[r` navigate commits
  in AtlasDiff, taking precedence over reference jumps.

In pull-request and issue detail views, `<leader>m` toggles raw/rendered
description instead of opening the Harpoon quick menu.

### AtlasDiff review view

| Keys | Mode | Action |
| --- | --- | --- |
| `c` | N, V | Add a comment to the pending review (line or selected range) |
| `C` | N, V | Post a comment immediately |
| `s` / `S` | N, V | Add a suggestion to the pending review / post it immediately |
| `<leader>n` | N, V | Add a local note that is never posted |
| `x` | N | Toggle the thread under the cursor resolved / unresolved |
| `dd` | N | Delete the comment under the cursor |
| `]c` / `[c` | N | Next / previous comment thread |
| `]x` / `[x` | N | Next / previous unresolved thread |
| `]n` / `[n` | N | Next / previous note |
| `]h` / `[h` | N | Next / previous diff hunk |
| `]f` / `[f`, `<Tab>` / `<S-Tab>` | N | Next / previous changed file |
| `]u` / `[u` | N | Next / previous unreviewed file |
| `]r` / `[r` | N | Next / previous commit |
| `-` | N | Toggle the current file reviewed |
| `<leader>gs` | N | Submit the pending review |
| `<leader>ga` | N | Approve the pull request |
| `<leader>gr` | N | Request changes |
| `A` | N | Open the review actions menu |
| `r` / `R` | N | Refresh review threads / reload the diff |
| `K` | N | Show file or commit details |
| `t` | N | Toggle side-by-side / inline layout |
| `gc` | N | Toggle compact mode, showing only changed hunks |
| `gf` | N | Open the file under review |
| `<leader>b` / `<leader>e` | N | Toggle / focus the changed-file explorer |
| `<leader>f` | N | Find a changed file |
| `i` | N | Toggle explorer list / tree view |
| `gC` | N | Toggle the commit list below the explorer |
| `gR` / `gD` / `gH` | N | Toggle review panel / detail panel / inline comments |
| `za` / `zA` | N | Toggle the comment thread or explorer directory fold / all folds |
| `f` | N | In the review panel, cycle its filter |
| `gx` | N | Open the pull request in the browser |
| `q` | N | Close the review |
| `g?` | N | Show contextual key help |

### Atlas comment and note editors

These Normal-mode keys apply in the floating editors that comment,
suggestion, and note actions open.

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-s>` | N, I | Submit the comment or note |
| `gT` | N | Insert a Conventional Comments template (comment editor) |
| `!` | N | Cycle the note type: issue, suggestion, note, praise (note editor) |

GitHub has no review tasks, so Atlas's `<leader>t` task action only reports
that the provider does not support tasks.

### Atlas dashboard and pull-request detail

`p` opens the detail panel for the PR under the cursor; while it is open it
follows the cursor. `<CR>` acts only on bookmark and starred rows (under `S`),
not on pull-request rows.

| Keys | Mode | Action |
| --- | --- | --- |
| `1` / `2` | N | Switch tab: Me (Atlas default) / My PRs |
| `S` | N | Bookmarks and starred items (once any exist) |
| `<CR>` | N | Open the selected bookmark or starred item |
| `gd` | N | Open the pull request in AtlasDiff |
| `gc` | N | Check out the pull request branch |
| `ge` | N | Edit the pull request |
| `a` / `i` | N | In a detail view, add a comment |
| `c` / `e` | N | Reply to / edit the comment under the cursor |
| `gr` | N | React to the comment under the cursor |
| `<C-s>` | N, I | Submit the open editor or form |
| `A` | N | Open the actions menu (merge, approve, close, …) |
| `?` / `i` | N | In a list view, search / edit the current search |
| `r` / `R` | N | Refresh the item / the whole view |
| `]p` / `[p` | N | Next / previous page |
| `]s` / `[s` | N | Next / previous pull request in the stack |
| `N` | N | Open notifications |
| `*` | N | Star / unstar the item |
| `gx` / `gy` / `y` | N | Open in browser / copy URL / copy ID |
| `K` | N | Show a pull-request summary popup |
| `p` / `t` | N | Toggle the detail panel / cycle list layout |
| `<Tab>` / `<S-Tab>` | N | Next / previous detail-panel tab |
| `za` | N | In a detail view, toggle the section fold |
| `<leader>m` | N | In a detail view, toggle raw / rendered description |
| `q` | N | Close the window |
| `g?` | N | Show contextual key help |
