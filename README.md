# Open WebUI Intranet Kit

Install and run [Open WebUI](https://github.com/open-webui/open-webui) on a **Windows PC with no internet** using one zip and three batch files.

- Python, all wheels, the RAG embedding model and the tiktoken cache are inside the zip.
- Closed-network PC: extract the zip, double-click `install_and_run.bat`. Later: `run_openwebui.bat`.
- Not included: Ollama and its models (bring them separately), Whisper models.

## For users on the closed network

1. On an internet PC open the [Releases page](../../releases) and download the three assets of the newest release:
   `OpenWebUI_Intranet_<version>_py311_win64.zip`, `...zip.sha256`, `OpenWebUI_Intranet_Guide.html`.
2. Carry them in (USB etc.). Compare the SHA256 (`Get-FileHash <zip> -Algorithm SHA256`) with the `.sha256` file.
3. Extract to a short path such as `D:\OpenWebUI` and run `install_and_run.bat`.
4. Open http://localhost:8080 - the first account becomes the admin.

Details, data/backup and upgrade steps: `intranet/README.md` (also inside the zip) and the guide HTML.

## For maintainers (internet PC) - when Open WebUI publishes a new version

```powershell
git switch main; git switch -c update/<version>-r1
$env:OPENWEBUI_KIT_OUT = 'E:\Temp\...\out'      # optional, any drive with ~8 GB free
.\internet\download_packages.bat <version> 311   # builds the kit zip + sha256
# test with tools\closed_net_test.bat, tools\smoke_test.py, tools\check_tiktoken.py
# then: merge to main, tag v<version>-r1, push, gh release create ...
```

Full runbook: [`docs/UPDATE.md`](docs/UPDATE.md). Ready-to-paste Claude Code prompts: [`docs/prompts/`](docs/prompts/).
Tag and branch rules: [`docs/VERSIONING.md`](docs/VERSIONING.md). History: [`CHANGELOG.md`](CHANGELOG.md).

## Repository layout

| Path | Content |
|---|---|
| `internet/download_packages.bat` | kit builder (internet PC) |
| `intranet/` | batch files + README that go into the kit zip (the single source of truth) |
| `tools/` | closed-network simulation wrapper, API smoke test, tiktoken check |
| `docs/` | VERSIONING, UPDATE runbook, prompts, guide HTML, release notes, process records |
| `Archive/` | older approaches (`Legacy_2025-12`, `Used_Version`, `Try_Version_Update`), kept for reference |

## Limits

Verified on Open WebUI 0.14.0 / CPython 3.11 / Windows 11 by simulating a closed network (no Python on PATH, dead proxy).
Not yet verified on a real air-gapped PC. New Open WebUI versions may add dependencies that need extra work at build time.
