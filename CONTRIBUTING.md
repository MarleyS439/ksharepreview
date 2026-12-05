# Contributing to KSharePreview

KSharePreview is **proprietary software** whose source code is public for reference (see [LICENSE](LICENSE)). Bug reports, translation fixes and suggestions are welcome; code contributions are accepted under the terms below.

## Reporting bugs and ideas

Open an issue at <https://github.com/MarleyS439/ksharepreview/issues> with:

- the KSharePreview version (`ksharepreview --version`), your distribution and Plasma version;
- the address you analyzed, if it is public (or a minimal HTML sample that shows the problem);
- what you expected and what happened.

Please do not post private addresses, tokens or personal data in issues.

## Sending changes

By opening a pull request, or sending a patch, translation or code suggestion in any other way, you state that you have the right to submit it and you grant the author a perpetual, worldwide, royalty-free and irrevocable license to use, modify, sublicense and distribute it under any terms, including the KSharePreview license (section 3 of [LICENSE](LICENSE)). Contributions do not give anyone the right to redistribute KSharePreview.

## Development setup

```bash
git clone https://github.com/MarleyS439/ksharepreview.git
cd ksharepreview
python3 -m unittest discover -s tests -v
python3 -m ksharepreview.main https://example.com
```

## Guidelines

- Keep dependencies minimal (`PySide6`, `requests`, Kirigami).
- Follow the KDE Human Interface Guidelines and the Breeze / Kirigami look (`org.kde.desktop` style).
- Write user-visible text in English and mark it for translation: `_("…")` in Python, `l10n.tr("…")` in QML. Add the Brazilian Portuguese translation to `ksharepreview/locale/pt_BR.po`; the tests check that every string is translated.
- Display text that comes from web pages with `textFormat: Text.PlainText`.
- Add unit tests in `tests/` for metadata parsing changes.
- Use neutral examples such as `https://example.com` in code, tests and documentation.
