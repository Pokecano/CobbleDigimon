# Giga Destroyer

Isolated WIP implementation of Giga Destroyer. This folder is not part of `CobbleDigimon-addon`.

## Move specification

- ID: `gigadestroyer`
- Fire-type special move
- 45 base power per hit (90 total)
- 100% accuracy
- 10 PP
- Normal priority
- One adjacent target
- Always hits exactly twice
- No secondary effect
- Pulse-compatible, so Mega Launcher boosts it

The move definition is in `gigadestroyer.js`. Its English and Spanish localization files are `en_us.json` and `es_es.json`.

Preview promotion without changing the addon:

```powershell
.\promote-move.ps1 giga_destroyer -DryRun
```

Promote it when ready:

```powershell
.\promote-move.ps1 giga_destroyer
```

This WIP pack defines the move but does not add it to any species learnset. When the move is eventually promoted, MetalGreymon and WarGreymon can reference it with an entry such as `1:gigadestroyer` at their agreed levels.
