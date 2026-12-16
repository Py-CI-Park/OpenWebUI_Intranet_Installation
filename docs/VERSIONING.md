# Versioning and branches

## Release tag

`v<Open WebUI version>-r<kit revision>`

| Situation | Next tag |
|---|---|
| Open WebUI changes (e.g. 0.14.0 -> 0.14.1) | `v0.14.1-r1` |
| Only scripts / docs change for the same Open WebUI version | `v0.14.0-r2` |

Each tag has one GitHub Release with three assets: the kit zip, its `.sha256`, and the guide HTML.
`VERSION.txt` inside the kit: line 1 = Open WebUI version, line 2 = Python tag (`cp311`).

## Branches

| Branch | Meaning |
|---|---|
| `main` | Latest released state. Only merged from a tested `update/*` branch. |
| `update/<owui version>-r<N>` | One branch per upstream bump or script revision, e.g. `update/0.14.0-r1`. Build, test, then merge to `main` and tag. |
| `feature/used_version`, `cursor/...` | Historic branches from the pre-kit era. Left untouched. |

Tags that are not releases:

| Tag | Meaning |
|---|---|
| `legacy-2025-12` | Last state of the pre-kit (online installer to `C:\OpenWebUI`) scripts. Copies live in `Archive/Legacy_2025-12/`. |

## Flow for every new Open WebUI version

1. `git switch main && git switch -c update/<version>-r1`
2. Follow `docs/UPDATE.md` (build, 7-point closed-network simulation, docs).
3. Commit, merge to `main` (fast-forward or merge commit), tag `v<version>-r1`, push `main` and the tag.
4. `gh release create` with the three assets.

The kit zip itself is never committed (it is in `.gitignore`); it only exists as a Release asset.
