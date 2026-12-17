# Neovim configuration

This directory is the source for `~/.config/nvim`. Chezmoi
symlinks it into place, `init.lua` loads the `declan` modules, and
[`lazy.nvim`](https://github.com/folke/lazy.nvim) discovers every plugin spec in
`lua/declan/lazy/`.

For the keyboard-oriented view of this setup, see [BINDINGS.md](BINDINGS.md).

## Startup and layout

```text
init.lua
└── lua/declan/init.lua
    ├── remap.lua       leader and global mappings
    ├── set.lua         editor options
    └── lazy_init.lua   lazy.nvim bootstrap and plugin discovery

lua/declan/lazy/        one plugin spec (or plugin family) per file
after/plugin/           shared LSP and Treesitter setup
after/ftplugin/         Markdown/text prose settings
scripts/                deterministic config, bindings, and agent-hook checks
lazy-lock.json          exact installed plugin revisions
undo/                   persistent undo data; not configuration
```

The editor uses Space as `<leader>`, two-space indentation, absolute and
relative line numbers, smart-case search, a permanent sign column, the
unnamed clipboard, and persistent undo under
`~/.config/nvim/undo`.

Code stays on one screen row per source line. Neovim's default `sidescroll=1`
and `sidescrolloff=0` shift the view one column at a time when the cursor
crosses a window edge. Horizontal wheel and trackpad scrolling is disabled.
Vertical scrolling keeps its default speed.

Editing windows use the full available width. Markdown wraps visually at word
boundaries with indented continuations. Markdown leaves `textwidth` at its
default of 0 while editing. On save, Conform runs Prettier with
`--prose-wrap always --print-width 80`. This joins soft line breaks within
paragraphs and counts link destinations toward the width. Long URLs can exceed
80 columns. Blank lines separate paragraphs and Markdown hard breaks stay intact.

Plain text wraps visually and uses native 80-column wrapping while typing with list indentation.
Both Markdown and plain text hide `listchars`.

Render-markdown displays H1 flush left and indents each deeper heading and
its body by two more spaces. This visual indentation adds no spaces to the file.

On macOS, startup replaces inherited `C.UTF-8` values in `LANG`, `LC_CTYPE`,
and `LC_ALL` with `en_US.UTF-8`. This keeps Perl-based tools such as Blink's
binary checksum check working even when the editor bypasses shell startup.

## Plugin index

The table includes every plugin pinned in `lazy-lock.json`, including support
libraries. “Configured by” points to the owning spec;
dependencies inherit that spec's load path unless noted otherwise.

| Plugin | What it does here | Configured by |
| --- | --- | --- |
| `lazy.nvim` | Bootstraps and manages the plugin graph; scans `declan.lazy` and suppresses change-detection notifications. | `lua/declan/lazy_init.lua` |
| `nvim-treesitter` | Installs parsers, starts syntax highlighting, and supplies syntax-aware indentation for configured filetypes. | `lazy/treesitter.lua`, `after/plugin/treesitter.lua` |
| `nvim-treesitter-textobjects` | Adds function/class/argument text objects and structural movement. | `lazy/treesitter.lua` |
| `blink.cmp` | Completion from LSP, paths, snippets, and the current buffer; automatically shows documentation and uses its `default` key preset. | `lazy/blink.lua` |
| `friendly-snippets` | Supplies language templates to Blink's native snippet source, including Rust functions and trait implementations. | `lazy/blink.lua` |
| `nvim-autopairs` | Inserts paired delimiters while typing, skips existing closing delimiters, and handles Enter/Backspace inside empty pairs; loads on InsertEnter. | `lazy/autopairs.lua` |
| `nvim-ts-autotag` | Closes and renames HTML/JSX/TSX tags while typing, using Treesitter. | `lazy/autotag.lua` |
| `nvim-surround` | Adds, changes, and deletes paired delimiters, tags, and function-call surrounds. | `lazy/surround.lua` |
| `nvim-origami` | Uses native folds with LSP, Treesitter, then indentation as fallback. Shows line counts and Git changes on closed folds. | `lazy/origami.lua` |
| `snacks.nvim` | File explorer, pickers, reference highlighting, indent guides, Zen mode, GitHub, Lazygit, large files, and LSP-aware file renames. | `lazy/snacks.lua`, `after/plugin/lsp.lua` |
| `plenary.nvim` | Shared Lua utility library for Harpoon and Obsidian. | dependency |
| `harpoon` (`harpoon2`) | Maintains a short working set of files with a quick menu and direct slots 1–4. | `lazy/harpoon.lua` |
| `nvim-web-devicons` | Supplies file and language icons to Snacks, Lualine, render-markdown, and Atlas. | dependency |
| `trouble.nvim` | Lists diagnostics, quickfix entries, and location-list entries. `:Trouble symbols toggle` opens the current file’s LSP outline on the right. | `lazy/trouble.lua` |
| `mason.nvim` | Installs and manages editor tooling in Neovim. | `lazy/mason.lua` |
| `mason-lspconfig.nvim` | Bridges Mason packages to Neovim LSP and ensures the shared servers below are installed. | `lazy/mason.lua`, `after/plugin/lsp.lua` |
| `nvim-lspconfig` | Supplies server definitions used by Neovim's native `vim.lsp.config`/`vim.lsp.enable` APIs. | `lazy/mason.lua`, `after/plugin/lsp.lua` |
| `rustaceanvim` | Starts `rust-analyzer` and provides Rust compiler diagnostics and error explanations. | `lazy/rustaceanvim.lua` |
| `conform.nvim` | Formats supported filetypes on save, preferring configured CLI formatters and falling back to LSP formatting. | `lazy/conform.lua` |
| `nvim-lint` | Runs Vale for Markdown and text after reads/writes and when leaving Insert mode; `<leader>lv` or `:ValeToggle` toggles linting and Vale diagnostics for the current buffer (default on). Re-enabling checks immediately. The plugin is skipped if `vale` is unavailable. | `lazy/lint.lua` |
| `codediff.nvim` | VS Code-style side-by-side or inline diffs for local changes, revisions, pull requests, history, and conflicts. Loads on `:CodeDiff`. | `lazy/codediff.lua` |
| `atlas.nvim` | Reviews GitHub pull requests through the authenticated `gh` CLI: PR dashboard, side-by-side review diffs, comment threads, suggestions, private notes, and review submission. Loads on `:Atlas`. | `lazy/atlas.lua` |
| `gitsigns.nvim` | Shows Git hunks, immediate current-line blame, hunk navigation/staging/reset/preview, and index diffs. | `lazy/gitsigns.lua` |
| `nvim-scrollbar` (`v1`) | Shows the visible portion of the file, cursor position, diagnostics, and Git changes along the right edge; skips special buffers such as picker panels. | `lazy/scrollbar.lua` |
| `gruvbox.nvim` | Supplies the base highlights for Kiln before UI plugins initialize. | `lazy/colorscheme.lua`, `colors/kiln.lua` |
| `lualine.nvim` | Shows the mode, relative filename, filetype, location and progress in Kiln colors. | `lazy/lualine.lua` |
| `render-markdown.nvim` | Renders Markdown inline in Normal, command-line, and Insert modes, revealing syntax on the cursor line. Headings use built-in H1–H6 icons without background bands. Links have no extra icons. Tables render with aligned cells and borders. `<leader>um` toggles rendering for the current Markdown buffer. | `lazy/render-markdown.lua` |
| `obsidian.nvim` | Adds wiki/Markdown link following, checkbox actions, and note commands to every Markdown file, treating the current file's directory as its workspace. Its UI renderer and `nvim-cmp` integration are disabled. | `lazy/obsidian.lua` |

## Kiln colors

[Kiln](colors/kiln.lua) shares its [palette](lua/declan/kiln.lua) with
Lualine. Its `#12120C` background matches Gruvbox Kiln in Ghostty and Rex.
Run `:colorscheme kiln` to reapply the editor colors.

In Rust, methods are amber, receivers are green, and parameters are bone.
The [Rust query](queries/rust/highlights.scm) gives named method receivers
such as `pedal` in `pedal.process(input)` priority over parameter colors.
Generic type parameters turn copper when rust-analyzer supplies semantic tokens.

## Snacks navigation and editing

`<leader>e` toggles Explorer. Opening a directory opens the same sidebar.
In Normal mode, press `<C-h>` in an editor to focus the open tree and
`<C-l>` in the tree to return to the editor without opening a file.
Explorer follows the current file and shows Git changes without diagnostic
counts. Dotfiles and Git-ignored entries are visible by default. The `.git`
directory is excluded. Select a file, press `r`, edit the proposed path and
press Enter to rename it immediately. Use an unused destination and save edits
first. Deletion uses system trash when available and can be permanent otherwise.

In the Explorer tree, `/` searches the visible rows without filtering them.
Use `n` and `N` to move between matches. Press `i` to filter across the
directory, including entries outside the visible rows.

`<leader><Space>` searches buffers, recent files and project files together.
`<leader>fc` shows changed files with a diff preview. File search and grep
exclude `node_modules`, `dist`, and `target`. Snacks handles `vim.ui.select`
menus. See [BINDINGS.md](BINDINGS.md#files-search-and-harpoon) for the pickers.

Words highlights references to the symbol under the cursor when an attached
server supports document highlighting. Indent draws guides and highlights the
current scope without animation. Scrolling stays native. `<leader>z` toggles
a centered Zen window on demand.

`<leader>gg` opens Lazygit in a terminal window. Use `<leader>gp` for pull
requests and `<leader>gi` for issues through Snacks and the authenticated
`gh` CLI. Atlas remains available for side-by-side review and private notes.

### File renaming and large files

Snacks loads at startup so Bigfile can classify the first file before language
tools attach. Files larger than 1.5 MiB or averaging over 1,000 bytes per line
use the `bigfile` filetype with basic syntax highlighting. This skips ordinary
filetype-specific LSP and Treesitter startup.

Use `<leader>cR` to rename a saved file. The mapping checks for unsaved
changes and an existing destination before handing the move to Snacks.
Supporting language servers can update imports in other buffers. Review those
edits before saving them. The Explorer’s own `r` action uses the standard
Snacks prompt, without the additional checks in `<leader>cR`.

## Reviewing changes with CodeDiff

`:CodeDiff` opens local changes with a file explorer and side-by-side diffs.
Use `:CodeDiff --inline` for a single code pane, or press `t` in a diff view to
switch layouts. `:CodeDiff main HEAD` compares revisions, and
`:CodeDiff history` opens commit history.

`:CodeDiff pr 24` fetches a pull request from `origin` and compares its head
against its merge base without checking out a branch. It stores fetched commits
in private Git refs and uses the remote's existing Git authentication, including
SSH for this dashboard repository. It does not require GitHub CLI. Use Snacks GitHub
or [Atlas](#reviewing-pull-requests-with-atlas) for comments and reviews.

CodeDiff automatically downloads its matching native diff library on first use
and after updates, plus its repository watcher when needed. `:CodeDiff install`
explicitly installs the diff library. Its prerequisites
are Git and a download tool (`curl` or `wget` on macOS/Linux); a compiler is not
required when a matching release binary is available.

Press `g?` for contextual key help. Review navigation and editing actions are
listed in [BINDINGS.md](BINDINGS.md#codediff-views).

## Reviewing pull requests with Atlas

`:Atlas review` picks an open pull request in the current repository;
`:Atlas review 123`, a pull-request URL, or `:Atlas review .` (the current
branch's pull request) opens one directly. `:Atlas pulls .` opens the
pull-request dashboard, and `:Atlas` alone shows a command picker.

Atlas automatically uses Snacks for its picker menus.

The dashboard has Atlas's default Me tab (`involves:@me`) and a My PRs tab
(`author:@me`). `@me` refers to the active GitHub CLI account.

Reviews open in AtlasDiff with a side-by-side layout. The viewer is pinned to
`AtlasDiff` rather than `auto`, which would select CodeDiff because it is
installed: Atlas's CodeDiff integration relies on CodeDiff internals. CodeDiff
remains the viewer for local changes and revisions.

Comments made with `c` collect in a pending review that `<leader>gs` submits;
`C` posts a comment immediately. Notes (`<leader>n`) stay local and are never
posted to GitHub.

Atlas sends every GitHub request through `gh`, so the active account must
have read access to the repository. Atlas recognizes a repository only
when a remote's host is `github.com` (or `GH_HOST`). SSH host
aliases such as `git@github-work:owner/repo.git` are not treated as GitHub
remotes. Run
`:checkhealth atlas` after `:Atlas` or `:Lazy load atlas.nvim` has loaded the
plugin; before that, Neovim reports no health check for it.

Atlas's own statusline is disabled because enabling it sets the global
`laststatus = 3` when the plugin loads. Atlas windows use Lualine like every
other window, and statuslines stay per window.

The diff's LSP mode (`pulls.diff.lsp`) is off. Enabling it backs the new side
of each review with a temporary worktree so language servers attach, which in
large repositories means a cold language-server index for every review.

Press `g?` in any Atlas window for its keys. The review flow is listed in
[BINDINGS.md](BINDINGS.md#atlas-pull-request-review).

## Language tooling

### LSP servers

Mason installs the following shared servers. Mason-lspconfig automatically
enables installed servers except `rust_analyzer` and `hls`. Rustaceanvim starts
Rust’s server and HLS stays inactive.

| Server | File/domain |
| --- | --- |
| `lua_ls` | Lua; configured to recognize the `vim` global |
| `ts_ls` | JavaScript and TypeScript |
| `pyright` | Python |
| `clangd` | C and C++ |
| `eslint` | Project JavaScript/TypeScript linting |
| `jsonls` | JSON and JSON-with-comments |
| `taplo` | TOML |
| `yamlls` | YAML |
| `marksman` | Markdown links, heading definitions, hover previews, and references |
| `kotlin_lsp` | Official JetBrains Kotlin server; completion, diagnostics, navigation, and semantic highlighting |

Blink supplies completion capabilities and Neovim advertises folding support.
LSP buffers get symbol navigation, references, call hierarchy, diagnostics,
rename, code actions, and inlay hints.

Kotlin uses Mason's `kotlin-lsp` package (`intellij-server --stdio`). The
server detects Gradle settings/build files, Maven `pom.xml`, or `workspace.json`
as project roots. Android Gradle support is experimental upstream. Kotlin
Treesitter highlighting works independently of server startup and indexing.

`gd` calls Neovim's LSP definition action. A single target opens directly
and multiple targets go to the quickfix list. Native `gri`, `grt`, and `grr`
find implementations, type definitions, and references. Use `<C-o>` or `H`
to return to the previous location.

Markdown uses Marksman through Mason. On a Markdown link, `K` previews the
linked section and `gd` jumps to its definition.
Cross-file navigation uses the nearest `.marksman.toml` or Git root. For a
notes folder outside Git, add an empty `.marksman.toml` at its root.

Rustaceanvim starts `rust-analyzer` from Neovim's PATH. Check the selected
binary with `:echo exepath('rust-analyzer')`. Mason can provide the executable
while Rustaceanvim owns the client.

On save, rust-analyzer runs `cargo check` for the package containing the edited
file when it can identify one. It uses a separate target directory and skips
`--all-targets`. A package can span multiple files. Use `<leader>xx` for
diagnostics in the current file or `<leader>xX` for all available diagnostics.
Run `cargo check --workspace` to catch breakage in other workspace members.

Diagnostics update while typing. Errors and warnings show their first message
line as compact virtual text beside the code, including on the cursor line.
Diagnostic virtual lines are disabled so messages do not push code down.
Hints and full messages remain available through the diagnostic float
(`<C-w>d`). Rust’s full compiler rendering uses `<leader>xr`, and
`<leader>xe` explains the error. Inlay hints start enabled. `<leader>uh`
toggles them in the current LSP buffer.
Use `grn` for symbol rename and `gra` for code actions.
`[d` and `]d` navigate diagnostics without automatically opening a float.
On Neovim 0.12.x, the shared LSP setup drops stale inlay hints that extend
past the end of a line. Remove this guard once the fix for
[Neovim issue 39772](https://github.com/neovim/neovim/issues/39772) is included
in the installed release.

### Formatting

Conform runs before save with a two-second timeout:

| Filetype | Formatter chain |
| --- | --- |
| Lua | `stylua` |
| Python | `black` |
| JavaScript, TypeScript, JSX/TSX, JSON/JSONC, YAML, MDX | `prettierd`, then `prettier` |
| Markdown | `prettier` with prose wrapping at 80 columns |
| TOML | `taplo` |
| Shell | `shfmt` |
| Rust | `rustfmt` |
| C/C++ | `clang-format` |

Where two formatters are listed, only the first available one runs. If no configured CLI
formatter is available, Conform asks the attached LSP to format.

Conform uses its built-in executable lookup. `:ConformInfo` shows which
formatters Neovim found. For Rust, `:echo exepath('rustfmt')` should point
to a formatter that runs on this machine.

### Treesitter

Parsers are installed for Bash, HTML, JavaScript, JSON, Kotlin, Lua, Markdown,
Markdown inline syntax, Python, Rust, TOML, TSX, TypeScript, and YAML.
Neovim maps each filetype to its parser. The same list controls installation,
highlighting, and indentation, including JSX, TSX, JSONC and shell aliases.
Markdown keeps native list indentation while typing.

## Other local behavior

- Rust snippets include `fn`, `pfn` (public function), and `impl-trait`. Select
  the snippet in Blink and accept with Ctrl-Y, then use Tab/Shift-Tab to move
  between placeholders. Blink uses Neovim's native snippet engine.
- Origami starts files unfolded and pauses folding during searches. Native
  fold commands control the view. Horizontal motions keep their normal behavior.

## External tools

Chezmoi links this directory to `~/.config/nvim`. Use `brew bundle` for
the root `Brewfile` dependencies. Some configured features still depend on
tools being available from the project, system, or Mason:

- Snacks uses `fd` for file search, `rg` for grep, and `git` for repository views.
- GitHub pickers and Atlas use `gh`. The Lazygit window requires `lazygit`.
- Formatting: the formatter executables listed above.
- Prose linting: `vale` (optional; `nvim-lint` does not load without it).
  Vale's macOS user config is `~/Library/Application Support/vale/.vale.ini`.
  The local `Rhetoric` vocabulary accepts pistis/pisteis, apodeixis, and
  enthymeme forms through `styles/config/vocabularies/Rhetoric/accept.txt`
  beside that config. Add accepted terms there; this vocabulary is local
  machine configuration, not installed by this dotfiles repository.
- Mason automatically installs the shared language servers. For Rust, provide
  `rust-analyzer` on Neovim's PATH, for example via `:MasonInstall rust-analyzer`.

## Maintenance

- `:Lazy` opens the plugin manager; `:Lazy sync` installs, updates, and cleans
  plugins while refreshing `lazy-lock.json`.
- `:Mason` shows installed language tools.
- `:ConformInfo` explains which formatter a buffer will use.
- `:checkhealth` checks Neovim and plugin dependencies.
- `scripts/check-config` checks StyLua, Lua syntax, headless startup, bindings,
  and lockfile documentation.
- `scripts/check-bindings` runs only the configured-binding coverage check.
- From the dotfiles root, `nvim --headless '+luafile nvim/scripts/tests/markdown_wrap.lua'`
  checks Markdown paste, wrapping on save, long links, code fences and repeat saves.
- `python3 scripts/agent_guard.py status` shows the private per-worktree edit
  counter and periodic-audit state.
- When adding or changing a mapping, update [BINDINGS.md](BINDINGS.md) beside
  the code that defines it.

## Agent safeguards

Codex and Claude Code share the deterministic guard in
`scripts/agent_guard.py`. Their repository-local lifecycle hooks take a content
baseline at the start of a prompt, detect net Neovim configuration changes,
and prevent the agent from finishing while fast checks or binding
documentation are stale.

A successful configuration-changing agent turn increments a counter stored
inside the worktree's private Git directory. On the tenth turn—or immediately
after `lazy-lock.json` changes—the guard requires the platform's configured
read-only Neovim auditor. A passing audit is tied to the exact configuration
fingerprint and resets the counter; another configuration change invalidates
that pass.

- Layout and Lua conventions: [STYLE.md](STYLE.md)
- Periodic review contract: [AUDIT.md](AUDIT.md)
- Canonical scoped instructions: `AGENTS.md` (`CLAUDE.md` points to it)
- Codex adapter: `../.codex/hooks.json` and
  `../.codex/agents/nvim-auditor.toml`
- Claude adapter: `../.claude/settings.json` and
  `../.claude/agents/nvim-auditor.md`

Both clients require the repository hooks to be trusted before they run. Use
their `/hooks` browser to inspect the exact commands first.
