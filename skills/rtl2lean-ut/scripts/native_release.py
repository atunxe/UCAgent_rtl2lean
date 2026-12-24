"""Validate the locally supplied Linux x86_64 build before assembly or use."""

import hashlib
import json
from pathlib import Path

NATIVE_VERSION = "0.1.0+g36174997237a"
SOURCE = "36174997237a962a8675a4e15ca50e1047fad8e4"
NATIVE_SHA256 = "ab2f45f79563d333b5fa30454ecb8c28c17db1821924d9137f513ecd0789e7ae"
WHEEL_SHA256 = "9be0763af34dff37845fb7f5cac2bda29017ae5dc5bd676ee2608dc9347dbf13"
TOOLCHAIN = "leanprover/lean4:v4.36.0"


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def validate_release(root, package):
    packages = root / "packages"
    release = json.loads((packages / "rtl2lean-release.json").read_text(encoding="utf-8"))
    wheel = release["wheels"]["linux-x86_64"]
    if (
        release["source"] != SOURCE
        or release["version"] != NATIVE_VERSION
        or wheel["native_sha256"] != NATIVE_SHA256
        or wheel["sha256"] != WHEEL_SHA256
        or not package.resolve().is_relative_to((root / ".venv").resolve())
        or sha(package / "_native.abi3.so") != NATIVE_SHA256
    ):
        raise ValueError("expected the verified 3617499 Linux x86_64 release in its own venv")
    filename = wheel["file"]
    if Path(filename).name != filename:
        raise ValueError("expected a local wheel filename")
    archive = packages / filename
    if archive.exists() and sha(archive) != WHEEL_SHA256:
        raise ValueError("the local rtl2lean wheel differs from release 3617499")
    return release
