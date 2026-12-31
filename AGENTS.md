# Leporello

Photo book and calendar editor in Blood. One program is the app, the command line, the MCP server and the background service.

```sh
cd app && blood check && blood test        # 48 tests
cd app && blood build -o ../build/leporello
node --test relay/worker.test.mjs
```

- `ops.blood` holds every operation. The window, MCP, HTTP and the command line all go through it, so a feature added there works everywhere. Anything an agent can do must also be possible by hand in the window.
- **Only the person at the window can order.** `gelato.place` is called from the window's last button and nowhere else. Never add ordering to `ops.blood`.
- `desk.blood` is the window's state and behavior, `desk_view.blood` and `desk_editor.blood` draw it, `desk_kit.blood` holds colors, icons and controls.
- `scene.blood` turns a page into shapes, text and photos. The PDF, the previews and the window all draw that same list.
- `update.blood` replaces installed programs. A broken updater can't repair itself, so `tools/update_test.py` runs it for real while packaging, on every system.
- To release: raise the version in `app/package.blood`, `app/agent.blood`, the workflow and `packaging/notes.md`; push a `release-*` branch for the Mac and Windows files; run `packaging/linux-box.sh VERSION`; put all files in one folder, run `packaging/manifest.py VERSION FOLDER` and publish everything in it, including `update.json`, as `vVERSION`.
- `std.path` only knows `/`. Use `store.around` instead of `std.path.parent`, so Windows works too.
- Lengths are millimeters, text sizes are points.
- `font_data.blood` is made by `tools/embed_fonts.py`. Don't edit it.
- `leporello _screens DIR` draws every screen to PNG without a window. `LEPORELLO_HOME` points to other project data, so tests don't touch real projects.
- In a container's block, `v.on_click` has to come first; it belongs to the last declared thing.
