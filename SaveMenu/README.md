# Save menu

`SaveMenu.asm` holds the campaign save storage and the data select screen.

- `art/MenuBG.bin`, `art/Misc.bin` and `art/Extra.bin` are Kosinski-compressed Sonic 3 & Knuckles save menu art.
- `art/Portraits.bin` holds the four uncompressed Knuckles and Tails finish cards.
- `maps/MenuBG.bin` and `maps/Layout.bin` are Enigma-compressed plane maps.
- `previews/ZoneArt.bin` holds eleven uncompressed 80 x 56 zone previews, `$8C0` bytes each, in this order: Emerald Hill, Chemical Plant, Aquatic Ruin, Casino Night, Hill Top, Mystic Cave, Oil Ocean, Metropolis, Sky Chase, Wing Fortress, Death Egg. `previews/ZonePalettes.bin` has one 32-byte palette for each.
