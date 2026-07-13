# Gabumon line — Cobblemon species templates

These files use the datapack path `data/digimon/species/` and follow the same four-stage progression as the Agumon family. Heights, weights, hitboxes, Pokédex numbers, yields, catch rates, friendship, egg data, move levels, and evolution levels remain provisional until tested in game.

## Locked stat progression

| Species | Type | HP | Atk | Def | SpA | SpD | Spe | BST |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Gabumon | Ice | 45 | 55 | 45 | 55 | 45 | 55 | 300 |
| Garurumon | Ice | 65 | 80 | 55 | 70 | 60 | 100 | 430 |
| WereGarurumon | Ice/Fighting | 80 | 120 | 75 | 70 | 70 | 115 | 530 |
| MetalGarurumon | Ice/Steel | 85 | 80 | 90 | 130 | 100 | 115 | 600 |

The line develops from a balanced Gabumon into a fast Garurumon, a fast physical WereGarurumon, and finally a fast special MetalGarurumon.

## Abilities

| Species | Ability 1 | Ability 2 | Hidden ability |
|---|---|---|---|
| Gabumon | Snow Cloak | Vital Spirit | Slush Rush |
| Garurumon | Snow Cloak | Strong Jaw | Slush Rush |
| WereGarurumon | Snow Cloak | Inner Focus | Iron Fist |
| MetalGarurumon | Compound Eyes | Clear Body | Skill Link |

Slush Rush deliberately ends before WereGarurumon because doubling base 115 Speed would be excessive. MetalGarurumon's abilities represent targeting systems, mechanical stability, and a full weapons barrage respectively.

## Custom moves

### Kaiser Nail

- Fighting / Physical / 85 BP / 100 accuracy / 10 PP
- Elevated critical-hit ratio
- Makes contact and carries the punching flag, allowing Iron Fist to raise it to 102 effective BP
- Does not receive any additional stat-boosting effect

### Garuru Missile

- Ice / Special / 20 BP per hit / 85 accuracy / 10 PP
- Hits 2–5 times and is Skill Link compatible
- Each successful hit independently has a 3% freeze chance
- With Skill Link, a connected attack reaches 100 BP and has approximately a 14.1% chance to freeze at least once
- Compound Eyes raises its effective accuracy to 100% but does not guarantee the hit count

### Garuru Tomahawk

- Steel / Special / 95 BP / 90 accuracy / 10 PP
- Elevated critical-hit ratio
- Single-target bomb move
- Compound Eyes raises its effective accuracy to 100%

## Coverage and balance notes

WereGarurumon has Ice, Fighting, Steel, and limited Dark coverage. Its high Attack and Speed are balanced through poor defensive typing, modest bulk, four-moveslot pressure, and the absence of Swords Dance, Bulk Up, Triple Axel, Close Combat, Knock Off, U-turn, Thunder Punch, and Slush Rush.

MetalGarurumon receives additional Skill Link-compatible physical attacks—Icicle Spear, Pin Missile, and Tail Slap—but they use its lower base 80 Attack. Its special coverage remains deliberately concentrated in Ice and Steel. Do not initially add Water, Ground, Psychic, or Flying coverage that would directly punish its Fire- and Fighting-type checks. Its Ice STAB already threatens Ground-types.

MetalGarurumon should initially remain without Nasty Plot, Calm Mind, Shift Gear, Agility, or reliable recovery. Its base 130 Special Attack and 115 Speed provide sufficient immediate power.

## Evolution placeholders

All forward `evolutions` arrays remain empty until evolution levels and the Crest of Friendship implementation are chosen. `preEvolution` links are already present on the later stages.

## Remaining implementation work

- Define Kaiser Nail, Garuru Missile, and Garuru Tomahawk in Cobblemon's battle move data/scripts.
- Confirm that per-hit freezing on Garuru Missile behaves as intended with Cobblemon's current Showdown integration.
- Add resource-pack language entries for names and Pokédex descriptions.
- Create models, textures, animations, species resolvers, and acquisition/spawn data.
- Add `pack.mcmeta` and merge this namespace with the main Digimon datapack when ready.
