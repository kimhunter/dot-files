#!/usr/bin/env python3
"""Install dotfiles from this repository into the user's home directory."""
import sys
from pathlib import Path
from typing import Iterable

# Files and directories the installer should never symlink into ~.
# Keep one entry per line (easier to read and to diff when adding new ones).
SKIP = {
    "Rakefile",
    "README",
    "Makefile",
    "setup.py",
    ".DS_Store",
}

# Filename prefixes the installer should never symlink into ~.
# Any file whose name starts with one of these is skipped.
SKIP_PREFIXES = {
    "README",
    "tmp",
    "temp",
}


def files_to_install(root: Path) -> Iterable[Path]:
    """Yield all files in *root* that are not in SKIP and are plain files."""
    for p in root.iterdir():
        if p.name in SKIP or p.name.startswith('.') or p.name.startswith(tuple(SKIP_PREFIXES)):
            continue
        if not p.is_file():
            continue
        yield p


def ask_overwrite(name: str, replace_all: bool) -> tuple[bool, bool]:
    """
    Ask the user what to do with an existing dot‑file.

    Returns a tuple:
        (overwrite, set_replace_all)
    """
    if replace_all:
        return True, False

    while True:
        sys.stdout.write(f"overwrite ~/.{name}? [ynaq] ")
        sys.stdout.flush()
        choice = sys.stdin.readline().strip().lower()

        if choice == "a":
            return True, True   # overwrite and set replace_all
        if choice == "y":
            return True, False
        if choice == "q":
            return 0, False
        # any other input: skip
        return False, False


def replace_file(src: Path, dst: Path) -> None:
    """Remove *dst* (if it exists) and create a symlink from *src* to *dst*."""
    try:
        if dst.is_symlink() or dst.exists():
            dst.unlink()
    except OSError as exc:
        print(f"Failed to remove {dst}: {exc}", file=sys.stderr)
        sys.exit(1)

    try:
        dst.symlink_to(src.resolve())
        print(f"linked ~/{dst.name}")
    except OSError as exc:
        print(f"Failed to link {src} -> {dst}: {exc}", file=sys.stderr)
        sys.exit(1)


def main() -> int:
    """Main entry point for the dotfiles installer."""
    repo_dir = Path.cwd()
    home_dir = Path.home()

    replace_all_flag = False

    for src_file in files_to_install(repo_dir):
        dst_file = home_dir / f".{src_file.name}"

        if dst_file.exists() or dst_file.is_symlink():
            do_replace, new_flag = ask_overwrite(src_file.name, replace_all_flag)
            if not replace_all_flag and new_flag:
                replace_all_flag = new_flag
            if do_replace:
                replace_file(src_file, dst_file)
            else:
                print(f"skipping ~/.{src_file.name}")
        else:
            replace_file(src_file, dst_file)


if __name__ == "__main__":
    main()
