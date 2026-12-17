import json
import subprocess
import time


def yabai(*args):
    return subprocess.check_output(["yabai", "-m", *args], text=True)


def yabai_ready():
    return (
        subprocess.run(
            ["yabai", "-m", "query", "--spaces", "--space"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        ).returncode
        == 0
    )


def start_yabai():
    if yabai_ready():
        return
    subprocess.run(["yabai", "--start-service"], check=True)


def active_display_id():
    display = json.loads(yabai("query", "--displays", "--display"))
    return display["id"]


def current_windows():
    return json.loads(yabai("query", "--windows", "--space"))


def get_rex_window() -> int | None:
    candidates = [
        window for window in current_windows()
        if window["app"] == "Rex"
        and not window["is-floating"]
        and not window["is-minimized"]
        and not window["is-hidden"]
    ]
    for window in candidates:
        if window["has-focus"]:
            return window["id"]
    return candidates[0]["id"] if candidates else None


def focus_window(window_id: int | None) -> None:
    if window_id is not None:
        yabai("window", str(window_id), "--focus")


def configure_center_stack(layout):
    outer_gap = layout.outer_gap
    padding = layout.center_padding
    if json.loads(yabai("query", "--spaces", "--space"))["type"] != "stack":
        yabai("space", "--layout", "stack")
    yabai("space", "--padding", f"abs:{outer_gap}:{outer_gap}:{padding}:{padding}")


def position_window(window_id, frame):
    target = str(window_id)
    window = json.loads(yabai("query", "--windows", "--window", target))
    if not window["is-floating"]:
        yabai("window", target, "--toggle", "float")
    yabai("window", target, "--resize", f"abs:{frame.width}:{frame.height}")
    yabai("window", target, "--move", f"abs:{frame.x}:{frame.y}")
