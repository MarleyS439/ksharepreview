# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
"""The Brazilian Portuguese translation must cover every user-visible string."""

from __future__ import annotations

import re
import tomllib
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

from ksharepreview import __version__, i18n

ROOT = Path(__file__).resolve().parent.parent
PKG = ROOT / "ksharepreview"
QML = PKG / "qml" / "Main.qml"
PY_SOURCES = [PKG / "backend.py", PKG / "metadata.py", PKG / "main.py"]
DESKTOP = ROOT / "data" / "io.github.marleys439.ksharepreview.desktop"
METAINFO = ROOT / "data" / "io.github.marleys439.ksharepreview.metainfo.xml"
XML_LANG = "{http://www.w3.org/XML/1998/namespace}lang"

_CALL = re.compile(r'(?:\bl10n\.tr|(?<![\w.])_)\(\s*"((?:[^"\\]|\\.)*)"\s*\)')


def source_strings() -> set[str]:
    found: set[str] = set()
    for path in [QML, *PY_SOURCES]:
        for m in _CALL.finditer(path.read_text(encoding="utf-8")):
            found.add(m.group(1))
    return found


def placeholders(text: str) -> list[str]:
    return sorted(re.findall(r"%\d|\{\w*\}", text))


class TestTranslations(unittest.TestCase):
    def setUp(self) -> None:
        self.catalog = i18n.load_catalog("pt_BR")
        self.strings = source_strings()

    def test_found_strings(self) -> None:
        self.assertGreaterEqual(len(self.strings), 30)

    def test_pt_br_covers_every_string(self) -> None:
        missing = sorted(s for s in self.strings if not self.catalog.get(s))
        self.assertEqual(missing, [], "strings without a pt_BR translation")

    def test_no_obsolete_entries(self) -> None:
        obsolete = sorted(set(self.catalog) - self.strings)
        self.assertEqual(obsolete, [], "pt_BR entries no longer used in the source")

    def test_placeholders_kept(self) -> None:
        for msgid, msgstr in self.catalog.items():
            self.assertEqual(placeholders(msgid), placeholders(msgstr), msgid)

    def test_no_untranslated_literals_in_qml(self) -> None:
        text = QML.read_text(encoding="utf-8")
        literal = re.compile(r'\b(?:text|title|placeholderText|explanation|ToolTip\.text)\s*:\s*"([^"]*)"')
        allowed = {"KSharePreview"}
        self.assertEqual([s for s in literal.findall(text) if s not in allowed], [])

    def test_translate_and_fallback(self) -> None:
        try:
            i18n.setup("pt_BR")
            self.assertEqual(i18n._("Paste"), "Colar")
            self.assertEqual(i18n._("not in the catalog"), "not in the catalog")
            self.assertTrue(i18n.accept_language_header().startswith("pt-BR"))
            i18n.setup("en")
            self.assertEqual(i18n._("Paste"), "Paste")
            self.assertTrue(i18n.accept_language_header().startswith("en-US"))
        finally:
            i18n.setup()

    def test_detect_language(self) -> None:
        cases = [
            ({"LANG": "pt_BR.UTF-8"}, "pt_BR"),
            ({"LANG": "pt_PT.UTF-8"}, "pt_BR"),
            ({"LANG": "en_US.UTF-8"}, "en"),
            ({"LANG": "de_DE.UTF-8"}, "en"),
            ({"LANG": "C.UTF-8"}, "en"),
            ({}, "en"),
            ({"LANG": "en_US.UTF-8", "LANGUAGE": "pt_BR:en"}, "pt_BR"),
            ({"LANG": "C", "LANGUAGE": "pt_BR"}, "en"),
            ({"LANG": "pt_BR.UTF-8", "LC_ALL": "en_US.UTF-8"}, "en"),
            ({"LANG": "en_US.UTF-8", "LC_MESSAGES": "pt_BR.UTF-8"}, "pt_BR"),
        ]
        for env, expected in cases:
            self.assertEqual(i18n.detect_language(env), expected, env)

    def test_desktop_entry_translated(self) -> None:
        text = DESKTOP.read_text(encoding="utf-8")
        for key in ("GenericName", "Comment", "Keywords"):
            self.assertRegex(text, rf"(?m)^{key}=.+")
            self.assertRegex(text, rf"(?m)^{key}\[pt_BR\]=.+")

    def test_metainfo_translated(self) -> None:
        root = ET.parse(METAINFO).getroot()
        description = root.find("description")
        assert description is not None
        newest = root.find("releases/release/description")
        assert newest is not None
        parents = [root, description, *description.iter("ul"), *root.iter("screenshot"), newest]
        for parent in parents:
            for tag in ("summary", "p", "li", "caption"):
                items = parent.findall(tag)
                english = [e for e in items if XML_LANG not in e.attrib]
                translated = [e for e in items if e.attrib.get(XML_LANG) == "pt-BR"]
                self.assertEqual(len(english), len(translated), f"<{tag}> in <{parent.tag}>")


class TestVersion(unittest.TestCase):
    def test_versions_match(self) -> None:
        project = tomllib.loads((ROOT / "pyproject.toml").read_text(encoding="utf-8"))["project"]
        self.assertEqual(project["version"], __version__)
        first_release = ET.parse(METAINFO).getroot().find("releases/release")
        assert first_release is not None
        self.assertEqual(first_release.get("version"), __version__)


if __name__ == "__main__":
    unittest.main()
