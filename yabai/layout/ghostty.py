import subprocess
import time

from AppKit import NSRunningApplication
from ScriptingBridge import SBApplication

from .config import AppConfig, WindowConfig
from .yabai import current_windows


BUNDLE_ID = "com.mitchellh.ghostty"


def get_or_create_window(app: AppConfig, config: WindowConfig) -> int:
    existing = find_window(config.name)
    if existing is not None:
        return existing

    pid, ghostty = get_ghostty(app)
    create_window(ghostty, config)
    return wait_for_window(config.name, pid)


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


def get_windows():
    pids = {instance.processIdentifier() for instance in running_instances()}
    return [window for window in current_windows() if window["pid"] in pids]


def find_window(name: str, pid: int | None = None) -> int | None:
    for window in get_windows():
        if window["title"] == name and (pid is None or window["pid"] == pid):
            return window["id"]
    return None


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


def wait_for_window(name: str, pid: int) -> int:
    for _ in range(50):
        window_id = find_window(name, pid)
        if window_id is not None:
            return window_id
        time.sleep(0.1)
    raise TimeoutError(f"Ghostty window {name!r} did not appear on the current desktop")


def close_window(window) -> None:
    window.closeWindow()
