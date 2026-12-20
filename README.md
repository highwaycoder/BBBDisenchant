# BBBDisenchant

WoW Forever addon: vendor vs auction vs disenchant value and a recommended action on item
tooltips, priced from BootyBayBroker. Player-facing docs: [BBBDisenchant/README.md](BBBDisenchant/README.md).

## Layout
- `BBBDisenchant/` — the addon folder exactly as it ships (TOC, Lua, README).
- `docs/` — specs and handover notes.
- `scripts/deploy-local.ps1` — copies the addon into your local WoW Forever AddOns folder for testing.
- `scripts/release.py` — builds `dist/BBBDisenchant-<version>.zip`; `--upload` also sends it to CurseForge.
- `.github/workflows/release.yml` — does the build + CurseForge upload + GitHub release on tag push.

## Releasing
1. Bump `## Version` in `BBBDisenchant/BBBDisenchant.toc` and add a `## <version>` section to
   `CHANGELOG.md` (it becomes the CurseForge changelog). `alpha`/`beta` in the version makes an
   alpha/beta file.
2. Commit, then tag and push:
   ```
   git tag v0.4.0
   git push origin main v0.4.0
   ```
   The workflow fails if the tag doesn't match the TOC version.

One-time GitHub setup (Settings → Secrets and variables → Actions):
- secret `CF_API_TOKEN`: from https://authors-old.curseforge.com/account/api-tokens
- secret (or variable) `CF_PROJECT_ID`: the project id from the CurseForge project page's About box
- variable `CF_GAME_VERSION_IDS` (optional): if the lookup of game version `1.60.1`
  (from `## Interface: 16001`) fails or is ambiguous, set the id(s) here.

Test in game: `.\scripts\deploy-local.ps1` mirrors `BBBDisenchant/` into the WoW Forever
AddOns folder (auto-detected; override with `-AddOnsPath` or `$env:WOW_FOREVER_ADDONS`), then `/reload`.

Local build only: `python scripts/release.py`. Local upload: set `CF_API_TOKEN` and
`CF_PROJECT_ID` in the environment and run `python scripts/release.py --upload`.
