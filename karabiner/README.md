# Keyboard modifiers

Right Command sends Control-Option for AeroSpace. Hold it with h/j/k/l to
focus windows, or a number to select a workspace. Add Shift to move windows.
Caps Lock sends Escape. These rules apply to keyboards enabled in Karabiner.
Left Command, plain Control, and Option have no remapping rules here.

The modifier split is Control for Neovim, Option for Rex, and Control-Option
for AeroSpace. Right Command is a convenient way to hold the last combination;
the physical Control-Option combination continues to work.

The shared Brewfile installs Karabiner-Elements; chezmoi links this whole directory to
`~/.config/karabiner`. Do not link only `karabiner.json`: Karabiner requires a
directory symlink to detect config changes. The Settings app may update this
file when preferences change.

On first installation, complete Karabiner's setup prompts for background
services, Accessibility, and its virtual keyboard driver extension. The rule
cannot operate until installation and these macOS permissions are complete.
Choose the virtual keyboard layout matching your physical keyboard.

To verify, hold Right Command and press a workspace number, then try Shift
with the same combination to move a window. Check left Command shortcuts and
Caps Lock-to-Escape as well.
