#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
# Removes KSharePreview for the current user. Same as: install.sh --uninstall
# Options: --dry-run, --yes, --prefix DIR
set -euo pipefail
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/install.sh" --uninstall "$@"
