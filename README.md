# CobbleDigimon

Cobblemon addon project that adapts Digimon species, models, animations, localization, and custom battle content.

## Project workflow

- `WIP/` contains unfinished species, moves, assets, and design documents.
- `CobbleDigimon-addon/` contains approved, release-ready addon content.
- `promote.ps1` promotes completed Digimon from WIP into the addon.
- `promote-move.ps1` promotes completed custom moves and merges their localization.
- `build.ps1` creates the distributable data-pack and resource-pack ZIP files in `dist/`.
- `deploy.ps1` deploys a local build for testing.

Work should be completed and tested in `WIP/` before it is promoted. Do not edit `CobbleDigimon-addon/` directly during normal development.

## Common commands

Preview a custom move promotion:

```powershell
.\promote-move.ps1 giga_destroyer -DryRun
```

Promote a completed Digimon or move:

```powershell
.\promote.ps1 metalgreymon
.\promote-move.ps1 giga_destroyer
```

Build release archives:

```powershell
.\build.ps1
```

