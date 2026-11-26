# The texts

The cartridge carries very little text, all in ASCII (the in-game font puts each letter at its code) and all in
English.

| where | text | who writes it |
|---|---|---|
| 0x18E1 | `   PLAYER-1 HI-SCORE PLAYER-2   ` | `rotulo_arriba` (0x1912): all of it with two players, only the first 20 characters with one |
| 0x477B | ` 1UP GAME OVER  2UP GAME OVER ` | `game_over` (0x4733): the half for the player who runs out of lives |
| 0x5927 | `PUSH 1PLAY START BUTTON` | the title (`titulo_texto`, 0x56A7) |
| 0x593E | `OR` | the title |
| 0x5927 + 0x5977 | `PUSH 2PLAY START BUTTON` | the same line again, with the `1` covered by the `2` at 0x5977 |
| 0x5940 | `ORIGINAL GAME :© TAITO 1983` | the title (byte 0x0F is the ©) |
| 0x595B | `REPROGRAMMED GAME:©SEGA 1985` | the title |

The big `ELEVATOR ACTION` on the title is not text: it is 7 rows of its own tiles (0x58B1) with a ™ at the end,
and above it a 24-tile logo (0x5B8E) whose colours run up and down in 24 steps (`anima_titulo`, 0x5AB5).

The score digits are written by adding 0x30 to each BCD digit, with leading zeros left blank (`cifras`, 0x55ED);
the round, the same way, in two digits (`ronda_marcador`, 0x193B).
