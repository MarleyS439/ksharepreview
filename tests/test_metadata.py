# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
"""Unit tests for the KSharePreview metadata extractor."""

from __future__ import annotations

import unittest
from unittest.mock import MagicMock, patch

from ksharepreview.metadata import fetch_link_metadata, normalize_url, parse_html_metadata


SAMPLE_HTML = """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Example Community</title>
  <meta name="description" content="An example community site.">
  <meta name="theme-color" content="#3daee9">
  <link rel="canonical" href="https://example.org/">
  <link rel="icon" href="/favicon.png">
  <meta property="og:title" content="Example — Digital Freedom">
  <meta property="og:description" content="Plasma, Kirigami and free apps.">
  <meta property="og:site_name" content="Example">
  <meta property="og:image" content="/assets/banner.png">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:image" content="https://cdn.example.com/twitter-card.jpg">
</head>
<body></body>
</html>
"""


class TestMetadataParser(unittest.TestCase):
    def test_normalize_url(self) -> None:
        self.assertEqual(normalize_url("example.org"), "https://example.org")
        self.assertEqual(normalize_url("http://example.com/a"), "http://example.com/a")
        self.assertEqual(normalize_url('  "<https://example.com/my page>"  '), "https://example.com/my%20page")
        with self.assertRaises(ValueError):
            normalize_url("   ")

    def test_fetch_fallback_on_400(self) -> None:
        resp_400 = MagicMock(status_code=400, text="Bad Request", url="https://example.com", encoding="utf-8")
        resp_200 = MagicMock(status_code=200, text=SAMPLE_HTML, url="https://example.org/", encoding="utf-8")
        with patch("ksharepreview.metadata.requests.Session") as mock_session_cls:
            mock_sess = mock_session_cls.return_value
            mock_sess.get.side_effect = [resp_400, resp_200]
            meta = fetch_link_metadata("https://example.org/")
            self.assertEqual(meta.title, "Example — Digital Freedom")
            self.assertEqual(mock_sess.get.call_count, 2)

    def test_parse_opengraph_twitter_and_relative_images(self) -> None:
        meta = parse_html_metadata(SAMPLE_HTML, final_url="https://example.org/pt/")
        self.assertEqual(meta.title, "Example — Digital Freedom")
        self.assertEqual(meta.description, "Plasma, Kirigami and free apps.")
        self.assertEqual(meta.site_name, "Example")
        self.assertEqual(meta.card_type, "summary_large_image")
        self.assertEqual(meta.theme_color, "#3daee9")
        self.assertEqual(meta.banner_url, "https://example.org/assets/banner.png")
        self.assertEqual(meta.favicon_url, "https://example.org/favicon.png")

        img_urls = [img["url"] for img in meta.images]
        self.assertIn("https://example.org/assets/banner.png", img_urls)
        self.assertIn("https://cdn.example.com/twitter-card.jpg", img_urls)
        self.assertIn("https://example.org/favicon.png", img_urls)
        self.assertGreaterEqual(len(meta.tags), 8)


if __name__ == "__main__":
    unittest.main()
