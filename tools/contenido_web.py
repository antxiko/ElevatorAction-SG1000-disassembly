#!/usr/bin/env python3
"""EL CONTENIDO de la web de esta ROM: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Todas las cifras de aqui estan medidas sobre esta ROM, con las herramientas
de tools/: CODIGO y DATOS los imprime tools/presupuesto.py (make sanity),
INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py (make densidad).
"""

NOMBRE = "Elevator Action"
EDITOR = "Sega"
ANIO = 1985
REPOSITORIO = "https://github.com/antxiko/ElevatorAction-SG1000-disassembly"
SHA1 = "f72b3e44309e7c2e447c46928ce795453102f717"

CODIGO = 17431
DATOS = 15337
RUTINAS = 952
INSTRUCCIONES = 8182
COMENTARIOS = 3776


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Elevator Action</em> es un juego de Taito (1983) que Sega reprogram&oacute; para su SG-1000 en "
          "1985, en un cartucho de 32 KB. Todos los derechos sobre el juego siguen siendo de sus titulares. Este "
          "trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la ROM no se distribuye.",
    "en": "<em>Elevator Action</em> is a 1983 Taito game that Sega reprogrammed for its SG-1000 in 1985, on a "
          "32 KB cartridge. All rights in the game remain with their holders. This is preservation, study and "
          "documentation work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Elevator Action (SG-1000) - desensamblado comentado",
        claim="La versi&oacute;n de Sega para su SG-1000: el mismo esp&iacute;a y el mismo rascacielos que en MSX, "
              "pero <b>programado de cero</b>. Quince edificios con sus puertas rojas, enemigos que piensan con "
              "listas de reglas y pulsan un mando invisible, y un reloj que, pasados unos cuatro minutos, suelta a "
              "todos los agentes a la vez.",
        ficha=["Taito 1983, reprogramado por <b>Sega</b> en <b>1985</b>",
               "Cartucho de <b>32 KB</b> (desde 0x0000, sin BIOS)",
               "<b>SG-1000</b> (y SC-3000 con teclado)", "Volcado <b>f72b3e44...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas del juego.</b> El edificio se pinta con los datos y los gr&aacute;ficos "
              "de la ROM, igual que los lee el juego; los personajes de Taito van en tablas, no en im&aacute;genes.",
    ),
    "en": dict(
        titulo="Elevator Action (SG-1000) - commented disassembly",
        claim="Sega's version for its SG-1000: the same spy and the same tower as on the MSX, but <b>written from "
              "scratch</b>. Fifteen buildings with their red doors, enemies that think with lists of rules and press "
              "an invisible joypad, and a clock that, after about four minutes, lets every agent loose at once.",
        ficha=["Taito 1983, reprogrammed by <b>Sega</b> in <b>1985</b>",
               "<b>32 KB</b> cartridge (from 0x0000, no BIOS)",
               "<b>SG-1000</b> (and SC-3000 with keyboard)", "Dump <b>f72b3e44...</b>"],
        aviso="<b>There are no screenshots of the game here.</b> The building is painted from the ROM's data and "
              "graphics, the way the game reads them; Taito's characters come as tables, not pictures.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the controls, the rounds, the points, the clock and the two players",
      "los mandos, las rondas, los puntos, el reloj y los dos jugadores"),
     ("THE-BUILDING.html", "EL-EDIFICIO.html", "The building", "El edificio",
      "one plan and fifteen sets of red doors, painted from the ROM",
      "un plano y quince juegos de puertas rojas, pintados desde la ROM"),
     ("THE-ENEMIES.html", "LOS-ENEMIGOS.html", "The enemies", "Los enemigos",
      "nine kinds of agent and the rules each one follows", "nueve clases de agente y las reglas que sigue cada una"),
     ("THE-SPRITES.html", "LOS-SPRITES.html", "The sprites", "Los sprites",
      "every drawing, who puts it on screen and in which pose", "cada dibujo, qui&eacute;n lo pone y en qu&eacute; postura"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every text in the ROM", "todos los textos de la ROM"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the 29 sound orders and the engine that plays them", "las 29 &oacute;rdenes de sonido y el motor que las toca")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "MSX against SG-1000, the keyboard, the dark floors, the car and the people drawn as tiles",
      "MSX contra SG-1000, el teclado, las plantas a oscuras, el coche y las personas dibujadas con tiles"),
     ("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "a jr that should be a jr z, an end mark nobody reaches and code nobody calls",
      "un jr que deb&iacute;a ser jr z, un final que nadie alcanza y c&oacute;digo que nadie llama")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the cartridge, the hardware, the loop, the RAM and the tools",
      "rehacer la ROM, el cartucho, el hardware, el bucle, la RAM y las herramientas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "edificio_cabecera.png"
