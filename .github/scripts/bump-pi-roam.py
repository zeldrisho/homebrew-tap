"""Update the Pi Roam server and host runtime pins from its stable manifest."""

import argparse
import json
import re
from pathlib import Path


PLATFORMS = ("darwin-arm64", "darwin-x64", "linux-arm64", "linux-x64")
DIGEST = r"[0-9a-f]{64}"
SEMVER = r"[0-9]+\.[0-9]+\.[0-9]+"
CASK_VERSION = rf'^  version "({SEMVER}),([0-9]{{12}})"$'


def checked(pattern, value):
    if not isinstance(value, str) or not re.fullmatch(pattern, value):
        raise ValueError(f"Unexpected manifest value: {value!r} (expected {pattern})")
    return value


def pins(manifest):
    if manifest["format"] != 2:
        raise ValueError("Unsupported Pi Roam manifest format")
    build = checked(r"[0-9]{12}", manifest["build"])
    node = checked(rf"v{SEMVER}", manifest["node"])
    pi_env = checked(rf"{SEMVER}-build\.{build}", manifest["piEnv"])
    pieces = manifest["pieces"]
    server = pieces["pi-roam"]
    checked(rf"pi-roam-{build}\.tar\.gz", server["file"])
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


def replace_once(text, pattern, replacement):
    updated, count = re.subn(pattern, replacement, text, flags=re.MULTILINE)
    if count != 1:
        raise ValueError(f"Expected exactly one cask match for {pattern}")
    return updated


def update_cask(cask, manifest, package):
    build, server_sha, node, esbuild, pi_env, node_checksums, pi_env_checksums = pins(manifest)
    release = checked(SEMVER, package["version"])
    versions = re.findall(CASK_VERSION, cask, flags=re.MULTILINE)
    if len(versions) != 1:
        raise ValueError("Expected exactly one cask version")
    old_release, old_build = versions[0]
    if build < old_build or tuple(map(int, release.split("."))) < tuple(map(int, old_release.split("."))):
        raise ValueError(f"Refusing to downgrade Pi Roam from {old_release},{old_build} to {release},{build}")

    updated = replace_once(cask, CASK_VERSION, f'  version "{release},{build}"')
    updated = replace_once(updated, rf'^  sha256 "{DIGEST}"$', f'  sha256 "{server_sha}"')
    updated = replace_once(updated, rf'^(  node_file = ")node-v{SEMVER}-esbuild-{SEMVER}-',
                           rf'\g<1>node-{node}-esbuild-{esbuild}-')
    updated = replace_once(updated, rf'^(  pi_env_version = "){SEMVER}-build\.', rf'\g<1>{pi_env}-build.')
    for name, checksums in (("node_sha256", node_checksums), ("pi_env_sha256", pi_env_checksums)):
        lines = "\n".join(f'    "{platform}"{" " * (12 - len(platform))} => "{checksums[platform]}",'
                          for platform in PLATFORMS)
        pattern = rf'^  {name} = \{{\n(?:    "[a-z0-9-]+" +=> "{DIGEST}",\n){{4}}  \}}\.fetch\(platform\)$'
        updated = replace_once(updated, pattern, f"  {name} = {{\n{lines}\n  }}.fetch(platform)")

    if build == old_build and updated != cask:
        raise ValueError("Pi Roam stable manifest changed the pins for an existing build")
    return updated


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    parser.add_argument("package", type=Path)
    parser.add_argument("cask", type=Path)
    args = parser.parse_args()
    current = args.cask.read_text(encoding="utf-8")
    manifest = json.loads(args.manifest.read_text(encoding="utf-8"))
    package = json.loads(args.package.read_text(encoding="utf-8"))
    new = update_cask(current, manifest, package)
    if new != current:
        args.cask.write_text(new, encoding="utf-8")
        print(",".join(re.search(CASK_VERSION, new, flags=re.MULTILINE).groups()))
