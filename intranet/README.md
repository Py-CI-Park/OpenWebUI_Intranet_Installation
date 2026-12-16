# Open WebUI offline kit (intranet side)

This folder is the content of the kit zip. Nothing here needs the internet.

## Quick start

1. Verify the zip against its `.sha256` file (PowerShell: `Get-FileHash <zip> -Algorithm SHA256`).
2. Extract the zip to a **short path without spaces or non-ASCII characters**, e.g. `D:\OpenWebUI`.
   The extracted folder is the install location. Do not move it after installing.
3. Double-click `install_and_run.bat`. First run: creates a venv, installs offline, starts the server (a few minutes).
4. Open http://localhost:8080 . **The first account you register becomes the admin.**
5. Next time: run `run_openwebui.bat`. Stop with `Ctrl+C` in its window.

## Files

| File | Purpose |
|---|---|
| `install_and_run.bat` | install (first time only) + run |
| `install_openwebui.bat` | install only |
| `run_openwebui.bat [port]` | run only |
| `VERSION.txt` | line 1: Open WebUI version, line 2: Python tag (cp311) |
| `python\` | bundled standalone Python 3.11 x64 (no Python needed on the PC) |
| `packages\` | all wheels (win_amd64, cp311) |
| `models\` | RAG embedding model + tiktoken cache |
| `venv\`, `data\`, `install.log` | created by install / run |

## Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `OPENWEBUI_HOST` | `127.0.0.1` | `0.0.0.0` shares the server on the intranet (create the admin account first) |
| `OPENWEBUI_PORT` | `8080` | port |
| `OPENWEBUI_INSTALL_DIR` | this folder | where `venv\` and `data\` live |
| `OPENWEBUI_PYTHON` | auto | python.exe to use instead of the bundled one |
| `OPENWEBUI_OPEN_FIREWALL` | off | `1` adds a TCP 8080 inbound rule at install time (admin rights) |
| `OPENWEBUI_NO_BROWSER` / `OPENWEBUI_NO_OLLAMA` / `OPENWEBUI_NOPAUSE` | off | `1` disables browser open / Ollama start / the final pause |

## Data and backup

All user data is in `data\` (`webui.db` + `-wal` + `-shm`, `uploads\`, `vector_db\`, `.webui_secret_key`).
Stop the server, then copy the whole `data\` folder. To upgrade, extract the new kit into a new folder and copy `data\` into it.

## Not included

Ollama and its models (bring them separately), Whisper speech models. Open WebUI runs fully offline
(`OFFLINE_MODE`, no telemetry, no version check) once these are in place.

## Troubleshooting

- **Port in use**: `run_openwebui.bat 8081`.
- **Moved the folder**: delete `venv\` and run `install_and_run.bat` again; `data\` is kept.
- **Files disappeared**: some security software deletes `.bat`/`.zip`; add the install folder to its exclusions.
- **Log**: `install.log` in the install folder.
