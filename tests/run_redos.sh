#!/usr/bin/env bash
# Run the backstop ReDoS proof inside a pinned Python image (stdlib re blows up;
# google-re2 matches in linear time).
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim sh -c '
  pip install -q -r requirements.txt >/dev/null 2>&1
  python3 tests/test_backstop.py
'
