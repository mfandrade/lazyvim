# Neovim Configuration

A fast, minimal, and modular Neovim configuration built around native APIs (`vim.pack`, `vim.lsp.completion`, `vim.treesitter.foldexpr`, `vim._core.ui2`) and lightweight, lazy-loaded plugins.

---

## Architecture & Plugin Management

The entry point (`init.lua`) is organized into five folded sections (`fdm=marker`):

| Section | Responsibility |
| :--- | :--- |
| `0-#DISABLINGS` | Disables unused providers (`perl`, `ruby`, `python3`) and built-in plugins (`netrw`, `gzip`, `tar`, `zip`, `tutor`, `shada`, `spellfile`). |
| `1-#OPTIONS` | Core behavior, UI (`cmdheight = 0`, `laststatus = 3`, `scrolloff = 999`, `winborder = 'rounded'`), Treesitter folding, wildmenu, and diagnostics. |
| `2-#KEYMAPS` | Custom `map()`/`del()` helpers, blackhole registers, navigation, window/buffer/tab management, toggles, and completion controls. |
| `3-#AUTOCOMMANDS` | Smart whitespace trimming, dynamic indent guides, cursor restoration, help window navigation, and native LSP completion. |
| `4-#PLUGINS` | Custom `vim_pack_add` lazy-loader wrapping Neovim's built-in `vim.pack`. |

### Modular Specs (`lua/core/*.lua`)
Heavy or multi-part configurations live under `lua/core/` and return a plugin spec table consumed by `vim_pack_add`:
* `core.lspconfig` — Language servers and LSP settings.
* `core.treesitter` & `core.treesitter-textobjects` — Parsers, syntax, and text objects.
* `core.conform` — Code formatting mapped to the `=` operator (`==` preserves native line reindent).

### Custom Plugin Commands
| Command | Action |
| :--- | :--- |
| `:PackAdd <repo...>` | Install and load plugins (`user/repo` or full URL). |
| `:PackUpdate [name...]` | Update specific or all installed plugins. |
| `:PackDel <name...>` | Remove installed plugins from disk (with tab completion). |
| `:PackPrune` | Prompt and delete inactive plugins from disk. |

---

## Key Features & Learned Patterns

* **Zero-Clutter UI (`cmdheight = 0` + `ui2`):** Uses experimental `vim._core.ui2` for messages, `which-key` (`helix` preset) for key hints, and `vim.notify` for option toggles.
* **Custom Statusline (`mini.statusline`):**
  * Left: Mode badge, Git branch, diagnostics (`E`/`W`), file icon + name.
  * Right: Active macro indicator (`@q`, refreshed via `RecordingEnter`/`RecordingLeave`), cached file size (`vim.b.file_size`), OS fileformat icon, buffer index (`cur,total`), `line:virtcol`, and `percent%/total`.
* **Git-Aware Trailing Whitespace Trim (`BufWritePre`):** Trims trailing spaces only inside added/modified `gitsigns` hunks (preserving untouched legacy lines), falling back to the current line outside Git repos.
* **Dynamic Native Indent Guides (`leadmultispace`):** Syncs `listchars.leadmultispace` width (`| `) automatically with the effective `shiftwidth()` on `BufWinEnter`, `FileType`, and `OptionSet`.
* **Non-Destructive Registers:** `x`, `X`, `_`, `__`, `c`, `cc`, `C`, `S`, and visual `p` route deleted text to the blackhole register (`"_`), keeping the unnamed register intact. Use `Y` and `D` in visual mode to yank/delete to the system clipboard (`"+`).
* **Full-Buffer Text Object (`al`):** Selects the entire buffer in operator-pending mode (`yal`, `dal`, `=al`) and restores the exact viewport/cursor position via `winsaveview()`.
* **Smart Help Windows (`FileType = help`):** Opens help in a dedicated tab (`<C-w>T`), sets `scrolloff = 0`, and binds `<Tab>` / `<S-Tab>` to jump between `|tags|`, `<CR>` to follow, and `q` to close.
* **Native LSP Autocompletion:** Enabled on `LspAttach` via `vim.lsp.completion.enable(..., { autotrigger = true })` with `completeopt = 'menu,fuzzy,noselect,noinsert'`.

---

## Keybindings Quick Reference

**Leaders:** `<Space>` (Leader) | `\` (LocalLeader)

### General & Editing
| Key | Mode | Action |
| :--- | :--- | :--- |
| `kj` | `i` | Exit Insert mode |
| `<Esc>` | `n` | Clear search highlight and echo area |
| `<Esc><Esc>` | `t` | Exit terminal mode and close buffer |
| `<C-s>` | `n` | Save file (`:update`) |
| `<F1>` | `n` | Open `:help` for `<cword>` (or prompt) |
| `w` / `e` / `b` | `n,o,x` | CamelCase/snake_case subword motions (`nvim-spider`) |
| `sa` / `sd` / `sr` | `n,x` | Add / Delete / Replace surrounds (`mini.surround`) |
| `sf` / `sF` / `sh` / `sn` | `n` | Find forward / backward / highlight / n-lines surround |
| `<C-a>` / `<C-x>` | `n` | Increment/cycle values (`boole.nvim`, supports counts) |
| `<A-j>` / `<A-k>` | `n,x` | Move line or selection down / up and reindent |
| `<A-S-j>` / `<A-S-k>` | `n,x` | Duplicate line or selection down / up |
| `=` / `==` | `n,x` | Format via `conform` (`=`) / Native line indent (`==`) |
| `g=` / `g==` | `n,x` | Native reindent motion / line |
| `<` / `>` | `x` | Indent left / right and reselect |
| `<leader>0` | `n` | Jump to first non-blank character (`^`) |
| `<leader>j` | `n` | Join lines keeping cursor position (`mzJ`z`) |
| `<leader><punct>` | `n` | Append `. , ; \ : ) ] }` to EOL |
| `J` / `K` | `n` | Scroll viewport down / up 1 line (`<C-e>` / `<C-y>`) |
| `<C-d>` / `<C-u>` | `n` | Scroll half-page down / up centered (`zz`) |
| `n` / `N` | `n` | Next / Previous search centered (`zzzv`) |
| `'` / `` ` `` | `n,x,o` | Swapped: `'` jumps to exact mark, `` ` `` to line mark |

### Completion (`Insert` mode)
| Key | Action |
| :--- | :--- |
| `<Down>` / `<Up>` | Next / Previous popup menu item (disabled when menu closed) |
| `<Right>` | Confirm selected popup menu item |

### Panes, Buffers & Tabs
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<C-h/j/k/l>` | `n` | Focus left / down / up / right pane |
| `<C-Arrows>` | `n` | Smart-resize pane left / down / up / right |
| `<leader>-` / `<leader>\|` | `n` | Horizontal / Vertical split |
| `<leader>=` | `n` | Equalize pane sizes |
| `<leader>z` | `n` | Toggle pane zoom |
| `<leader>q` / `<leader>Q` | `n` | Quit window / Quit all |
| `H` / `L` | `n` | Previous / Next listed buffer (no wrap) |
| `<leader>bb` | `n` | Switch to alternate buffer (`<C-^>`) |
| `<leader>bd` / `<leader>bD` | `n` | Delete buffer / Force delete buffer |
| `<leader>bo` / `<leader>bh` | `n` | Delete other buffers / Delete hidden buffers |
| `]<Tab>` / `[<Tab>` | `n` | Next / Previous tab |
| `<leader><Tab><Tab>` | `n` | New tab |
| `<leader><Tab>d` / `o` | `n` | Close tab / Close other tabs |
| `<leader><Tab>1..9` | `n` | Go to tab #1–9 |

### Files & Search (`<leader>f`)
| Key | Action |
| :--- | :--- |
| `<leader>fn` | New empty buffer (`:enew`) |
| `<leader>ff` | Fuzzy `:find ` prompt (`path+=**`) |
| `<leader>fb` | Fuzzy `:buffer ` prompt |
| `<leader>f/` | Ripgrep `:grep ` prompt |
| `<leader>fw` | Ripgrep word under cursor |
| `<leader>ft` | Find all TODOs in quickfix (`TodoQuickFix`) |
| `<leader>fn` / `p` / `P` | Copy filename / relative path / absolute path to `+` |

### Code, LSP & Symbols (`<leader>c` & Outline)
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>k` | `n` | Hover documentation |
| `<leader>ca` | `n,x` | Code action |
| `<leader>ci` | `n` | Go to implementation |
| `<leader>cr` | `n` | Rename symbol |
| `<leader>cR` | `n` | Find references |
| `<leader>ct` | `n` | Go to type definition |
| `<leader>cC` | `n` | Run codelens |
| `<leader>co` | `n` | Document symbols (LSP) |
| `<leader>cd` / `<leader>cD` | `n` | Line diagnostic float / Diagnostics loclist |
| `<leader>o` | `n` | Toggle `Outline` sidebar (blocks, classes, methods, functions) |

*Inside **Outline** window:* `<CR>` jump & close · `p` preview · `h`/`zc` fold · `l`/`zo` unfold · `za` toggle fold · `zA` toggle all · `q`/`<Esc>` close.

### Git & Comments
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>g` | `n` | Open `LazyGit` |
| `]h` / `[h` | `n` | Next / Previous Git hunk |
| `<leader>h` | `n` | Preview hunk inline |
| `ih` | `o,x` | Select inner Git hunk text object |
| `]t` / `[t` | `n` | Next / Previous `TODO`/`FIXME`/`NOTE` comment |

### Toggles
| Key | Option / Plugin |
| :--- | :--- |
| `<leader>v` | Invisible characters (`list` / indent guides) |
| `<leader>w` | Line wrap (`wrap`) |
| `<leader>E` | Spaces vs. tabs (`expandtab`) |
| `<leader>C` | Cycle `conceallevel` (`0` → `3` → `1`) |
| `<leader>l` | Cycle line numbers (`number` → `relativenumber` → `off`) |
| `<leader>T` | Transparent background (`TransparentToggle`) |
| `:ColorizerToggle` | Inline virtual-text color previews |