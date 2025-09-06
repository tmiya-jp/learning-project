#!/usr/bin/env bash
set -euo pipefail


ROOT_DIR=$(pwd)
COMMON_DIR="$ROOT_DIR/common"


# create directory tree
mkdir -p "$COMMON_DIR/src/learnkit" "$COMMON_DIR/notebooks" "$COMMON_DIR/templates"


# helper: create file only if missing
write_file() {
local target="$1"; shift || true
if [ -e "$target" ]; then
echo "skip (exists): $target"
return 0
fi
mkdir -p "$(dirname "$target")"
cat > "$target"
echo "created: $target"
}

# ------------------ learnkit package ------------------
write_file "$COMMON_DIR/src/learnkit/__init__.py" <<'EOF'
from .data import load_csv, save_csv
from .viz import plot_line, plot_hist
from .utils import set_seed


__all__ = [
"load_csv",
"save_csv",
"plot_line",
"plot_hist",
"set_seed",
]
EOF


write_file "$COMMON_DIR/src/learnkit/data.py" <<'EOF'
from pathlib import Path
import pandas as pd


def load_csv(path: str | Path) -> pd.DataFrame:
"""CSV を DataFrame として読み込む"""
return pd.read_csv(path)


def save_csv(df: pd.DataFrame, path: str | Path, index: bool = False) -> None:
"""DataFrame を CSV として保存"""
Path(path).parent.mkdir(parents=True, exist_ok=True)
df.to_csv(path, index=index)
EOF

write_file "$COMMON_DIR/src/learnkit/viz.py" <<'EOF'
"""折れ線グラフを描画"""
plt.figure()
plt.plot(df[x], df[y])
plt.title(title)
plt.xlabel(x)
plt.ylabel(y)
plt.show()


def plot_hist(df: pd.DataFrame, column: str, bins: int = 20, title: str = ""):
"""ヒストグラムを描画"""
plt.figure()
plt.hist(df[column], bins=bins)
plt.title(title or f"Histogram of {column}")
plt.xlabel(column)
plt.ylabel("count")
plt.show()
EOF


write_file "$COMMON_DIR/src/learnkit/utils.py" <<'EOF'
import random
import numpy as np


def set_seed(seed: int = 42):
"""乱数シードを固定"""
random.seed(seed)
np.random.seed(seed)
try:
import torch
torch.manual_seed(seed)
torch.cuda.manual_seed_all(seed)
except Exception:
pass
EOF


# ------------------ package metadata ------------------
write_file "$COMMON_DIR/pyproject.toml" <<'EOF'
[project]
name = "learnkit"
version = "0.1.0"
description = "Shared utilities for learning-project"
requires-python = ">=3.10"
dependencies = []


[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"


[tool.setuptools]
packages = { find = { where = ["src"] } }
EOF

# ------------------ templates ------------------
write_file "$COMMON_DIR/templates/assignment-README.md" <<'EOF'
# <課題名>


## 目的
- 学習・実験の狙い


## データ
- 出典 / 前処理


## 方法
- モデル / 設定 / 評価指標


## 実行手順


uv run python src/app/train.py


## 結果
- メトリクス:
- 所感:


## 次の一手
- 改善アイデア / TODO
EOF


write_file "$COMMON_DIR/templates/notebook.ipynb" <<'EOF'
{
"cells": [
{"cell_type": "markdown", "metadata": {}, "source": ["# Exploration Notebook
", "自由に実験を書く
"]},
{"cell_type": "code", "execution_count": null, "metadata": {}, "outputs": [], "source": ["from learnkit import set_seed
", "set_seed(42)"]}
],
"metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}},
"nbformat": 4,
"nbformat_minor": 5
}
EOF


write_file "$COMMON_DIR/templates/pyproject.toml" <<'EOF'
[project]
name = "assignment"
version = "0.1.0"
description = "Assignment project"
requires-python = ">=3.10"
dependencies = [
"numpy",
"pandas",
"matplotlib",
"scikit-learn",
"ipykernel"
]


[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"


[tool.ruff]
line-length = 100
EOF


write_file "$COMMON_DIR/templates/requirements.txt" <<'EOF'
[project]
name = "assignment"
version = "0.1.0"
description = "Assignment project"
requires-python = ">=3.10"
dependencies = [
"numpy",
"pandas",
"matplotlib",
"scikit-learn",
"ipykernel"
]

[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"


write_file "$COMMON_DIR/templates/requirements.txt" <<'EOF'
numpy
pandas
matplotlib
scikit-learn
ipykernel
EOF
# ------------------ misc ------------------
write_file "$COMMON_DIR/.gitignore" <<'EOF'
__pycache__/
*.pyc


.ipynb_checkpoints/


# Data (サンプル以外は除外推奨)
data/*
!data/sample.*


# Env/Lock
.venv/
uv.lock
requirements.lock.txt
EOF


write_file "$COMMON_DIR/pre-commit-config.yaml" <<'EOF'
repos:
- repo: https://github.com/psf/black
rev: 24.4.2
hooks:
- id: black
- repo: https://github.com/astral-sh/ruff-pre-commit
rev: v0.6.9
hooks:
- id: ruff
- repo: https://github.com/kynan/nbstripout
rev: 0.6.1
hooks:
- id: nbstripout
EOF


write_file "$COMMON_DIR/notebooks/cheatsheet.ipynb" <<'EOF'
{
"cells": [
{"cell_type": "markdown", "metadata": {}, "source": ["# Cheatsheet
", "よく使うコード断片をここにメモ
"]}
],
"metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}},
"nbformat": 4,
"nbformat_minor": 5
}
EOF


printf "
Completed: %s
" "$COMMON_DIR"
echo "Next steps:"
echo " - (任意) pre-commit install"
echo " - 課題から参照: uv add -e ./common または pip install -e ./common"