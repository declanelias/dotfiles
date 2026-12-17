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
    font_size: float | None = None


@dataclass
class AppConfig:
    app: str
    args: list[str]
    driver: str = "open"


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

    config = Config(
        layout=LayoutConfig(**layout["layout"]),
        left=[WindowConfig(**window) for window in layout.get("left", [])],
        right=[WindowConfig(**window) for window in layout.get("right", [])],
        apps={name: AppConfig(**app) for name, app in apps.items()},
    )
    validate_windows(config)
    return config


def validate_windows(config: Config) -> None:
    names = set()
    for window in config.left + config.right:
        if not window.name.strip() or window.name in names:
            raise ValueError(f"Side windows need unique, nonempty names: {window.name!r}")
        names.add(window.name)
        if window.font_size is not None and window.font_size <= 0:
            raise ValueError(f"Invalid font size for {window.name}")


def read_toml(path: Path) -> dict:
    with path.open("rb") as file:
        return tomllib.load(file)
