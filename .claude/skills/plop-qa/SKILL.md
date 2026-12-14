---
name: plop-qa
description: Use when reviewing a ¡Plop! version or a change that shows on the web - exporting the web build, running the Playwright QA bot of the recreo folder against it (or against the published site after a deploy), and reading its report.
---

# ¡Plop! QA in the browser

The QA bot lives outside this repository, in `C:\Users\peixe\Claude Code\recreo\plop\` (the user's QA folder, shared with other games; not a git repository: never commit from it). It plays the web build in Chromium with a real mouse, reading the game's state from `window.plop` (the `?qa` bridge, `QaBridge`). Its reports, screenshots, logs and videos stay in that folder. GUT and autoplay still run as before: the bot adds the browser (WebGL, the mouse on the canvas, the menus, the browser's save and a reload); it replaces neither.

## When

- **Every version, before the release:** the test `completa` against the local build. Its report must be all ✅ before asking the user to release.
- **After each deploy to Pages:** the test `humo` against the published site with `--version-esperada <version>`.
- **A task that changes what the web shows:** `humo` (or `completa`) when the reviewer asks for it.

## How

The venv's interpreter only (`.venv/Scripts/python.exe`), never a bare `python`. From Bash:

1. Export: `mkdir -p build/web && ./tools/godot.cmd --headless --path . --export-release "Web" build/web/index.html`.
2. Full test, local build: `cd "/c/Users/peixe/Claude Code/recreo" && .venv/Scripts/python.exe plop/bot.py --prueba completa --nueva --servir "C:/Users/peixe/Documents/plop/build/web" --headless`. `--headless` is what `recreo/plop/instrucciones.md` («Medición») decided: the bot always launches Chromium with the GPU flags, so headless runs at about 70 fps, and `completa` takes about 4 minutes. Without `--headless` the browser opens a window; that is only for watching a run live, launched from the user's Terminal panel (`run_in_terminal`). Run it in the background and wait for `🏁` in `plop/logs/partida-*.log`; exit 0 means every check passed. `--minutos` is only a safety cap (30 by default for `completa`, 5 for the others): the test ends by itself, and if the cap or an error stops `humo` or `completa` before the end, the report gets «La prueba terminó entera ❌» and the exit code is 1.
3. Smoke, published: `.venv/Scripts/python.exe plop/bot.py --prueba humo --headless --sin-video --url "https://apergas.github.io/plop/?qa" --version-esperada <version>`.
4. Read the report, `plop/informes/<stamp>-<version>.md`, and look at every screenshot with the Read tool. Copy what the run teaches about the game into `plop/feedback.md`; keep `plop/instrucciones.md`'s «Resultados de las pruebas» up to date.

`--nueva` wipes the bot's own profile (its save), never the player's. The bot blocks service workers, so it never sees a cached older build.
