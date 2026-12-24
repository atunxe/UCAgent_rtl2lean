"""Exercise the same local release checks used by the installer and launcher."""

import json
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

import native_release as release


class ReleaseChecks(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.package = self.root / ".venv/lib/rtl2lean"
        self.package.mkdir(parents=True)
        self.native = self.package / "_native.abi3.so"
        self.native.write_bytes(b"native")
        self.wheel = self.root / "packages/test.whl"
        self.wheel.parent.mkdir()
        self.wheel.write_bytes(b"test")
        self.pins = {"WHEEL_SHA256": release.sha(self.wheel), "NATIVE_SHA256": release.sha(self.native)}
        data = {
            "source": release.SOURCE,
            "version": release.NATIVE_VERSION,
            "wheels": {
                "linux-x86_64": {
                    "file": self.wheel.name,
                    "sha256": self.pins["WHEEL_SHA256"],
                    "native_sha256": self.pins["NATIVE_SHA256"],
                }
            },
        }
        self.manifest = self.wheel.parent / "rtl2lean-release.json"
        self.manifest.write_text(json.dumps(data))

    def validate(self):
        with patch.multiple(release, **self.pins):
            return release.validate_release(self.root, self.package)

    def test_local_archive_optional_but_checked_when_present(self):
        self.assertEqual(self.validate()["source"], release.SOURCE)
        self.wheel.write_bytes(b"changed")
        with self.assertRaisesRegex(ValueError, "wheel"):
            self.validate()
        self.wheel.unlink()
        self.assertEqual(self.validate()["version"], release.NATIVE_VERSION)

    def test_reject_changed_native_extension(self):
        self.native.write_bytes(b"changed")
        with self.assertRaisesRegex(ValueError, "3617499"):
            self.validate()

    def test_reject_mismatched_metadata(self):
        data = json.loads(self.manifest.read_text())
        data["source"] = "unknown"
        self.manifest.write_text(json.dumps(data))
        with self.assertRaisesRegex(ValueError, "3617499"):
            self.validate()
