#!/usr/bin/env python3
"""La musica y los efectos EJECUTANDO el motor de sonido de la ROM.

Cada pieza se pide como en el juego: `calla_todo` (0x3750), la orden en 0xC2EF y
`sonido_cuadro` (0x31B4) una vez por cuadro, que es lo que hace la interrupcion
(0x03EE) a 60 por segundo. Lo que el motor escribe en el puerto 0x7F se apunta
cuadro a cuadro y se toca con un SN76489 emulado: tres canales de onda cuadrada
y uno de ruido (registro de 15 bits), reloj de 3,579545 MHz.

No se publica nada: los MP3 salen en la maquina de cada cual, con su ROM.

Uso:  musica.py lista | mp3 0x81 f.mp3 | todas <directorio>
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z80run  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM = os.path.join(RAIZ, "elevator_sg.sg")
RELOJ = 3579545
MUESTRAS = 44100
CUADRO = 60

# (orden, fichero, que es). La 0x88 es la misma que la 0x87.
PIEZAS = [
    (0x81, "81_partida.mp3", "la musica de la partida"),
    (0x82, "82_muerte.mp3", "la muerte del agente"),
    (0x83, "83_azotea.mp3", "la entrada en la azotea"),
    (0x84, "84_game_over.mp3", "GAME OVER"),
    (0x85, "85_aviso_tiempo.mp3", "el aviso de tiempo"),
    (0x86, "86_puerta.mp3", "la puerta"),
    (0x87, "87_disparo.mp3", "el disparo"),
    (0x89, "89_bala_choca.mp3", "la bala choca"),
    (0x8A, "8A_impacto.mp3", "el impacto"),
    (0x8B, "8B_salto.mp3", "el salto"),
    (0x8C, "8C_golpe.mp3", "el golpe"),
    (0x8D, "8D_pasos.mp3", "los pasos"),
    (0x8E, "8E_cae_hueco.mp3", "el agente cae por el hueco"),
    (0x8F, "8F_fin_tiempo.mp3", "pasado el tiempo"),
    (0x90, "90_ascensor.mp3", "el ascensor"),
    (0x91, "91_titulo.mp3", "el titulo"),
    (0x92, "92_escalera_sube.mp3", "la escalera de subida"),
    (0x93, "93_escalera_baja.mp3", "la escalera de bajada"),
    (0x94, "94_agente_aplastado.mp3", "el agente aplastado"),
    (0x95, "95_enemigo_aplastado.mp3", "un enemigo aplastado"),
    (0x96, "96_enemigo_muere.mp3", "un enemigo muere"),
    (0x97, "97_lampara_cae.mp3", "la lampara a media caida"),
    (0x98, "98_lampara_suelo.mp3", "la lampara llega al suelo"),
    (0x99, "99_documento.mp3", "el documento"),
    (0x9A, "9A_bonificacion.mp3", "la bonificacion"),
    (0x9B, "9B_vuelta_puertas.mp3", "de vuelta a las puertas"),
    (0x9C, "9C_llegada_puerta.mp3", "la llegada a la puerta"),
    (0x9D, "9D_coche.mp3", "el coche"),
]


class MaquinaSG(z80run.Maquina):
    """Solo interesa el puerto 0x7F (el SN76489): se apunta todo lo que llega."""
    def __init__(self):
        super().__init__()
        self.sn = []

    def escribe(self, p, v):
        if p & 0xFF == 0x7F:
            self.sn.append(v & 0xFF)

    def lee(self, p):
        return 0xFF


def registros(orden, max_s=120):
    """Lista, cuadro a cuadro, de los bytes que el motor manda al SN76489."""
    z = z80run.Z80()
    z.maq = MaquinaSG()
    z.carga(open(ROM, "rb").read(), 0)
    z.sp = 0xC3F0
    z.corre(0x3750)                               # calla_todo
    z.mem[0xC2EF] = orden
    cuadros = []
    vistos = {}
    fin = None
    for _ in range(max_s * CUADRO):
        z.maq.sn = []
        z.sp = 0xC3F0
        z.corre(0x31B4)                           # sonido_cuadro
        cuadros.append(z.maq.sn)
        vivos = any(z.mem[0xC2F1 + 0x1C * k] & 0x80 for k in range(5))
        if not vivos and len(cuadros) > 2:
            break
        # Las que dan vueltas: el estado ENTERO del motor (0xC2EF-0xC37C) se repite.
        # Se deja la primera vuelta completa y otra mas, y se corta.
        estado = bytes(z.mem[0xC2EF:0xC37D])
        if fin is None and estado in vistos:
            fin = len(cuadros) + (len(cuadros) - vistos[estado])
        vistos.setdefault(estado, len(cuadros))
        if fin is not None and len(cuadros) >= fin:
            break
    return cuadros


def toca(cuadros):
    """El SN76489: periodos de 10 bits, atenuacion de 2 dB por paso, ruido de 15 bits."""
    per = [0x3FF, 0x3FF, 0x3FF, 0x10]
    vol = [15, 15, 15, 15]
    latch = 0
    nruido = 0
    tabla = [10 ** (-0.1 * i) if i < 15 else 0.0 for i in range(16)]
    fase = [0.0, 0.0, 0.0]
    lfsr = 0x4000
    resto = 0.0
    out = []
    n = MUESTRAS // CUADRO
    t = np.arange(1, n + 1)
    for escritos in cuadros:
        for b in escritos:
            if b & 0x80:
                latch = (b >> 4) & 7
                c, esvol = latch >> 1, latch & 1
                if esvol:
                    vol[c] = b & 15
                elif c == 3:
                    nruido = b & 7
                    lfsr = 0x4000
                else:
                    per[c] = (per[c] & 0x3F0) | (b & 15)
            else:
                c, esvol = latch >> 1, latch & 1
                if not esvol and c < 3:
                    per[c] = (per[c] & 15) | ((b & 0x3F) << 4)
        buf = np.zeros(n)
        for c in range(3):
            if per[c] > 1 and vol[c] < 15:
                f = RELOJ / (32.0 * per[c])          # la onda cambia cada `per` ciclos de RELOJ/16
                ph = fase[c] + t * f / MUESTRAS
                buf += np.where((ph % 1.0) < 0.5, 1.0, -1.0) * tabla[vol[c]]
                fase[c] = ph[-1] % 1.0
        pr = [0x10, 0x20, 0x40, per[2]][nruido & 3] or 1
        desplaz = RELOJ / 16.0 / pr / CUADRO + resto
        k = int(desplaz)
        resto = desplaz - k
        bits = np.empty(max(k, 1))
        for i in range(max(k, 1)):
            if k:
                fb = ((lfsr ^ (lfsr >> 1)) & 1) if nruido & 4 else (lfsr & 1)
                lfsr = (lfsr >> 1) | (fb << 14)
            bits[i] = 1.0 if lfsr & 1 else -1.0
        if vol[3] < 15:
            idx = (np.arange(n) * len(bits) // n)
            buf += bits[idx] * tabla[vol[3]]
        out.append(buf)
    a = np.concatenate(out) if out else np.zeros(1)
    return (a / 4.0 * 32000).astype(np.int16)


def mp3(orden, ruta):
    import lameenc
    pcm = toca(registros(orden))
    enc = lameenc.Encoder()
    enc.set_bit_rate(128)
    enc.set_in_sample_rate(MUESTRAS)
    enc.set_channels(1)
    enc.set_quality(2)
    datos = enc.encode(pcm.tobytes()) + enc.flush()
    open(ruta, "wb").write(datos)
    return len(pcm) / MUESTRAS


def main():
    if sys.argv[1] == "lista":
        for o, f, q in PIEZAS:
            print("0x%02X %-26s %s" % (o, f, q))
    elif sys.argv[1] == "mp3":
        print("%.1f s" % mp3(int(sys.argv[2], 0), sys.argv[3]))
    elif sys.argv[1] == "todas":
        os.makedirs(sys.argv[2], exist_ok=True)
        for o, f, q in PIEZAS:
            s = mp3(o, os.path.join(sys.argv[2], f))
            print("0x%02X %-26s %5.1f s  %s" % (o, f, s, q))


if __name__ == "__main__":
    main()
