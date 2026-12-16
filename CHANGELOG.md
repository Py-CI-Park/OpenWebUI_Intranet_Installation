# Changelog

Tags follow `v<Open WebUI version>-r<kit revision>` (see `docs/VERSIONING.md`). Size and SHA256 of each kit are in `docs/releases/<tag>.md`.

## v0.14.0-r1 - 2026-12-17

First release of the one-zip offline kit. Open WebUI 0.14.0, CPython 3.11 x64 (bundled), Windows 10/11 x64.

### Added
- `internet/download_packages.bat [version|latest] [pytag]`: builds the kit zip + `.sha256` (wheels for win_amd64/cp311 only,
  bundled standalone Python, RAG embedding model, tiktoken cache). Output folder can be changed with `OPENWEBUI_KIT_OUT`.
- `intranet/install_and_run.bat`, `install_openwebui.bat`, `run_openwebui.bat`: portable install into the extracted folder,
  fully offline (`pip --no-index`), offline-safe runtime environment, default bind `127.0.0.1:8080`.
- `tools/`: closed-network simulation wrapper, API smoke test (criteria b-f), tiktoken check (criterion g).
- `docs/`: `VERSIONING.md`, `UPDATE.md` runbook, Claude Code prompts (build from scratch / update upstream), guide HTML, release notes.
- `.gitattributes`: `*.bat -text` keeps CRLF in the repository itself.

### Changed
- The earlier online-installer scripts (install to `C:\OpenWebUI`) moved to `Archive/Legacy_2025-12/` (tag `legacy-2025-12`).
- Root README, Claude.md, gemini.md rewritten for the kit design.

### Fixed during this release's testing
- Embedding model failed to load offline ("cached snapshot ... is incomplete") because `huggingface_hub` 1.x checks the tree manifest
  of a partial download. The builder now removes the `trees` folder after downloading the model.

### Verified
Closed-network simulation (Windows-only PATH, dead proxy) on Windows 11: install with bundled Python, `/health`, admin signup,
Ollama model list, RAG embedding, chat, tiktoken. Details in `docs/releases/v0.14.0-r1.md`. Not verified on a real air-gapped PC. Kit: 739,732,438 bytes, SHA256 `0250bc19472f21f4a9faccb2d52e8a295dcc1719dd0983a631acb67c6f58a0ae`.
