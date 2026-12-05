# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
"""Helpers for tools/screenshots.sh. Not part of the application.

  screenshot_capture.py site DIR
      Writes a sample web page with realistic OpenGraph / Twitter Card tags
      and its images (drawn with Qt) into DIR.

  screenshot_capture.py capture REPO SITE_DIR OUT_DIR SUFFIX
      Serves SITE_DIR on 127.0.0.1 as an HTTP proxy for http://example.com,
      opens the real KSharePreview window offscreen on that page and saves
      preview, images and metadata screenshots (1152x720) into OUT_DIR.
      Nothing is fetched from the Internet.
"""

from __future__ import annotations

import os
import sys
import threading
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SAMPLE_URL = "http://example.com/blog/calmer-desktop"
SIZE = (1152, 720)

SAMPLE_HTML = """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Ten small habits for a calmer desktop · Example Journal</title>
  <meta name="description" content="Fewer notifications, tidier workspaces and a few shortcuts that save minutes every day.">
  <meta name="author" content="Example Journal">
  <meta name="theme-color" content="#3daee9">
  <link rel="canonical" href="https://example.com/blog/calmer-desktop">
  <link rel="icon" href="/favicon-32.png" sizes="32x32" type="image/png">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png" sizes="180x180">
  <meta property="og:type" content="article">
  <meta property="og:site_name" content="Example Journal">
  <meta property="og:locale" content="en_US">
  <meta property="og:url" content="https://example.com/blog/calmer-desktop">
  <meta property="og:title" content="Ten small habits for a calmer desktop">
  <meta property="og:description" content="Fewer notifications, tidier workspaces and a few shortcuts that save minutes every day.">
  <meta property="og:image" content="http://example.com/images/calmer-desktop-1200x630.png">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta property="og:image:alt" content="A tidy desktop with a single window and soft blue light">
  <meta property="article:published_time" content="2026-11-30T09:00:00Z">
  <meta property="article:section" content="Productivity">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:site" content="@example">
  <meta name="twitter:title" content="Ten small habits for a calmer desktop">
  <meta name="twitter:description" content="Fewer notifications, tidier workspaces and a few shortcuts that save minutes every day.">
  <meta name="twitter:image" content="http://example.com/images/calmer-desktop-1200x600.png">
</head>
<body><h1>Ten small habits for a calmer desktop</h1></body>
</html>
"""


def make_site(site: Path) -> None:
    from PySide6.QtCore import QPointF, QRectF, Qt
    from PySide6.QtGui import QColor, QFont, QGuiApplication, QImage, QLinearGradient, QPainter, QPainterPath

    _app = QGuiApplication(sys.argv[:1])  # noqa: F841 (fonts need an application)
    (site / "images").mkdir(parents=True, exist_ok=True)
    (site / "index.html").write_text(SAMPLE_HTML, encoding="utf-8")

    def banner(path: Path, w: int, h: int, c1: str, c2: str) -> None:
        img = QImage(w, h, QImage.Format.Format_RGB32)
        p = QPainter(img)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        g = QLinearGradient(0, 0, w, h)
        g.setColorAt(0, QColor(c1))
        g.setColorAt(1, QColor(c2))
        p.fillRect(0, 0, w, h, g)
        # A stylised desktop: soft window shapes on the right
        p.setPen(Qt.PenStyle.NoPen)
        for i, (x, y, ww, hh, a) in enumerate([(700, 120, 400, 260, 60), (760, 200, 380, 250, 90), (640, 300, 360, 220, 40)]):
            p.setBrush(QColor(255, 255, 255, a))
            path_ = QPainterPath()
            path_.addRoundedRect(QRectF(x, y * h / 630, ww, hh * h / 630), 18, 18)
            p.drawPath(path_)
        p.setBrush(QColor(255, 255, 255, 230))
        p.drawEllipse(QPointF(90, 110 * h / 630), 18, 18)
        p.setPen(QColor("white"))
        f = QFont("Noto Sans")
        f.setPixelSize(30)
        f.setBold(True)
        p.setFont(f)
        p.drawText(QRectF(124, 92 * h / 630, 500, 40), "Example Journal")
        f.setPixelSize(64)
        p.setFont(f)
        p.drawText(QRectF(72, 190 * h / 630, 640, 300), Qt.TextFlag.TextWordWrap, "Ten small habits for a calmer desktop")
        f.setPixelSize(26)
        f.setBold(False)
        p.setFont(f)
        p.drawText(QRectF(76, h - 90, 700, 40), "Productivity · 6 min read")
        p.end()
        img.save(str(path))

    banner(site / "images" / "calmer-desktop-1200x630.png", 1200, 630, "#1d99f3", "#1abc9c")
    banner(site / "images" / "calmer-desktop-1200x600.png", 1200, 600, "#3d5afe", "#1d99f3")

    def icon(path: Path, s: int) -> None:
        img = QImage(s, s, QImage.Format.Format_ARGB32)
        img.fill(Qt.GlobalColor.transparent)
        p = QPainter(img)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        p.setPen(Qt.PenStyle.NoPen)
        g = QLinearGradient(0, 0, s, s)
        g.setColorAt(0, QColor("#1d99f3"))
        g.setColorAt(1, QColor("#1abc9c"))
        p.setBrush(g)
        p.drawRoundedRect(QRectF(0, 0, s, s), s * 0.22, s * 0.22)
        p.setPen(QColor("white"))
        f = QFont("Noto Sans")
        f.setPixelSize(int(s * 0.62))
        f.setBold(True)
        p.setFont(f)
        p.drawText(QRectF(0, 0, s, s), Qt.AlignmentFlag.AlignCenter, "E")
        p.end()
        img.save(str(path))

    icon(site / "apple-touch-icon.png", 180)
    icon(site / "favicon-32.png", 32)


class _ProxyHandler(BaseHTTPRequestHandler):
    """Answers proxied requests for http://example.com/... from the sample site."""

    site: Path

    def do_GET(self) -> None:  # noqa: N802
        parts = urllib.parse.urlsplit(self.path)
        rel = parts.path.lstrip("/")
        target = self.site / rel if rel else self.site / "index.html"
        if parts.netloc not in ("", "example.com") or not target.is_file():
            target = self.site / "index.html" if rel.startswith("blog/") else None
        if target is None:
            self.send_error(404)
            return
        data = target.read_bytes()
        ctype = "text/html; charset=utf-8" if target.suffix == ".html" else "image/png"
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args: object) -> None:
        pass


def capture(repo: Path, site: Path, out: Path, suffix: str) -> None:
    _ProxyHandler.site = site
    server = ThreadingHTTPServer(("127.0.0.1", 0), _ProxyHandler)
    port = server.server_address[1]
    threading.Thread(target=server.serve_forever, daemon=True).start()
    # requests (page) and Qt (images) both go through the local server
    os.environ["http_proxy"] = os.environ["HTTP_PROXY"] = f"http://127.0.0.1:{port}"
    os.environ.pop("no_proxy", None)
    os.environ.pop("NO_PROXY", None)

    sys.path.insert(0, str(repo))
    from PySide6.QtCore import QTimer
    from PySide6.QtGui import QGuiApplication
    from PySide6.QtNetwork import QNetworkProxy
    from PySide6.QtQuick import QQuickWindow

    import ksharepreview.main as app_main

    def window() -> QQuickWindow | None:
        wins = [w for w in QGuiApplication.topLevelWindows() if isinstance(w, QQuickWindow) and w.isVisible()]
        return max(wins, key=lambda w: w.width() * w.height()) if wins else None

    def resize() -> None:
        w = window()
        if w is not None:
            w.resize(*SIZE)

    def tab(index: int) -> None:
        w = window()
        if w is not None:
            w.setProperty("currentTab", index)

    def grab(name: str) -> None:
        w = window()
        if w is None:
            print("no window for", name, flush=True)
            return
        path = out / f"{name}{suffix}.png"
        w.grabWindow().save(str(path))
        print(path, flush=True)

    steps = [
        (300, resize),
        (9000, lambda: grab("preview")),
        (9200, lambda: tab(1)),
        (12000, lambda: grab("images")),
        (12200, lambda: tab(2)),
        (14500, lambda: grab("metadata")),
        (15000, lambda: QGuiApplication.quit()),
    ]

    base = app_main.QApplication

    class CaptureApp(base):  # type: ignore[misc, valid-type]
        def exec(self) -> int:  # noqa: A003
            QNetworkProxy.setApplicationProxy(QNetworkProxy(QNetworkProxy.ProxyType.HttpProxy, "127.0.0.1", port))
            for delay, fn in steps:
                QTimer.singleShot(delay, fn)
            return super().exec()

    app_main.QApplication = CaptureApp
    sys.argv = ["ksharepreview", SAMPLE_URL]
    code = app_main.main()
    server.shutdown()
    raise SystemExit(code)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "site":
        make_site(Path(sys.argv[2]))
    elif len(sys.argv) == 6 and sys.argv[1] == "capture":
        capture(Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4]), sys.argv[5])
    else:
        print(__doc__, file=sys.stderr)
        raise SystemExit(2)
