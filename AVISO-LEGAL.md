# Aviso legal y atribucion

*(Also available [in English](LEGAL-NOTICE.md).)*

## De quien es cada cosa

**El juego no es nuestro.** *Elevator Action* es de **Taito** (1983) y esta version la reprogramo **Sega** para su SG-1000 en 1985, en un cartucho de 32 KB. Todos los derechos sobre el juego
siguen siendo de sus titulares.

**Lo que si es nuestro** son las herramientas de este repositorio, los
comentarios del listado, el analisis y la documentacion. Eso se publica con la
licencia de `LICENSE`.

## Que hay en este repositorio

El fichero `src/elevator_sg.asm` es el desensamblado comentado del cartucho. Se publica
para la **preservacion, el estudio y la documentacion** de un titulo que es
parte de la historia del software del SG-1000.

La imagen del cartucho (`.sg`) **no** se distribuye aqui. Quien quiera volver a
montar el listado tiene que poner la suya, y el `Makefile` comprueba su sha256
antes de hacer nada.

## En que se apoya

En nada de nadie. Todo lo que se afirma aqui sale de leer este binario o de medirlo ejecutando sus rutinas, y cada afirmacion lleva su evidencia al lado: la instruccion que lee un dato, la tabla que cierra exactamente donde tiene que cerrar, o la medida hecha al ejecutarlo. Lo que no esta cerrado se dice que no lo esta.

## Si eres uno de los autores

Si trabajaste en *Elevator Action* o tienes derechos sobre el juego, y preferirias que este
material no estuviera publicado, **dilo y se retira, sin discusion**. La
intencion de este trabajo es justo la contraria de perjudicarte: es dejar
constancia de como se hizo.
