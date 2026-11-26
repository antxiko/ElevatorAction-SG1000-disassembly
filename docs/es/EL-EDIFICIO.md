# El edificio

Los quince edificios comparten un único plano: **201 filas de 32 tiles**. La tabla 0x5500 dice qué tipo de fila va
en cada una y cada tipo son 32 tiles en 0x71DF (hay 103 tipos). Cuando la vista cambia, `pinta_edificio` (0x54BD)
copia las 20 filas que se ven a la tabla de nombres que no está en pantalla, y la interrupción cambia de tabla en
el cuadro siguiente: el juego dibuja siempre en la de atrás (0x3800 o 0x3C00) y nunca se ve a medio pintar.

Encima del plano se pintan cada vez los ascensores, las puertas rojas que quedan, las lámparas rotas y las puertas
que se están abriendo.

## Lo que cambia de un edificio a otro

| | dónde | qué |
|---|---|---|
| las puertas rojas | 0x058C, 16 bytes por edificio | un bit por cada una de las 118 puertas (tabla 0x48ED) |
| el ascensor del sótano | 0x0557, primer byte | cuál de los cinco últimos baja seis filas más, hasta el coche |
| las cabinas largas | 0x0557, segundo byte | un bit por cada uno de los cinco últimos ascensores: los marcados llevan cabina de 0x13 y paran 12 filas más arriba |

| edificio | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| puertas rojas | 4 | 5 | 6 | 6 | 7 | 8 | 8 | 8 | 9 | 9 | 10 | 10 | 11 | 12 | 14 |

## Los planos

Pintados con los patrones y colores de la partida tal como los descomprime el juego, con las puertas rojas de cada
edificio puestas como las pone `pinta_rojas` (0x52F9). No llevan las cabinas de los ascensores, que el juego dibuja
aparte según dónde esté cada una (`tools/mapas.py`, con la ROM: `make imagenes`).

| | | | | |
|---|---|---|---|---|
| ![edificio 0](../imagenes/edificio_00.png) | ![edificio 1](../imagenes/edificio_01.png) | ![edificio 2](../imagenes/edificio_02.png) | ![edificio 3](../imagenes/edificio_03.png) | ![edificio 4](../imagenes/edificio_04.png) |
| 0 | 1 | 2 | 3 | 4 |
| ![edificio 5](../imagenes/edificio_05.png) | ![edificio 6](../imagenes/edificio_06.png) | ![edificio 7](../imagenes/edificio_07.png) | ![edificio 8](../imagenes/edificio_08.png) | ![edificio 9](../imagenes/edificio_09.png) |
| 5 | 6 | 7 | 8 | 9 |
| ![edificio 10](../imagenes/edificio_10.png) | ![edificio 11](../imagenes/edificio_11.png) | ![edificio 12](../imagenes/edificio_12.png) | ![edificio 13](../imagenes/edificio_13.png) | ![edificio 14](../imagenes/edificio_14.png) |
| 10 | 11 | 12 | 13 | 14 |

## Los ascensores

Once, en 0xC260 (13 bytes cada uno), montados desde la tabla 0x0536: fila de arriba, fila de abajo y columna.
Van y vienen solos entre sus dos extremos, con una espera larga en cada planta, y cada paso son 8 cuadros. Dentro de
una cabina parada, arriba y abajo la mandan hacia donde se pulse; los enemigos hacen lo mismo con su mando
virtual. Si una cabina baja sobre alguien, se para y da la vuelta mientras dura la cuenta del aplastado
(`bajo_ascensor`, 0x3126).

| ascensor | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| fila de arriba | 0x13 | 0x61 | 0x6D | 0x79 | 0x7F | 0x85 | 0x9D | 0x9D | 0xA9 | 0x9D | 0xA3 |
| fila de abajo | 0x55 | 0x6D | 0x79 | 0x9D | 0x8B | 0x9D | 0xC1 | 0xC1 | 0xC1 | 0xC1 | 0xC1 |
| columna | 14 | 14 | 2 | 26 | 14 | 2 | 22 | 18 | 14 | 10 | 6 |

## Las puertas y las lámparas

Las 118 puertas están en 0x48ED: fila, columna y un tercer byte con el lado hacia el que abren (bit 7) y su número
de bit en la tabla de puertas rojas (bits 0-6). Las 36 lámparas, en 0x4D2A, con su fila, su columna y su bit en
0xC032 (encendida = 1). Los enemigos solo salen por puertas que no sean rojas y que estén a la vista.
