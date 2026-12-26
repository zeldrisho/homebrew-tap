"""Apply cask bump proposals and format autobump commits."""

import argparse
import json
import subprocess
from pathlib import Path

def commit_subject(path, version):
    if not isinstance(version, str):
        raise ValueError(f"Invalid cask version for {path}: {version!r}")
    primary = version.split(",", 1)[0]
    if not primary or any(char.isspace() for char in primary):
        raise ValueError(f"Invalid primary cask version for {path}: {primary!r}")
    return f"{path.stem} {primary}"


def read_proposals(directory, excluded):
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    tracked = set(subprocess.check_output(
        ["git", "ls-files", "-z", "--", "Casks/"], text=True
    ).split("\0"))
    updates = {}
    for proposal in sorted(directory.glob("*.json")):
        token = proposal.stem
        path = Path("Casks") / f"{token}.rb"
        if path in excluded:
            continue
        data = json.loads(proposal.read_text(encoding="utf-8"))
        casks = data["casks"]
        if (data["base"] != head or set(casks) != {token}
                or path.as_posix() not in tracked or path.is_symlink() or not path.is_file()
                or not isinstance(casks[token], str)):
            raise ValueError(f"Invalid cask proposal: {proposal.name}")
        updates[path] = (casks[token].encode("utf-8"), commit_subject(path, data["version"]))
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
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("apply", "commit"):
        command = commands.add_parser(name)
        command.add_argument("directory", type=Path)
        command.add_argument("--exclude", type=Path, action="append", default=[], help="skip a cask path")
    subject = commands.add_parser("subject", help="format the subject for a cask bump")
    subject.add_argument("cask", type=Path)
    subject.add_argument("version")
    args = parser.parse_args()

    if args.command == "subject":
        print(commit_subject(args.cask, args.version))
    else:
        updates = read_proposals(args.directory, args.exclude)
        if args.command == "commit":
            commit_proposals(updates)
        else:
            for path, (contents, _) in updates.items():
                path.write_bytes(contents)
