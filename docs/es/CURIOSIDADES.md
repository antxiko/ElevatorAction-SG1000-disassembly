# Curiosidades

## No es el mismo juego que en MSX

La versión de MSX es de Taito, del mismo 1985, y [también está desensamblada](https://antxiko.github.io/ElevatorAction-disassembly/).
La pantalla de título del SG-1000 dice *REPROGRAMMED GAME: SEGA 1985*, y se nota en el código: de las 8.174
secuencias de seis instrucciones seguidas del SG-1000 (quitando los operandos), **solo una** aparece en el de MSX.
No hay rutinas copiadas ni adaptadas: Sega lo escribió de cero.

También cambia la manera de hacer los edificios. En MSX hay un solo edificio y en cada ronda se sortea qué puertas
son rojas; en el SG-1000 hay quince edificios fijos con sus puertas rojas apuntadas en la ROM, y cada ronda elige
uno entre tres.

## Los enemigos pulsan un mando

Los enemigos no tienen código propio para andar, saltar o disparar: usan el del agente (`mueve_persona`, 0x2D3F),
con un mando virtual que rellenan unas listas de reglas. Cada regla es una rutina que, si se cumple, añade su
dirección o su botón y salta directamente a la siguiente tanda (`pulsa`, 0x2D38, quita su vuelta de la pila). Las
nueve clases de enemigo solo se diferencian en qué reglas miran y en qué orden: están en [Los enemigos](LOS-ENEMIGOS.html).

## Las personas de la escalera son tiles

Mientras el agente o un enemigo suben o bajan una escalera, sus sprites salen de la pantalla (Y 0xFE) y lo que se
ve son tiles del fondo: cada 8 cuadros `escalera_anda` (0x15C3) cambia los tiles de la escalera por otros con la
persona dibujada en el siguiente peldaño (tablas 0x1686 y 0x16B6). Al acabar la escalera, los sprites vuelven a
aparecer en la planta de arriba o de abajo.

## Con teclado

Con el teclado SK-1100, o en un SC-3000, el juego también se maneja con teclas. Al encender programa el 8255 del
teclado y mira si contesta (`mira_teclado`, 0x1AC5). Si contesta, `lee_teclado` (0x19BF) lee la fila 7, que son
los mandos, y además unas teclas de las filas 1 a 6 que hacen de direcciones y botones; el jugador 1 y el 2 usan
teclas distintas.

## Veintiún sprites y solo cuatro por línea

El VDP del SG-1000 solo pinta cuatro sprites por línea. El juego usa 21 (el agente, cuatro enemigos, la lámpara,
siete balas y el documento con su 500) y, para que ninguno desaparezca del todo, cada cuadro los copia a la VRAM empezando
siete más allá (`sprites_a_vram`, 0x185A): los que coinciden en una línea se turnan y parpadean.

## La bala que se convierte en coche

El coche del final usa cuatro sprites. Uno de ellos es el dibujo 0xEC, que en la partida es la bala: al empezar la
escena del coche, el juego escribe encima un trozo del coche (0x4486 a la VRAM 0x1F60) y, cuando el coche ha
salido, devuelve el de la bala desde una copia que guarda en 0x44A6.

## Dos tablas de nombres

El juego dibuja la vista siempre en la tabla de nombres que no se ve y la interrupción cambia de una a otra (0x3800
y 0x3C00, registro 2 del VDP). Las dos tienen el marcador pintado: por eso los rótulos, las vidas y la ronda se
escriben dos veces.

## El reloj que suelta a todos

A los 60 bloques de 256 cuadros de una ronda (unos cuatro minutos) se acaba el tiempo: los cuatro huecos de enemigo
dejan de esperar entre uno y otro, salen las clases más duras y cambia la música. No hay un aviso en pantalla, solo
el sonido 0x85 un bloque antes.
