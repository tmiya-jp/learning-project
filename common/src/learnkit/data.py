from pathlib import Path
import pandas as pd


def load_csv(path: str | Path) -> pd.DataFrame:
"""CSV を DataFrame として読み込む"""
return pd.read_csv(path)


def save_csv(df: pd.DataFrame, path: str | Path, index: bool = False) -> None:
"""DataFrame を CSV として保存"""
Path(path).parent.mkdir(parents=True, exist_ok=True)
df.to_csv(path, index=index)
