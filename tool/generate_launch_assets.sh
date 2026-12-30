#!/usr/bin/env bash
#
# Draw every native launch asset again from the logo of the shop.
#
# The app's own opening draws the logo itself and needs nothing from here. The screen the platform
# shows before any Dart runs cannot: a splash drawable renders neither an SVG nor a scaled bitmap,
# so the logo is baked into one PNG per density, and its ground written into the two platforms.
#
# Run this whenever the logo or the ground of the launch changes in brand/brand.json.
#
#   ./tool/generate_launch_assets.sh
#
# Requires rsvg-convert (librsvg2-bin) and Python with Pillow.
set -euo pipefail

cd "$(dirname "$0")/.."
command -v rsvg-convert >/dev/null || { echo "need rsvg-convert (apt install librsvg2-bin)"; exit 1; }

python3 tool/generate_launch_assets.py
echo "native launch assets drawn again from the logo of the shop"
