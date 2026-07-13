CobbleDigimon - rebuilt to the official Cobblemon custom-Pokemon spec.

Everything lives in ONE namespace: cobblemon (not a custom 'digimon' namespace).
Structure follows wiki.cobblemon.com/index.php/Tutorials/Creating_A_Custom_Pokemon:
  assets/cobblemon/bedrock/pokemon/animations/<mon>/<mon>.animation.json
  assets/cobblemon/bedrock/pokemon/models/<mon>/<mon>.geo.json
  assets/cobblemon/bedrock/pokemon/posers/<mon>.json      (flat, no subfolder)
  assets/cobblemon/bedrock/pokemon/resolvers/<mon>/0_<mon>_base.json  (cobblemon: refs)
  assets/cobblemon/textures/pokemon/<mon>/<mon>.png
  data/cobblemon/species/digimon/<mon>.json

Deployed to the instance as resourcepacks/CobbleDigimon.zip (enabled in options.txt).
