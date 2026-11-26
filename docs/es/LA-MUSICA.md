# La m&uacute;sica

El chip de sonido es el SN76489 (puerto 0x7F): tres canales de tono y uno de ruido. El motor (0x31B4) lleva cinco canales de 28 bytes: los tres primeros para la m&uacute;sica y dos para efectos, que callan el canal de m&uacute;sica que les toca mientras suenan. El juego pide un sonido escribiendo su orden en 0xC2EF; la m&uacute;sica de la muerte (0x82) tiene prioridad y casi nada la corta. Las notas van con duraci&oacute;n, tempo, transporte, deslizamiento, envolventes de volumen y de tono, subrutinas y repeticiones (&oacute;rdenes 0xE0 a 0xEE).

La m&uacute;sica es de Taito y no se publica grabada. Con la ROM en la ra&iacute;z, `make musica` deja las 28 piezas en MP3 en `docs/audio/` (`tools/musica.py`): ejecuta el motor de la ROM cuadro a cuadro, apunta lo que escribe en el SN76489 y lo toca con un SN76489 emulado. Las que dan vueltas se cortan tras dos pasadas, cuando el estado entero del motor se repite.

| orden | qu&eacute; es | tipo |
|---|---|---|
| 0x81 | la m&uacute;sica de la partida | m&uacute;sica |
| 0x82 | la muerte del agente | m&uacute;sica |
| 0x83 | la entrada en la azotea (ronda 1) | m&uacute;sica |
| 0x84 | GAME OVER | m&uacute;sica |
| 0x85 | el aviso de tiempo | m&uacute;sica |
| 0x86 | la puerta | efecto |
| 0x87 | el disparo del agente | efecto |
| 0x88 | el disparo de un enemigo (el mismo) | efecto |
| 0x89 | la bala choca | efecto |
| 0x8A | el impacto (enemigo herido, l&aacute;mpara) | efecto |
| 0x8B | el salto | efecto |
| 0x8C | el golpe (patada, l&aacute;mpara encima) | efecto |
| 0x8D | los pasos | efecto |
| 0x8E | el agente cae por el hueco | m&uacute;sica |
| 0x8F | pasado el tiempo | m&uacute;sica |
| 0x90 | el ascensor | efecto |
| 0x91 | el t&iacute;tulo | m&uacute;sica |
| 0x92 | la escalera de subida | efecto |
| 0x93 | la escalera de bajada | efecto |
| 0x94 | el agente aplastado | m&uacute;sica |
| 0x95 | un enemigo aplastado | efecto |
| 0x96 | un enemigo muere | efecto |
| 0x97 | la l&aacute;mpara a media ca&iacute;da | efecto |
| 0x98 | la l&aacute;mpara llega al suelo | efecto |
| 0x99 | el documento | efecto |
| 0x9A | la bonificaci&oacute;n | efecto |
| 0x9B | de vuelta a las puertas | efecto |
| 0x9C | la llegada a la puerta | efecto |
| 0x9D | el coche | m&uacute;sica |
