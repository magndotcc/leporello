# Leporello

Make photo books, calendars, cards and posters on your own computer, then have them printed. Free, open source, and no account needed to design.

![A wall calendar in the editor](docs/edit-familie-muster.png)

## What it does

- **A first draft of every page.** Pick a folder of photos and Leporello lays out the whole book or calendar. No photo leaves your computer for this.
- **A full editor.** Drag, resize, turn and crop with snapping. Text, colored areas, borders, paper colors, page layouts, undo and redo.
- **Calendars** for the wall, the desk or the whole year, with public holidays for each German state. The family planner has a column for each person and the calendar weeks.
- **Checks before printing.** It warns about photos that are too small, empty frames and text too close to the cut.
- **English and German**, light and dark.
- **Small and quick.** One 18 MB program. A 32-page book becomes print PDFs in well under a second.

![Editing a photo](docs/photo-unser-jahr.png)

## Printing

| Way | How it works |
| --- | --- |
| CEWE | Leporello saves the cover and the pages as two PDFs and opens CEWE's upload page. You pay there. Books only. |
| Gelato | Leporello saves one PDF and opens Gelato's website, with the steps to follow. You sign in and pay there. |
| Any other printer | One PDF with 3 mm bleed. |

![The print screen](docs/order-unser-jahr.png)

Check the preview the printer shows you before you pay:

- The CEWE cover size is worked out from page count and paper, not taken from CEWE's own template.
- The Gelato cover size follows sheets measured for books of 28, 100 and 200 pages. No order has been placed with a real account yet.

### Ordering without leaving Leporello

Nobody needs this to print. If you have a Gelato API key, Leporello can show prices and order directly: choose Gelato on the print screen, then **I have a Gelato API key**.

Gelato then fetches the print file from the internet. Leporello's own upload service does that with nothing to set up. It keeps the file, with your photos in it, at an unguessable address and deletes it after 7 days.

You can also run the service yourself. [relay/](relay) has it for Cloudflare Workers, and your copy only takes uploads with your password:

```sh
cd relay
npm install
npx cf auth login
echo '{"UPLOAD_KEY":"a long password you make up"}' > secret.json
npx cf deploy --secrets-file secret.json
rm secret.json
```

Then choose **Use my own server** in Leporello's settings and enter the address the deploy printed and your password.

## Install

Download from [Releases](https://github.com/magndotcc/leporello/releases/latest):

| System | File |
| --- | --- |
| Windows 10 or 11 | `Leporello-…-windows-setup.exe` |
| macOS 15 or newer, Apple silicon | `Leporello-…-mac-arm64.dmg` |
| Debian 12, Ubuntu 22.04 or newer | `leporello_…_amd64.deb` |
| Other Linux on x86-64 | `leporello-…-linux-x86_64.tar.gz`, unpack and run `./setup.sh` |

The Windows and Mac files aren't signed by a paid developer account, so both systems warn you the first time:

- **Windows:** choose **More info**, then **Run anyway**.
- **Mac:** open it once, then go to **System Settings › Privacy & Security** and choose **Open Anyway**.

New versions install by themselves, on Windows, Mac and Linux. With the `.deb`, Leporello tells you when one is out and you install it. You can turn this off in the settings.

On Linux you need a Vulkan graphics driver, and on x86-64 a processor from about 2013 or later.

Linux is tested by hand. Windows and Mac are built and tested automatically, which includes drawing every screen, but nobody has used them by hand yet.

### Build it yourself

On Linux, with [Blood](https://github.com/anomalyco/blood) 0.0.23, Clang 19 and the development files of Wayland, xkbcommon, xcb, HarfBuzz, Fontconfig and FreeType:

```sh
git clone https://github.com/magndotcc/leporello
cd leporello
./install.sh
```

`./install.sh --remove` takes it off again and keeps your projects. For the other systems, see [the release build](.github/workflows/release.yml).

## Agents

Agents can do everything in the editor except order. Only you can order, with the last button in the window.

On its first start, Leporello asks whether to add itself to the agents it finds: Claude Code, Codex, Gemini, Cursor and OpenCode. You can also run `leporello connect`. Agents then have three ways in:

- **MCP:** `leporello mcp`
- **Command line:** `leporello help` lists every operation. Answers are JSON.
- **Background service:** HTTP on this computer only, protected by a token. Its address and token are in `~/.local/share/leporello/service.json`.

```sh
leporello create_project --product book-square-20 --title "Summer" --paths ~/Pictures/summer
leporello preview_page --project summer --page 2 --out page.png
```

## CEWE projects

Leporello opens CEWE photo books (`.mcf` and `.mcfx`) with their photos, positions, crops and text. CEWE's own backgrounds and clip art can't come along. This was tested with files made to match the format, not with a wide range of real ones.

## License

[MIT](LICENSE). Parts by others: [THIRD-PARTY.md](THIRD-PARTY.md).
