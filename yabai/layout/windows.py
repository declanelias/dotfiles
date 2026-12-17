import subprocess
import time
from pathlib import Path

from . import ghostty
from .display import Layout, SideWindow
from .yabai import current_windows, position_window


def create_side_windows(layout: Layout) -> None:
    for window in layout.left + layout.right:
        create_side_window(window)


def create_side_window(window: SideWindow) -> None:
    window_id = launch_window(window)
    position_window(window_id, window.frame)


def launch_window(side_window: SideWindow) -> int:
    if side_window.app.driver == "ghostty":
        return ghostty.get_or_create_window(side_window.app, side_window.window)
    if side_window.app.driver != "open":
        raise ValueError(f"Unknown window driver: {side_window.app.driver}")
    return open_window(side_window.app.app, resolve_args(side_window))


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
