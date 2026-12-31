# Our copy of Blood's window toolkit

`ui` and `abi` are from Blood 0.0.23. What we changed:

- **Mouse buttons on Linux and Windows.** The right and middle button reach the app. Before, only the left one did (`linux/wayland_linux.c`, `linux/x11_linux.c`, `win/shell_win.c`).
- **Shift, Ctrl and Alt with the mouse on Linux.** Presses, moves and wheel turns carry the keys held at that moment. This is what makes Ctrl and wheel, and Shift-click, work.
- **Sideways scrolling on Linux**, and a mark on touchpad scrolling so it can be told from wheel notches.
- **`ui/doc/contract.blood`**: `text` and `rev` are public. The checker refused reads of them from other packages.

The Windows change is compiled and its tests run on every release, but no one has tried the buttons by hand.
