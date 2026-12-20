# Live wallpaper module tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Live Wallpaper module tests for Blazium Engine"></p>

**Live Wallpaper:** Exports a project as a Windows live wallpaper that runs behind the desktop icons.

Main classes: `LiveWallpaper`, `EditorExportPlatformWindowsLiveWallpaper`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-livewallpaper-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Live Wallpaper tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **12 tests, 42 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-livewallpaper-walkthrough.mp4) (27 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Standalone Autowork + PowerShell gate for the Blazium `livewallpaper` module. This repository is not the engine module.

## Requirements

- Windows
- Blazium editor built with `module_livewallpaper_enabled=yes`, `module_autowork_enabled=yes`, and `tests=yes`
- Flavored export template built with `livewallpaper_template=yes` (`blazium.windows.template_release.x86_64.livewallpaper.exe`)
- Use the editor tests console binary: `blazium.windows.editor.tests.x86_64.console.exe`

## Environment

| Variable | Used for |
|---|---|
| `BLAZIUM_EXE` | Editor / tests binary (required) |
| `BLAZIUM_TEMPLATE` | Flavored live wallpaper export template (required for export) |
| `TEST_PROJECT` | Optional override of this suite root |

Scripts error with the variable name if a required tool is unset. They do not assume a sibling engine checkout. Committed export presets leave `custom_template` empty; `validate_all.ps1` injects `BLAZIUM_TEMPLATE` into a temporary copy.

## How to run

```powershell
$env:BLAZIUM_EXE = "blazium.windows.editor.tests.x86_64.console.exe"
$env:BLAZIUM_TEMPLATE = "blazium.windows.template_release.x86_64.livewallpaper.exe"
& $env:BLAZIUM_EXE --headless --path . --script res://run_tests.gd
.\tools\validate_all.ps1
```

## Coverage

- **C++ doctest** (`--test-case=*[LiveWallpaper]*`): cmdline parse, WorkerW attach bookkeeping.
- **Autowork**: class registration, `LiveWallpaper` singleton, setting values, `MODE_*` enum, disabled runtime (`get_workerw() == 0`), export preset strings.
- **PowerShell**: export `.exe` / `.zip` (or Desktop pack + flavored template fallback), packed setting scan, `--livewallpaper-preview` smoke.

## License

MIT License. See `LICENSE`.
