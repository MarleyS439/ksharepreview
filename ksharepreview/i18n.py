# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
"""Translations that follow the system language.

Source strings are English. Catalogs are plain gettext ``.po`` files in
``ksharepreview/locale/`` and are parsed directly at start-up, so there is no
compile step and no extra runtime dependency. The language is chosen from the
standard locale environment variables (``LANGUAGE``, ``LC_ALL``,
``LC_MESSAGES``, ``LANG``), the same way gettext does; English is the fallback.
"""

from __future__ import annotations

import ast
import os
from collections.abc import Mapping
from pathlib import Path

LOCALE_DIR = Path(__file__).resolve().parent / "locale"

_catalog: dict[str, str] = {}
_language = "en"


def parse_po(text: str) -> dict[str, str]:
    """Parse a gettext ``.po`` file into ``{msgid: msgstr}``.

    Supports the subset used by this project: ``msgctxt``-free entries with
    single or multi-line ``msgid``/``msgstr`` strings. Fuzzy and untranslated
    entries are skipped, as gettext does.
    """
    catalog: dict[str, str] = {}
    msgid: list[str] | None = None
    msgstr: list[str] | None = None
    current: list[str] | None = None
    fuzzy = False

    def flush() -> None:
        nonlocal msgid, msgstr, fuzzy
        if msgid is not None and msgstr is not None:
            key, value = "".join(msgid), "".join(msgstr)
            if key and value and not fuzzy:
                catalog[key] = value
        msgid = msgstr = None
        fuzzy = False

    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            flush()
            current = None
            continue
        if line.startswith("#"):
            if line.startswith("#,") and "fuzzy" in line:
                fuzzy = True
            continue
        if line.startswith("msgid "):
            if msgstr is not None:
                flush()
            msgid = [ast.literal_eval(line[6:].strip())]
            current = msgid
        elif line.startswith("msgstr "):
            msgstr = [ast.literal_eval(line[7:].strip())]
            current = msgstr
        elif line.startswith('"') and current is not None:
            current.append(ast.literal_eval(line))
    flush()
    return catalog


def available_languages() -> list[str]:
    return sorted(p.stem for p in LOCALE_DIR.glob("*.po"))


def _normalize(code: str) -> str:
    """'pt_BR.UTF-8@euro' -> 'pt_BR'."""
    return code.split(".", 1)[0].split("@", 1)[0].replace("-", "_").strip()


def detect_language(environ: Mapping[str, str] | None = None) -> str:
    """Return the catalog to use ('pt_BR') or 'en' for the English source."""
    env = os.environ if environ is None else environ
    available = available_languages()

    locale_value = env.get("LC_ALL") or env.get("LC_MESSAGES") or env.get("LANG") or ""
    candidates: list[str] = []
    # gettext ignores LANGUAGE when the locale is "C"/"POSIX"
    if _normalize(locale_value) not in ("C", "POSIX") and env.get("LANGUAGE"):
        candidates.extend(env["LANGUAGE"].split(":"))
    candidates.append(locale_value)

    for cand in candidates:
        code = _normalize(cand)
        if not code:
            continue
        if code in ("C", "POSIX") or code.split("_")[0] == "en":
            return "en"
        if code in available:
            return code
        lang = code.split("_")[0]
        # Any Portuguese variant gets the Brazilian Portuguese catalog
        for avail in available:
            if avail.split("_")[0] == lang:
                return avail
    return "en"


def load_catalog(language: str) -> dict[str, str]:
    if language == "en":
        return {}
    path = LOCALE_DIR / f"{language}.po"
    if not path.is_file():
        return {}
    return parse_po(path.read_text(encoding="utf-8"))


def setup(language: str | None = None) -> str:
    """Load the catalog for ``language`` (default: from the environment)."""
    global _catalog, _language
    _language = language or detect_language()
    _catalog = load_catalog(_language)
    return _language


def current_language() -> str:
    return _language


def accept_language_header() -> str:
    """Accept-Language value sent with page requests, matching the UI language."""
    if _language == "en":
        return "en-US,en;q=0.9"
    tag = _language.replace("_", "-")
    lang = _language.split("_")[0]
    return f"{tag},{lang};q=0.9,en-US;q=0.8,en;q=0.7"


def _(text: str) -> str:
    """Translate ``text`` (an English source string)."""
    return _catalog.get(text, text)


tr = _

setup()
