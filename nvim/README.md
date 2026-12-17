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
    ├── lazy_init.lua   lazy.nvim bootstrap and plugin discovery
    └── pdf.lua         open PDFs in tdf instead of a buffer

lua/declan/lazy/        one plugin spec (or plugin family) per file
after/plugin/           shared LSP, Treesitter, and color setup
after/ftplugin/         Markdown/text prose settings
scripts/                deterministic config, bindings, and agent-hook checks
lazy-lock.json          exact installed plugin revisions
undo/                   persistent undo data; not configuration
```

The editor uses Space as `<leader>`, two-space indentation, absolute and
relative line numbers, smart-case search, horizontal scrolling without soft
wrapping, a permanent
sign column, the unnamed clipboard, and persistent undo under
`~/.config/nvim/undo`.

Long lines scroll horizontally one column at a time, keeping eight columns
visible beside the cursor where possible. Native `zh`/`zl` scroll left/right;
`zH`/`zL` scroll by half a window.

Files use the full available window width, including in fullscreen and new
tabs. No Neck Pain is disabled, so there are no added blank side margins.

Markdown windows also wrap long lines visually at word boundaries, with indented
continuations. This keeps pasted text and headings visible even when source
reflow leaves them intact; visual wrapping does not insert newlines into the file.

Markdown and plain-text buffers use an 80-column source wrap width, preserve
list indentation while wrapping, and hide `listchars`. Markdown reflows all
paragraphs only on save, using Treesitter to preserve code blocks, tables,
headings, and intentional hard breaks. Typing, pasting, pressing Enter, and leaving
Insert mode do not reflow the source. On save, a single newline within a paragraph
is normalized by the existing wrapping rules; a blank line keeps paragraphs
separate. Saving formats the whole buffer regardless of the cursor position or
which paragraphs were edited, and reflow stays in the same undo step as the edit.
Plain-text buffers retain native wrapping while typing.
Inline links count only their labels toward the wrap width: destinations and
optional titles stay intact without forcing early breaks. Complete links remain
together, so a label longer than the wrap width can exceed it. Paragraphs without
inline links retain native formatting. The source wrapper lives in
`lua/declan/prose.lua` and `lua/declan/markdown_wrap.lua`.

Rendered Markdown sections also indent by two spaces per heading level: H1 is
flush left, H2 and its body indent two spaces, H3 and its body four, and so on.
This is visual indentation supplied by render-markdown; it adds no spaces to the
file and is separate from the source paragraph's 80-column wrap width.

On macOS, startup replaces inherited `C.UTF-8` values in `LANG`, `LC_CTYPE`,
and `LC_ALL` with `en_US.UTF-8`. This keeps Perl-based tools such as Blink's
binary checksum check working even when the editor bypasses shell startup.

## Plugin index

The table includes every plugin pinned in `lazy-lock.json`, including support
libraries and debugger adapters. “Configured by” points to the owning spec;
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
| `nvim-ufo` | Provides folding with an LSP → Treesitter → indent fallback, fold-count virtual text, semantic file/container outline actions, and fold peeking. | `lazy/ufo.lua` |
| `promise-async` | Promise implementation used by UFO's asynchronous provider fallback. | `lazy/ufo.lua` |
| `telescope.nvim` | Finds files, Git files, buffers, and text; ignores `.git`, `node_modules`, `dist`, and `target`. | `lazy/telescope.lua` |
| `telescope-fzf-native.nvim` | Compiled FZF sorter used by Telescope and optional fuzzy matching in Dropbar menus. | `lazy/telescope.lua`, `lazy/dropbar.lua` |
| `glance.nvim` | VS Code-style floating symbol previews with a grouped results list; loads on the `Glance` command. | `lazy/glance.lua`, `after/plugin/lsp.lua` |
| `plenary.nvim` | Shared Lua utility library for Telescope, Harpoon, and Obsidian. | dependency |
| `harpoon` (`harpoon2`) | Maintains a short working set of files with a quick menu and direct slots 1–4. | `lazy/harpoon.lua` |
| `oil.nvim` | Replaces netrw with an editable directory buffer; operations are applied with `:write`, deletion goes to trash, and hidden files are shown. | `lazy/oil.lua` |
| `oil-git.nvim` | Adds Git status decorations to Oil, including directory highlights. | `lazy/oil.lua` |
| `oil-lsp-diagnostics.nvim` | Shows aggregated LSP diagnostics beside files/directories in Oil. | `lazy/oil.lua` |
| `nvim-web-devicons` | Supplies file/language icons to Oil, Lualine, render-markdown, Atlas, and the currently disabled Markview setup. | dependency |
| `dropbar.nvim` | Renders a file-and-symbol breadcrumb winbar using LSP with Treesitter fallback; the breadcrumb is keyboard-pickable. | `lazy/dropbar.lua` |
| `trouble.nvim` | Presents diagnostics, quickfix entries, and location-list entries in a navigable problem view. | `lazy/trouble.lua` |
| `mason.nvim` | Installs and manages editor tooling in Neovim. | `lazy/mason.lua` |
| `mason-lspconfig.nvim` | Bridges Mason packages to Neovim LSP and ensures the shared servers below are installed. | `lazy/mason.lua`, `after/plugin/lsp.lua` |
| `nvim-lspconfig` | Supplies server definitions used by Neovim's native `vim.lsp.config`/`vim.lsp.enable` APIs. | `lazy/mason.lua`, `after/plugin/lsp.lua` |
| `rustaceanvim` | Owns `rust-analyzer`, Rust diagnostics, error explanations, and Rust-specific inlay-hint controls. | `lazy/rustaceanvim.lua` |
| `haskell-tools.nvim` | Owns HLS and adds Hoogle, evaluation, project-file, and GHCi tools. | `lazy/haskell-tools.lua` |
| `conform.nvim` | Formats supported filetypes on save, preferring configured CLI formatters and falling back to LSP formatting. | `lazy/conform.lua` |
| `nvim-lint` | Runs Vale for Markdown and text after reads/writes and when leaving Insert mode; `<leader>lv` or `:ValeToggle` toggles linting and Vale diagnostics for the current buffer (default on). Re-enabling checks immediately. The plugin is skipped if `vale` is unavailable. | `lazy/lint.lua` |
| `codediff.nvim` | VS Code-style side-by-side or inline diffs for local changes, revisions, pull requests, history, and conflicts. Loads on `:CodeDiff`. | `lazy/codediff.lua` |
| `atlas.nvim` | Reviews GitHub pull requests through the authenticated `gh` CLI: PR dashboard, side-by-side review diffs, comment threads, suggestions, private notes, and review submission. Loads on `:Atlas`. | `lazy/atlas.lua` |
| `gitsigns.nvim` | Shows Git hunks, immediate current-line blame, hunk navigation/staging/reset/preview, and index diffs. | `lazy/gitsigns.lua` |
| `nvim-scrollbar` (`v1`) | Shows the visible portion of the file, cursor position, diagnostics, and Git changes along the right edge; skips special buffers such as Oil and plugin panels. | `lazy/scrollbar.lua` |
| `no-neck-pain.nvim` | **Disabled** so editing windows use the full available width. | `lazy/no-neck-pain.lua` |
| `nord.nvim` | Provides classic Nord syntax colors with the editor background disabled over the existing terminal background. | `lazy/colorscheme.lua`, `after/plugin/colors.lua` |
| `zenbones.nvim` | Retains the published grayscale Zenwritten statusline. | `lazy/colorscheme.lua`, `lazy/lualine.lua` |
| `lush.nvim` | Supplies the color-generation engine used by Zenbones and Zenwritten. | dependency |
| `lualine.nvim` | Renders the published Zenwritten statusline and shows the filename relative to the working directory. | `lazy/lualine.lua` |
| `render-markdown.nvim` | Renders Markdown inline in Normal, command-line, and Insert modes, revealing syntax on the cursor line. Headings use built-in H1–H6 icons and bold Nord blue text with no background band. Links use Nord blue without icons; tables render with aligned cells and borders. `<leader>um` toggles rendering for the current Markdown buffer. | `lazy/render-markdown.lua`, `after/plugin/colors.lua` |
| `markview.nvim` | Prepared Markdown renderer with numbered, uncolored headings and raw markup in Insert mode. It remains **disabled** with `enabled = false`; render-markdown owns the active display. | `lazy/markview.lua` |
| `obsidian.nvim` | Adds wiki/Markdown link following, checkbox actions, and note commands to every Markdown file, treating the current file's directory as its workspace. Its UI renderer and `nvim-cmp` integration are disabled. | `lazy/obsidian.lua` |
| `nvim-dap` | Core Debug Adapter Protocol client and session control. | `lazy/dap.lua` |
| `nvim-dap-ui` | Supplies scopes, breakpoints, stacks, watches, REPL, and console panes; opens/closes with debug sessions. | `lazy/dap.lua` |
| `nvim-nio` | Async I/O dependency required by `nvim-dap-ui`. | `lazy/dap.lua` |
| `nvim-dap-python` | Registers debugpy adapters and default Python launch/pytest configurations. | `lazy/dap.lua` |
| `nvim-dap-vscode-js` | Connects `nvim-dap` to VS Code's JavaScript debugger through the `pwa-node` adapter. | `lazy/dap.lua` |
| `vscode-js-debug` | Built debugger implementation for JavaScript and TypeScript. | `lazy/dap.lua` |
| `persistent-breakpoints.nvim` | Persists breakpoints between sessions and reloads them when buffers are read. | `lazy/dap.lua` |

## Reviewing changes with CodeDiff

`:CodeDiff` opens local changes with a file explorer and side-by-side diffs.
Use `:CodeDiff --inline` for a single code pane, or press `t` in a diff view to
switch layouts. `:CodeDiff main HEAD` compares revisions, and
`:CodeDiff history` opens commit history.

`:CodeDiff pr 24` fetches a pull request from `origin` and compares its head
against its merge base without checking out a branch. It stores fetched commits
in private Git refs and uses the remote's existing Git authentication, including
SSH for this dashboard repository. It does not require GitHub CLI. GitHub
comments and review submission belong to [Atlas](#reviewing-pull-requests-with-atlas).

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

The dashboard has Atlas's default Me tab (`involves:@me`) and a My PRs tab
(`author:@me`). `@me` is whichever account the `gh` wrapper selects.

Reviews open in AtlasDiff with a side-by-side layout. The viewer is pinned to
`AtlasDiff` rather than `auto`, which would select CodeDiff because it is
installed: Atlas's CodeDiff integration relies on CodeDiff internals. CodeDiff
remains the viewer for local changes and revisions.

Comments made with `c` collect in a pending review that `<leader>gs` submits;
`C` posts a comment immediately. Notes (`<leader>n`) stay local and are never
posted to GitHub.

Atlas sends every GitHub request through `gh`, so the `gh` account in use must
be able to read the repository; the dotfiles `gh` wrapper selects the MAG
account when Neovim's working directory is under `~/mag`. Atlas recognizes a
repository only when a remote's host is `github.com` (or `GH_HOST`); SSH host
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

The shared LSP setup installs and enables these servers:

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

Rust is intentionally owned by `rustaceanvim`, and Haskell by
`haskell-tools.nvim`; neither is started by the shared LSP file. Every attached
server receives Blink completion capabilities and folding-range capabilities
for UFO. LSP buffers get symbol navigation, references, call hierarchy,
diagnostics, rename/code actions, document highlighting, and enabled inlay
hints.

Kotlin uses Mason's `kotlin-lsp` package (`intellij-server --stdio`). The
server detects Gradle settings/build files, Maven `pom.xml`, or `workspace.json`
as project roots. Android Gradle support is experimental upstream. Kotlin
Treesitter highlighting works independently of server startup and indexing.

`gd`, `gi`, `gy`, and `gr` open Glance popups for definitions, implementations,
type definitions, and references. The popup shows target code beside a grouped
results list without changing the editing layout. Enter jumps to the selected
location; Escape or `q` closes the results list. Even a single result opens a
preview. Glance uses the existing language servers rather than starting its own.
Jump mappings ignore queued callbacks after the popup closes, avoiding Glance's
missing `jump` method error when its session has already been destroyed.

Markdown uses Marksman through Mason. On a Markdown link, `K` previews the
linked section and `gd` opens its definition in Glance; Enter jumps there.
Cross-file navigation uses the nearest `.marksman.toml` or Git root. For a
notes folder outside Git, add an empty `.marksman.toml` at its root.

Rustaceanvim starts the pinned standalone rust-analyzer `2026-10-05` from
`~/.local/bin/rust-analyzer-2026-10-05`. Install the upstream
`rust-analyzer-aarch64-apple-darwin.gz` release there before opening Rust
files; the archive's SHA-256 is
`64d3f6b8aacd94a93a03298d7988dfa0c747f8a4fcc539a4e59d9c9f920ca62f`.
The rustup-provided rust-analyzer 1.98.0 panicked while computing diagnostics
for `websocket.rs`; the pinned server keeps native diagnostics enabled.
Workspace Cargo checking is enabled so compiler diagnostics run on startup
and on save, without requiring a manual flycheck.

Diagnostics update while typing. Errors and warnings show their first message
line as compact virtual text beside the code, including on the cursor line.
Diagnostic virtual lines are disabled so messages do not push code down.
Hints and full messages remain available through the diagnostic float
(`<leader>xd`); Rust's full compiler rendering uses `<leader>xr`, and
`<leader>xe` explains the error. `<leader>uh` toggles Rust inlay type hints.
Code changes use `<leader>cr` for symbol rename and `<leader>ca` for code actions.
`[d` and `]d` navigate diagnostics without automatically opening a float.
On Neovim 0.12.x, the shared LSP setup also drops stale, out-of-range inlay
hints before rendering to prevent an upstream redraw failure from hiding those
diagnostic messages.

### Formatting

Conform runs before save with a two-second timeout:

| Filetype | Formatter chain |
| --- | --- |
| Lua | `stylua` |
| Python | `black` |
| JavaScript, TypeScript, JSX/TSX, JSON/JSONC, YAML, Markdown/MDX | `prettierd`, then `prettier` |
| TOML | `taplo` |
| Shell | `shfmt` |
| Rust | `rustfmt` |
| C/C++ | `clang-format` |

Only the first available Prettier implementation runs. If no configured CLI
formatter is available, Conform asks the attached LSP to format.

`prettierd` prepends `/opt/homebrew/opt/node/bin` to its own PATH so its
daemon uses the same Node as Homebrew's launcher. This avoids startup failures
when the shell prefers Node 20, which rejects the launcher's TypeScript flag.

`rustfmt` uses the executable in `~/.cargo/bin` when available, otherwise
Homebrew's rustup executable. This supports both machines without using Mason's
incompatible formatter binary.

### Treesitter

Parsers are installed for Bash, Haskell, HTML, JavaScript, JSON, Kotlin, Lua, Markdown,
Markdown inline syntax, Python, Rust, TOML, TSX, TypeScript, and YAML.
Highlighting and Treesitter indentation are enabled for the corresponding
filetypes, including `javascriptreact`, `typescriptreact`, `jsonc`, and `sh`.
Markdown uses native indentation so paragraph reflow retains list indentation.

## Other local behavior

- Opening a local PDF (`nvim file.pdf`, `:e`, Oil, Telescope) never loads its
  bytes. Inside Rex, `tdf` opens in a split to the right of the editor and the
  editor window returns to the buffer it came from; quitting `tdf` closes that
  pane. Rex detection and session routing use `REX_BLOCK`; `REX_SESSION` is
  not required. Outside Rex, `tdf` opens in a terminal tab instead, at lower resolution
  because Neovim's terminal cannot display image protocols. Without `tdf` on
  `PATH`, PDFs behave normally. `:noautocmd edit file.pdf` opens the raw file.
- Rust snippets include `fn`, `pfn` (public function), and `impl-trait`. Select
  the snippet in Blink and accept with Ctrl-Y, then use Tab/Shift-Tab to move
  between placeholders. Blink uses Neovim's native snippet engine.
- Oil always hides `.git` but shows Git-ignored entries, which oil-git marks as
  ignored.
- UFO is disabled for special buffers such as Oil. New buffers start fully
  unfolded. Its semantic outline closes `@function.outer` textobjects while
  leaving structural containers visible; paired actions reopen functions for
  the whole file or only the current `impl`/class/trait. UFO-backed `zm`/`zr`
  mappings synchronously initialize Treesitter/indent folds and then close/open
  relative nesting levels across the file.
- Markdown headings have no background band; they use built-in level icons and bold Nord function blue across all six levels. Links use the same blue with underlines, overriding Nord’s green Markdown defaults.
- Classic Nord supplies syntax colors while leaving editor and floating-window
  backgrounds transparent over Ghostty's existing Zenwritten `#191919`
  background. Lualine retains its grayscale Zenwritten theme.

## External tools

Chezmoi installs the shared `Brewfile` dependencies and links this directory
to `~/.config/nvim`. Some configured features still depend on
tools being available from the project, system, or Mason:

- Search: `git` and `rg` (Telescope live grep).
- PDF viewing: `tdf` (currently `~/.local/bin/tdf`, not in the `Brewfile`) and,
  for the side pane, the `rex` CLI.
- Telescope/Dropbar FZF build: `make` and a C compiler.
- JavaScript debugging: `node`/`npm`; the adapter is built by Lazy.
- Python debugging: Mason's `debugpy` package at
  `~/.local/share/nvim/mason/packages/debugpy/venv/bin/python`.
- Formatting: the formatter executables listed above.
- Prose linting: `vale` (optional; `nvim-lint` does not load without it).
  Vale's macOS user config is `~/Library/Application Support/vale/.vale.ini`.
  The local `Rhetoric` vocabulary accepts pistis/pisteis, apodeixis, and
  enthymeme forms through `styles/config/vocabularies/Rhetoric/accept.txt`
  beside that config. Add accepted terms there; this vocabulary is local
  machine configuration, not installed by this dotfiles repository.
- Language servers: installed automatically by Mason except
  `rust-analyzer`/HLS, which are managed outside the shared ensure list.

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
  checks link-aware wrapping, cursor preservation, Markdown safeguards, undo/redo,
  manual line breaks, deferred paste reflow, and actual saves with format-on-save plugins.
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
