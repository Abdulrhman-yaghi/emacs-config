# Emacs config

A modular Emacs 30 setup for web (HTML/CSS/Tailwind/JS/TS), PHP/Laravel,
Python/Django, C/C++ (CMake) and PostgreSQL. It uses VS Code-style keys
(`C-s` saves, `C-c`/`C-v` copy and paste), and the normal Emacs keys still work.

## Install

```sh
git clone <this repo> ~/.emacs.d
emacs            # packages install themselves on first start
emacs .          # open a folder like VS Code: file tree on the left
```

Requires **Emacs 30.1+**. Optional tools that get picked up when they're installed:
`clangd`, `pyright`, `ruff`, `intelephense`, `tsc` / `typescript-language-server`,
`vscode-html/css-language-server`, `tailwindcss-language-server`, `rass`,
`prettier`, `pint`, `blade-formatter`, `clang-format`, `gdb`, `ripgrep`,
`cmake`, `ninja`.

## Layout

| File | What it sets up |
|---|---|
| `early-init.el` | No menu, tool or scroll bars; faster startup |
| `init.el` | Package archives, loads the modules below |
| `lisp/core-defaults.el` | Editing defaults, backups, autosaves, which-key |
| `lisp/core-ui.el` | Gruber Darker theme, doom-modeline, tabs, treemacs |
| `lisp/core-completion.el` | vertico, orderless, consult, embark, corfu, cape |
| `lisp/core-treesit.el` | Tree-sitter grammars and mode remapping |
| `lisp/core-dev.el` | eglot, flymake, apheleia, dape, vterm, magit |
| `lisp/core-vscode.el` | VS Code-style keys and `emacs .` folder workflow |
| `lisp/lang-*.el` | Per-language servers, formatters and tools |

---

## Shortcuts

`C-` = Ctrl, `M-` = Alt, `S-` = Shift. `C-x C-s` means press `C-x`, then `C-s`.
Press **`C-c ?`** in Emacs to see the VS Code key list, and **`C-g`** to cancel
anything.

### The basics

| Action | Key | Emacs-native key |
|---|---|---|
| **Save file** | `C-s` | `C-x C-s` |
| Save as | `C-S-s` | `C-x C-w` |
| **Open file** | `C-o` | `C-x C-f` |
| Open recent file | `C-c r` | |
| Close file (buffer) | `C-w` | `C-x k` |
| **Exit Emacs** | `C-x C-c` | |
| Cancel / escape anything | `C-g` | |
| Run any command | `C-S-p` | `M-x` |

### Copy, paste, undo

Copy and cut need a selection. With nothing selected, `C-c` and `C-x` start
Emacs commands as usual.

| Action | Key | Emacs-native key |
|---|---|---|
| Select text | `S-<arrows>` or mouse drag | `C-SPC` then move |
| Select all | `C-a` | `C-x h` |
| **Copy** | `C-c` (with selection) | `M-w` |
| **Cut** | `C-x` (with selection) | `C-w`¹ |
| **Paste** | `C-v` | `C-y` |
| Paste from history | `M-y` | |
| **Undo** | `C-z` | `C-_` |
| Redo | `C-S-z` | `C-?` |
| Right-click menu | mouse right button | |

¹ `C-w` closes the buffer in this config; use `C-x` with a selection to cut.

### Search

| Action | Key | Emacs-native key |
|---|---|---|
| **Search in this file** | `C-f` (again: next, `C-S-f`: previous) | `C-s` |
| Search lines in this file (list) | `C-c l` | |
| **Search the whole project** (ripgrep) | `C-S-f` | `C-c s` |
| **Find a file in the project** | `C-p` | `C-x p f` / `C-c p` |
| Switch project | `C-x p p` | |
| Switch buffer | `C-c b` | `C-x b` |
| Project buffers | `C-x p b` | |
| Jump to symbol (functions, classes) | `C-c i` | |
| Go to line | `M-g g` | |

### Terminal, sidebar, windows

| Action | Key | Emacs-native key |
|---|---|---|
| **Open terminal** (vterm, project root) | ``C-` `` | `C-c t` |
| Toggle file sidebar | `C-b` | `<f8>` |
| Focus file sidebar | `C-S-e` | `M-x treemacs-select-window` |
| Next / previous tab | `C-<tab>` / `C-S-<tab>` | `C-x <right>` / `C-x <left>` |
| Split below / right | `C-x 2` / `C-x 3` | |
| Close this / other windows | `C-x 0` / `C-x 1` | |
| Jump to other window | `C-x o` | |
| Zoom in / out / reset | `C-=` / `C--` / `C-0` | |

### Editing

| Action | Key | Emacs-native key |
|---|---|---|
| Comment / uncomment line | `C-/` | `C-x C-;` |
| Delete line | `C-S-k` | `C-S-<backspace>` |
| Move line up / down | `M-<up>` / `M-<down>` | |
| Duplicate line | `M-S-<down>` | `M-x duplicate-dwim` |
| Autocomplete | appears as you type; `TAB` | |
| Format buffer | `C-c f` (also on save) | |
| Actions on thing at point | `C-.` | |
| Default action at point | `C-;` | |

### Code navigation and LSP (eglot)

| Action | Key |
|---|---|
| Go to definition | `<f12>` |
| Find references | `S-<f12>` |
| Go back | `M-<left>` |
| Rename symbol | `<f2>` / `C-c e` |
| Code actions / quick fix | `C-c a` |
| Organize imports | `C-c o` |
| Show docs | `C-c h` |
| Next / previous error | `M-n` / `M-p` |
| List all errors | `C-c !` |

### Run, build, debug

| Action | Key |
|---|---|
| **Run current Python file** (uses `.venv`) | `C-<f5>` |
| Compile project | `C-c c` |
| Recompile | `C-c C` |
| CMake configure / build / test (C/C++) | `C-c m c` / `C-c m b` / `C-c m t` |
| Start debugger (dape) | `<f5>` |
| Stop debugger | `S-<f5>` |
| Toggle breakpoint | `<f9>` |
| Step over / into / out | `<f10>` / `<f11>` / `S-<f11>` |
| PostgreSQL shell | `M-x sql-postgres` |
| Send SQL buffer / region / paragraph | `C-c C-b` / `C-c C-r` / `C-c C-c` |

### Git (Magit)

Open with **`C-c g`**, then press single keys:

| Action | Key in Magit |
|---|---|
| Stage / unstage file or hunk | `s` / `u` |
| Stage all | `S` |
| **Commit** | `c c`, type the message, then `C-c C-c` (`C-c C-k` aborts) |
| Amend last commit | `c a` |
| **Push** | `P p` |
| Pull | `F p` |
| Log | `l l` |
| Show diff of item | `TAB` |
| Refresh / quit | `g` / `q` |
| Help (all Magit keys) | `?` |

To make **separate commits**, stage only the files (or hunks) for one change
with `s`, commit with `c c`, and repeat for the next change.

### Help

| Action | Key |
|---|---|
| VS Code key list | `C-c ?` |
| What does this key do? | `C-h k` |
| Describe a command | `C-h f` |
| All active bindings | `C-h B` |
| Show the keys that can follow a prefix | wait after `C-x`, `C-c`, … (which-key) |
