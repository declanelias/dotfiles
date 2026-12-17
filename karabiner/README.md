# Keyboard modifiers

With a center window focused, hold Right Command to navigate the yabai stack.

| Key | Action |
| --- | --- |
| H | Previous window, wrapping to the last |
| L | Next window, wrapping to the first |
| Tab | Return to the most recently focused window in the stack |

Karabiner calls `/opt/homebrew/bin/yabai` directly. The shortcuts require
yabai to be running and operate on the focused stack. Floating side windows
are outside that stack.

Right Command still sends Control-Option for other shortcuts.
Caps Lock sends Escape. These rules apply to keyboards enabled in Karabiner.
Left Command, plain Control, and Option have no remapping rules here.

Rex uses Option for terminal shortcuts. The physical Control-Option
combination continues to work alongside Right Command.

The Brewfile installs Karabiner-Elements. Chezmoi links this whole directory to
`~/.config/karabiner`. Karabiner requires a
directory symlink to detect config changes. The Settings app may update this
file when preferences change.

On first installation, complete Karabiner's setup prompts for background
services, Accessibility, and its virtual keyboard driver extension. The rule
cannot operate until installation and these macOS permissions are complete.
Choose the virtual keyboard layout matching your physical keyboard.

Use Karabiner-EventViewer to verify that Right Command sends Control-Option.
Check left Command shortcuts and Caps Lock-to-Escape as well.
