"""Apply Homebrew bump proposals to existing casks in the tap checkout."""

import argparse
import json
import subprocess
from pathlib import Path


def read_proposals(directory):
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    tracked = set(subprocess.check_output(
        ["git", "ls-files", "-z", "--", "Casks/"], text=True
    ).split("\0"))
    updates = {}
    for proposal in sorted(directory.glob("*.json")):
        # Pi Roam's runtime pins must be updated alongside the server archive.
        if proposal.stem == "pi-roam":
            continue
        data = json.loads(proposal.read_text(encoding="utf-8"))
        token = proposal.stem
        casks = data["casks"]
        title = data["title"]
        path = Path("Casks") / f"{token}.rb"
        if (data["base"] != head or set(casks) != {token}
                or path.as_posix() not in tracked or path.is_symlink() or not path.is_file()
                or not isinstance(casks[token], str) or not isinstance(title, str)
                or not title.strip() or title.splitlines() != [title]):
            raise ValueError(f"Invalid cask proposal: {proposal.name}")
        updates[path] = (casks[token].encode("utf-8"), title)
    return updates


def commit_proposals(updates):
    for path, (contents, _) in updates.items():
        if path.read_bytes() != contents:
            raise ValueError(f"Cask no longer matches its proposal: {path}")

    for path, (_, title) in updates.items():
        diff = subprocess.run(["git", "diff", "--quiet", "HEAD", "--", str(path)])
        if diff.returncode == 1:
            subprocess.run(["git", "commit", "--only", "-m", title, "--", str(path)], check=True)
        else:
            diff.check_returncode()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--commit", action="store_true", help="commit already applied proposals")
    args = parser.parse_args()
    updates = read_proposals(args.directory)
    if args.commit:
        commit_proposals(updates)
    else:
        for path, (contents, _) in updates.items():
            path.write_bytes(contents)
