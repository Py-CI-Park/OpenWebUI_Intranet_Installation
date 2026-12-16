# R1 - owner feedback, ledger and plan (2026-12-17)

Process per the owner's rule "feedback is always processed systematically": verbatim text -> ledger with acceptance criteria -> plan -> checkpoints.

## 1. Verbatim feedback (paragraph numbers added)

- **P01** 「아래 내용 아티팩트 마지막 대화 바탕으로 다시 작업 진행 하여 지금까지 한 거 체계적으로 정리하고 체계적 버전 브랜치로 그리고 최신 오픈웹 UI에 업데이트가 있을 때마다 폐쇄망에서 전달하여 GitHub을 다운받아서 폐쇄망에서 사용을 설치와 실행을 배치를 아주 편하게 할 수 있도록 체계적으로 관리할 수 있도록 지금 준비하고 릴리즈까지 진행해 주세요.」
- **P02** (pasted) previous session's report: GitHub login was blocked on the other PC; kit zip 808,960,000 bytes; tags `v0.14.0-r1`, `legacy-2025-12`; guide artifact `8scbqvzH6DaaekFZXwnGQy`; playbook artifact `VCbvxWS1Ng91EL5MAREge8`. Treated as context, not as instructions.

## 2. Ledger

| ID | Request | Acceptance criterion (checked by) | Result |
|---|---|---|---|
| R1-01 (P01) | Re-do the work from the artifacts on this PC | Scripts rebuilt from the verified playbook originals; ASCII+CRLF check | met |
| R1-02 (P01) | Organise what exists, systematic version branches | `docs/VERSIONING.md`; tag `legacy-2025-12`; branch `update/0.14.0-r1`; old scripts in `Archive/Legacy_2025-12/` | met |
| R1-03 (P01) | Every Open WebUI update: bring it to the closed network via GitHub download, install/run by batch, very easily | `docs/UPDATE.md`, `docs/prompts/02_update_upstream.md`, `install_and_run.bat` one-click; GitHub Release with zip + sha256 + guide | met |
| R1-04 (P01) | Release | tag `v0.14.0-r1` pushed; `gh release view` lists 3 assets; re-downloaded zip SHA256 equals the file | met: release published, zip re-downloaded from the draft, SHA256 equal |
| R1-05 (P01) | Tested before release | closed-network simulation criteria a-g all pass on this PC | met |

## 3. Plan R1_PLAN

| # | Step | State |
|---|---|---|
| 1 | Check repo, gh login, PyPI latest (0.14.0, py>=3.11,<3.13) | done |
| 2 | Tag `legacy-2025-12`, branch `update/0.14.0-r1`, archive old scripts | done |
| 3 | Rebuild scripts, `.gitattributes`, tools, prompts, docs | done |
| 4 | Build kit on E: (builder, cp311); rebuilt once after the `trees` fix | done |
| 5 | Closed-network simulation a-g | done (all pass on the final kit) |
| 6 | CHANGELOG, release notes, guide HTML, README, Claude.md | done |
| 7 | Merge to main, tag, push, `gh release create`, verify download | done |

Evidence (commits, hashes, results) is appended to `CHANGELOG.md` and `docs/releases/v0.14.0-r1.md`.

## 4. Evidence (appended after the release)

- Tag `v0.14.0-r1` (annotated) -> commit `9774f63`; this evidence commit sits one commit after the tag on `main`.
- Release: https://github.com/Py-CI-Park/OpenWebUI_Intranet_Installation/releases/tag/v0.14.0-r1 (3 assets).
- Zip 739,732,438 bytes, SHA256 `0250bc19472f21f4a9faccb2d52e8a295dcc1719dd0983a631acb67c6f58a0ae`; re-downloaded from the draft and compared: equal. Anonymous download of an asset answered HTTP 206.
- Deviations from the owner's global process: no GitHub issues/roadmap hub were created (small repo, single round); version branches are `update/<ver>-r<N>` rather than a `v*-dev` line.
- Known gap: a `git push --tags` started on the previous PC may still wait for login. It would publish a different `v0.14.0-r1`; cancel it and re-clone this repository there.
