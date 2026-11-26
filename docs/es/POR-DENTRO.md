# Por dentro

## Rehacer la ROM

El repositorio no trae el juego. Con la ROM en la raíz como `elevator_sg.sg` (32.768 bytes, sha1
`f72b3e44309e7c2e447c46928ce795453102f717`), `make all` traza el código, genera el listado, lo vuelve a
ensamblar con pasmo y comprueba que sale **la misma ROM byte a byte**; después pasan los tests. Hace falta
`pasmo`, `z80dasm`, `make` y Python 3.

| | |
|---|---|
| código | 17.431 bytes |
| datos | 15.337 bytes |
| instrucciones | 8.182, de las que 3.776 llevan comentario (46,2 %) |
| rutinas con nombre | 952 |

El listado sale de `src/elevator_sg.notes` (nombres y comentarios), `src/elevator_sg.entries` (el arranque, la
interrupción, la NMI, las seis tablas de saltos y las tres vueltas que se apilan antes de un `jp (hl)`) y
`src/elevator_sg.nocode`.

## El cartucho

32 KB planos de 0x0000 a 0x7FFF, sin mapper. El SG-1000 no tiene BIOS: el cartucho empieza en la dirección 0 con
`di / ld sp,0xC400 / im 1 / jp 0x0069`, la interrupción del VDP entra por 0x0038 y el botón de pausa por la NMI
(0x0066).

| zona | qué hay |
|---|---|
| 0x0000-0x381F | el código, con sus tablas pequeñas entremedias |
| 0x3820-0x3F0D | el sonido: 28 piezas y sus envolventes |
| 0x3F0E-0x5B45 | más código: choques, fin de ronda, puertas, dibujo, título y demostraciones |
| 0x5B46-0x5C4D | el logotipo del título |
| 0x5C4E-0x5FFF | un 0x00 y relleno con 0xFF |
| 0x6000-0x719E | patrones, colores y sprites, comprimidos |
| 0x719F-0x7EBE | el pie del marcador y los 103 tipos de fila del edificio |
| 0x7EBF-0x7FFF | un 0x00 y relleno con 0xFF |

## El hardware

- **VDP** (puertos 0xBE y 0xBF), en Graphics II: patrones en 0x0000, colores en 0x2000, dos tablas de nombres
  (0x3800 y 0x3C00), atributos de sprites en 0x3B00 y dibujos de sprite en 0x1800. Los registros, en 0x1B24.
- **SN76489** (puerto 0x7F): el sonido. El motor está en [La música](LA-MUSICA.html).
- **Mandos** (puertos 0xDC y 0xDD) y, si está, el **teclado** por el 8255 (0xDE y 0xDF).

Los gráficos van comprimidos con un esquema sencillo (`descomprime`, 0x1CB2): un byte de cuenta; con el bit 7 a
cero, el byte siguiente se repite esas veces; con el bit 7 a uno, siguen esos bytes tal cual.

## El bucle

`bucle_juego` (0x00FE) hace un cuadro: espera a la interrupción, saca enemigos por las puertas, ejecuta los 13
actores (cada uno con su estado de la tabla 0x015F), mueve los ascensores y la vista y repinta lo que haya cambiado.
La interrupción (`int_cuadro`, 0x0315) usa los registros alternativos, copia los sprites a la VRAM, cambia de tabla
de nombres, lee los mandos, lleva el reloj y toca el sonido; la parte del juego solo la hace si el bucle ya ha
acabado su cuadro (0xC053).

## La RAM

El SG-1000 tiene 1 KB, de 0xC000 a 0xC3FF, y la pila baja desde 0xC400.

| dónde | qué |
|---|---|
| 0xC000 | 0 si hay teclado |
| 0xC002 | la pausa |
| 0xC008, 0xC00B, 0xC00E | el récord y los puntos de los dos jugadores (BCD) |
| 0xC012-0xC02D | la copia del otro jugador; 0xC02E la ronda, 0xC02F las vidas |
| 0xC030, 0xC031 | la vista y el edificio de la ronda |
| 0xC032-0xC037 | las lámparas (un bit cada una) |
| 0xC038-0xC047 | las puertas rojas que quedan (un bit cada una) |
| 0xC049, 0xC04A | el reloj de la ronda |
| 0xC04F, 0xC050 | los mandos, de este cuadro y del anterior |
| 0xC051, 0xC09C | el mando virtual de los enemigos y el último de cada uno |
| 0xC0A0-0xC20B | los 13 actores, de 28 bytes: balas del agente (0-2), balas enemigas (3-6), el agente (7), los enemigos (8-11) y la lámpara que cae (12) |
| 0xC20C-0xC25F | la copia de los 21 sprites |
| 0xC260-0xC2EE | los 11 ascensores, de 13 bytes |
| 0xC2EF-0xC37C | el sonido: la petición, lo que suena y los 5 canales |

## Las herramientas

`tools/z80trace.py` sigue el flujo desde los puntos de entrada; `tools/mkasm.py` escribe el listado con las notas;
`tools/verify_build.sh` lo ensambla y lo compara; `tools/presupuesto.py` comprueba que no quede un byte sin
explicar; `tools/densidad.py` mide los comentarios y `tools/mapas.py` pinta los edificios. Con la ROM, `make sprites` y `make musica` sacan en tu máquina los sprites (PNG y GIF) y la música (MP3), que no se publican.
