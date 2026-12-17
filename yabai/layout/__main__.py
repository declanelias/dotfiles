from .config import load_config
from .display import calculate_layout, get_display
from .rex import start_side_rex_server
from .windows import create_side_windows
from .yabai import configure_center_stack, start_yabai


def main():
    config = load_config()

    start_yabai()
    start_side_rex_server()

    display = get_display()
    layout = calculate_layout(config, display)

    configure_center_stack(layout)
    create_side_windows(layout)


if __name__ == "__main__":
    main()
