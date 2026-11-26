# La partida

Un espía baja un edificio de treinta plantas, de la azotea al coche que le espera en el sótano. Por el camino tiene
que entrar en todas las puertas rojas, donde están los documentos. De las otras puertas salen agentes enemigos que
disparan, saltan, se agachan y usan los ascensores como él.

## Los mandos

| mando | qué hace |
|---|---|
| izquierda / derecha | andar |
| abajo | agacharse (en el suelo de la planta o sobre el techo de una cabina) |
| arriba, ante una puerta roja | entrar a por el documento |
| arriba / abajo, al pie de una escalera | subir o bajar por ella |
| arriba / abajo, dentro de una cabina | mover el ascensor (solo parado en una planta) |
| botón 1 | disparar (tres balas a la vez como mucho) |
| botón 2 | saltar; en el aire se puede cambiar de lado |
| el botón PAUSE del SG-1000 | pausa (llega por la NMI, 0x0066) |

En el título, un botón del mando 1 empieza una partida de un jugador y uno del mando 2 una de dos, por turnos:
el que pierde una vida deja jugar al otro (`lee_mandos` junta los dos botones de cada mando en un bit). Con el teclado SK-1100 (o en un SC-3000) también se juega con teclas: el juego mira si el
8255 del teclado contesta (`mira_teclado`, 0x1AC5) y entonces lee unas filas de teclas además de los mandos
(`lee_teclado`, 0x19BF).

## Las rondas y los edificios

Hay quince edificios con el mismo plano y distintas puertas rojas. Cada ronda elige uno al azar dentro de su banda
(`ronda_nueva`, 0x008E): el primero de la banda sale con probabilidad 1/2 y los otros dos con 1/4 cada uno.

| ronda | edificios |
|---|---|
| 1 | 0, 1 o 2 |
| 2 | 3, 4 o 5 |
| 3 | 6, 7 u 8 |
| 4 | 9, 10 u 11 |
| 5 en adelante | 12, 13 o 14 |

En la primera ronda el agente cruza la azotea andando y baja con el primer ascensor (`entrada_azotea`, 0x41C5).

## Los documentos y el coche

Entrar por una puerta roja da **500 puntos** y la puerta deja de ser roja. Si el agente llega al sótano y quedan
puertas rojas, salta fuera del ascensor y la vista sube planta a planta hasta la primera que falta, donde vuelve a
aparecer (`vuelve_a_puertas`, 0x4581). Con todas abiertas, anda hasta el coche, salta dentro y el coche se va: al
pasar, cobra **1.000 puntos por cada ronda** (la ronda 3 da 3.000) y empieza la siguiente.

## Los puntos

| cómo | puntos | con la planta a oscuras |
|---|---|---|
| un enemigo de un disparo | 100 | 150 |
| un enemigo de una patada (saltando) | 150 | 200 |
| la lámpara cae sobre un enemigo | 300 | |
| un enemigo aplastado por el ascensor en el que va el agente | 300 | |
| un documento | 500 | |
| el coche, por ronda | 1.000 | |

Hay una **vida extra a los 10.000 puntos**, una sola por jugador. La partida empieza con tres vidas y el récord en
10.000.

## Las lámparas

Hay 36 lámparas colgadas del techo. Un disparo a una la hace caer; al llegar al suelo la pantalla se queda a
oscuras unos 256 cuadros (`apaga_luces` pone negro el color de 38 tiles). Mientras dura, los disparos y las
patadas dan más puntos. Si la lámpara cae sobre un enemigo, son 300.

## Las maneras de morir

- Una bala enemiga, de pie o agachado; en el aire, la bala le hace caer.
- Que una cabina baje sobre él, o quedar aplastado entre el techo de una cabina y el de la planta.
- Caer por el hueco de un ascensor.

Tocar a un enemigo no hace daño: el choque entre los dos solo se mira con el agente en el aire, y entonces es una
patada (`choques_agente`, 0x3F0E).

## El reloj

Desde que empieza la ronda, el juego cuenta bloques de 256 cuadros (`reloj`, 0x02F5). En el bloque 59 suena un
aviso (sonido 0x85) y en el 60 se acaba el tiempo: suena otra música (0x8F), los enemigos salen sin esperar y
son los de la última fila de la tabla. 60 bloques son 15.360 cuadros de partida, algo más de cuatro minutos.

## La demostración

Sin pulsar nada, el título da paso a tres demostraciones por turno: la ronda 3 en el edificio 0, con la vista
empezando en tres alturas distintas y el agente movido por mandos grabados (`demos`, 0x59F5: pares de mando y
cuadros).
