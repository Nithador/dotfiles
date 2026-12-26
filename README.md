# dotfiles

Shell, tmux, Neovim (LazyVim) and terminal setup for a Mac and Linux servers, managed with [chezmoi](https://chezmoi.io).

> **Saving changes: always commit with chezmoi, then push.**
> Configs on this Mac are symlinks into `~/.local/share/chezmoi`, so editing them changes the repo,
> but nothing reaches GitHub (or other machines) until you commit and push:
>
> ```sh
> chezmoi git status                      # what changed
> chezmoi git -- commit -am "what and why"
> chezmoi git push
> ```
>
> New files: `chezmoi add <file>` first. Other machines then pick it up with `chezmoi update`.
> A new shell on the Mac reminds you about uncommitted or unpushed changes.

## Install

On a new machine (macOS or Linux, no root needed):

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply Nithador
```

chezmoi asks three things once per machine:

| Question | Answer |
|---|---|
| Machine group | `mac`: a Mac with Homebrew (everything)<br>`own`: a Linux server you control with sudo: zsh, tmux and git from the package manager, tools in `~/.local/bin`<br>`hpc`: a cluster without sudo: bash, tools in `~/.local/bin`, the system's tmux and git |
| Git user name / email | Stored only on that machine (`~/.gitconfig`), never in this repo |

A guess is pre-selected (macOS, then sudo/root, otherwise cluster).

## What goes where

| | mac | own | hpc |
|---|---|---|---|
| Shell | zsh: fzf-tab, atuin, autosuggestions, starship | zsh, same | bash: fzf, zoxide, starship |
| tmux | prefix `C-a`, plugins | prefix `C-b`, no plugins | prefix `C-b`, no plugins |
| Neovim | LazyVim with language extras and debuggers | LazyVim, no language extras | LazyVim, no language extras |
| Tools | Homebrew (`Brewfile`) | pinned binaries in `~/.local/bin` | pinned binaries in `~/.local/bin` |

Pinned versions: `.chezmoidata/versions.toml`.

## Day to day

- Most files are **symlinks into this repo**: edit `~/.config/nvim/...` or `~/.zshrc` directly, then commit with `chezmoi git -- commit -am "..."` and `chezmoi git push`.
- Files generated per machine (`~/.tmux.local.conf`, `~/.config/starship.toml`) are edited with `chezmoi edit <file>`.
- New file: `chezmoi add <file>`.
- Get the latest on a machine: `chezmoi update`.
- Machine-private settings (not in the repo): `~/.zshrc.local`, `~/.gitconfig`.
