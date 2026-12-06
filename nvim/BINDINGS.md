# Neovim keybindings

This is the binding index for this configuration. `<leader>` is **Space**.

Leader groups follow the action: `c` for code changes, `x` for problems and
lists, `u` for display toggles, `f` for finding files/text, `w` for windows,
`d` for debugging, and `h` for Git hunks. The remaining `l` mappings cover
call hierarchy, Haskell tools, and Vale linting.

The main tables cover every explicit mapping in `nvim/`, including mappings
created on LSP attach or for a language/filetype. The final sections also index
the keyboard defaults selected by this configuration for Blink, Surround,
Obsidian, Oil, Telescope, Glance, Harpoon, Dropbar, Trouble, CodeDiff, Atlas, and DAP UI. Mouse-only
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
`<C-w>` commands. Unlock-first Zellij lets both forms reach Neovim.

## Files, search, breadcrumbs, and Harpoon

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>e` | N | Global | Toggle Oil in the current window |
| `<leader>ff` | N | Global | Telescope: find files |
| `<leader>fg` | N | Global | Telescope: live grep |
| `<leader>fb` | N | Global | Telescope: open buffer list |
| `<leader>fr` | N | Global | Telescope: find Git-tracked/untracked files |
| `<leader>fs` | N | Global | Prompt for a string, then grep for it |
| `<leader>;` | N | Global | Pick a Dropbar breadcrumb component/symbol |
| `<leader>a` | N | Global | Add current file to the Harpoon list |
| `<leader>m` | N | Global | Toggle the Harpoon quick menu |
| `<leader>1`, `<leader>2`, `<leader>3`, `<leader>4` | N | Global | Open Harpoon item 1 … 4 |

## LSP and diagnostics

These maps are buffer-local and appear whenever an LSP client attaches.
Kotlin buffers use the same maps when the JetBrains Kotlin server attaches.

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `gd` | N | LSP buffer | Glance: peek definitions |
| `gi` | N | LSP buffer | Glance: peek implementations |
| `gy` | N | LSP buffer | Glance: peek type definitions |
| `gr` | N | LSP buffer | Glance: peek references |
| `<leader>li` | N | LSP buffer | Show incoming calls to this symbol |
| `<leader>lo` | N | LSP buffer | Show outgoing calls from this symbol |
| `[d` | N | LSP buffer | Jump to the previous diagnostic without opening a float |
| `]d` | N | LSP buffer | Jump to the next diagnostic without opening a float |
| `<leader>cr` | N | LSP buffer | Rename symbol across references known to the language server |
| `<leader>ca` | N | LSP buffer | Show code actions, fixes, and refactors |
| `<leader>xd` | N | LSP buffer | Open the diagnostic float |

Symbol rename updates buffers across files; it does not replace arbitrary
matching text or automatically save the edits. `:w` saves the current buffer;
`:wa` saves all modified buffers, including other files changed by rename.

Neovim's default `grr`, `grn`, `gra`, `gri`, `grt`, and `grx` Normal maps and
`gra` Visual map are deliberately removed. This lets the shorter `gr` references map
run without waiting for a chord timeout.

Symbol navigation opens a floating Glance popup with a code preview and grouped
results, including when there is only one result. Select a location and press
Enter to jump, or dismiss the popup to stay in the original file. See the Glance
defaults below for navigation inside the popup.

### Rust-only

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>uh` | N | Rust buffer | Toggle Rust inlay type hints |
| `<F13>` | N | Rust buffer | Toggle Rust inlay type hints; Ghostty sends F13 for Option+Command+I |
| `<leader>xr` | N | Rust buffer | Render the full `rustc` diagnostic |
| `<leader>xe` | N | Rust buffer | Explain the current error with `rustc --explain` |

### Haskell-only

These exist in Haskell, literate Haskell, Cabal, and Cabal-project buffers.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>lhh` | N | Search Hoogle for a signature |
| `<leader>lhe` | N | Evaluate code snippets in comments |
| `<leader>lhp` | N | Open the Cabal or `package.yaml` project file |
| `<leader>lhr` | N | Toggle the package GHCi REPL |
| `<leader>lhf` | N | Toggle a GHCi REPL for the current file |
| `<leader>lhq` | N | Quit the GHCi REPL |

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
| `<leader>xx` | N | Global | Toggle all diagnostics in Trouble |
| `<leader>xX` | N | Global | Toggle current-buffer diagnostics in Trouble |
| `<leader>xq` | N | Global | Toggle the quickfix list in Trouble |
| `<leader>xl` | N | Global | Toggle the location list in Trouble |

## Debugging

The first debug key loads the DAP stack. The UI also opens automatically when a
session initializes and closes when it terminates or exits.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>dd` | N | Open DAP UI and start/continue |
| `<leader>d<Space>` | N | Start or continue |
| `<leader>dl` | N | Step into |
| `<leader>dj` | N | Step over |
| `<leader>dh` | N | Step out |
| `<F1>` | N | Step out |
| `<F2>` | N | Step over |
| `<F3>` | N | Step into |
| `<leader>d-` | N | Restart debug session |
| `<leader>d_` | N | Terminate session, close UI, and restore line numbers |
| `<leader>du` | N | Toggle DAP UI and restore line numbers |
| `<leader>db` | N | Toggle a persistent breakpoint |
| `<leader>dgt` | N | Set DAP log level to TRACE |
| `<leader>dge` | N | Open the DAP log |

## Folds

| Keys | Mode | Action |
| --- | --- | --- |
| `zf` | N | Collapse every function/method body in the file into a semantic outline |
| `zF` | N | Open every function/method fold in the file |
| `zq` | N | Collapse function/method bodies only in the enclosing `impl`/class/trait |
| `zQ` | N | Open function/method folds only in the enclosing `impl`/class/trait |
| `zK` | N | Peek inside the closed fold under the cursor |
| `zm` / `{count}zm` | N | Close one or `{count}` more fold levels across the file |
| `zr` / `{count}zr` | N | Open one or `{count}` more fold levels across the file |
| `zR` | N | Open every fold |
| `zM` | N | Close every fold |

The outline actions use Treesitter's `@function.outer` and `@class.outer`
textobjects, so methods and their enclosing `impl`/class/trait are selected by
syntax rather than numeric fold depth. These mappings replace native `zf{motion}`
(create a manual fold over a motion) and `zF` (create a manual fold over counted
lines). `zm` and `zr` retain Vim's relative level-stepping semantics but route
through UFO so its pinned `foldlevel` does not desynchronize provider folds.
Entering level mode installs Treesitter fold ranges synchronously, with
indentation fallback, so stepping does not wait for an asynchronous LSP fold
response. Native `za`, `zo`/`zc`, `zO`/`zC`, `zj`/`zk`, and `zv` remain
available. `K` retains Neovim's normal LSP-hover/keyword behavior, and `<Tab>`
retains its normal-mode jump behavior.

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

Blink's configured `default` preset supplies these Insert-mode maps. Each falls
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

Enter, terminal pastes, and native `p`/`P` puts leave Markdown source line breaks
alone while editing. Saving reflows all paragraphs at 80 columns, preserving
Markdown structures and blank lines between paragraphs.

Marksman supplies Markdown LSP navigation: `K` shows the linked section in a
hover popup, `gd` peeks at its definition in Glance, and `gr` peeks at references.
Press Enter in Glance to jump to the selected definition. These work on explicit
Markdown/wiki links, including links to headings in another file.

| Keys | Mode | Scope | Action |
| --- | --- | --- | --- |
| `<leader>um` | N | Markdown buffer | Toggle inline Markdown rendering for this buffer |
| `<leader>lv` | N | Markdown/text buffer | Toggle Vale linting and its diagnostics for this buffer |

`:RenderMarkdown buf_toggle` also toggles rendering for the current buffer.
The current line shows raw syntax; surrounding headings, links, and tables stay
rendered in Normal and Insert modes.

`:ValeToggle` performs the same linting toggle as `<leader>lv`. Vale starts enabled in each buffer;
disabling it hides its diagnostics and pauses automatic checks until re-enabled.
Re-enabling runs Vale immediately. These controls require `vale` on PATH.

Obsidian installs these Normal-mode maps in Markdown buffers:

| Keys | Action |
| --- | --- |
| `gf` | Follow the Markdown/wiki link under the cursor; fall back to normal `gf` |
| `<leader>ch` | Cycle the checkbox under the cursor |
| `<CR>` | Context action: follow a link or toggle a checkbox |

Neovim's Markdown runtime also provides `]]`/`[[` for next/previous section and
`gO` for the document outline. In Markdown buffers those runtime maps take
precedence over the same global Treesitter class/type movement keys.

## Oil buffer

These maps apply only inside the editable Oil directory buffer. Normal Vim
editing commands—such as `dd` to delete a line and `p` to place it elsewhere—
compose file operations; `:write` applies the changes.

| Keys | Mode | Action |
| --- | --- | --- |
| `<CR>` | N, V, O | Open entry |
| `-` | N | Parent directory |
| `_` | N | Open Neovim's working directory |
| `q` / `<C-c>` | N | Close Oil and restore the previous buffer |
| `<C-l>` | N, V, O | Refresh directory |
| `gv` / `<C-s>` | N, V, O | Open entry in a vertical split |
| `gh` / `<C-h>` | N, V, O | Open entry in a horizontal split |
| `gt` / `<C-t>` | N, V, O | Open entry in a new tab |
| `gp` / `<C-p>` | N, V, O | Toggle preview |
| `` ` `` | N | `:cd` to the Oil directory |
| `g~` | N | Set the tab-local directory to the Oil directory |
| `gs` | N | Change sort order |
| `gx` | N, V, O | Open entry with an external application |
| `g.` | N | Toggle hidden files |
| `g\` | N | Jump to/from the trash directory |
| `g?` | N | Show Oil's key help |

The `g` variants for split/tab/preview are convenient local aliases for Oil's
Control-key defaults; unlock-first Zellij lets both forms reach Neovim.

## Plugin-window defaults

These keys are not authored individually in this repo; they come from the
default plugin setups selected here. They are included because they are useful
once one of the configured plugin windows is open.

### Telescope picker

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-n>` / `<Down>` | I | Next result |
| `<C-p>` / `<Up>` | I | Previous result |
| `j` / `k` | N | Next / previous result |
| `<CR>` | I, N | Open selected result |
| `<C-x>` / `<C-v>` / `<C-t>` | I, N | Open in split / vertical split / tab |
| `<Tab>` / `<S-Tab>` | I, N | Toggle selection and move down / up |
| `<C-q>` | I, N | Send results to quickfix and open it |
| `<M-q>` | I, N | Send selected results to quickfix and open it |
| `<C-u>` / `<C-d>` | I, N | Scroll preview up / down |
| `<C-f>` / `<C-k>` | I, N | Scroll preview left / right |
| `<PageUp>` / `<PageDown>` | I, N | Scroll result list |
| `<M-f>` / `<M-k>` | I, N | Scroll result list left / right |
| `<C-c>` | I | Close picker |
| `<Esc>` | N | Close picker |
| `<C-/>` (often `<C-_>`) | I | Show picker mappings |
| `?` | N | Show picker mappings |
| `H` / `M` / `L` | N | Move to top / middle / bottom result |
| `gg` / `G` | N | Move to first / last result |
| `<C-l>` | I | Complete the tag under the prompt cursor |
| `<C-r><C-w>` / `<C-r><C-a>` | I | Insert the original word / WORD into the prompt |
| `<C-r><C-f>` / `<C-r><C-l>` | I | Insert the original filename / line into the prompt |
| `<C-w>` | I | Delete the previous prompt word |

`<C-j>` is deliberately a no-op in Telescope's Insert mode so it cannot add a
newline to the prompt.

### Glance popup

These Normal-mode defaults apply inside Glance. The popup initially focuses
the results list; the code preview is editable.

| Keys | Scope | Action |
| --- | --- | --- |
| `j` / `k`, `<Down>` / `<Up>` | List | Next / previous item |
| `<Tab>` / `<S-Tab>` | List, preview | Next / previous location, skipping groups and cycling |
| `<C-u>` / `<C-d>` | List | Scroll preview up / down |
| `<CR>` / `o` | List | Jump to selected location and close popup |
| `v` / `s` / `t` | List | Open selected location in vertical split / split / tab |
| `l` / `h` | List | Open / close result group |
| `<leader>l` | List, preview | Switch focus between list and code preview |
| `q` / `Q` / `<Esc>` | List | Close popup |
| `Q` | Preview | Close popup |
| `<C-q>` | List | Send locations to the built-in quickfix list |

Jump keys ignore queued callbacks after the popup closes.
`:Glance resume` reopens the most recently closed preview session.

### Harpoon quick menu

| Keys | Action |
| --- | --- |
| `<CR>` | Open selected Harpoon item |
| `q` / `<Esc>` | Close the menu |
| `:write` | Save edited list and close the menu |

### Dropbar picker and menu

After `<leader>;`, press one of the displayed `a`–`z` pivot labels to choose a
breadcrumb. If that component opens a menu:

| Keys | Action |
| --- | --- |
| `<CR>` | Select the component under the cursor |
| `i` | Open fuzzy finding within the menu |
| `q` / `<Esc>` | Close the menu |

### DAP UI

Actions apply only where the current DAP UI element supports them.

| Keys | Action |
| --- | --- |
| `<CR>` / double-click | Expand or collapse item |
| `o` | Open/jump to item |
| `d` | Remove item |
| `e` | Edit value/expression |
| `r` | Send item to REPL |
| `t` | Toggle item |
| `w` | Add item to watches |
| `q` / `<Esc>` | Close a DAP floating window |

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
instead of Oil. Diff-buffer `<leader>hs` and `<leader>hr` use CodeDiff's hunk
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

These panel fold keys replace the global UFO fold actions within the panel.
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
  instead of their editing or Oil meanings; Visual `S` replaces
  nvim-surround's Visual `S{char}`, and the explorer's `gy` copies the pull
  request URL.
- `<leader>e` focuses the changed-file explorer instead of Oil, `K` shows
  file/commit details instead of LSP hover, and `]h` / `[h` move between diff
  hunks instead of Gitsigns hunks.
- `<leader>f` runs Atlas's changed-file finder immediately, so Telescope's
  `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>fr`, and `<leader>fs` are
  unreachable there.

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
