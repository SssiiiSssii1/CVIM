<div align="center">

<img src="assets/hero.svg" alt="CVIM" width="100%"/>

</div>

My Neovim config, written in Lua. I built it for the way I actually work: web, Go, Rust, and C++ for competitive programming.

- Plugins load lazily with `lazy.nvim`
- LSP for Lua, TypeScript, Go, Rust, C/C++, Markdown, and YAML
- Format on save with `conform.nvim` and Mason-managed formatters
- Treesitter text objects, sticky function context, rainbow delimiters, TODO search, and lightweight pair/surround helpers
- Project-wide search/replace, live-preview rename, and saved editor sessions
- A clean cyberdream theme with a small statusline and a clock
- A built-in C++ workflow for competitive programming, no plugin needed

## Competitive programming

<img src="assets/terminal.svg" alt="CP commands demo" width="100%"/>

`:CPNew` makes a solution file, `:CPInit` adds `input.txt` and `expected.txt`, `:CPTest` runs it and compares the output. `:CPBuild` and `:CPRun` do what they say.

## Install

```bash
git clone https://github.com/SssiiiSssii1/CVIM ~/.config/nvim
nvim
```

`lazy.nvim` installs itself on first launch. Mason then installs the language servers and formatters. You need a recent Neovim, `git`, a Nerd Font, and `g++` for the CP commands.

Press `<Space><Space>` to see every keybinding.
