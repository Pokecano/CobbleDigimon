# Omegamon and Merciful Mode — locked design notes

## Design role

Omegamon is intended to occupy the same broad power class as Rayquaza: a 680-BST restricted legendary created by fusing WarGreymon and MetalGarurumon. Omegamon Merciful Mode is its Mega Evolution-equivalent transformation at 780 BST.

Fusion availability is not treated as sufficient battle balance by itself. Omegamon should be regulated as a restricted legendary, and Merciful Mode should count as the team's single Mega Evolution or equivalent temporary transformation.

## Base Omegamon

| Property | Value |
|---|---|
| Typing | Steel/Fairy |
| Ability | Neuroforce |
| BST | 680 |
| Intended role | Bulky mixed weakness exploiter |

### Base stats

| HP | Atk | Def | SpA | SpD | Spe | BST |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 135 | 110 | 135 | 110 | 90 | 680 |

### Neuroforce

Neuroforce increases damage from super-effective attacks by 25%. It does not increase neutral damage.

This ability represents Omegamon combining WarGreymon's combat instincts with MetalGarurumon's targeting systems. It intentionally rewards the broad coverage of Omega Sword and Garuru Cannon without providing a free offensive stat increase on entry.

## Omegamon Merciful Mode

| Property | Value |
|---|---|
| Typing | Pure Fairy |
| Ability | Magic Guard |
| BST | 780 |
| Intended role | Purified, resilient mixed restricted legendary |

### Base stats

| HP | Atk | Def | SpA | SpD | Spe | BST |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 150 | 135 | 150 | 135 | 110 | 780 |

### Transformation

- Omegamon transforms into Merciful Mode using a dedicated held item provisionally named **Merciful Core**.
- The item should function like a Mega Stone and prevent Omegamon from holding Life Orb, Choice items, Leftovers, Heavy-Duty Boots, or other conventional items.
- Merciful Mode counts against the team's one-Mega or equivalent transformation limit.
- Merciful Mode cannot transform again or use another special transformation mechanic.

### Pure Fairy rationale

Merciful Mode loses Steel because it transcends its mechanical armor and becomes a fully holy or purifying form. Compared with Steel/Fairy, pure Fairy has far fewer resistances and gains weaknesses to Poison and Steel. This makes its 780 BST easier to interact with defensively.

Losing Steel also removes STAB from Garuru Cannon. Merciful Mode retains Fairy STAB on Omega Sword.

### Magic Guard

Magic Guard represents a purified body unaffected by corruptive or environmental damage. It prevents indirect damage but does not prevent sleep, paralysis, stat reduction, or direct super-effective attacks.

Merciful Mode should initially remain without full-strength reliable recovery or conventional offensive setup moves.

## Signature move effectiveness system

Omega Sword and Garuru Cannon do **not** use Flying Press-style multiplied dual-type effectiveness. Instead, each move uses a custom **best-of dual typing** rule.

### Best-of dual typing algorithm

1. Calculate normal effectiveness using the first attack type against the target's complete typing.
2. Calculate normal effectiveness using the second attack type against the target's complete typing.
3. Use whichever complete result is higher.
4. Cap final type effectiveness at 2x.
5. Apply STAB once if the user shares either move component. Never apply double STAB.

This means the moves can exploit either type's coverage, but they can never produce a 4x hit. A defender's secondary typing still matters.

Example: against Fire/Steel, Fire effectiveness is neutral after Fire's resistance and Steel's weakness cancel. Fairy effectiveness is 1/4x. Omega Sword therefore deals neutral damage, not 2x.

## Omega Sword

| Property | Value |
|---|---|
| Components | Fire + Fairy |
| Displayed/base type | Fairy |
| Category | Physical |
| Power | 90 |
| Accuracy | 100% |
| PP | 5 |
| Target | One opponent |
| Flags | Contact, slicing |
| Secondary effect | None |
| Maximum effectiveness | 2x |

### Example effectiveness

| Target | Fire result | Fairy result | Final result |
|---|---:|---:|---:|
| Steel | 2x | 1/2x | 2x |
| Dragon | 1x | 2x | 2x |
| Dark | 1x | 2x | 2x |
| Grass | 2x | 1x | 2x |
| Bug/Dark | 2x | 2x | 2x capped |
| Fire | 1/2x | 1x | 1x |
| Poison | 1x | 1/2x | 1x |
| Fire/Steel | 1x | 1/4x | 1x |

Omega Sword receives STAB from base Omegamon's Fairy typing and Merciful Mode's Fairy typing.

## Garuru Cannon

| Property | Value |
|---|---|
| Components | Ice + Steel |
| Displayed/base type | Steel |
| Category | Special |
| Power | 90 |
| Accuracy | 100% |
| PP | 5 |
| Target | One opponent |
| Secondary effect | None initially |
| Maximum effectiveness | 2x |

### Example effectiveness

| Target | Ice result | Steel result | Final result |
|---|---:|---:|---:|
| Dragon | 2x | 1x | 2x |
| Ground | 2x | 1x | 2x |
| Fairy | 1x | 2x | 2x |
| Rock | 1x | 2x | 2x |
| Ice | 1/2x | 2x | 2x |
| Dragon/Flying | 4x | 1x | 2x capped |
| Water | 1/2x | 1/2x | 1/2x |
| Fire | 1/2x | 1/2x | 1/2x |
| Steel | 1/2x | 1/2x | 1/2x |
| Water/Ground | 1x | 1/2x | 1x |

Base Omegamon receives STAB from the Steel component. Pure-Fairy Merciful Mode does not receive STAB on Garuru Cannon.

## Relative damage notes

For base Omegamon, a neutral signature attack has an effective value of:

```text
90 BP x 1.5 STAB = 135
```

A super-effective signature attack with Neuroforce has an effective value of:

```text
90 BP x 1.5 STAB x 2 effectiveness x 1.25 Neuroforce = 337.5
```

For comparison, an ordinary 120 BP STAB attack hitting super effectively reaches an effective value of 360. Neuroforce therefore makes Omegamon's coverage highly rewarding without exceeding the ceiling of conventional high-powered legendary attacks, and the custom effectiveness cap prevents 4x results.

## Initial balance restrictions

Base Omegamon and Merciful Mode should initially avoid:

- Adaptability, Download, Intrepid Sword, Sharpness, Mega Launcher, Fairy Aura, Tinted Lens, Soul-Heart, or Moxie
- Swords Dance, Calm Mind, Dragon Dance, Shift Gear, or comparable setup
- Reliable 50% recovery
- Ground coverage that automatically removes Fire- and Steel-type counterplay
- Priority Omega Sword
- Signature move powers above 90 BP without additional testing
- Extra secondary effects on the two signature attacks

Merciful Mode may receive restrained supportive moves such as Protect, Safeguard, Helping Hand, Wide Guard, Mist, or Life Dew. Full recovery and offensive setup should be withheld during initial testing.

## Implementation notes

- The best-of dual typing and 2x cap require custom move scripting; ordinary dual-type/Flying Press behavior is not suitable.
- Test effectiveness against every mono-type and dual-type combination.
- Confirm that STAB applies exactly once when either component matches the user.
- Confirm that Neuroforce triggers only after the custom final effectiveness is determined to be greater than 1x.
- Omega Sword should interact with contact and slicing effects, but Omegamon should not receive Sharpness.
- Garuru Cannon should not carry a Mega Launcher-compatible pulse flag unless deliberately rebalanced.
- Fusion and defusion must preserve both source Digimon's stored data according to the eventual fusion system design.
