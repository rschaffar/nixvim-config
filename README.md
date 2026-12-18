# Robert's Nixvim Config

A fully declarative Neovim configuration built as a [Nix flake](https://nixos.wiki/wiki/Flakes) using [nixvim](https://github.com/nix-community/nixvim). No manual plugin management — everything is reproducible and self-contained.

## Features

**LSP servers:** Lua, Nix, Bash, JSON, JavaScript/TypeScript, C/C++, Rust, Java, C#/.NET (Roslyn), Python, Scala (Metals), LaTeX

**Treesitter grammars:** Nix, Vim/Vimdoc, Bash, Lua, Python, JSON, Java, C#, Rust, C/C++, Markdown, YAML, TOML, Scala, JavaScript/TypeScript/TSX/JSDoc

**Plugins:**
- Completion via nvim-cmp + Copilot
- Telescope for fuzzy finding
- Neo-tree file explorer
- Harpoon for quick file navigation
- DAP for debugging
- Git integration (lazygit)
- Glance for LSP peek definitions/references, LazyDev for Neovim Lua development
- Search and replace with Grug-far
- Code folding with nvim-ufo
- Session management
- Which-key for keybinding discovery
- Mini.nvim utilities
- Tokyo Night Moon colorscheme + Lualine statusline

## Usage

C# language features use [roslyn.nvim](https://github.com/seblyng/roslyn.nvim) with the Roslyn server from Nixpkgs. A .NET SDK must be on `PATH` (SDK 10+ is recommended); launching Neovim from the project's development shell lets `global.json` select the intended SDK.

```bash
# Run the full config directly
nix run github:rschaffar/nixvim-config

# Run the light config for headless / low-bandwidth machines
nix run github:rschaffar/nixvim-config#light

# Build both profiles and run startup and keymap checks
nix flake check
```

The `light` output disables the heaviest bundled tooling (Java, C#/.NET, C/C++, Python, Scala, JS/TS, Bash, Nix LSP stacks, DAP helpers, Git tooling, and extra desktop utilities) while keeping the core editor/plugins.

To integrate into an existing flake, add this as an input and include the package in your environment.

## Navigation and editing

`Space` is the leader. In normal mode, `gr` is an LSP prefix, not a command:
`grr` opens Glance references, `gra` offers code actions, `grn` renames,
`gri` jumps to implementations, `grt` jumps to type definitions, and `grx` runs a code lens.

Tree-sitter shortcuts depend on the language's available queries:

- Use `af`/`if` for a function, `ac`/`ic` for a class, `aa`/`ia` for a parameter,
  `ai`/`ii` for a conditional, `al`/`il` for a loop, and `ab`/`ib` for a block.
  For example, `vaf` selects a function and `cia` changes a parameter.
- `]m`/`[m` jump to function starts, `]M`/`[M` to ends, `]]`/`[[` to class starts,
  `][`/`[]` to class ends, and `]a`/`[a` to parameters. Repeat forward with `;` or backward with `,`.
- `Space sa`/`Space sA` swap the current parameter with the next/previous one.

## Project formatters

`Ctrl-Alt-L` runs `:Format`. It searches upward from the current file for a trusted
`.nvim-format.json`. When that file defines the current Neovim filetype, its command receives the
current buffer on standard input and must return only formatted text on standard output. The command
runs from the directory containing the configuration file. For example:

```json
{
  "version": 1,
  "formatters": {
    "java": {
      "command": ["java-quality", "format", "--stdin", "{file}"],
      "timeout_ms": 300000
    }
  }
}
```

Command entries are argument arrays, not shell expressions. `{file}` expands to the absolute buffer
path and `{root}` to the directory containing `.nvim-format.json`. The executable must be available in
Neovim's environment. Neovim prompts before trusting a new or changed project formatter file and
persists the decision in its standard trust database.

If there is no project file or no entry for the current filetype, `:Format` falls back to
`vim.lsp.buf.format()`. Invalid, untrusted, timed-out, or failed project commands leave the buffer
unchanged and do not fall back to a different formatter.

## Structure

```
config/
├── default.nix          # Root module — imports everything, declares extra packages
├── options.nix          # Neovim options (tabs, line numbers, etc.)
├── keymaps.nix          # Global keybindings
├── autocmds.nix         # Autocommands
├── format.nix           # Trusted project formatter discovery and execution
└── plugins/
    ├── lsp.nix          # LSP server configurations + keymaps
    ├── treesitter.nix   # Treesitter grammars
    ├── cmp.nix          # Completion engine
    ├── copilot.nix      # GitHub Copilot
    ├── telescope.nix    # Fuzzy finder
    ├── neo-tree.nix     # File explorer
    ├── dap.nix          # Debug Adapter Protocol
    ├── git.nix          # Git integration
    ├── harpoon.nix      # File navigation
    └── ...              # Colorscheme, statusline, editing, etc.
```
