#!/usr/bin/env bash
set -euo pipefail

NAME=${1:-"new-topic"}
DIR="assignments/${NAME}"

mkdir -p "$DIR"/{notebooks,src/app,data,reports,tests}

cp common/templates/assignment-README.md "$DIR"/README.md 2>/dev/null || true
cp common/templates/pyproject.toml "$DIR"/pyproject.toml 2>/dev/null || true
cp common/templates/notebook.ipynb "$DIR"/notebooks/01_explore.ipynb 2>/dev/null || true

echo "3.11.9" > "$DIR"/.python-version
printf "numpy\npandas\nscikit-learn\nipykernel\n" > "$DIR"/requirements.txt

echo "Created: $DIR"