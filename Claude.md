# Project instructions - OpenWebUI_Intranet_Installation

Windows offline ("closed network") kit for Open WebUI. Read `README.md`, `docs/VERSIONING.md`, `docs/UPDATE.md` first.

## Design (current, since v0.14.0-r1)
- `internet/download_packages.bat [version|latest] [pytag]` builds one zip: wheels (win_amd64, cp311, wheels only), bundled standalone Python,
  embedding model (all-MiniLM-L6-v2), tiktoken cache, the batch files from `intranet/`, `VERSION.txt`.
- `intranet/` is the **single source of truth** for the batch files shipped in the kit. Never edit them inside an extracted kit.
- Install location = the extracted folder (portable). `data\` holds all user data. Default bind is `127.0.0.1:8080`.
- Tags `v<Open WebUI version>-r<N>`; work on `update/<version>-r<N>` branches; `main` = last release. See `docs/VERSIONING.md`.
- The older `C:\OpenWebUI` online-installer design lives in `Archive/Legacy_2025-12/` (tag `legacy-2025-12`).

## Rules for editing
- Batch files: ASCII-only messages, CRLF line endings, quoted paths. `.gitattributes` keeps `*.bat` as `-text`; do not let tools convert to LF.
  Check: `python -c "import pathlib;[p.read_bytes().decode('ascii') for p in pathlib.Path('intranet').glob('*.bat')]"` and no bare `\n`.
- Never publish a kit before the 7-point closed-network simulation passes (`docs/UPDATE.md` step 4).
- Build outputs, test installs and `data\` go under `E:\Temp\Project\OpenWebUI_Intranet_Installation\<yyyymmdd-hhmm-task>\` (owner temp rule); the zip is not committed.
- Do not enter or print tokens/passwords. `gh` login is done by the human.
- Verify the actual bytes before claiming a result (hash of the zip, `pip show open-webui`, API responses).

## Language
Chat with the owner in Korean. Repo docs are English except owner-facing guides; batch messages are ASCII English.
