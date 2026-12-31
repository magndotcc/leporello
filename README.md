# Leporello

Make photo books, calendars, cards and posters on your own computer, then have them printed. Free, open source, and no account needed to design.

![A wall calendar in the editor](docs/edit-familie-muster.png)

## What it does

- **A first draft of every page.** Pick a folder of photos and Leporello lays out the whole book or calendar. No photo leaves your computer for this.
- **A full editor.** Drag, resize, turn and crop with snapping. Text, colored areas, borders, paper colors, page layouts, undo and redo.
- **Calendars** for the wall, the desk or the whole year, with public holidays for each German state.
- **Checks before printing.** It warns about photos that are too small, empty frames and text too close to the cut.
- **English and German**, light and dark.
- **Small and quick.** One 18 MB program. A 32-page book becomes print PDFs in well under a second.

![Editing a photo](docs/photo-unser-jahr.png)

## Printing

| Way | How it works |
| --- | --- |
| CEWE | Leporello saves the cover and the pages as two PDFs and opens CEWE's upload page. You pay there. Books only. |
| Gelato | You order inside Leporello, through your own Gelato account. |
| Any other printer | One PDF with 3 mm bleed. |

![The print screen](docs/order-unser-jahr.png)

Check the preview the printer shows you before you pay:

- The CEWE cover size is worked out from page count and paper, not taken from CEWE's own template.
- Gelato ordering was built from their documentation and tested against a stand-in, not yet with a real account.

### Setting up Gelato

Gelato fetches print files from a web address, so you need a small upload service of your own. [relay/](relay) has one for Cloudflare Workers. It needs a password to upload, and files go away after 7 days.

```sh
cd relay
npx wrangler r2 bucket create leporello-relay
npx wrangler secret put UPLOAD_KEY
npx wrangler deploy
```

Then open Settings in Leporello and enter your Gelato API key, the address `wrangler` printed and the password you chose.

## Install

Linux on x86-64, with [Blood](https://github.com/anomalyco/blood) 0.0.23 and the development files of Wayland, xkbcommon, xcb, HarfBuzz, Fontconfig and FreeType:

```sh
git clone https://github.com/magndotcc/leporello
cd leporello
./install.sh
```

`./install.sh --remove` takes it off again and keeps your projects.

**macOS and Windows are untested.** The code has parts for both, but nobody has built or run it there.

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
