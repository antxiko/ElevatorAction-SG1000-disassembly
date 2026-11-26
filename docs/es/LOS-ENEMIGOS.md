# Los enemigos

Cada enemigo es una persona como el agente: anda, se agacha, salta y dispara con el mismo c&oacute;digo (`mueve_persona`, 0x2D3F). La diferencia es que su mando no lo pulsa nadie: en su turno (los cuatro huecos de enemigo piensan por orden, uno por cuadro) recorre tres tandas de reglas y la primera que se cumple en cada tanda a&ntilde;ade una direcci&oacute;n o un bot&oacute;n a su mando virtual (0xC051). Entre turno y turno repite lo &uacute;ltimo que decidi&oacute;.

Hay nueve clases (los estados 0x0A a 0x12). Cu&aacute;l sale por cada hueco depende de la ronda (tabla 0x023B); pasado el tiempo salen los de la &uacute;ltima fila:

| ronda | hueco 1 | hueco 2 | hueco 3 | hueco 4 |
|---|---|---|---|---|
| 1 | 0x0A | 0x0E | 0x0B | &mdash; |
| 2 | 0x0E | 0x0B | 0x0C | &mdash; |
| 3 | 0x0B | 0x0C | 0x0D | &mdash; |
| 4 | 0x0C | 0x0D | 0x10 | &mdash; |
| 5 en adelante | 0x0D | 0x10 | 0x11 | &mdash; |
| pasado el tiempo | 0x0D | 0x10 | 0x11 | 0x12 |

## Las reglas de cada clase

Las tandas, en el orden en que las mira el juego. En cada tanda vale la primera regla que se cumple.

### Clase 0x0A

1. al pie de una escalera, la toma hacia donde est&aacute; el agente; delante de una puerta, a veces entra.
2. cerca del borde del edificio, se da la vuelta; con el agente en una cabina arriba, va hacia el ascensor; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. una vez de cada ocho, a la altura del agente, dispara; con un hueco delante, se da la vuelta o espera; dentro de una cabina, sale alej&aacute;ndose del agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x0B

1. al pie de una escalera, la toma hacia donde est&aacute; el agente; a veces, con una bala del agente a su altura, se agacha; agachado y sin balas del agente volando, se levanta; agachado y a otra altura que el agente, se levanta; delante de una puerta, a veces entra.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. con balas del agente volando, dispara a su altura; en una cabina y mirando al agente, dispara; una vez de cada ocho, a la altura del agente, dispara; con una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x0C

1. al pie de una escalera, la toma hacia donde est&aacute; el agente; con una bala del agente a su altura, se agacha; agachado y con el agente subiendo o bajando, se levanta; agachado y a otra altura que el agente, se levanta; delante de una puerta, a veces entra.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. con balas del agente volando, dispara a su altura; en una cabina y mirando al agente, dispara; a menos de 40 p&iacute;xeles del agente, dispara; una vez de cada ocho, a la altura del agente, dispara; se para siempre que pisa un suelo de los tipos 1 a 3 (ver Secretos y fallos); dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x0D

1. de pie frente al agente, se agacha; agachado y sin el agente delante, se levanta; agachado y con una bala cerca, salta; agachado, lejos del agente y mir&aacute;ndole, salta; al pie de una escalera, la toma hacia donde est&aacute; el agente; delante de una puerta, a veces entra; agachado y a otra altura que el agente, se levanta.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. con balas del agente volando, dispara a su altura; en el aire y a la altura del agente, dispara; en una cabina y mirando al agente, dispara; a menos de 40 p&iacute;xeles del agente, dispara; con una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x0E

1. delante de una puerta y con balas del agente volando, entra; al pie de una escalera, la toma hacia donde est&aacute; el agente.
2. cerca del borde del edificio, se da la vuelta; con el agente en una cabina arriba, va hacia el ascensor; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. a menos de 40 p&iacute;xeles del agente, dispara; una vez de cada ocho, a la altura del agente, dispara; con el borde o una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x0F

1. a veces, con una bala del agente a su altura, se agacha; agachado y sin balas del agente volando, se levanta; agachado y a otra altura que el agente, se levanta; al pie de una escalera, la toma hacia donde est&aacute; el agente.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. con balas del agente volando, dispara a su altura; una vez de cada ocho, a la altura del agente, dispara; con el borde o una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x10

1. con una bala del agente a su altura, se agacha; una vez de cada cuatro, frente al agente, se agacha; agachado y sin balas del agente volando, se levanta; agachado y a otra altura que el agente, se levanta; al pie de una escalera, la toma hacia donde est&aacute; el agente; delante de una puerta, a veces entra.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. en una cabina y mirando al agente, dispara; con balas del agente volando, dispara a su altura; a menos de 40 p&iacute;xeles del agente, dispara; una vez de cada ocho, a la altura del agente, dispara; con una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x11

1. una vez de cada cuatro, frente al agente, se agacha; agachado y sin el agente delante, se levanta; agachado, lejos del agente y mir&aacute;ndole, salta; agachado y con una bala cerca, salta; al pie de una escalera, la toma hacia donde est&aacute; el agente; delante de una puerta, a veces entra.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. en el aire y a la altura del agente, dispara; con una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.

### Clase 0x12

1. delante de una puerta, a veces entra; de pie frente al agente, se agacha; agachado y sin el agente delante, se levanta; agachado y con una bala cerca, salta; agachado, lejos del agente y mir&aacute;ndole, salta; agachado y a otra altura que el agente, se levanta; al pie de una escalera, la toma hacia donde est&aacute; el agente.
2. cerca del borde del edificio, se da la vuelta; a veces, pegado al agente, da media vuelta; parado, echa a andar.
3. en el aire y a la altura del agente, dispara; en una cabina y mirando al agente, dispara; a menos de 40 p&iacute;xeles del agente, dispara; con una cabina delante, espera; dentro de una cabina, sube, baja o sale hacia el agente; en una cabina vac&iacute;a abajo del todo, sale o se queda.
