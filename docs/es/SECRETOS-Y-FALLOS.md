# Secretos y fallos

No hay trucos ni pantallas escondidas: el juego no mira más que los mandos, unas teclas fijas del teclado y el
botón de pausa. Lo que sí hay son descuidos que se ven en el propio código.

## Un `jr` que debía ser `jr z`

Las reglas de los enemigos que miran lo que tienen delante de los pies van todas igual: leen el tile, comparan con
un valor y, solo si coincide, saltan. La que espera ante un borde (`regla_hueco_borde`, 0x29CD) compara con 4 y salta
**sin condición** (`jr`, 0x18, en 0x29E0) donde sus hermanas llevan `jr z` (0x28, como en 0x29C6). Así, los cinco
bytes que siguen (`cp 0x42 / ret nz / jr`), que mirarían la cabina vacía, no se ejecutan nunca, y la regla se cumple
siempre que el enemigo pise un suelo de los tipos 1 a 3 lejos del borde izquierdo de la pantalla, haya o no un
borde delante. Solo la usa la clase 0x0C: con ella espera 5 cuadros y sigue andando hacia donde mira.

## La envolvente de tono que no acaba

Las envolventes del motor de sonido leen un nibble por paso: 0 vuelve al principio, 1 se queda y 2 acaba. La de
volumen mira los tres (0x3577: `cp 0x20 / jr z`). La de tono tiene el mismo `cp 0x20 / ret z` en 0x35B2, pero el
`jr nz` de 0x35AB salta tres bytes más allá, a 0x35B5, y nunca pasa por él: una envolvente de tono no puede acabar
con un 2, que se suma como un valor más.

## Código que nadie llama

Los saltos indirectos del cartucho son seis `jp (hl)`, y todos van por tablas que están en el listado; con eso
medido, lo que no alcanza ningún `call`, `jp`, `jr` ni tabla no se ejecuta.

| dónde | qué es |
|---|---|
| 0x131D | 22 bytes: la segunda mitad de `altura_persona` (0x1306) repetida, con su `ret` |
| 0x278A | 27 bytes: una regla de enemigo completa que ninguna tanda llama (mira la postura, el lado del agente y cómo se mueve) |
| 0x29E2 | los 5 bytes que deja sueltos el `jr` de 0x29E0 |
| 0x35B2 | los 3 bytes del final de la envolvente de tono |

## Pequeños descuidos

- `tapa_musica` (0x31D1) da tres vueltas para los dos canales de efectos: la tercera mira 0xC37D, que ya no es un
  canal, y según lo que haya allí deja sonar o calla el canal 3.
- `jugadores` (0x5877) carga `HL` y `BC` dos veces seguidas antes de borrar los puntos: la primera pareja sobra.
- La tabla de lámparas se pone a 0xFF (todas encendidas) con 48 bits para 36 lámparas (`lamparas_enteras`, 0x067C).
