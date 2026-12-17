import tomllib
from dataclasses import dataclass
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


@dataclass
class LayoutConfig:
    side_width_percent: int
    outer_gap: int
    inner_gap: int


@dataclass
class WindowConfig:
    name: str
    application: str
    command: str
    weight: int


@dataclass
class AppConfig:
    app: str
    args: list[str]


@dataclass
class Config:
    layout: LayoutConfig
    left: list[WindowConfig]
    right: list[WindowConfig]
    apps: dict[str, AppConfig]


def load_config(
    layout_path: Path = ROOT / "layout.toml",
    apps_path: Path = ROOT / "apps.toml",
) -> Config:
    layout = read_toml(layout_path)
    apps = read_toml(apps_path)

    return Config(
        layout=LayoutConfig(**layout["layout"]),
        left=[WindowConfig(**window) for window in layout.get("left", [])],
        right=[WindowConfig(**window) for window in layout.get("right", [])],
        apps={name: AppConfig(**app) for name, app in apps.items()},
    )


def read_toml(path: Path) -> dict:
    with path.open("rb") as file:
        return tomllib.load(file)
