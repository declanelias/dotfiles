from dataclasses import dataclass
from typing import NamedTuple

from AppKit import NSScreen

from .config import AppConfig, Config, LayoutConfig, WindowConfig
from .yabai import active_display_id


class Frame(NamedTuple):
    x: int
    y: int
    width: int
    height: int


@dataclass
class SideWindow:
    window: WindowConfig
    app: AppConfig
    frame: Frame


@dataclass
class Layout:
    outer_gap: int
    center_padding: int
    left: list[SideWindow]
    right: list[SideWindow]


def get_display() -> Frame:
    return visible_frame(active_display_id())


def visible_frame(display_id: int) -> Frame:
    frame = find_screen(display_id).visibleFrame()
    return Frame(
        x=round(frame.origin.x),
        y=calculate_top_y(frame),
        width=round(frame.size.width),
        height=round(frame.size.height),
    )


def find_screen(display_id: int):
    for screen in NSScreen.screens():
        if screen.deviceDescription()["NSScreenNumber"] == display_id:
            return screen
    raise ValueError(f"Display {display_id} not found")


def calculate_top_y(frame) -> int:
    primary_height = NSScreen.screens()[0].frame().size.height
    return round(primary_height - frame.origin.y - frame.size.height)


def calculate_layout(config: Config, display: Frame) -> Layout:
    settings = config.layout
    side_width = calculate_side_width(settings, display)
    left = calculate_left_frame(display, settings, side_width)
    right = calculate_right_frame(display, settings, side_width)

    return Layout(
        outer_gap=settings.outer_gap,
        center_padding=side_width + settings.outer_gap + settings.inner_gap,
        left=calculate_column(config.left, config.apps, left, settings.inner_gap),
        right=calculate_column(config.right, config.apps, right, settings.inner_gap),
    )


def calculate_side_width(settings: LayoutConfig, display: Frame) -> int:
    percent = settings.side_width_percent
    if type(percent) is not int or not 0 < percent < 50:
        raise ValueError("side_width_percent must be an integer from 1 to 49")
    for gap in (settings.inner_gap, settings.outer_gap):
        if type(gap) is not int or gap < 0:
            raise ValueError("Gaps must be nonnegative integers")

    usable_width = display.width - 2 * (settings.outer_gap + settings.inner_gap)
    width = usable_width * percent // 100
    if width < 1 or display.height <= 2 * settings.outer_gap:
        raise ValueError("Gaps leave too little room for the windows")
    return width


def calculate_left_frame(display: Frame, settings: LayoutConfig, width: int) -> Frame:
    gap = settings.outer_gap
    return Frame(display.x + gap, display.y + gap, width, display.height - 2 * gap)


def calculate_right_frame(display: Frame, settings: LayoutConfig, width: int) -> Frame:
    gap = settings.outer_gap
    x = display.x + display.width - gap - width
    return Frame(x, display.y + gap, width, display.height - 2 * gap)


def calculate_column(
    windows: list[WindowConfig],
    apps: dict[str, AppConfig],
    column: Frame,
    gap: int,
) -> list[SideWindow]:
    if any(type(window.weight) is not int or window.weight <= 0 for window in windows):
        raise ValueError("Window weights must be positive integers")

    usable_height = column.height - gap * (len(windows) - 1)
    total_weight = sum(window.weight for window in windows)
    weight_used = height_used = 0
    result = []

    for index, window in enumerate(windows):
        weight_used += window.weight
        bottom = usable_height * weight_used // total_weight
        height = bottom - height_used
        if height < 1:
            raise ValueError(f"No height left for {window.name}")

        y = column.y + height_used + index * gap
        frame = Frame(column.x, y, column.width, height)
        if window.application not in apps:
            raise ValueError(f"Unknown application for {window.name}: {window.application}")
        result.append(SideWindow(window, apps[window.application], frame))
        height_used = bottom

    return result
