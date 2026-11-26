"""El edificio, pintado con los datos de la ROM tal como los usa el juego.

- Las 201 filas: 0x5500 da el tipo de cada fila, 0x71DF los 32 tiles de cada tipo
  (lo que hace pinta_edificio, 0x54BD).
- Los graficos: los patrones de la partida (0x645C) y sus colores (0x6F12),
  descomprimidos como descomprime (0x1CB2): Graphics II, iguales en los tres tercios.
- Las puertas rojas de cada edificio: los 16 bytes de 0x058C + 16 * edificio son
  bits de las 118 puertas de 0x48ED (fila, columna, lado); se pintan con los tiles
  de 0x5398 como pinta_rojas (0x52F9): la fila de arriba de la puerta es la
  fila de la tabla menos 8.

Uso: mapas.py <rom> <directorio_salida>
Sale edificio_NN.png (uno por edificio, 0-14) y edificio_cabecera.png.
"""
import os
import sys

from PIL import Image

PALETA = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252),
          (212, 82, 77), (66, 235, 245), (252, 85, 84), (255, 121, 120), (212, 193, 84),
          (230, 206, 128), (33, 176, 59), (201, 91, 186), (204, 204, 204), (255, 255, 255)]


def rle(d, p, n):
    out = bytearray()
    while len(out) < n:
        c = d[p]
        if c & 0x80:
            k = c & 0x7F
            out += d[p + 1:p + 1 + k]
            p += 1 + k
        else:
            out += bytes([d[p + 1]]) * c
            p += 2
    return bytes(out[:n])


def tiles(d):
    pat = rle(d, 0x645C, 0x800)
    col = rle(d, 0x6F12, 0x800)
    cache = {}

    def tile(t):
        if t not in cache:
            im = Image.new("RGB", (8, 8))
            for y in range(8):
                p, c = pat[8 * t + y], col[8 * t + y]
                fg, bg = PALETA[c >> 4], PALETA[c & 15]
                for x in range(8):
                    im.putpixel((x, y), fg if p & (0x80 >> x) else bg)
            cache[t] = im
        return cache[t]
    return tile


def nombres_edificio(d):
    filas = d[0x5500:0x55C9]
    return [list(d[0x71DF + 32 * t:0x71DF + 32 * t + 32]) for t in filas]


def puertas_rojas(d, edificio):
    bits = d[0x058C + 16 * edificio:0x058C + 16 * edificio + 16]
    rojas = []
    for i in range(118):
        fila, colum, lado = d[0x48ED + 3 * i], d[0x48ED + 3 * i + 1], d[0x48ED + 3 * i + 2]
        n = lado & 0x7F
        palabra = bits[2 * (n >> 4)] | bits[2 * (n >> 4) + 1] << 8
        if palabra & (0x8000 >> (n & 15)):
            rojas.append((fila, colum, lado >> 7))
    return rojas


def pinta(d, edificio):
    tile = tiles(d)
    nom = nombres_edificio(d)
    for fila, colum, lado in puertas_rojas(d, edificio):
        t = d[0x5398 + 8 * lado:0x5398 + 8 * lado + 8]
        for k in range(4):
            r = fila - 8 + k
            if 0 <= r < len(nom):
                nom[r][colum] = t[2 * k]
                nom[r][colum + 1] = t[2 * k + 1]
    im = Image.new("RGB", (256, 8 * len(nom)))
    for r, fila in enumerate(nom):
        for c, t in enumerate(fila):
            im.paste(tile(t), (8 * c, 8 * r))
    return im


def main():
    rom, sal = sys.argv[1], sys.argv[2]
    d = open(rom, "rb").read()
    os.makedirs(sal, exist_ok=True)
    for e in range(15):
        pinta(d, e).save(os.path.join(sal, "edificio_%02d.png" % e))
        print("edificio %2d: %d puertas rojas" % (e, len(puertas_rojas(d, e))))
    cab = pinta(d, 0).crop((0, 0, 256, 96)).resize((512, 192), Image.NEAREST)
    cab.save(os.path.join(sal, "edificio_cabecera.png"))


if __name__ == "__main__":
    main()
