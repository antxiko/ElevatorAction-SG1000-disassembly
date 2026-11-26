# Los textos

El cartucho lleva muy poco texto, todo en ASCII (la fuente de la partida pone cada letra en su código) y todo en
inglés.

| dónde | texto | quién lo escribe |
|---|---|---|
| 0x18E1 | `   PLAYER-1 HI-SCORE PLAYER-2   ` | `rotulo_arriba` (0x1912): entero con dos jugadores, solo los 20 primeros caracteres con uno |
| 0x477B | ` 1UP GAME OVER  2UP GAME OVER ` | `game_over` (0x4733): la mitad del jugador que se queda sin vidas |
| 0x5927 | `PUSH 1PLAY START BUTTON` | el título (`titulo_texto`, 0x56A7) |
| 0x593E | `OR` | el título |
| 0x5927 + 0x5977 | `PUSH 2PLAY START BUTTON` | la misma línea otra vez, con el `1` tapado por el `2` de 0x5977 |
| 0x5940 | `ORIGINAL GAME :© TAITO 1983` | el título (el byte 0x0F es el ©) |
| 0x595B | `REPROGRAMMED GAME:©SEGA 1985` | el título |

El rótulo grande `ELEVATOR ACTION` del título no es texto: son 7 filas de tiles propios (0x58B1) con una marca ™
al final, y encima va un logotipo de 24 tiles (0x5B8E) cuyos colores corren arriba y abajo 24 pasos
(`anima_titulo`, 0x5AB5).

Las cifras del marcador se escriben sumando 0x30 a cada cifra BCD, con los ceros de la izquierda en blanco
(`cifras`, 0x55ED); la ronda, igual, en dos cifras (`ronda_marcador`, 0x193B).
