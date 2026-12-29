# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Common Commands

- **Install dotfiles**: Run the repository's installer to symlink dotfiles into your home directory.

  ```sh
  python3 setup.py
  ```

  The script prompts for overwriting existing dotfiles and creates symlinks for each file in the repo (excluding README, Makefile, etc.).

- **macOS system tweaks**: Apply a set of preferred macOS defaults.

  ```sh
  ./bin/setup_mac.sh
  ```

  Adjusts Dock behavior, window‑drag delay, and Finder save‑panel defaults.

- **Create a RAM disk (macOS)**: Quickly provision an in‑memory volume.

  ```sh
  ./bin/ramdisk <SIZE_MB> [VOLUME_NAME]
  ```

  Example: `./bin/ramdisk 1024` creates a 1 GB RAM disk named `ramdisk1024`.

- **Run auxiliary scripts**: Several helper scripts live in `bin/`. They can be invoked directly, e.g.:

  ```sh
  ./bin/scrub          # (description if known)
  ./bin/sp
  ```

  Use `--help` or read the script header for usage.

## High‑Level Architecture

- The repository is a **dot‑files collection** intended to be installed into a user’s `$HOME`. Each top‑level file (e.g., `bashrc`, `zshrc`, `vimrc`, `gitconfig`) is a configuration snippet that the installer symlinks.

- **Installation flow (`setup.py`)**
  1. Enumerates files in the repo root, skipping a small whitelist (`SKIP` set).
  2. For each file, determines the target `$HOME/.<name>` path.
  3. If the target exists, prompts the user to overwrite, skip, or apply to all.
  4. Creates a symlink from the repo file to the home directory.

- **macOS tweaks (`bin/setup_mac.sh`)** use `defaults write` to adjust system preferences. These are idempotent and safe to run multiple times.

- **Utility scripts** in `bin/` provide assorted convenience tools (e.g., `ramdisk` for temporary storage, `colorToCocoa` for color conversion). They are self‑contained shell scripts and can be executed directly.

- **Vim configuration** lives under `vim/` and is sourced by the top‑level `vimrc`. The structure mirrors typical Vim runtime layout:
  - `plugin/`, `syntax/`, `ftdetect/`, etc., each providing language‑specific support.
  - `lib/` contains generated Cocoa indexes used by the `cocoa.vim` plugin.

- **Configuration files** (`config/`) contain per‑tool settings:
  - `config/git/ignore` is the global `.gitignore`.
  - `config/nvim/init.vim` is the Neovim entry point.

- **No test suite or build system** is defined; the repository consists mainly of scripts and configuration files. Development consists of editing these files and re‑running the installer or individual scripts as needed.

## Development Tips

- Edit files directly in the repository; changes are reflected the next time you run `setup.py`.
- When adding a new dot‑file, add it to the repository root and ensure it is not listed in the `SKIP` set.
- For new utility scripts, place them in `bin/` and make them executable (`chmod +x`).
- Keep Vim plugin files under the existing `vim/` hierarchy to stay compatible with the provided `vimrc`.