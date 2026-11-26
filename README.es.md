# Elevator Action (SG-1000) - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Elevator Action** para SG-1000: el juego de Taito (1983) que Sega reprogramó en 1985, en un cartucho de 32 KB que empieza en 0x0000.

- **100 %** del binario explicado: 17.431 bytes de código y 15.337 de datos con nombre, ni un byte sin asignar.
- **46,2 %** del listado comentado, 952 rutinas y etiquetas, ninguna por debajo del 10 % de comentarios.
- El listado se reensambla en la ROM original **byte a byte**.
- Medido contra la versión de MSX: de 8.174 secuencias de seis instrucciones, solo una coincide. Es un programa escrito de cero.
- Quince edificios con sus puertas rojas, pintados con los datos y los gráficos de la ROM; enemigos que piensan con listas de reglas y pulsan un mando virtual; teclado SK-1100; y dos descuidos que se ven en el código.

La web: <https://antxiko.github.io/ElevatorAction-SG1000-disassembly/es/>
(en inglés: <https://antxiko.github.io/ElevatorAction-SG1000-disassembly/>).

## Reproducirlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `elevator_sg.sg` (sha1 `f72b3e44...`) y ejecuta `make`. El detalle, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Taito y de Sega, y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Mira [AVISO-LEGAL.md](AVISO-LEGAL.md).
