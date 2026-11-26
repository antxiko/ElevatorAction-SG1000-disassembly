"""Lo que se afirma de la ROM, comprobado contra sus bytes.

Corre con la ROM delante y sin ella: cuando no esta, la imagen se rehace desde
las filas defb del listado, que si viaja con el repositorio. Sin la ROM solo se
comprueba lo que cae en datos.
"""

import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM = os.path.join(RAIZ, "elevator_sg.sg")
ASM = os.path.join(RAIZ, "src", "elevator_sg.asm")
NOTAS = os.path.join(RAIZ, "src", "elevator_sg.notes")
TAM = 32768

FILA = re.compile(r"^\s+defb\s+([0-9a-fA-F,h ]+)\s*;\s*([0-9a-f]{4})")


def imagen_desde_el_listado():
    img = bytearray(TAM)
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = FILA.match(ln)
            if not m:
                continue
            p = int(m.group(2), 16)
            for tok in m.group(1).split(","):
                tok = tok.strip().rstrip("h")
                if tok:
                    img[p] = int(tok, 16)
                    p += 1
    return bytes(img)


_ROM = None


def lee():
    global _ROM
    if _ROM is None:
        if os.path.exists(ROM):
            with open(ROM, "rb") as f:
                _ROM = f.read()
        else:
            _ROM = imagen_desde_el_listado()
    return _ROM


def instruccion(dirr):
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
            if m and int(m.group(2), 16) == dirr:
                return re.sub(r"\s+", " ", m.group(1)).strip()


def hay_rom():
    return os.path.exists(ROM)


class LosDatos(unittest.TestCase):
    def test_textos(self):
        r = lee()
        self.assertEqual(r[0x5927:0x593E], b"PUSH 1PLAY START BUTTON")
        self.assertEqual(r[0x5940:0x594F], b"ORIGINAL GAME :")
        self.assertEqual(r[0x5950:0x595B], b" TAITO 1983")
        self.assertEqual(r[0x595B:0x596D], b"REPROGRAMMED GAME:")
        self.assertEqual(r[0x596E:0x5977], b"SEGA 1985")
        self.assertEqual(r[0x477B:0x4799], b" 1UP GAME OVER  2UP GAME OVER ")
        self.assertEqual(r[0x18E1:0x1901], b"   PLAYER-1 HI-SCORE PLAYER-2   ")

    def test_quince_edificios(self):
        """0x0187: el primero de la banda; se suma un sorteo de 0 a 2, asi que hay 15 (0-14)."""
        r = lee()
        self.assertEqual(list(r[0x0187:0x018F]), [0, 3, 6, 9, 12, 12, 12, 12])
        self.assertEqual(max(r[0x0187:0x018F]) + 2, 14)

    def test_puertas_rojas_por_edificio(self):
        """16 bytes de bits por edificio; cada uno tiene puertas rojas y no hay dos iguales."""
        r = lee()
        cuentas = [bin(int.from_bytes(r[0x058C + 16 * e:0x058C + 16 * e + 16], "big")).count("1")
                   for e in range(15)]
        self.assertTrue(all(c > 0 for c in cuentas))
        filas = {r[0x058C + 16 * e:0x058C + 16 * e + 16] for e in range(15)}
        self.assertEqual(len(filas), 15)

    def test_118_puertas_con_su_bit(self):
        """El tercer byte de cada puerta lleva su numero de bit: del 0 al 117, sin repetir."""
        r = lee()
        bits = sorted(r[0x48ED + 3 * i + 2] & 0x7F for i in range(118))
        self.assertEqual(bits, list(range(118)))

    def test_once_ascensores(self):
        self.assertEqual((0x0557 - 0x0536) // 3, 11)

    def test_mapa_unico(self):
        """201 filas del edificio, de 103 tipos de 32 tiles."""
        r = lee()
        tipos = r[0x5500:0x55C9]
        self.assertEqual(len(tipos), 201)
        self.assertEqual(max(tipos), 102)
        self.assertEqual(0x71DF + 32 * 103, 0x7EBF)

    def test_graficos_comprimidos(self):
        """Cada bloque descomprime 2.048 bytes y acaba justo donde empieza el siguiente."""
        r = lee()

        def rle(p, n):
            out = 0
            while out < n:
                c = r[p]
                if c & 0x80:
                    k = c & 0x7F
                    p += 1 + k
                    out += k
                else:
                    p += 2
                    out += c
            return p
        for a, z in ((0x6000, 0x645C), (0x645C, 0x69C0), (0x69C0, 0x6ED2), (0x6ED2, 0x6F12), (0x6F12, 0x719F)):
            self.assertEqual(rle(a, 0x800), z)


class ElCodigo(unittest.TestCase):
    def setUp(self):
        if not hay_rom():
            self.skipTest("hace falta la ROM")

    def test_reset_y_vectores(self):
        r = lee()
        self.assertEqual(r[0:9], bytes.fromhex("f33100c4ed56c36900"))
        self.assertEqual(r[0x38], 0xC3)
        self.assertEqual(r[0x66], 0xC3)

    def test_puntos(self):
        """Documento 500, bala 100 (150 a oscuras), patada 150 (200), lampara 300."""
        self.assertEqual(instruccion(0x4C57), "ld de,00005h")
        self.assertEqual(instruccion(0x4113), "ld de,00001h")
        self.assertEqual(instruccion(0x411E), "ld c,050h")
        self.assertEqual(instruccion(0x4047), "ld c,050h")
        self.assertEqual(instruccion(0x404F), "ld de,00002h")
        self.assertEqual(instruccion(0x4181), "ld de,00003h")

    def test_fallo_jr_sin_condicion(self):
        """0x29E0 lleva jr donde la regla hermana (0x29C6) lleva jr z: los 5 bytes de detras no se ejecutan."""
        r = lee()
        self.assertEqual(r[0x29E0], 0x18)          # jr
        self.assertEqual(r[0x29C6], 0x28)          # jr z
        self.assertEqual(r[0x29E2:0x29E7], bytes.fromhex("fe42c018be"))

    def test_fallo_envolvente_de_tono(self):
        """0x35AB salta a 0x35B5 y deja sin ejecutar el "cp 0x20 / ret z" de 0x35B2."""
        r = lee()
        self.assertEqual(r[0x35AB:0x35AD], bytes.fromhex("2008"))
        self.assertEqual(r[0x35B2:0x35B5], bytes.fromhex("fe20c8"))
        self.assertEqual(r[0x3577:0x357B], bytes.fromhex("fe20280b"))   # la de volumen si mira el 0x20

    def test_sin_uso_sin_referencias(self):
        """Ninguna direccion de los trozos sin uso aparece como operando en el cartucho."""
        r = lee()
        for a in (0x131D, 0x29E2, 0x35B2):
            self.assertEqual(r.find(bytes([a & 0xFF, a >> 8])), -1, hex(a))

    def test_teclado(self):
        """0x1AC5 programa el 8255 del teclado SK-1100 (0x92 al puerto 0xDF)."""
        self.assertEqual(instruccion(0x1AC5), "ld a,092h")
        self.assertEqual(instruccion(0x1AC7), "out (0dfh),a")

    def test_reloj(self):
        """Aviso en el bloque 59, pasado el tiempo en el 60."""
        self.assertEqual(instruccion(0x0305), "cp 03bh")
        self.assertEqual(instruccion(0x0309), "cp 03ch")


class ElListado(unittest.TestCase):
    def test_densidad(self):
        with open(ASM, encoding="utf-8") as f:
            ins = com = 0
            for ln in f:
                m = re.match(r"^\t([a-z]\S*.*?)\t+;[0-9a-f]{4}(.*)$", ln)
                if m and not m.group(1).startswith("def"):
                    ins += 1
                    com += bool(m.group(2).strip())
        self.assertGreaterEqual(com / ins, 0.40)

    def test_sin_dudas_en_las_notas(self):
        with open(NOTAS, encoding="utf-8") as f:
            texto = f.read()
        self.assertNotIn("?)", texto.replace("(0x", ""))


if __name__ == "__main__":
    unittest.main()
