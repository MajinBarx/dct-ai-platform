"""Publish the tagged revision as an experimental prerelease. Run by the release workflow."""
import json
import os
import subprocess

from pack import MOD, ROOT, pack, test_release_mode


def tag_for(ref, version):
    """The pushed tag, which has to name the version in mod.json."""
    expected = f"refs/tags/{MOD}-v{version}"
    if ref != expected:
        raise ValueError(f"{ref!r} does not match mod.json ({expected})")
    return ref.removeprefix("refs/tags/")


def main():
    test_release_mode()
    info = json.loads((ROOT / f"gameplay/{MOD}/mod.json").read_text(encoding="utf-8-sig"))
    tag = tag_for(os.environ["GITHUB_REF"], info["version"])
    pack(MOD, tag, gameplay=True)
    subprocess.run(["gh", "release", "create", tag, f"dist/{tag}.zip", f"dist/{tag}.sha256",
        "--repo", os.environ["GITHUB_REPOSITORY"], "--verify-tag", "--prerelease", "--latest=false",
        "--title", f"[Experimental] {info['name']} {info['version']}",
        "--notes-file", "RELEASE_NOTES.md"], check=True)
    print(f"Published {tag}")


if __name__ == "__main__":
    main()
