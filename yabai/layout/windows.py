import subprocess
import time
from pathlib import Path

from . import ghostty
from .display import Layout, SideWindow
from .yabai import current_windows, position_window


def create_side_windows(layout: Layout) -> dict[str, int]:
    windows = layout.left + layout.right
    terminals = [w for w in windows if w.app.driver == "ghostty"]
    ids = ghostty.get_or_create_windows(terminals)
    for window in windows:
        if window.app.driver == "open":
            ids[window.window.name] = open_window(window.app.app, resolve_args(window))
        elif window.app.driver != "ghostty":
            raise ValueError(f"Unknown window driver: {window.app.driver}")
    return ids


def position_side_windows(layout: Layout, window_ids: dict[str, int]) -> None:
    for window in layout.left + layout.right:
        position_window(window_ids[window.window.name], window.frame)


def resolve_args(side_window: SideWindow) -> list[str]:
    window = side_window.window
    return [
        arg.format(name=window.name, command=window.command)
        for arg in side_window.app.args
    ]


def open_window(app: str, args: list[str]) -> int:
    existing = {window["id"] for window in current_windows()}
    launch = ["open", "-n", "-a", app]
    if args:
        launch.extend(["--args", *args])
    subprocess.run(launch, check=True)
    return wait_for_window(Path(app).stem, existing)


def wait_for_window(app_name, existing):
    for _ in range(50):
        for window in current_windows():
            if window["app"] == app_name and window["id"] not in existing:
                return window["id"]
        time.sleep(0.1)
    raise TimeoutError(f"No new {app_name} window appeared on the current desktop")
