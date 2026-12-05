# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
"""Entry point of the KSharePreview KDE Plasma application."""

from __future__ import annotations

import os
import sys
from pathlib import Path

from PySide6.QtCore import QLibraryInfo, QLocale, QTimer, QTranslator, QUrl
from PySide6.QtGui import QIcon
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuickControls2 import QQuickStyle
from PySide6.QtWidgets import QApplication

from . import __version__
from .backend import SharePreviewBackend, Translator
from .i18n import _, current_language


def main() -> int:
    if len(sys.argv) > 1 and sys.argv[1] in ("--version", "-v"):
        print(f"KSharePreview {__version__}")
        return 0
    if len(sys.argv) > 1 and sys.argv[1] in ("--help", "-h"):
        print(_("Usage: ksharepreview [URL]"))
        return 0

    os.environ.setdefault("QT_QUICK_CONTROLS_STYLE", "org.kde.desktop")
    QQuickStyle.setStyle(os.environ["QT_QUICK_CONTROLS_STYLE"])

    app = QApplication(sys.argv)
    app.setApplicationName("KSharePreview")
    app.setOrganizationName("MarleyS439")
    app.setApplicationVersion(__version__)
    app.setDesktopFileName("io.github.marleys439.ksharepreview")

    # Qt's own strings (standard buttons, dialogs) in the same language as the app
    qt_translator = QTranslator(app)
    if current_language() != "en" and qt_translator.load(
        QLocale(current_language()), "qtbase", "_", QLibraryInfo.path(QLibraryInfo.LibraryPath.TranslationsPath)
    ):
        app.installTranslator(qt_translator)

    local_icon = Path(__file__).resolve().parent.parent / "data" / "ksharepreview.svg"
    app.setWindowIcon(QIcon.fromTheme("io.github.marleys439.ksharepreview", QIcon(str(local_icon))))

    initial_url = sys.argv[1] if len(sys.argv) > 1 else ""
    backend = SharePreviewBackend(initial_url=initial_url)

    engine = QQmlApplicationEngine()
    translator = Translator(app)
    engine.rootContext().setContextProperty("backend", backend)
    engine.rootContext().setContextProperty("l10n", translator)

    qml_file = Path(__file__).resolve().parent / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1

    if initial_url:
        QTimer.singleShot(100, lambda: backend.fetchUrl(initial_url))

    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
