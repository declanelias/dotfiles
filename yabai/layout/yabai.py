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
