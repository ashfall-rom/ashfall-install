#!/usr/bin/env bash
# Put the Retroid Pocket 5 back on stock firmware (.31 or retail 1.0.0.189).
#
#   ./restore-stock.sh                  # restore stock .31 and stay there
#   ./restore-stock.sh --31             # explicit alias for stock .31
#   ./restore-stock.sh --189            # roll back to retail stock 1.0.0.189
#                                       # (via .31 + Local FOTA update.zip)
#   ./restore-stock.sh --then-install   # restore .31, wait for USB debugging,
#                                       # then install AshFall in the same run
#   ./restore-stock.sh --check          # preflight only: device, battery, plan
#   ./restore-stock.sh --dry-run        # download + verify, print the plan, write nothing
#
# For .31 it downloads the public .31 package (3.1 GB, pinned SHA-256 per volume
# and per image), verifies everything, then flashes super + the slot-A boot
# chain in ONE fastboot process and wipes userdata/metadata.
#
# For .189 it ensures clean stock .31 is running, downloads + verifies the signed
# 1.0.0.168-full-1.0.0.189.zip (2.3 GiB, pinned SHA-256), pushes it to
# /sdcard/update.zip, and launches Retroid Pocket FOTA for Local update.
#
# Options are forwarded to install.sh: --189, --31, --serial, --no-oc, --yes,
# --fresh-download, --wait-debug SECONDS, --help.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$HERE/install.sh" --stock "$@"
