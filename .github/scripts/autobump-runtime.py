"""Update a cask's server and host runtime pins from a runtime manifest."""

import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


PLATFORMS = ("darwin-arm64", "darwin-x64", "linux-arm64", "linux-x64")
DIGEST = r"[0-9a-f]{64}"
SEMVER = r"[0-9]+\.[0-9]+\.[0-9]+"
CASK_VERSION = rf'^  version "({SEMVER}),([0-9]{{12}})"$'
RUNTIME_PINS = re.compile(r"^  (node_sha256|pi_env_sha256) = \{$", re.MULTILINE)
CURL = ["curl", "--disable", "--fail", "--silent", "--show-error", "--location",
        "--proto", "=https", "--proto-redir", "=https", "--retry", "3"]


def find_cask():
    # Casks bundling both runtimes need their pins updated alongside the server.
    paths = subprocess.check_output(["git", "ls-files", "-z", "--", "Casks/"], text=True)
    matches = []
    for name in filter(None, paths.split("\0")):
        path = Path(name)
        if path.suffix == ".rb" and not path.is_symlink() and path.is_file():
            if set(RUNTIME_PINS.findall(path.read_text(encoding="utf-8"))) == {"node_sha256", "pi_env_sha256"}:
                matches.append(path)
    if len(matches) > 1:
        raise ValueError(f"Expected at most one runtime cask, found: {matches}")
    return matches[0] if matches else None


def source_url(cask, variable):
    urls = re.findall(rf'^ +{variable} = "(https://[^"\s]+)"$', cask, flags=re.MULTILINE)
    if len(urls) != 1:
        raise ValueError(f"Expected exactly one HTTPS {variable} in the runtime cask")
    return urls[0]


def fetch_json(url):
    return json.loads(subprocess.check_output([*CURL, "--max-time", "60", "--url", url]))


def checked(pattern, value):
    if not isinstance(value, str) or not re.fullmatch(pattern, value):
        raise ValueError(f"Unexpected manifest value: {value!r} (expected {pattern})")
    return value


def pins(manifest, server_key):
    if manifest["format"] != 2:
        raise ValueError("Unsupported runtime manifest format")
    build = checked(r"[0-9]{12}", manifest["build"])
    node = checked(rf"v{SEMVER}", manifest["node"])
    pi_env = checked(rf"{SEMVER}-build\.{build}", manifest["piEnv"])
    pieces = manifest["pieces"]
    server = pieces[server_key]
    checked(rf"{re.escape(server_key)}-{build}\.tar\.gz", server["file"])
    server_sha = checked(DIGEST, server["sha256"])

    node_checksums, pi_env_checksums = {}, {}
    esbuild_versions = set()
    for platform in PLATFORMS:
        node_piece = pieces["node"][platform]
        node_sha = checked(DIGEST, node_piece["sha256"])
        suffix = f"-atomic-{node_sha[:24]}" if platform.startswith("linux-") else ""
        node_pattern = rf"node-{re.escape(node)}-esbuild-({SEMVER})-{platform}{suffix}\.tar\.gz"
        node_file = checked(node_pattern, node_piece["file"])
        esbuild_versions.add(re.fullmatch(node_pattern, node_file)[1])
        node_checksums[platform] = node_sha

        env_piece = pieces["piEnv"][platform]
        checked(rf"pi-env-{re.escape(pi_env)}-{platform}\.tar\.gz", env_piece["file"])
        pi_env_checksums[platform] = checked(DIGEST, env_piece["sha256"])

    if len(esbuild_versions) != 1:
        raise ValueError("Expected one esbuild version for every platform")
    return build, server_sha, node, esbuild_versions.pop(), pi_env.split("-build.")[0], node_checksums, pi_env_checksums


def verify_archives(manifest, server_key, channel_url):
    """Check the exact server and runtime archives before publishing their pins."""
    pieces = manifest["pieces"]
    archives = [pieces[server_key], *(pieces[kind][platform]
                                    for kind in ("node", "piEnv") for platform in PLATFORMS)]
    with TemporaryDirectory(prefix="runtime-archives-") as directory:
        archive = Path(directory) / "archive.tar.gz"
        for piece in archives:
            filename = piece["file"]
            size = piece["size"]
            if type(size) is not int or size <= 0:
                raise ValueError(f"Invalid archive size for {filename}")
            subprocess.run([
                *CURL, "--max-time", "120",
                "--max-filesize", str(size), "--output", str(archive),
                f"{channel_url}/files/{filename}",
            ], check=True)
            if archive.stat().st_size != size:
                raise ValueError(f"Size mismatch for {filename}")
            digest = hashlib.sha256()
            with archive.open("rb") as file:
                for chunk in iter(lambda: file.read(1024 * 1024), b""):
                    digest.update(chunk)
            if digest.hexdigest() != piece["sha256"]:
                raise ValueError(f"SHA-256 mismatch for {filename}")


def replace_once(text, pattern, replacement):
    updated, count = re.subn(pattern, replacement, text, flags=re.MULTILINE)
    if count != 1:
        raise ValueError(f"Expected exactly one cask match for {pattern}")
    return updated


def update_cask(cask, manifest, package, server_key):
    build, server_sha, node, esbuild, pi_env, node_checksums, pi_env_checksums = pins(manifest, server_key)
    release = checked(SEMVER, package["version"])
    versions = re.findall(CASK_VERSION, cask, flags=re.MULTILINE)
    if len(versions) != 1:
        raise ValueError("Expected exactly one cask version")
    old_release, old_build = versions[0]
    if build < old_build or tuple(map(int, release.split("."))) < tuple(map(int, old_release.split("."))):
        raise ValueError(f"Refusing to downgrade from {old_release},{old_build} to {release},{build}")

    updated = replace_once(cask, CASK_VERSION, f'  version "{release},{build}"')
    updated = replace_once(updated, rf'^  sha256 "{DIGEST}"$', f'  sha256 "{server_sha}"')
    updated = replace_once(updated, rf'^(  node_file = ")node-v{SEMVER}-esbuild-{SEMVER}-',
                           rf'\g<1>node-{node}-esbuild-{esbuild}-')
    updated = replace_once(updated, rf'^(  pi_env_version = "){SEMVER}-build\.', rf'\g<1>{pi_env}-build.')
    for name, checksums in (("node_sha256", node_checksums), ("pi_env_sha256", pi_env_checksums)):
        lines = "\n".join(f'    "{platform}"{" " * (12 - len(platform))} => "{checksums[platform]}",'
                          for platform in PLATFORMS)
        suffix = ".fetch(platform)" if name == "node_sha256" else ""
        pattern = rf'^  {name} = \{{\n(?:    "[a-z0-9-]+" +=> "{DIGEST}",\n){{4}}  \}}{re.escape(suffix)}$'
        updated = replace_once(updated, pattern, f"  {name} = {{\n{lines}\n  }}{suffix}")

    if build == old_build and updated != cask:
        raise ValueError("Runtime manifest changed the pins for an existing build")
    return updated


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("find", help="find the tracked cask with runtime pins")
    bump = commands.add_parser("bump", help="check a runtime cask for updates")
    bump.add_argument("cask", type=Path)
    args = parser.parse_args()

    if args.command == "find":
        path = find_cask()
        if path is not None:
            print(path)
    else:
        current = args.cask.read_text(encoding="utf-8")
        channel = source_url(current, "channel_url").rstrip("/")
        package_url = source_url(current, "package_url")
        if package_url.count("#{commit}") != 1:
            raise ValueError("Expected the package URL to include the manifest commit")
        manifest = fetch_json(f"{channel}/manifest.json")
        commit = checked(r"[0-9a-f]{40}", manifest["sha"])
        package = fetch_json(package_url.replace("#{commit}", commit))
        server_key = args.cask.stem
        new = update_cask(current, manifest, package, server_key)
        if new != current:
            verify_archives(manifest, server_key, channel)
            args.cask.write_text(new, encoding="utf-8")
            print(",".join(re.search(CASK_VERSION, new, flags=re.MULTILINE).groups()))
