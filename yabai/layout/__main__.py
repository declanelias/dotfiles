from .config import load_config
from .display import calculate_layout, get_display
from .windows import create_side_windows, position_side_windows
from .yabai import configure_center_stack, focus_window, get_rex_window, start_yabai


def main():
    config = load_config()

    start_yabai()

    display = get_display()
    layout = calculate_layout(config, display)
    rex = get_rex_window()

    try:
        configure_center_stack(layout)
        window_ids = create_side_windows(layout)
        position_side_windows(layout, window_ids)
    finally:
        focus_window(rex)


if __name__ == "__main__":
    main()
