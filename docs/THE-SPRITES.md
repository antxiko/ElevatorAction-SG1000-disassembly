# The sprites

The SG-1000 has 64 16x16 sprite drawings (at 0x69C0, compressed, to VRAM 0x1800). The agent and the enemies use two sprites, head and body, one colour each; bullets use one. The tables come from the animation table (0x0BC0): for each character, eight sequences with frames per step, number of steps and the drawing and colour of each sprite, facing right and facing left. The drawings are Taito's, so they come as numbers here, not as pictures.

## The agent

| sequence | steps | sprites | drawings |
|---|---|---|---|
| standing / walking | 2 | 2 | 0x00, 0x18, 0x28, 0x2C, 0x54, 0x58 |
| crouching | 1 | 2 | 0x00, 0x18, 0x30, 0x5C |
| in the air | 1 | 2 | 0x04, 0x1C, 0x34, 0x60 |
| falling dead | 7 | 2 | 0x08, 0x14, 0x20, 0x24, 0x34, 0x44, 0x48, 0x60, 0x70, 0x74 |
| shooting standing | 1 | 2 | 0x00, 0x18, 0x38, 0x64 |
| shooting crouched | 1 | 2 | 0x00, 0x18, 0x3C, 0x68 |
| shooting in the air | 1 | 2 | 0x04, 0x1C, 0x40, 0x6C |
| crushed | 5 | 2 | 0x0C, 0x10, 0x4C, 0x50 |

## The enemies

| sequence | steps | sprites | drawings |
|---|---|---|---|
| standing / walking | 2 | 2 | 0x28, 0x2C, 0x54, 0x58, 0x78, 0x94 |
| crouching | 1 | 2 | 0x30, 0x5C, 0x78, 0x94 |
| in the air | 1 | 2 | 0x8C, 0xA0, 0xA8, 0xAC |
| falling dead | 7 | 2 | 0x34, 0x44, 0x48, 0x60, 0x70, 0x74, 0x80, 0x90, 0x9C, 0xA4 |
| shooting standing | 1 | 2 | 0x38, 0x64, 0x78, 0x94 |
| shooting crouched | 1 | 2 | 0x3C, 0x68, 0x78, 0x94 |
| shooting in the air | 1 | 2 | 0x8C, 0xA0, 0xA8, 0xAC |
| crushed | 5 | 2 | 0x4C, 0x50, 0x84, 0x88 |

## Bullets and objects

| sequence | steps | sprites | drawings |
|---|---|---|---|
| the bullet in flight | 1 | 1 | 0xEC |
| the bullet's impact | 1 | 1 | 0xB0, 0xB4 |
| the enemy lying on the floor | 1 | 1 | 0xB8 |
| the falling lamp | 1 | 2 | 0xBC, 0xC0 |
| sequence 4 (patterns 0xC4-0xD0) | 1 | 2 | 0xC4, 0xC8, 0xCC, 0xD0 |
| the document in hand | 2 | 1 | 0xE4, 0xE8 |
| sequences 6 and 7, the same one (patterns 0xD4-0xE0) | 1 | 2 | 0xD4, 0xD8, 0xDC, 0xE0 |

## The ones placed by hand

- **0xE4 and 0xE8**: the document the agent carries when he comes out of a red door (`documento_en_mano`, 0x1E15), depending on which way he faces.
- **0xF8**: the 500 that flashes above the agent when he picks up a document (0x4C34).
- **0xEC, 0xF0, 0xF4 and 0xFC**: the car in the basement (0x4476). While it drives off, drawing 0xEC &mdash;the bullet's&mdash; is replaced by a piece of the car (0x4486 to VRAM 0x1F60) and at the end the bullet's is put back from its copy at 0x44A6.

## Seeing them with your ROM

With the ROM at the root, `make sprites` leaves in `docs/sprites/` the sheet of the 64 drawings and a GIF for each sequence in the table (`tools/sprites.py`). They are not published: they are Taito's.
