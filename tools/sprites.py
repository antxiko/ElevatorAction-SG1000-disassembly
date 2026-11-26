#!/usr/bin/env python3
"""Los sprites, sacados de la ROM de cada cual. No se publican.

- La hoja: los 64 dibujos de 16x16, descomprimidos de 0x69C0 como lo hace
  `pantalla_titulo` (0x17A2) hacia la VRAM 0x1800. En el VDP un dibujo de 16x16
  son cuatro bloques de 8x8: arriba-izquierda, abajo-izquierda, arriba-derecha y
  abajo-derecha.
- Las animaciones: la tabla 0x0BC0 (`anima_actor`, 0x0AFF), tres personajes
  (el agente, los enemigos, balas y objetos) con ocho secuencias cada uno: cuadros
  por paso, pasos, uno o dos sprites y el dibujo y color de cada paso, a la
  derecha y a la izquierda. Con dos sprites, el segundo va 16 pixeles por debajo
  (0x175D, 0x2E39). Un GIF por secuencia, a 60 cuadros por segundo; suponemos un
  cuadro de partida por cuadro de video.

Uso: sprites.py <directorio>
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mapas import PALETA, rle  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM = os.path.join(RAIZ, "elevator_sg.sg")
ESCALA = 4
PERSONAJES = ["agente", "enemigo", "objetos"]
SECUENCIAS = [["de_pie_andando", "agachado", "en_el_aire", "cae_muerto", "dispara_de_pie", "dispara_agachado",
               "dispara_en_el_aire", "aplastado"]] * 2 + \
             [["bala", "impacto", "enemigo_tendido", "lampara", "secuencia_4", "documento", "secuencia_6", "secuencia_7"]]


def dibujo(spr, n, color, fondo=None):
    im = Image.new("RGBA", (16, 16), fondo or (0, 0, 0, 0))
    base = 8 * n
    for bloque, (dx, dy) in enumerate(((0, 0), (0, 8), (8, 0), (8, 8))):
        for y in range(8):
            b = spr[base + 8 * bloque + y]
            for x in range(8):
                if b & (0x80 >> x):
                    im.putpixel((dx + x, dy + y), PALETA[color] + (255,))
    return im


def hoja(d, spr, sal):
    im = Image.new("RGB", (8 * 20, 8 * 20), (40, 40, 40))
    for k in range(64):
        n = 4 * k
        im.paste(dibujo(spr, n, 15, (0, 0, 0, 255)), ((k % 8) * 20 + 2, (k // 8) * 20 + 2))
    im.resize((im.width * ESCALA, im.height * ESCALA), Image.NEAREST).save(os.path.join(sal, "hoja_sprites.png"))


def animaciones(d, spr, sal):
    W = lambda a: d[a] | d[a + 1] << 8  # noqa: E731
    hechos = 0
    for ch in range(3):
        for s in range(8):
            p = W(0x0BC0 + 16 * ch + 2 * s)
            cuadros, ultimo, dos = d[p], d[p + 1], d[p + 2]
            pasos = ultimo + 1
            n = 4 if dos else 2
            fotos = []
            for i in range(pasos):
                im = Image.new("RGB", (48, 40), (0, 0, 0))
                for lado, dx in ((0, 4), (1, 28)):
                    e = d[p + 3 + (lado * pasos + i) * n:p + 3 + (lado * pasos + i) * n + n]
                    capa = dibujo(spr, e[0], e[1] & 15)
                    im.paste(capa, (dx, 4), capa)
                    if dos:
                        capa = dibujo(spr, e[2], e[3] & 15)
                        im.paste(capa, (dx, 20), capa)
                fotos.append(im.resize((48 * ESCALA, 40 * ESCALA), Image.NEAREST))
            ruta = os.path.join(sal, "%s_%d_%s.gif" % (PERSONAJES[ch], s, SECUENCIAS[ch][s]))
            fotos[0].save(ruta, save_all=True, append_images=fotos[1:], duration=max(20, round(1000 * cuadros / 60)),
                          loop=0)
            hechos += 1
    return hechos


def main():
    sal = sys.argv[1]
    os.makedirs(sal, exist_ok=True)
    d = open(ROM, "rb").read()
    spr = rle(d, 0x69C0, 0x800)
    hoja(d, spr, sal)
    print("hoja_sprites.png y %d animaciones en %s" % (animaciones(d, spr, sal), sal))


if __name__ == "__main__":
    main()
