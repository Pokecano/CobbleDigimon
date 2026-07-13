# Agumon line — Cobblemon species templates

These four files follow Cobblemon's current species JSON structure and are arranged at the datapack path `data/cobblemon/species/digimon/`. They provide the agreed stats, typings, and currently selected abilities, while leaving unfinished moves and later evolution details available for continued design.

## Stat progression

| Species | Type | HP | Atk | Def | SpA | SpD | Spe | BST |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Agumon | Fire | 45 | 65 | 40 | 60 | 40 | 50 | 300 |
| Greymon | Fire | 70 | 100 | 75 | 70 | 60 | 55 | 430 |
| MetalGreymon | Fire/Steel | 90 | 120 | 95 | 95 | 70 | 60 | 530 |
| WarGreymon | Fire/Steel | 90 | 125 | 100 | 120 | 85 | 80 | 600 |

The line progresses from a lightly physical Agumon to a physical Greymon, then a durable physical attacker with credible ranged offense in MetalGreymon. WarGreymon becomes a true mixed attacker with the requested base 80 Speed.

## Placeholders to complete

- `abilities`: Agumon is Blaze / Vital Spirit / hidden Defiant; Greymon is Blaze / Sheer Force / hidden Rock Head; WarGreymon is Blaze / Inner Focus / hidden Dauntless Shield. MetalGreymon's entries remain open until finalized.
- `moves`: empty until level-up, egg, TM, tutor, and signature moves are designed. Cobblemon entries use strings such as `1:ember`, `tm:protect`, and `tutor:firepunch`.
- `evolutions`: empty to keep the templates load-safe. Add structured evolution objects after choosing levels and implementing the Crest of Courage item.
- Physical species data: height, weight, scale, and hitboxes are provisional gameplay values and should be tuned against the finished models.
- Pokédex numbers `10001`–`10004`, yields, catch rates, experience yields, friendship, egg data, and gender ratio are provisional balancing values.
- The Pokédex translation keys need entries in the resource pack language file.

## Evolution design draft

Suggested progression:

1. Agumon evolves into Greymon by level-up.
2. Greymon evolves into MetalGreymon by level-up.
3. MetalGreymon evolves into WarGreymon using a custom Crest of Courage requirement or item-based evolution.

For a normal level evolution, place an object like this in the source species' `evolutions` array and replace the values:

```json
{
  "id": "agumon_greymon",
  "variant": "level_up",
  "result": "greymon",
  "consumeHeldItem": false,
  "learnableMoves": [],
  "requirements": [
    {
      "variant": "level",
      "minLevel": 16
    }
  ]
}
```

Do not add a made-up Crest item ID until that item exists in the pack/mod; an unresolved identifier can prevent the evolution data from loading correctly.

## Signature move notes

- Agumon: Pepper Breath (Fire, likely special).
- Greymon: Mega Flame (Fire, likely special).
- MetalGreymon: Giga Destroyer (Fire, special).
- WarGreymon: Gaia Force (Fire, special) and Dramon Killer (Steel, physical).
- Dramon Killer is intended to behave like Freeze-Dry: a Steel-type move with special effectiveness against Dragon-type targets. Its battle effect must be implemented separately; listing a move ID here does not define that effect.

## Locked WarGreymon abilities

- **Blaze:** maintains mechanical continuity with the Fire-type line and supports physical or special Fire attacks in a late-battle situation.
- **Inner Focus:** represents courage as an inability to be intimidated or made to flinch.
- **Dauntless Shield (hidden):** represents both the Brave Shield and the Crest of Courage, granting a one-time Defense increase on entry under its modern battle behavior.

## Locked WarGreymon learnset

WarGreymon's defining learnset is now:

| Level | Move | Purpose |
|---:|---|---|
| 1 | Metal Claw | Inherited physical Steel move |
| 1 | Anchor Shot | Inherited physical Steel move with trapping utility |
| 1 | Flamethrower | Inherited reliable special Fire move |
| 1 | Giga Destroyer | Inherited custom special Fire pulse move |
| 1 | Dragon Claw | Reliable physical Dragon coverage |
| 55 | Dragon Pulse | Reliable special Dragon coverage |
| 60 | No Retreat | Raises all stats once and prevents switching |
| 65 | Dramon Killer | Custom physical Steel signature move |
| 70 | Gaia Force | Custom special Fire signature move |

The level 1 entries are intended to remain available through move relearning after evolution. The exact evolution level can be used to adjust when each later move becomes naturally accessible.

### Custom move specifications

**Giga Destroyer**

- Fire / Special / 45 BP per hit / 100 accuracy / 10 PP
- Always hits exactly twice, for 90 total base power
- Pulse-compatible so Mega Launcher boosts it on MetalGreymon
- Single target and no secondary effect

**Dramon Killer**

- Steel / Physical / 90 BP / 100 accuracy / 10 PP
- Single target and makes contact
- Uses Freeze-Dry-style effectiveness: it is specifically super effective against Dragon-type targets, after which the target's other type modifies the result normally

**Gaia Force**

- Fire / Special / 100 BP / 100 accuracy / 5 PP
- Targets all opposing Pokemon
- No secondary effect; normal spread-move damage reduction applies when it hits multiple targets

### Balance boundaries

WarGreymon's coverage is intentionally concentrated in Fire, Steel, and Dragon. It should not initially receive Earthquake, Close Combat, reliable recovery, priority damage, Swords Dance, Dragon Dance, Scale Shot, or pivoting moves. This preserves meaningful answers to No Retreat sets and should be revisited only after playtesting.

## Installation context

These are species-data templates, not a complete playable pack. A finished implementation also needs a valid `pack.mcmeta`, resource-pack assets, models, textures, animations/resolvers, language entries, spawn or acquisition rules, and definitions/scripts for any custom moves or items.

The namespace is currently `digimon`. If you choose a different namespace, rename the `data/digimon/` directory and update related resource identifiers consistently.
