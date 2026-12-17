import subprocess
import time

from AppKit import NSRunningApplication
from ScriptingBridge import SBApplication

from .config import AppConfig, WindowConfig
from .display import SideWindow
from .yabai import current_windows


BUNDLE_ID = "com.mitchellh.ghostty"


def get_or_create_windows(windows: list[SideWindow]) -> dict[str, int]:
    if not windows:
        return {}

    names = {side.window.name for side in windows}
    existing = find_windows(names)
    missing = [side for side in windows if side.window.name not in existing]
    if not missing:
        return existing

    pid, ghostty = get_ghostty(missing[0].app)
    for side in missing:
        create_window(ghostty, side.window)

    return existing | wait_for_windows(names - existing.keys(), pid)


def get_ghostty(app: AppConfig):
    if not running_instances():
        subprocess.run(["open", "-a", app.app, "--args", *app.args], check=True)

    for _ in range(50):
        ready = [instance for instance in running_instances() if instance.isFinishedLaunching()]
        if ready:
            pid = min(instance.processIdentifier() for instance in ready)
            return pid, SBApplication.applicationWithProcessIdentifier_(pid)
        time.sleep(0.1)
    raise TimeoutError("Ghostty did not finish launching")


def running_instances():
    return NSRunningApplication.runningApplicationsWithBundleIdentifier_(BUNDLE_ID)


def find_windows(names: set[str], pid: int | None = None) -> dict[str, int]:
    pids = {pid} if pid is not None else {app.processIdentifier() for app in running_instances()}
    found = {}
    for window in current_windows():
        if window["pid"] in pids and window["title"] in names:
            found.setdefault(window["title"], window["id"])
    return found


def create_window(ghostty, config: WindowConfig):
    settings = ghostty.newSurfaceConfigurationFrom_(None)
    if settings is None:
        raise RuntimeError(f"Could not configure Ghostty: {ghostty.lastError()}")
    settings["command"] = config.command
    if config.font_size is not None:
        settings["fontSize"] = float(config.font_size)

    window = ghostty.newWindowWithConfiguration_(settings)
    if window is None:
        raise RuntimeError(f"Could not open {config.name}: {ghostty.lastError()}")
    configure_window(window, config)
    return window


def configure_window(window, config: WindowConfig) -> None:
    tab = window.selectedTab()
    tab.setNameOverride_(config.name)
    if tab.lastError():
        raise RuntimeError(f"Could not name {config.name}: {tab.lastError()}")


def wait_for_windows(names: set[str], pid: int) -> dict[str, int]:
    for _ in range(50):
        found = find_windows(names, pid)
        if found.keys() == names:
            return found
        time.sleep(0.1)
    missing = ", ".join(sorted(names - found.keys()))
    raise TimeoutError(f"Ghostty windows missing on the current desktop: {missing}")


def close_window(window) -> None:
    window.closeWindow()
