# Los sprites

El SG-1000 tiene 64 dibujos de sprite de 16x16 (en 0x69C0, comprimidos, a la VRAM 0x1800). El agente y los enemigos llevan dos sprites, cabeza y cuerpo, de un solo color cada uno; las balas, una. Las tablas salen de la tabla de animaciones (0x0BC0): para cada personaje, ocho secuencias con los cuadros por paso, cu&aacute;ntos pasos y el dibujo y el color de cada sprite, mirando a la derecha y a la izquierda. Los dibujos son de Taito, as&iacute; que aqu&iacute; van como n&uacute;meros y no como im&aacute;genes.

## El agente

| secuencia | pasos | sprites | dibujos |
|---|---|---|---|
| de pie / andando | 2 | 2 | 0x00, 0x18, 0x28, 0x2C, 0x54, 0x58 |
| agachado | 1 | 2 | 0x00, 0x18, 0x30, 0x5C |
| en el aire | 1 | 2 | 0x04, 0x1C, 0x34, 0x60 |
| cayendo muerto | 7 | 2 | 0x08, 0x14, 0x20, 0x24, 0x34, 0x44, 0x48, 0x60, 0x70, 0x74 |
| disparando de pie | 1 | 2 | 0x00, 0x18, 0x38, 0x64 |
| disparando agachado | 1 | 2 | 0x00, 0x18, 0x3C, 0x68 |
| disparando en el aire | 1 | 2 | 0x04, 0x1C, 0x40, 0x6C |
| aplastado | 5 | 2 | 0x0C, 0x10, 0x4C, 0x50 |

## Los enemigos

| secuencia | pasos | sprites | dibujos |
|---|---|---|---|
| de pie / andando | 2 | 2 | 0x28, 0x2C, 0x54, 0x58, 0x78, 0x94 |
| agachado | 1 | 2 | 0x30, 0x5C, 0x78, 0x94 |
| en el aire | 1 | 2 | 0x8C, 0xA0, 0xA8, 0xAC |
| cayendo muerto | 7 | 2 | 0x34, 0x44, 0x48, 0x60, 0x70, 0x74, 0x80, 0x90, 0x9C, 0xA4 |
| disparando de pie | 1 | 2 | 0x38, 0x64, 0x78, 0x94 |
| disparando agachado | 1 | 2 | 0x3C, 0x68, 0x78, 0x94 |
| disparando en el aire | 1 | 2 | 0x8C, 0xA0, 0xA8, 0xAC |
| aplastado | 5 | 2 | 0x4C, 0x50, 0x84, 0x88 |

## Balas y objetos

| secuencia | pasos | sprites | dibujos |
|---|---|---|---|
| la bala volando | 1 | 1 | 0xEC |
| el impacto de la bala | 1 | 1 | 0xB0, 0xB4 |
| el enemigo tendido en el suelo | 1 | 1 | 0xB8 |
| la l&aacute;mpara cayendo | 1 | 2 | 0xBC, 0xC0 |
| secuencia 4 (patrones 0xC4-0xD0) | 1 | 2 | 0xC4, 0xC8, 0xCC, 0xD0 |
| el documento en la mano | 2 | 1 | 0xE4, 0xE8 |
| secuencias 6 y 7, la misma (patrones 0xD4-0xE0) | 1 | 2 | 0xD4, 0xD8, 0xDC, 0xE0 |

## Los que se ponen a mano

- **0xE4 y 0xE8**: el documento que el agente lleva en la mano al salir de una puerta roja (`documento_en_mano`, 0x1E15), seg&uacute;n hacia d&oacute;nde mira.
- **0xF8**: el 500 que parpadea sobre el agente al recoger un documento (0x4C34).
- **0xEC, 0xF0, 0xF4 y 0xFC**: el coche del s&oacute;tano (0x4476). Mientras se va, el dibujo 0xEC &mdash;el de la bala&mdash; se sustituye por un trozo del coche (0x4486 a la VRAM 0x1F60) y al acabar se devuelve el de la bala desde su copia en 0x44A6.

## Verlos con tu ROM

Con la ROM en la ra&iacute;z, `make sprites` deja en `docs/sprites/` la hoja de los 64 dibujos y un GIF por cada secuencia de la tabla (`tools/sprites.py`). No se publican: son de Taito.
