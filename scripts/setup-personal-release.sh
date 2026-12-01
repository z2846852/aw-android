#!/usr/bin/env bash
# Optional manual trigger. No private repository PAT or signing secrets required.
set -euo pipefail
gh workflow run build.yml --repo z2846852/aw-android --ref master
