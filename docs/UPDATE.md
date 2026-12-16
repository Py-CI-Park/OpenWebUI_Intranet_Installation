# Runbook: reflect a new Open WebUI version

Takes about 1-2 hours (mostly downloads and the first start). Can be handed to Claude Code with `docs/prompts/02_update_upstream.md`.

## 0. Prerequisites (internet PC)
- `gh auth status` shows "Logged in" (if not: `gh auth login --hostname github.com --git-protocol https --web`, done by the human).
- `git status` clean on `main`, then `git switch -c update/<version>-r1`.
- Free disk: about 8 GB for staging plus the test install. Put it on another drive with `OPENWEBUI_KIT_OUT`.
- Any 64-bit Python 3.x on PATH (3.13 is fine for the builder).

## 1. Check upstream
```powershell
python -c "import json,urllib.request as u;d=json.load(u.urlopen('https://pypi.org/pypi/open-webui/json'))['info'];print(d['version'],d['requires_python'])"
git tag --list "v*" --sort=-v:refname | Select-Object -First 1   # last released: v<owui>-r<N>
```
Proceed only if the PyPI version is newer than the released one. If `requires_python` no longer allows 3.11, choose a new `pytag` (312).

## 2. Build the kit
```powershell
$env:OPENWEBUI_KIT_OUT = 'E:\Temp\Project\OpenWebUI_Intranet_Installation\<yyyymmdd-hhmm-task>\out'
$env:OPENWEBUI_NOPAUSE = '1'
.\internet\download_packages.bat <version> 311
```
Result: `OpenWebUI_Intranet_<version>_py311_win64.zip` and `.sha256`. If `pip download` fails with a package that has no wheel, a new dependency is sdist-only: read the error, add a pinned wheel source or build the wheel once on a PC with a compiler and put it into `packages\` before zipping.

## 3. Check what changed upstream
In the installed venv (or the extracted wheel), grep `open_webui/env.py` and `config.py` for the variables set in `run_openwebui.bat`:
`OFFLINE_MODE`, `DATA_DIR`, `SENTENCE_TRANSFORMERS_HOME` (via sentence-transformers), `TIKTOKEN_CACHE_DIR` (via tiktoken), `ENABLE_VERSION_UPDATE_CHECK`.
Confirm the default RAG embedding model is still `sentence-transformers/all-MiniLM-L6-v2` (`RAG_EMBEDDING_MODEL`).

## 4. Closed-network simulation (gate for the release)
1. Compare the zip hash with the `.sha256` file.
2. Extract to a short path (`E:\owui_test\<tag>`). Extract the previous version's `data\` copy into it too, to test the upgrade.
3. In one terminal: `tools\closed_net_test.bat E:\owui_test\<tag>\OpenWebUI_Intranet_...` (Windows-only PATH, dead proxy).
4. In another terminal: `python -I tools\smoke_test.py` and `<kit>\venv\Scripts\python.exe -I tools\check_tiktoken.py <kit>\models\tiktoken`.
5. Pass criteria: a install, b health, c signup=admin, d models, e embedding, f chat, g tiktoken.
6. Stop only the server you started (by PID), delete the test `data\` and extracted folder.

## 5. Docs and release
1. `CHANGELOG.md`, `docs/releases/<tag>.md` (include size and SHA256), update the guide HTML (`docs/guide/`).
2. Commit. Verify the `.bat` files inside the zip equal the committed ones (`git show HEAD:intranet/x.bat` vs extracted).
3. Merge to `main`, `git tag -a <tag> -m "..."`, `git push origin main <tag>`.
4. ```powershell
   gh release create <tag> <zip> <zip>.sha256 docs\guide\OpenWebUI_Intranet_Guide.html --title <tag> --notes-file docs\releases\<tag>.md
   ```
5. Download the zip asset again and compare its SHA256.

## Known pitfalls
See the section "새 Open WebUI 버전 반영 > 빌드 중 겪은 문제와 해결" of `docs/guide/OpenWebUI_Intranet_Guide.html`, and `docs/prompts/01_build_from_scratch.md`.
