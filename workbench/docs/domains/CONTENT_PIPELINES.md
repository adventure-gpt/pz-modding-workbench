# Content, World, and Distribution Pipelines

## Supported Domains

- Items, recipes, distributions, rooms, buildings, zones, corpses, and maps.
- Tiles, furniture, multi-tile objects, sprites, models, animation, and masks.
- Sound, radio, media, translations, and large text corpora.
- Workshop metadata, preview assets, Discord, and server configuration.

Use exact game labels and schemas extracted from the installed scripts. Generated
assets must be visually inspected in all required orientations and footprints.
Multi-tile sprites must be split using Project Zomboid's isometric cell offsets,
not arbitrary image halves.

Large corpora and translation overlays require stable IDs, resumable builds,
duplicate detection, page/item constraints, provenance, and runtime indexing so
chunk creation and context menus do not scan the entire dataset.
