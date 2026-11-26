# Secrets and bugs

There are no cheats or hidden screens: the game reads nothing but the joypads, a fixed set of keyboard keys and the
pause button. What there is are slips you can see in the code itself.

## A `jr` that should be a `jr z`

The enemy rules that look at what is in front of their feet all work the same way: they read the tile, compare it
with a value and jump only if it matches. The one that waits at an edge (`regla_hueco_borde`, 0x29CD) compares with
4 and jumps **unconditionally** (`jr`, 0x18, at 0x29E0) where its siblings have `jr z` (0x28, as at 0x29C6). So the
five bytes that follow (`cp 0x42 / ret nz / jr`), which would check for the empty car, never run, and the rule holds
whenever the enemy stands on floor types 1 to 3 away from the left edge of the screen, whether there is an edge
ahead or not. Only kind 0x0C uses it: with it, it waits 5 frames and keeps walking the way it faces.

## The pitch envelope that never ends

The sound engine's envelopes read one nibble per step: 0 goes back to the start, 1 holds and 2 ends. The volume one
checks all three (0x3577: `cp 0x20 / jr z`). The pitch one has the same `cp 0x20 / ret z` at 0x35B2, but the `jr nz`
at 0x35AB jumps three bytes further, to 0x35B5, and never goes through it: a pitch envelope cannot end with a 2,
which is added as just another value.

## Code nobody calls

The cartridge's indirect jumps are six `jp (hl)`, and all of them go through tables that are in the listing; with
that measured, whatever no `call`, `jp`, `jr` or table reaches never runs.

| where | what it is |
|---|---|
| 0x131D | 22 bytes: the second half of `altura_persona` (0x1306) repeated, with its `ret` |
| 0x278A | 27 bytes: a whole enemy rule that no batch calls (it checks the posture, the agent's side and how he moves) |
| 0x29E2 | the 5 bytes left loose by the `jr` at 0x29E0 |
| 0x35B2 | the 3 bytes of the end of the pitch envelope |

## Small slips

- `tapa_musica` (0x31D1) loops three times for the two effect channels: the third looks at 0xC37D, which is no
  longer a channel, and depending on what is there lets channel 3 play or mutes it.
- `jugadores` (0x5877) loads `HL` and `BC` twice in a row before clearing the scores: the first pair is wasted.
- The lamp table is set to 0xFF (all lit) with 48 bits for 36 lamps (`lamparas_enteras`, 0x067C).
