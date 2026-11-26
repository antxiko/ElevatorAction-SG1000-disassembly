; ==========================================================================
; Elevator Action (SG-1000) - cartucho de 32 KB en 0x0000
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00000


; ======================================================================
; CODIGO 0x0000..0x0009  (9 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Arranque  =====
; ----------------------------------------------------------------------
inicio:		; Arranque: sin interrupciones, pila y modo 1
	di			;0000   ; sin interrupciones mientras se monta todo
	ld sp,0c400h		;0001   ; la pila baja desde 0xC400 (la RAM del SG-1000 va de 0xC000 a 0xC3FF)
	im 1		;0004   ; interrupcion en modo 1: el VDP salta a 0x0038
	jp arranque		;0006

; ----------------------------------------------------------------------
; DATOS relleno_0009: Relleno con 0xFF hasta la interrupcion
;   0x0009..0x0038  (47 bytes)
DATA_relleno_0009:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0009  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0019  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0029  ...............

; ======================================================================
; CODIGO 0x0038..0x003b  (3 bytes)
; ======================================================================


interrupcion:		; Interrupcion del VDP (im 1): todo el trabajo esta en 0x0315
	jp int_cuadro		;0038

; ----------------------------------------------------------------------
; DATOS relleno_003B: Relleno con 0xFF hasta la NMI
;   0x003b..0x0066  (43 bytes)
DATA_relleno_003B:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 003b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 004b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 005b  ...........

; ======================================================================
; CODIGO 0x0066..0x015f  (249 bytes)
; ======================================================================


pausa:		; NMI: el boton de pausa del SG-1000 (0x194F)
	jp nmi_pausa		;0066
arranque:		; RAM a cero, ronda 1 y al titulo
	ld hl,0c000h		;0069   ; los 1 KB de RAM...
	ld de,0c001h		;006c   ; ...con LDIR desde el primer byte...
	ld bc,003ffh		;006f   ; ...1.023 bytes mas
	ld (hl),l			;0072   ; ...a cero (L vale 0)
	ldir		;0073
	ld hl,0c00ah		;0075   ; 0xC00A = 1: el record de partida es 10.000
	ld (hl),001h		;0078   ; (0xC008-0xC00A en BCD: 01 00 00)
partida_nueva:		; Titulo, demostracion y partida; vuelve aqui al acabar
	ld hl,0c004h		;007a   ; 0xC004 bit 7: modo titulo/demostracion
	set 7,(hl)		;007d   ; (la interrupcion no mueve la partida)
	call pantalla_titulo		;007f   ; pantalla apagada, VRAM borrada y los graficos del titulo
	call mira_teclado		;0082   ; hay teclado SK-1100?
	call pantalla_con_int		;0085   ; enciende la pantalla
	call calla_todo		;0088   ; calla el sonido
	call titulo		;008b   ; el titulo: vuelve cuando se pulsa para jugar
ronda_nueva:		; Elige uno de los 15 edificios y lo monta
	di			;008e
	ld hl,0c02eh		;008f   ; 0xC02E: la ronda, de 0 en adelante
	ld a,(hl)			;0092   ; la ronda
	cp 008h		;0093   ; de la octava ronda en adelante...
	jr c,L_0099		;0095
	ld a,007h		;0097   ; ...se queda en la banda de la septima
L_0099:
	and 007h		;0099   ; de 0 a 7
	ld e,a			;009b   ; como indice...
	ld d,000h		;009c
	ld hl,00187h		;009e   ; 0x0187: el primer edificio de la banda (0, 3, 6, 9, 12, 12, 12, 12)
	add hl,de			;00a1   ; ...en la tabla de 8 bytes
	ld e,(hl)			;00a2   ; E = el primer edificio de la banda
	ld a,r		;00a3   ; y se sortea uno de los tres siguientes: R and 3, con el 3 pasado a 0
	and 003h		;00a5   ; 0, 1, 2 o 3...
	cp 003h		;00a7
	jr nz,L_00AC		;00a9   ; ...y el 3 pasa a ser 0: el 0 sale el doble
	sub a			;00ab
L_00AC:
	add a,e			;00ac
	ld (0c031h),a		;00ad   ; 0xC031: el edificio de esta ronda (0-14)
	call datos_edificio		;00b0   ; copia sus 16 bytes de 0x058C a 0xC038
	call lamparas_enteras		;00b3   ; todas las lamparas encendidas
vida_nueva:		; Monta la pantalla del edificio y deja al agente arriba
	call monta_ascensores		;00b6   ; los 11 ascensores en su sitio
	call pantalla_apagada		;00b9   ; pantalla apagada mientras se monta
	call pausa_larga		;00bc   ; una pausa
	call graficos_partida		;00bf   ; patrones y colores de la partida
	call marcador		;00c2   ; rotulos y marcador en las dos tablas
	call borra_actores		;00c5   ; los 13 actores a cero
	ld a,(0c099h)		;00c8   ; 0xC099: el agente acaba de perder una vida?
	and a			;00cb   ; perdio una vida: no hay entrada
	jr nz,L_00D7		;00cc
	ld a,(0c02eh)		;00ce   ; ...o no es la primera ronda...
	and a			;00d1   ; a partir de la segunda ronda tampoco
	jr nz,L_00D7		;00d2
	call entrada_azotea		;00d4   ; ...entonces aparece en la azotea
L_00D7:
	call mueve_ascensores		;00d7   ; los ascensores, su recorrido y sus dibujos
	call dibuja_ascensores		;00da   ; y pintados
	call puertas_en_vista		;00dd   ; las puertas rojas que se ven
	call lamparas_en_vista		;00e0   ; las lamparas rotas que se ven
	call redibuja		;00e3   ; el edificio en la tabla que se dibuja
	ld hl,0c055h		;00e6   ; al primer cuadro, cambiar de tabla de nombres
	set 7,(hl)		;00e9   ; bit 7: en el proximo cuadro la interrupcion cambia de tabla
	ld hl,0c053h		;00eb   ; y que la interrupcion trabaje
	ld (hl),0ffh		;00ee
	ei			;00f0   ; interrupciones en marcha
	call pantalla_con_int		;00f1   ; pantalla encendida
a_jugar:		; Bucle de la partida: un cuadro por vuelta
	ld hl,0c004h		;00f4   ; fuera del modo titulo
	res 7,(hl)		;00f7   ; bit 7 a cero: la interrupcion mueve la partida
	ld hl,0c17ch		;00f9   ; 0xC17C: el estado del agente (actor 7)...
	ld (hl),001h		;00fc   ; ...1: el agente
bucle_juego:		; Un cuadro: enemigos nuevos, los 13 actores, ascensores, vista, marcador
	call fin_cuadro		;00fe   ; espera a que la interrupcion haya hecho su parte
	call saca_enemigos		;0101   ; saca enemigos por las puertas
	ld hl,0c09ah		;0104   ; 0xC09A bit 7: en este cuadro nadie ha parado aun un ascensor
	res 7,(hl)		;0107   ; (lo pone 0x3132)
	ld b,00dh		;0109   ; 13 actores de 28 bytes desde 0xC0A0...
	ld ix,0c0a0h		;010b
	ld iy,0c20ch		;010f   ; ...y su hueco en la copia de los atributos de sprites, desde 0xC20C
L_0113:
	push bc			;0113   ; B: los actores que quedan
	ld a,(ix+018h)		;0114   ; el estado del actor (bit 7 = vivo)
	and 07fh		;0117   ; sin el bit de vivo
	ld de,0015fh		;0119   ; la tabla de 20 estados de 0x015F
	call lee_puntero		;011c
	ld de,actor_hecho		;011f   ; al acabar el estado se vuelve a 0x012E
	push de			;0122   ; la vuelta del estado
	jp (hl)			;0123   ; al estado
lee_puntero:		; HL = la palabra de la tabla DE en la posicion A
	add a,a			;0124   ; cada entrada son dos bytes
	ld l,a			;0125   ; L = A * 2
	ld h,000h		;0126
	add hl,de			;0128   ; HL = la tabla + A * 2
	ld e,(hl)			;0129
	inc hl			;012a
	ld d,(hl)			;012b   ; DE = la palabra
	ex de,hl			;012c   ; en HL
	ret			;012d
actor_hecho:		; Tras su estado: anima y mueve el sprite del actor vivo
	bit 7,(ix+018h)		;012e   ; vivo?
	jr z,L_013A		;0132   ; no: sin animar ni mover
	call anima_actor		;0134   ; la animacion
	call mueve_actor		;0137   ; y la posicion en los sprites
L_013A:
	pop bc			;013a   ; los actores que quedan
	ld a,b			;013b   ; A = cual es (13 a 1)
	call siguiente_actor		;013c   ; al siguiente actor y su hueco de sprites
	djnz L_0113		;013f   ; los 13
	call baja_vista		;0141   ; la vista baja tras la caida del agente
	call mueve_ascensores		;0144   ; mueve los ascensores
	call sigue_vista		;0147   ; la vista sigue al agente
	call dibuja_ascensores		;014a   ; redibuja los ascensores que se ven
	call puertas_en_vista		;014d   ; las puertas rojas que se ven
	call lamparas_en_vista		;0150   ; las lamparas rotas
	call redibuja		;0153   ; el edificio, si ha cambiado
	call espera_pausa		;0156   ; en pausa, espera aqui
	call alarma_tiempo		;0159   ; la alarma de tiempo
	jp bucle_juego		;015c   ; otro cuadro

; ----------------------------------------------------------------------
; DATOS estados_actor: Los 20 estados de un actor (0x0119): 0 libre, 1-9 el
;   agente y sus disparos, 10-18 los enemigos
;   0x015f..0x0187  (40 bytes)
DATA_estados_actor:
	defb 066h,01dh,067h,01dh,06dh,01eh,0e3h,01fh,072h,020h,0e3h,01fh,06dh,01eh,0e3h,01fh	; 015f  f.g.m...r ..m...
	defb 066h,01dh,067h,01dh,0abh,020h,0b7h,020h,0c3h,020h,0cfh,020h,0dbh,020h,0e7h,020h	; 016f  f.g.. . . . . . 
	defb 0f3h,020h,0ffh,020h,00bh,021h,066h,01dh	; 017f  . . .!f.

; ----------------------------------------------------------------------
; DATOS primer_edificio: Primer edificio de la banda de cada ronda (0x009E);
;   se le suma un sorteo de 0 a 2
;   0x0187..0x018f  (8 bytes)
DATA_primer_edificio:
	defb 000h,003h,006h,009h,00ch,00ch,00ch,00ch	; 0187  ........

; ======================================================================
; CODIGO 0x018f..0x023b  (172 bytes)
; ======================================================================


saca_enemigos:		; Sube el contador de cada uno de los 4 huecos de enemigo y saca uno cuando toca
	xor a			;018f   ; 0xC08C: el hueco que se mira, de 0 a 3
	ld (0c08ch),a		;0190   ; el primer hueco
	ld ix,0c180h		;0193   ; los 4 enemigos, en los actores 8-11
L_0197:
	ld a,(ix+018h)		;0197   ; el hueco esta ocupado?
	and a			;019a
	jr nz,L_01DA		;019b   ; ocupado: al siguiente
	ld a,(0c08ch)		;019d   ; el numero del hueco
	ld d,a			;01a0
	ld a,(0c09bh)		;01a1   ; 0xC09B sube cada cuadro: sus dos bits altos dicen que hueco puede salir
	rlca			;01a4   ; los dos bits altos...
	rlca			;01a5
	and 003h		;01a6   ; ...a los bajos: 0-3
	cp d			;01a8   ; le toca a este hueco?
	jr nz,L_01DA		;01a9
	ld a,(0c049h)		;01ab   ; pasado el tiempo (0xC049 bit 7) salen sin esperar
	and 080h		;01ae   ; bit 7: pasado el tiempo
	jr nz,L_01CD		;01b0
	ld d,03ch		;01b2   ; la espera normal: 60 cuadros...
	ld a,(0c170h)		;01b4   ; ...pero con el agente en una cabina (0xC170 = 0x41) solo 15
	cp 041h		;01b7
	jr nz,L_01BD		;01b9   ; si no, 60
	ld d,00fh		;01bb
L_01BD:
	ld a,r		;01bd   ; mas un sorteo de 0 a 15
	and 00fh		;01bf
	add a,d			;01c1
	ld d,a			;01c2   ; D: la espera de este hueco
	ld a,(ix+01bh)		;01c3   ; el contador del hueco
	inc a			;01c6   ; un cuadro mas
	ld (ix+01bh),a		;01c7
	cp d			;01ca   ; aun no
	jr c,L_01DA		;01cb
L_01CD:
	call elige_enemigo		;01cd   ; que enemigo sale
	ld a,(ix+018h)		;01d0   ; la ronda no saca nada en este hueco (estado 0)
	and a			;01d3
	jr z,L_01DA		;01d4   ; nada
	call elige_puerta		;01d6   ; por que puerta
	ret			;01d9   ; un enemigo por cuadro como mucho
L_01DA:
	ld de,0001ch		;01da   ; al siguiente hueco
	add ix,de		;01dd   ; 28 bytes
	ld a,(0c08ch)		;01df
	inc a			;01e2
	ld (0c08ch),a		;01e3   ; el hueco siguiente
	cp 004h		;01e6   ; los cuatro
	jr nz,L_0197		;01e8
	ret			;01ea
alarma_tiempo:		; A los 59 bloques de 256 cuadros pide la musica de prisa (0x85, o 0x8F si ya ha pasado)
	ld a,(0c007h)		;01eb   ; 0xC007 bit 0: lo pone el reloj (0x030F)
	bit 0,a		;01ee
	ret z			;01f0   ; sin aviso pendiente
	and 0feh		;01f1   ; el aviso se consume
	ld (0c007h),a		;01f3
	ld a,(0c049h)		;01f6   ; el bloque...
	and 07fh		;01f9   ; ...sin el bit 7
	cp 03bh		;01fb   ; antes del bloque 59 nada
	ret c			;01fd
	ld a,(0c2efh)		;01fe   ; si ya suena 0x82 no se cambia
	cp 082h		;0201
	jr z,L_0214		;0203   ; la muerte del agente no se corta
	ld a,085h		;0205   ; la musica de aviso...
	ld hl,0c049h		;0207
	bit 7,(hl)		;020a   ; ya ha pasado el tiempo?
	jr z,L_0210		;020c
	ld a,08fh		;020e   ; ...o la de pasado el tiempo
L_0210:
	ld de,0c2efh		;0210   ; 0xC2EF: la peticion al motor de sonido
	ld (de),a			;0213   ; la peticion
L_0214:
	ret			;0214
elige_enemigo:		; El estado del enemigo nuevo segun la ronda (0x023B, cuatro por ronda y hueco)
	ld a,(0c049h)		;0215   ; pasado el tiempo, la fila 5
	and 080h		;0218   ; bit 7 de 0xC049
	jr nz,L_0227		;021a   ; pasado el tiempo: los de la fila 5
	ld a,(0c02eh)		;021c   ; la ronda, hasta la 4...
	cp 005h		;021f   ; a partir de la quinta ronda...
	jr c,L_0229		;0221
	ld a,004h		;0223   ; ...siempre la fila 4
	jr L_0229		;0225
L_0227:
	ld a,005h		;0227   ; fila 5: los de pasado el tiempo
L_0229:
	add a,a			;0229   ; cuatro bytes por fila, uno por hueco
	add a,a			;022a   ; por 4
	ld hl,0c08ch		;022b   ; mas el hueco (0xC08C)
	add a,(hl)			;022e
	ld e,a			;022f
	ld d,000h		;0230
	ld hl,0023bh		;0232   ; la tabla 0x023B
	add hl,de			;0235
	ld a,(hl)			;0236   ; el estado del enemigo nuevo (0: ninguno)
	ld (ix+018h),a		;0237   ; a su actor
	ret			;023a

; ----------------------------------------------------------------------
; DATOS enemigo_por_ronda: Estado del enemigo nuevo: 6 filas (rondas 0-4 y
;   pasado el tiempo) x 4 huecos
;   0x023b..0x0253  (24 bytes)
DATA_enemigo_por_ronda:
	defb 00ah,00eh,00bh,000h,00eh,00bh,00ch,000h,00bh,00ch,00dh,000h,00ch,00dh,010h,000h	; 023b  ................
	defb 00dh,010h,011h,000h,00dh,010h,011h,012h	; 024b  ........

; ======================================================================
; CODIGO 0x0253..0x027d  (42 bytes)
; ======================================================================


elige_puerta:		; La puerta por la que sale el enemigo, segun la planta que se ve (0x027D) y un sorteo de 0-1
	ld a,(0c030h)		;0253   ; la vista: las plantas van de 6 en 6 pixeles desde la 13
	sub 00dh		;0256   ; la vista desde 0x0D
	ld b,000h		;0258   ; B = la planta
	jr c,L_0262		;025a   ; por encima: la planta 0
L_025C:
	sub 006h		;025c   ; cuantas veces 6
	inc b			;025e
	jr nc,L_025C		;025f
	dec b			;0261   ; una de mas
L_0262:
	ld a,b			;0262   ; cuatro puertas por planta y hueco
	add a,a			;0263   ; por 4: la fila de la tabla
	add a,a			;0264
	ld e,a			;0265
	ld d,000h		;0266
	ld hl,0c08ch		;0268   ; mas el hueco
	ld l,(hl)			;026b
	ld h,000h		;026c
	add hl,de			;026e
	ld de,0027dh		;026f   ; en la tabla 0x027D
	add hl,de			;0272
	ld d,(hl)			;0273   ; D = la puerta
	ld a,r		;0274   ; un sorteo de 0 o 1
	and 001h		;0276
	add a,d			;0278   ; la puerta o la siguiente
	ld (0c090h),a		;0279   ; 0xC090: la puerta elegida
	ret			;027c

; ----------------------------------------------------------------------
; DATOS puerta_por_planta: Puertas candidatas para cada hueco, 4 por planta
;   visible (0x0253)
;   0x027d..0x02f5  (120 bytes)
DATA_puerta_por_planta:
	defb 001h,004h,006h,005h,006h,008h,002h,00bh,004h,003h,000h,008h,000h,007h,009h,00ah	; 027d  ................
	defb 003h,005h,008h,00ah,001h,009h,00ah,005h,000h,006h,004h,008h,002h,004h,00bh,009h	; 028d  ................
	defb 000h,007h,004h,00ah,007h,002h,005h,009h,002h,00bh,009h,008h,008h,005h,007h,004h	; 029d  ................
	defb 005h,000h,008h,00ch,008h,006h,00ch,00dh,007h,001h,00ch,009h,000h,006h,005h,00ah	; 02ad  ................
	defb 00bh,007h,005h,00dh,000h,005h,008h,00ch,008h,005h,00ah,00dh,00ah,007h,005h,006h	; 02bd  ................
	defb 004h,008h,002h,007h,000h,004h,007h,00bh,008h,009h,000h,005h,000h,006h,007h,006h	; 02cd  ................
	defb 002h,000h,001h,003h,002h,004h,003h,005h,003h,002h,005h,004h,004h,003h,005h,002h	; 02dd  ................
	defb 005h,004h,002h,003h,001h,002h,003h,002h	; 02ed  ........

; ======================================================================
; CODIGO 0x02f5..0x0410  (283 bytes)
; ======================================================================


reloj:		; Cuenta bloques de 256 cuadros en 0xC049; a 59 avisa, a 60 pone el bit 7 (pasado el tiempo)
	ld hl,0c049h		;02f5   ; ya ha pasado el tiempo: nada
	bit 7,(hl)		;02f8   ; bit 7 de 0xC049
	ret nz			;02fa
	inc hl			;02fb   ; 0xC04A: los cuadros
	inc (hl)			;02fc   ; un cuadro mas
	ret nz			;02fd   ; hasta 256
	dec hl			;02fe   ; el bloque
	ld a,(hl)			;02ff
	inc a			;0300   ; uno mas
	ld (hl),a			;0301
	ld a,(hl)			;0302   ; 0xC049: los bloques de 256 cuadros (unos 4 s y cuarto)
	and 07fh		;0303   ; sin el bit 7
	cp 03bh		;0305   ; al bloque 59...
	jr z,L_030F		;0307
	cp 03ch		;0309   ; ...y al 60 se acaba el tiempo
	ret c			;030b   ; antes del 60 nada
	set 7,(hl)		;030c   ; bit 7: pasado el tiempo
	ret			;030e
L_030F:
	ld hl,0c007h		;030f   ; el aviso: lo recoge 0x01EB
	set 0,(hl)		;0312   ; bit 0 de 0xC007
	ret			;0314
int_cuadro:		; La interrupcion: registros alternativos, VDP, sprites, mandos, contadores y sonido
	exx			;0315   ; guarda los registros en los alternativos: el resto del programa no los usa
	ex af,af'			;0316
	push ix		;0317   ; y guarda IX e IY en la pila
	push iy		;0319
	call estado_vdp		;031b   ; lee el estado del VDP (y asi baja la peticion)
	ld a,(0c003h)		;031e   ; 0xC003: cuadros desde el ultimo, hasta 15
	inc a			;0321   ; uno mas...
	cp 00fh		;0322   ; ...hasta 15 (el antirrebote de la pausa)
	jr c,L_0328		;0324
	ld a,00fh		;0326
L_0328:
	ld (0c003h),a		;0328   ; guarda
	ld a,(0c002h)		;032b   ; 0xC002: en pausa no se hace nada
	and a			;032e
	jp nz,L_03F1		;032f   ; en pausa solo el aviso de 0xC04C
	ld a,(0c053h)		;0332   ; 0xC053: el bucle de la partida ya ha acabado su cuadro?
	and a			;0335
	jp z,L_03EE		;0336   ; si no, solo el sonido
	call sprites_a_vram		;0339   ; los atributos de sprites a la VRAM, girando el orden
	ld a,(0c005h)		;033c   ; 0xC005 bit 0: en la demostracion...
	and 001h		;033f
	call z,marcador_cifras		;0341   ; ...no se pintan las cifras del marcador
	ld hl,0c055h		;0344   ; 0xC055 bit 7: cambiar de tabla de nombres
	bit 7,(hl)		;0347
	jr z,L_036E		;0349   ; no hay que cambiar
	ld a,(0c001h)		;034b   ; 0xC001: la tabla en la que se ha dibujado (0x38 o 0x3C)
	and a			;034e
	jr z,L_036E		;034f   ; aun sin tabla
	rrca			;0351   ; registro 2 del VDP = direccion / 0x400
	rrca			;0352
	and 00fh		;0353   ; 0x38 -> 0x0E, 0x3C -> 0x0F
	ld b,a			;0355
	ld c,002h		;0356   ; registro 2
	call registro_vdp		;0358   ; la tabla nueva se ve
	ld b,038h		;035b   ; y la proxima se dibuja en la otra
	ld a,(0c001h)		;035d
	cp 038h		;0360   ; era la 0x3800?
	jr nz,L_0366		;0362
	ld b,03ch		;0364   ; la proxima en 0x3C00
L_0366:
	ld a,b			;0366
	ld (0c001h),a		;0367   ; 0xC001: donde se dibuja la proxima vez
	sub a			;036a
	ld (0c055h),a		;036b   ; 0xC055 a cero: cambio hecho
L_036E:
	ld hl,0c096h		;036e   ; 0xC096: la planta a oscuras (bit 7 apagar, bit 0 contando)
	bit 7,(hl)		;0371   ; bit 7: hay que apagar
	jr nz,L_0385		;0373
	bit 0,(hl)		;0375   ; bit 0: a oscuras, contando
	jr z,L_038E		;0377
	ld hl,0c097h		;0379   ; 0xC097: la cuenta (empieza en 0: 256 cuadros)
	dec (hl)			;037c
	jr nz,L_038E		;037d   ; aun a oscuras
	call enciende_luces		;037f   ; se acabo: luz otra vez
	sub a			;0382   ; 0xC096 = 0
	jr L_038A		;0383
L_0385:
	call apaga_luces		;0385   ; se apaga la luz
	ld a,001h		;0388   ; 0xC096 = 1: contando
L_038A:
	ld hl,0c096h		;038a
	ld (hl),a			;038d   ; guarda
L_038E:
	call lee_mandos		;038e   ; los mandos
	cpl			;0391   ; a nivel alto: un bit puesto por direccion pulsada
	ld c,a			;0392
	and 003h		;0393   ; arriba y abajo a la vez...
	cp 003h		;0395
	jr z,L_03A0		;0397   ; las dos a la vez: nada
	ld a,c			;0399
	and 00ch		;039a   ; ...o izquierda y derecha a la vez: nada
	cp 00ch		;039c
	jr nz,L_03A2		;039e   ; bien
L_03A0:
	xor a			;03a0   ; C = 0: sin direcciones
	ld c,a			;03a1
L_03A2:
	ld a,(0c04fh)		;03a2   ; 0xC050: los mandos del cuadro anterior
	ld (0c050h),a		;03a5
	ld a,c			;03a8   ; los de este cuadro
	ld (0c04fh),a		;03a9   ; 0xC04F: los de este
	ld b,00dh		;03ac   ; 13 actores
	ld ix,0c0a0h		;03ae
	ld de,0001ch		;03b2
L_03B5:
	bit 7,(ix+018h)		;03b5
	jr z,L_03C4		;03b9   ; libre
	bit 7,(ix+008h)		;03bb   ; animando? (bit 7 de (ix+8))
	jr z,L_03C4		;03bf
	inc (ix+009h)		;03c1   ; (ix+9) un cuadro mas
L_03C4:
	add ix,de		;03c4
	djnz L_03B5		;03c6   ; los 13
	ld hl,0c261h		;03c8   ; baja la espera de los 11 ascensores
	ld b,00bh		;03cb   ; 11 ascensores...
	ld de,0000dh		;03cd   ; ...de 13 bytes
L_03D0:
	ld a,(hl)			;03d0   ; (ix+1): su espera
	and a			;03d1
	jr z,L_03D5		;03d2   ; ya a cero
	dec (hl)			;03d4   ; un cuadro menos
L_03D5:
	add hl,de			;03d5
	djnz L_03D0		;03d6   ; los 11
	call reloj		;03d8   ; el reloj de la ronda
	ld a,(0c09bh)		;03db   ; 0xC09B: el turno de los huecos de enemigo...
	inc a			;03de   ; el siguiente
	and a			;03df
	jr nz,L_03E7		;03e0   ; a cero da la vuelta...
	ld a,r		;03e2   ; ...0-3 al azar
	rra			;03e4
	and 003h		;03e5   ; (R / 2) and 3
L_03E7:
	ld (0c09bh),a		;03e7
	xor a			;03ea   ; cuadro hecho: el bucle puede seguir
	ld (0c053h),a		;03eb   ; 0xC053 = 0: el bucle puede seguir
L_03EE:
	call sonido_cuadro		;03ee   ; el motor de sonido, en todos los cuadros
L_03F1:
	ld a,0ffh		;03f1   ; 0xC04C: la interrupcion ha pasado
	ld (0c04ch),a		;03f3   ; (lo espera 0x1AD7)
	ex af,af'			;03f6   ; recupera los registros
	exx			;03f7
	pop iy		;03f8
	pop ix		;03fa
	ei			;03fc   ; sale con ei / ret (no reti: en el SG-1000 da igual)
	ret			;03fd
siguiente_actor:		; IX al actor siguiente y IY a su hueco de sprites (4 u 8 bytes, tabla 0x0410)
	ld de,0001ch		;03fe   ; el actor siguiente: 28 bytes mas
	add ix,de		;0401
	ld l,a			;0403   ; A = el que acaba de moverse (13 a 1)
	ld h,000h		;0404
	ld de,00410h		;0406   ; la tabla 0x0410
	add hl,de			;0409
	ld e,(hl)			;040a   ; E = sus bytes de sprites
	ld d,000h		;040b
	add iy,de		;040d   ; IY al hueco siguiente
	ret			;040f

; ----------------------------------------------------------------------
; DATOS bytes_sprites: Bytes de sprites de cada actor segun B: 8 (dos sprites)
;   para los 7 ultimos, 4 para los 6 primeros
;   0x0410..0x041e  (14 bytes)
DATA_bytes_sprites:
	defb 008h,008h,008h,008h,008h,008h,008h,004h,004h,004h,004h,004h,004h,004h	; 0410  ..............

; ======================================================================
; CODIGO 0x041e..0x0536  (280 bytes)
; ======================================================================


mueve_actor:		; Suma la velocidad del actor a su posicion segun las direcciones de (ix+7)
	ld c,(ix+007h)		;041e   ; (ix+7): bit 3 derecha, bit 2 izquierda, bit 1 abajo, bit 0 arriba
	bit 3,c		;0421   ; derecha?
	jr z,L_0438		;0423
	call pos_x		;0425   ; X con decimales: (iy+1).(ix+2) + (ix+1).(ix+0)
	add hl,de			;0428   ; X + velocidad
	ld (ix+002h),l		;0429   ; la parte decimal
	ld (iy+001h),h		;042c   ; la entera, en el sprite
	bit 2,(ix+00dh)		;042f   ; con dos sprites, el segundo a la misma X
	jr z,L_0438		;0433
	ld (iy+005h),h		;0435   ; el segundo sprite, a la misma X
L_0438:
	bit 2,c		;0438   ; izquierda?
	jr z,L_0451		;043a
	call pos_x		;043c
	and a			;043f
	sbc hl,de		;0440   ; X - velocidad
	ld (ix+002h),l		;0442
	ld (iy+001h),h		;0445
	bit 2,(ix+00dh)		;0448
	jr z,L_0451		;044c
	ld (iy+005h),h		;044e
L_0451:
	bit 1,c		;0451   ; Y con decimales: (iy+0).(ix+5) + (ix+4).(ix+3)
	jr z,L_0471		;0453   ; abajo?
	call pos_y		;0455
	add hl,de			;0458   ; Y + velocidad
	ld (ix+005h),l		;0459
	ld a,h			;045c
	sub (iy+000h)		;045d   ; lo que avanza la parte entera
	ld b,a			;0460   ; cuanto se ha movido, para el segundo sprite
	ld (iy+000h),h		;0461   ; la Y nueva en el sprite
	bit 2,(ix+00dh)		;0464
	jr z,L_0471		;0468
	ld a,(iy+004h)		;046a   ; el segundo sprite...
	add a,b			;046d
	ld (iy+004h),a		;046e   ; ...se mueve lo mismo
L_0471:
	bit 0,c		;0471   ; arriba?
	ret z			;0473
	call pos_y		;0474
	and a			;0477
	sbc hl,de		;0478   ; Y - velocidad
	ld (ix+005h),l		;047a
	ld a,h			;047d   ; lo que avanza
	sub (iy+000h)		;047e
	ld b,a			;0481
	ld (iy+000h),h		;0482   ; la Y nueva
	bit 2,(ix+00dh)		;0485
	ret z			;0489
	ld a,(iy+004h)		;048a   ; el segundo sprite, lo mismo
	add a,b			;048d
	ld (iy+004h),a		;048e
	ret			;0491
pos_x:		; HL = X con decimales, DE = velocidad X
	ld h,(iy+001h)		;0492   ; H = la X del sprite
	ld l,(ix+002h)		;0495   ; L = sus decimales
	ld d,(ix+001h)		;0498   ; DE = la velocidad X (entera y decimal)
	ld e,(ix+000h)		;049b
	ret			;049e
pos_y:		; HL = Y con decimales, DE = velocidad Y
	ld h,(iy+000h)		;049f   ; H = la Y del sprite
	ld l,(ix+005h)		;04a2   ; L = sus decimales
	ld d,(ix+004h)		;04a5   ; DE = la velocidad Y
	ld e,(ix+003h)		;04a8
	ret			;04ab
monta_ascensores:		; Los 11 ascensores en 0xC260 (13 bytes cada uno) desde la tabla 0x0536
	ld ix,0c260h		;04ac   ; 0xC260-0xC2EE a cero
	ld hl,0c260h		;04b0   ; 143 bytes...
	ld de,0c261h		;04b3
	ld bc,0008eh		;04b6
	ld (hl),000h		;04b9
	ldir		;04bb   ; ...a cero
	ld hl,00536h		;04bd   ; tres bytes por ascensor: planta de arriba, de abajo y columna
	ld b,00bh		;04c0   ; 11 ascensores...
	ld de,0000dh		;04c2   ; ...de 13 bytes
L_04C5:
	ld a,(hl)			;04c5   ; la planta de arriba
	ld (ix+000h),a		;04c6   ; +0 planta actual y +4 la de arriba
	ld (ix+004h),a		;04c9
	inc hl			;04cc
	ld a,(hl)			;04cd   ; la de abajo
	ld (ix+005h),a		;04ce   ; +5 la de abajo
	inc hl			;04d1
	ld a,(hl)			;04d2   ; la columna
	ld (ix+006h),a		;04d3   ; +6 la columna
	ld (ix+007h),007h		;04d6   ; +7 la altura de la cabina (7 plantas)
	ld (ix+003h),005h		;04da   ; (ix+3) = 5: sube y esta arriba
	ld (ix+001h),080h		;04de   ; (ix+1) = 0x80: parado un rato
	inc hl			;04e2
	add ix,de		;04e3   ; el siguiente
	djnz L_04C5		;04e5   ; los 11
	ld a,(0c031h)		;04e7   ; dos bytes por edificio en 0x0557
	ld l,a			;04ea
	ld h,000h		;04eb
	add hl,hl			;04ed   ; por 2
	ld de,00557h		;04ee
	add hl,de			;04f1   ; los dos bytes del edificio
	ld a,(hl)			;04f2
	ld (0c048h),a		;04f3   ; 0xC048: el ascensor que baja al sotano
	call ascensor_sotano		;04f6   ; que llega una planta mas abajo
	ld a,(ix+005h)		;04f9   ; su planta de abajo...
	add a,006h		;04fc   ; ...6 mas abajo: el sotano
	ld (ix+005h),a		;04fe
	inc hl			;0501   ; el segundo byte
	ld ix,0c2aeh		;0502   ; los 5 ultimos ascensores (0xC2AE en adelante)...
	ld de,0000dh		;0506
	ld b,005h		;0509
	ld c,(hl)			;050b   ; C: un bit por ascensor
L_050C:
	rlc c		;050c   ; ...con un bit por ascensor en el segundo byte...
	jr nc,L_051C		;050e   ; bit a cero: el normal
	ld (ix+007h),013h		;0510   ; ...son cabinas de 0x13 y paran 12 mas arriba
	ld a,(ix+005h)		;0514   ; su planta de abajo...
	sub 00ch		;0517   ; ...12 mas arriba
	ld (ix+005h),a		;0519
L_051C:
	add ix,de		;051c   ; el siguiente
	djnz L_050C		;051e
	ret			;0520
ascensor_sotano:		; IX = el ascensor de 0xC048 contando desde 0xC2AE (13 bytes cada uno)
	ld ix,0c2aeh		;0521   ; los 5 ultimos ascensores...
	ld a,(0c048h)		;0525   ; ...el numero de 0xC048...
	ld e,a			;0528
	add a,a			;0529
	ld d,a			;052a
	add a,a			;052b
	add a,a			;052c
	add a,a			;052d
	sub e			;052e   ; ...por 13 (16 - 1 - 2)
	sub d			;052f
	ld e,a			;0530
	ld d,000h		;0531
	add ix,de		;0533   ; IX = el ascensor
	ret			;0535

; ----------------------------------------------------------------------
; DATOS ascensores: Planta de arriba, planta de abajo y columna de los 11
;   ascensores
;   0x0536..0x0557  (33 bytes)
DATA_ascensores:
	defb 013h,055h,00eh,061h,06dh,00eh,06dh,079h,002h,079h,09dh,01ah,07fh,08bh,00eh,085h	; 0536  .U.am.my.y......
	defb 09dh,002h,09dh,0c1h,016h,09dh,0c1h,012h,0a9h,0c1h,00eh,09dh,0c1h,00ah,0a3h,0c1h	; 0546  ................
	defb 006h	; 0556

; ----------------------------------------------------------------------
; DATOS ascensores_edif: Por edificio: el ascensor que baja al sotano y los
;   bits de los 5 ultimos
;   0x0557..0x0575  (30 bytes)
DATA_ascensores_edif:
	defb 003h,090h,004h,018h,002h,0c0h,001h,090h,003h,060h,002h,050h,001h,030h,000h,088h	; 0557  .........`.P.0..
	defb 004h,018h,001h,0c0h,002h,070h,002h,028h,000h,070h,003h,0e0h,004h,0f8h	; 0567  .....p.(.p....

; ======================================================================
; CODIGO 0x0575..0x058c  (23 bytes)
; ======================================================================


datos_edificio:		; Copia a 0xC038 los 16 bytes del edificio de 0xC031 (tabla 0x058C)
	ld a,(0c031h)		;0575   ; el edificio de esta ronda
	add a,a			;0578
	add a,a			;0579
	add a,a			;057a
	add a,a			;057b   ; por 16
	ld e,a			;057c
	ld d,000h		;057d
	ld hl,0058ch		;057f   ; en la tabla 0x058C
	add hl,de			;0582
	ld de,0c038h		;0583   ; a 0xC038: las puertas rojas que quedan
	ld bc,00010h		;0586
	ldir		;0589
	ret			;058b

; ----------------------------------------------------------------------
; DATOS edificios: 16 bytes por cada uno de los 15 edificios
;   0x058c..0x067c  (240 bytes)
DATA_edificios:
	defb 000h,000h,000h,000h,000h,000h,000h,040h,000h,020h,000h,000h,001h,004h,000h,000h	; 058c  .......@. ......
	defb 000h,000h,000h,000h,080h,000h,000h,004h,040h,000h,001h,010h,000h,000h,000h,000h	; 059c  ........@.......
	defb 000h,000h,000h,000h,010h,000h,000h,002h,000h,002h,000h,020h,000h,020h,000h,040h	; 05ac  ........... . .@
	defb 000h,000h,000h,000h,080h,000h,080h,000h,020h,000h,008h,000h,020h,000h,000h,020h	; 05bc  ........ ... .. 
	defb 000h,000h,000h,000h,020h,000h,040h,000h,000h,010h,001h,040h,010h,000h,000h,080h	; 05cc  .... .@....@....
	defb 000h,000h,000h,000h,010h,000h,000h,020h,000h,020h,020h,010h,010h,001h,000h,010h	; 05dc  ....... .  .....
	defb 000h,000h,000h,001h,000h,000h,000h,020h,020h,000h,000h,000h,008h,028h,000h,048h	; 05ec  .......  ....(.H
	defb 000h,000h,000h,020h,001h,000h,002h,000h,000h,004h,000h,001h,044h,000h,000h,080h	; 05fc  ... ........D...
	defb 000h,000h,000h,000h,010h,000h,000h,002h,000h,002h,004h,002h,008h,008h,000h,044h	; 060c  ...............D
	defb 000h,000h,008h,000h,040h,000h,010h,010h,020h,000h,000h,040h,004h,040h,000h,010h	; 061c  ....@... ..@.@..
	defb 001h,000h,001h,000h,020h,000h,000h,010h,080h,000h,001h,010h,020h,001h,000h,080h	; 062c  .... ....... ...
	defb 000h,000h,080h,000h,010h,000h,000h,001h,001h,010h,000h,002h,004h,010h,000h,0a0h	; 063c  ................
	defb 000h,000h,000h,080h,010h,010h,000h,088h,080h,000h,010h,000h,030h,000h,000h,060h	; 064c  ............0..`
	defb 000h,000h,000h,040h,080h,000h,010h,008h,020h,040h,090h,000h,046h,000h,000h,004h	; 065c  ...@.... @..F...
	defb 008h,000h,040h,000h,000h,001h,020h,048h,022h,000h,001h,000h,024h,000h,000h,094h	; 066c  ..@... H"...$...

; ======================================================================
; CODIGO 0x067c..0x0984  (776 bytes)
; ======================================================================


lamparas_enteras:		; 0xC032-0xC037 a 0xFF: las 36 lamparas encendidas
	ld hl,0ffffh		;067c
	ld (0c032h),hl		;067f   ; 48 bits a 1: 36 lamparas y 12 que sobran
	ld (0c034h),hl		;0682
	ld (0c036h),hl		;0685
	ret			;0688
sigue_vista:		; Mueve la vista una planta arriba o abajo cuando lo pide un ascensor (0xC056)
	ld a,(0c099h)		;0689   ; 0xC099: el agente ha perdido la vida
	and a			;068c
	jp nz,fin_de_vida		;068d   ; se acaba la vida
	ld a,(0c056h)		;0690   ; 0xC056: bit 1 bajar, bit 0 subir
	ld c,a			;0693
	and a			;0694   ; nada pedido
	ret z			;0695
	bit 1,c		;0696
	jr nz,L_06A0		;0698   ; bajar
	bit 0,c		;069a
	jr z,L_06C0		;069c   ; ni subir ni bajar
	jr L_06B0		;069e
L_06A0:
	ld a,(0c030h)		;06a0   ; al fondo (0xBB) acaba la ronda
	cp 0bbh		;06a3
	jp z,fin_de_vida		;06a5   ; al fondo: el sotano
	inc a			;06a8   ; una fila mas abajo
	ld (0c030h),a		;06a9   ; la vista baja: todo sube 8 pixeles
	ld c,0f8h		;06ac   ; -8 pixeles
	jr L_06BD		;06ae
L_06B0:
	ld a,(0c030h)		;06b0   ; arriba del todo (7) no se sube mas
	cp 007h		;06b3
	jr z,L_06C0		;06b5   ; arriba del todo
	dec a			;06b7
	ld (0c030h),a		;06b8   ; la vista sube: todo baja 8 pixeles
	ld c,008h		;06bb   ; +8 pixeles
L_06BD:
	call desplaza_actores		;06bd   ; los actores se corren
L_06C0:
	sub a			;06c0
	ld (0c056h),a		;06c1   ; peticion atendida
	ret			;06c4
desplaza_actores:		; Corre en vertical C pixeles todos los actores y borra los que salen de la vista
	ld ix,0c0a0h		;06c5   ; los 13 actores
	ld iy,0c20ch		;06c9   ; y sus sprites
	ld b,00dh		;06cd
L_06CF:
	ld l,(ix+018h)		;06cf   ; el estado
	ld a,l			;06d2
	and 07fh		;06d3   ; el agente (estado 1) no se mueve: le sigue la vista
	dec a			;06d5
	jp z,L_0776		;06d6   ; el agente se queda
	bit 7,l		;06d9
	jp z,L_0776		;06db   ; muerto o libre: nada
	ld a,l			;06de
	and 07fh		;06df
	cp 004h		;06e1   ; el estado 4 se mueve aparte
	jp z,desplaza_estado4		;06e3
	ld l,c			;06e6   ; C con signo, por 4
	ld h,0ffh		;06e7   ; HL = C con signo
	bit 7,c		;06e9
	jr nz,L_06EE		;06eb
	inc h			;06ed
L_06EE:
	add hl,hl			;06ee   ; por 4: la direccion en la tabla de nombres cambia de fila (32 bytes por 8 pixeles)
	add hl,hl			;06ef
	ld e,(ix+014h)		;06f0   ; (ix+0x14): la direccion de los pies en la tabla de nombres
	ld d,(ix+015h)		;06f3
	add hl,de			;06f6
	ld (ix+014h),l		;06f7   ; guarda la nueva
	ld (ix+015h),h		;06fa
	ld e,l			;06fd
	ld d,h			;06fe
	push bc			;06ff
	ld bc,03800h		;0700   ; dentro de la vista? (0x3800 o 0x3C00 mas 0x2C0)
	push hl			;0703
	ld a,h			;0704
	cp 03ch		;0705   ; en la tabla de 0x3C00?
	jr c,L_070B		;0707
	ld b,03ch		;0709
L_070B:
	ld hl,002c0h		;070b   ; el final de la vista: 0x2C0 mas alla
	add hl,bc			;070e
	ld b,h			;070f
	ld c,l			;0710
	pop hl			;0711
	and a			;0712
	sbc hl,bc		;0713   ; la direccion pasa del final?
	pop bc			;0715
	jr nc,L_072A		;0716   ; si: fuera
	ex de,hl			;0718   ; la direccion otra vez
	push bc			;0719
	ld bc,03840h		;071a   ; el principio de la vista: 0x40 mas alla
	ld a,h			;071d
	cp 03ch		;071e
	jr c,L_0724		;0720
	ld b,03ch		;0722
L_0724:
	and a			;0724
	sbc hl,bc		;0725   ; antes del principio?
	pop bc			;0727
	jr nc,L_0733		;0728   ; dentro: se mueve
L_072A:
	push bc			;072a
	call borra_actor		;072b   ; fuera: el actor desaparece
	pop bc			;072e
	jr L_0776		;072f
desplaza_sigue:		; Siguiente vuelta de 0x06C5
	jr L_06CF		;0731
L_0733:
	ld a,(ix+010h)		;0733   ; en una puerta o en la escalera...
	and 0a0h		;0736
	jr z,L_0741		;0738
	ld a,(ix+012h)		;073a   ; ...(ix+0x12), la Y guardada, tambien
	add a,c			;073d
	ld (ix+012h),a		;073e
L_0741:
	bit 7,(ix+010h)		;0741   ; en la escalera...
	jr z,L_0752		;0745
	ld a,(ix+010h)		;0747
	bit 7,a		;074a
	jr z,L_0776		;074c   ; ...solo se mueve en el paso 0
	and 007h		;074e
	jr nz,L_0776		;0750
L_0752:
	ld l,009h		;0752   ; L bit 3: un solo sprite
	bit 2,(ix+00dh)		;0754
	jr z,L_075C		;0758
	ld l,001h		;075a
L_075C:
	ld a,(iy+000h)		;075c   ; la Y del primer sprite
	add a,c			;075f
	cp 08ah		;0760   ; por debajo de 0x8A o por encima de 9: fuera
	jr nc,L_072A		;0762
	cp 009h		;0764
	jr c,L_072A		;0766
	ld (iy+000h),a		;0768   ; movido
	bit 3,l		;076b   ; un solo sprite: ya
	jr nz,L_0776		;076d
	ld a,(iy+004h)		;076f   ; el segundo sprite
	add a,c			;0772
L_0773:
	ld (iy+004h),a		;0773
L_0776:
	ld a,b			;0776   ; al siguiente actor
	call siguiente_actor		;0777
	djnz desplaza_sigue		;077a
	ret			;077c   ; fin
desplaza_estado4:		; El actor en estado 4 se mueve sin limite de arriba; a 0xA2 se marca para borrar
	ld a,(iy+000h)		;077d   ; la Y de la lampara
	add a,c			;0780
	cp 0a2h		;0781   ; por debajo de 0xA2...
	jr nc,L_078A		;0783
	ld (iy+000h),a		;0785   ; ...se mueve
	jr L_0773		;0788
L_078A:
	set 7,(ix+00eh)		;078a   ; si no, se rompe (bit 7 de (ix+0xE))
	jr L_0776		;078e
baja_vista:		; Tras caer el agente, baja la vista 0xC098 plantas de golpe
	ld a,(0c098h)		;0790
	and a			;0793   ; nada pendiente
	ret z			;0794
	add a,a			;0795   ; por 8 pixeles...
	add a,a			;0796
	add a,a			;0797
	neg		;0798   ; ...hacia arriba
	ld c,a			;079a
	call desplaza_actores		;079b   ; todos los actores se corren
	ld a,(0c098h)		;079e   ; las plantas que baja...
	ld b,a			;07a1
	ld a,(0c030h)		;07a2
	add a,b			;07a5   ; ...la vista
	cp 0bch		;07a6   ; sin pasar de 0xBB
	jr c,L_07AC		;07a8
	ld a,0bbh		;07aa
L_07AC:
	ld (0c030h),a		;07ac   ; la vista nueva
	sub a			;07af
	ld (0c098h),a		;07b0   ; hecho
	ld (0c056h),a		;07b3   ; y sin peticion del ascensor
	ret			;07b6
mueve_ascensores:		; Los 11 ascensores: esperan, suben o bajan un paso entre su planta de arriba y la de abajo
	ld ix,0c260h		;07b7   ; 0xC260: el primer ascensor
	sub a			;07bb
	ld (0c054h),a		;07bc   ; 0xC054: el numero del ascensor que se mira
L_07BF:
	ld a,(ix+001h)		;07bf   ; (ix+1): la espera en cuadros; 0x80 = parado en una planta
	and a			;07c2
	jp z,ascensor_paso		;07c3   ; a cero: se mueve
	and 007h		;07c6   ; aun esperando: solo se redibuja
	jp z,L_0856		;07c8   ; parado: a redibujar
	ld a,(0c055h)		;07cb   ; 0xC055 bit 0: ya se ha redibujado algo este cuadro
	and 001h		;07ce
	jp nz,L_0856		;07d0   ; ya se pinta otro: este espera
	jp L_085A		;07d3   ; a mirar el agente
ascensor_paso:		; Ascensor listo: un paso hacia arriba o hacia abajo segun el bit 0 de (ix+3)
	ld a,(ix+003h)		;07d6   ; (ix+3): se borran los bits de arriba, abajo y llegado
	and 0e3h		;07d9
	ld (ix+003h),a		;07db
	bit 0,(ix+003h)		;07de   ; bit 0 a cero: baja
	jr z,ascensor_baja		;07e2   ; bajando
ascensor_sube:		; Sube un paso; en la planta de arriba da la vuelta
	ld a,(ix+000h)		;07e4   ; en la planta de arriba (ix+4)?
	cp (ix+004h)		;07e7
	jr z,ascensor_vuelta_arriba		;07ea   ; arriba: da la vuelta
	dec a			;07ec   ; una planta mas arriba
	ld (ix+000h),a		;07ed
	ld a,0f8h		;07f0   ; los enemigos que van dentro suben 8 pixeles
	ld (0c08ch),a		;07f2
	call mueve_enemigos_ascensor		;07f5   ; mueve los enemigos de dentro
	ld a,(ix+002h)		;07f8   ; (ix+2): el paso dentro de la planta, de 0 a 5
	and a			;07fb
	jr z,L_0803		;07fc   ; 0 pasa a 5...
	dec a			;07fe   ; ...y al pasar por 1, parada
	jr z,L_083B		;07ff
	jr L_082B		;0801   ; si no, otro paso
L_0803:
	ld a,005h		;0803   ; 5: el paso de abajo
	jr L_082B		;0805
ascensor_vuelta_arriba:		; Arriba del todo: cambia de sentido
	ld a,(ix+003h)		;0807
	xor 003h		;080a   ; cambia el sentido
	ld (ix+003h),a		;080c
ascensor_baja:		; Baja un paso; en la planta de abajo da la vuelta
	ld a,(ix+000h)		;080f   ; en la planta de abajo (ix+5)?
	cp (ix+005h)		;0812
	jr z,ascensor_vuelta_abajo		;0815   ; abajo: da la vuelta
	inc a			;0817   ; una planta mas abajo
	ld (ix+000h),a		;0818
	ld a,008h		;081b   ; los enemigos que van dentro bajan 8 pixeles
	ld (0c08ch),a		;081d
	call mueve_enemigos_ascensor		;0820   ; mueve los enemigos de dentro
	ld a,(ix+002h)		;0823
	cp 005h		;0826   ; en el paso 5: parada
	jr z,L_083B		;0828
	inc a			;082a   ; el paso siguiente
L_082B:
	ld (ix+001h),008h		;082b   ; 8 cuadros entre paso y paso
	jr L_0840		;082f
ascensor_vuelta_abajo:		; Abajo del todo: cambia de sentido y sube
	ld a,(ix+003h)		;0831
	xor 003h		;0834   ; cambia el sentido
	ld (ix+003h),a		;0836
	jr ascensor_sube		;0839   ; y sube
L_083B:
	sub a			;083b
	ld (ix+001h),080h		;083c   ; en una planta: espera larga (0x80)
L_0840:
	push bc			;0840
	ld (ix+002h),a		;0841   ; el paso dentro de la planta
	pop bc			;0844
	ld a,(ix+000h)		;0845   ; la planta...
	cp (ix+004h)		;0848
	jr z,ascensor_arriba		;084b   ; ...es la de arriba?
	cp (ix+005h)		;084d   ; ...o la de abajo?
	jr nz,L_0856		;0850
	set 3,(ix+003h)		;0852   ; bit 3: en la planta de abajo
L_0856:
	set 4,(ix+003h)		;0856   ; bit 4: hay que redibujarlo
L_085A:
	bit 7,(ix+003h)		;085a   ; bit 7: el agente va dentro...
	jr z,L_086E		;085e   ; no
	ld a,(ix+003h)		;0860   ; ...y la vista le sigue (0xC056)
	and 003h		;0863   ; el sentido
	or 080h		;0865   ; bit 7: hay peticion
	ld (0c056h),a		;0867
	res 7,(ix+003h)		;086a   ; peticion hecha
L_086E:
	ld de,0000dh		;086e
	add ix,de		;0871   ; el siguiente
	ld a,(0c054h)		;0873
	inc a			;0876
	ld (0c054h),a		;0877   ; 0xC054 + 1
	cp 00bh		;087a   ; los 11
	jp nz,L_07BF		;087c
	ret			;087f
ascensor_arriba:		; Bit 2: en la planta de arriba
	set 2,(ix+003h)		;0880   ; bit 2: en la planta de arriba
	jr L_0856		;0884
dibuja_ascensores:		; Pinta los ascensores que se ven y han cambiado: el hueco, la cabina y sus cables
	ld ix,0c260h		;0886   ; el primero
	sub a			;088a
	ld (0c054h),a		;088b   ; 0xC054 = 0
L_088E:
	ld a,(0c055h)		;088e   ; una sola vez por cuadro
	and 001h		;0891
	jr nz,L_089C		;0893   ; ya hay uno: todos se repintan
	bit 4,(ix+003h)		;0895   ; sin cambios no se pinta
	jp z,dibuja_siguiente		;0899
L_089C:
	ld a,(0c030h)		;089c   ; la vista y la altura de la cabina: se ve algo?
	ld b,a			;089f   ; B = la vista
	ld a,(ix+007h)		;08a0   ; el hueco del ascensor...
	sub 002h		;08a3
	add a,(ix+005h)		;08a5   ; ...hasta su planta de abajo
	cp b			;08a8
	jp c,dibuja_siguiente		;08a9   ; por encima de la vista: nada
	ld a,b			;08ac
	add a,013h		;08ad   ; la vista, 19 filas mas abajo
	cp (ix+004h)		;08af
	jp c,dibuja_siguiente		;08b2   ; por debajo: nada
	ld a,b			;08b5
	sub (ix+007h)		;08b6   ; la vista menos la altura de la cabina
	cp (ix+000h)		;08b9
	jp nc,ascensor_fuera_abajo		;08bc   ; la cabina queda por encima
	ld a,b			;08bf
	add a,014h		;08c0   ; o por debajo
	cp (ix+000h)		;08c2
	jp c,ascensor_fuera_arriba		;08c5   ; la cabina queda por debajo
	ld hl,0c030h		;08c8   ; la cabina corta el borde de arriba de la vista
	ld a,(hl)			;08cb   ; las filas que asoman por arriba
	sub (ix+000h)		;08cc
	jr c,L_08EA		;08cf   ; la cabina empieza dentro de la vista
	ld b,a			;08d1
	ld a,(ix+007h)		;08d2   ; C: las filas que se ven
	sub b			;08d5
	ld c,a			;08d6
	sub a			;08d7   ; A = 0: desde la primera fila de la tabla
	jr L_090B		;08d8
L_08DA:
	ld a,b			;08da
	sub (ix+004h)		;08db   ; cuanto queda del hueco por debajo
	jr nc,L_08E4		;08de
	neg		;08e0   ; en positivo
	jr L_08E5		;08e2
L_08E4:
	sub a			;08e4   ; nada
L_08E5:
	call dir_ascensor		;08e5   ; la direccion de la fila
	jr L_093E		;08e8   ; sin cabina
L_08EA:
	neg		;08ea
	add a,(ix+007h)		;08ec   ; la altura de la cabina, menos lo que no cabe abajo
	sub 014h		;08ef
	jr c,L_0901		;08f1   ; entera
	ld b,a			;08f3
	ld a,(ix+007h)		;08f4   ; C: las filas que se ven
	sub b			;08f7
	ld c,a			;08f8
	ld a,(ix+000h)		;08f9   ; la fila de la tabla
	sub (hl)			;08fc
	ld b,000h		;08fd
	jr L_090B		;08ff
L_0901:
	ld a,(ix+000h)		;0901   ; la fila de la tabla...
	sub (hl)			;0904
	ld c,a			;0905
	ld b,000h		;0906
	ld c,(ix+007h)		;0908   ; ...y la altura entera
L_090B:
	call cabina_arriba		;090b
	call dir_ascensor		;090e   ; DE = la direccion
	ld a,b			;0911
	push bc			;0912
	add a,a			;0913   ; B por 3: tres tiles por fila
	add a,b			;0914
	ld c,a			;0915
	ld b,000h		;0916
	ld hl,009a8h		;0918   ; los trozos de 0x09A8 (cabina normal)...
	bit 3,(ix+003h)		;091b   ; en la planta de abajo?
	jr z,L_0924		;091f
	ld hl,009e1h		;0921   ; ...o 0x09E1 (en la planta de abajo)
L_0924:
	ld a,(ix+007h)		;0924
	cp 007h		;0927   ; cabina normal (7)?
	jr z,L_0933		;0929
	push bc			;092b
	ld bc,00024h		;092c   ; la de 0x13: 36 bytes antes
	and a			;092f
	sbc hl,bc		;0930
	pop bc			;0932
L_0933:
	add hl,bc			;0933   ; la primera fila que se ve
	pop bc			;0934
	ld (ix+008h),c		;0935   ; (ix+8) filas, (ix+0xB/0xC) de donde
	ld (ix+00bh),h		;0938
	ld (ix+00ch),l		;093b
L_093E:
	ld (ix+009h),d		;093e   ; (ix+9/0xA): la direccion en la tabla de nombres
	ld (ix+00ah),e		;0941
	ld a,(0c055h)		;0944   ; ya hay un ascensor para pintar
	or 001h		;0947   ; bit 0: algo que pintar
	ld (0c055h),a		;0949
dibuja_siguiente:		; Al siguiente ascensor
	ld de,0000dh		;094c
	add ix,de		;094f   ; 13 bytes
	ld a,(0c054h)		;0951
	inc a			;0954
	ld (0c054h),a		;0955   ; el siguiente
	cp 00bh		;0958   ; los 11
	jp nz,L_088E		;095a
	ret			;095d
ascensor_fuera_arriba:		; El ascensor se ha ido por debajo de la vista: bit 0 de (ix+3)
	ld a,(ix+002h)		;095e
	and a			;0961   ; entre plantas: nada
	jr nz,dibuja_siguiente		;0962
	ld a,(ix+003h)		;0964
	and 0fch		;0967   ; el sentido...
	or 001h		;0969   ; ...bit 0
	ld (ix+003h),a		;096b
	jr dibuja_siguiente		;096e
ascensor_fuera_abajo:		; El ascensor se ha ido por encima de la vista: bit 1 de (ix+3)
	ld a,(ix+002h)		;0970
	and a			;0973   ; entre plantas: con el hueco
	jp nz,L_08DA		;0974
	ld a,(ix+003h)		;0977   ; el sentido...
	and 0fch		;097a
	or 002h		;097c   ; ...bit 1
	ld (ix+003h),a		;097e
	jp L_08DA		;0981   ; el hueco

; ----------------------------------------------------------------------
; DATOS trozos_ascensor: Tiles de la cabina y el hueco del ascensor, de 19 en
;   19
;   0x0984..0x09f6  (114 bytes)
DATA_trozos_ascensor:
	defb 0e7h,0e8h,0e9h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h	; 0984  ................
	defb 0b3h,0b3h,0b0h,0b1h,0b2h,08ch,08dh,08ch,08ch,08dh,08ch,08ch,08dh,08ch,08ch,08dh	; 0994  ................
	defb 08ch,08ch,08dh,08ch,0e7h,0e8h,0e9h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h	; 09a4  ................
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b0h,0b1h,0b2h,0e7h,0e8h,0e9h,0b3h,0b3h,0b3h,0b3h	; 09b4  ................
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b0h,0b1h,0b2h,08ch,08dh	; 09c4  ................
	defb 08ch,08ch,08dh,08ch,08ch,08dh,08ch,08ch,08dh,08ch,08ch,08dh,08ch,0e7h,0e8h,0e9h	; 09d4  ................
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b1h	; 09e4  ................
	defb 0b1h,0b1h	; 09f4

; ======================================================================
; CODIGO 0x09f6..0x0bc0  (458 bytes)
; ======================================================================


dir_ascensor:		; DE = direccion en la tabla de nombres de la fila A del ascensor
	add a,a			;09f6   ; 32 bytes por fila
	add a,a			;09f7
	add a,a			;09f8
	ld l,a			;09f9   ; HL = A * 8...
	ld h,000h		;09fa
	add hl,hl			;09fc   ; ...* 4 = A * 32
	add hl,hl			;09fd
	ex de,hl			;09fe
	ld l,(ix+006h)		;09ff   ; mas la columna del ascensor
	ld h,000h		;0a02
	add hl,de			;0a04
	ld de,03840h		;0a05   ; sobre la tabla de nombres que se dibuja
	ld a,(0c001h)		;0a08
	and a			;0a0b   ; aun sin tabla: 0x3840
	jr z,L_0A0F		;0a0c
	ld d,a			;0a0e   ; la tabla que se dibuja
L_0A0F:
	add hl,de			;0a0f
	ex de,hl			;0a10   ; DE = la direccion
	ret			;0a11
cabina_arriba:		; En la planta de arriba la cabina asoma una fila menos
	push af			;0a12
	bit 2,(ix+003h)		;0a13   ; en la planta de arriba?
	jr z,L_0A2F		;0a17
	ld a,(0c054h)		;0a19   ; el primer ascensor...
	and a			;0a1c
	jr nz,L_0A26		;0a1d
	ld hl,0c004h		;0a1f   ; ...durante la entrada en la azotea
	bit 0,(hl)		;0a22
	jr z,L_0A2F		;0a24
L_0A26:
	ld a,b			;0a26   ; la primera fila que se ve
	and a			;0a27
	jr nz,L_0A2F		;0a28
	dec c			;0a2a   ; una fila menos...
	inc b			;0a2b   ; ...que empieza una mas abajo
	pop af			;0a2c
	inc a			;0a2d   ; A + 1
	ret			;0a2e
L_0A2F:
	pop af			;0a2f
	ret			;0a30
mueve_enemigos_ascensor:		; Mueve 0xC08C pixeles los enemigos que van en el ascensor 0xC054
	push bc			;0a31
	push ix		;0a32
	ld a,(0c054h)		;0a34   ; el ascensor que se mueve
	ld c,a			;0a37
	ld iy,0c230h		;0a38   ; los 4 huecos de sprites de los enemigos (0xC230)
	ld b,004h		;0a3c   ; 4 enemigos
	ld ix,0c180h		;0a3e   ; desde el actor 8
L_0A42:
	bit 7,(ix+018h)		;0a42   ; vivo...
	jr z,L_0A68		;0a46   ; muerto
	ld a,c			;0a48   ; ...y en este ascensor (ix+0x1A)?
	cp (ix+01ah)		;0a49
	jr nz,L_0A68		;0a4c
	ld a,(0c08ch)		;0a4e   ; la Y del sprite...
	add a,(iy+000h)		;0a51
	cp 08ah		;0a54   ; ...fuera de la vista: el enemigo desaparece
	jr nc,L_0A78		;0a56
	cp 001h		;0a58
	jr c,L_0A78		;0a5a
	ld (iy+000h),a		;0a5c   ; la Y nueva
	ld a,(0c08ch)		;0a5f   ; y la del segundo sprite
	add a,(iy+004h)		;0a62
	ld (iy+004h),a		;0a65   ; la nueva
L_0A68:
	ld de,00008h		;0a68   ; su hueco de sprites: 8 bytes
	add iy,de		;0a6b
	ld de,0001ch		;0a6d   ; el siguiente enemigo
	add ix,de		;0a70
	djnz L_0A42		;0a72   ; los 4
	pop ix		;0a74
	pop bc			;0a76
	ret			;0a77
L_0A78:
	push bc			;0a78
	call borra_actor		;0a79   ; fuera de la vista
	pop bc			;0a7c
	jr L_0A68		;0a7d
suma_puntos:		; Suma los puntos D:E:C (BCD) al jugador; vida extra y record
	ld a,(0c005h)		;0a7f   ; en la demostracion no se puntua
	and a			;0a82
	ret nz			;0a83
	ld hl,0c00bh		;0a84   ; 0xC00B: el jugador 1...
	ld a,(0c011h)		;0a87   ; ...0xC011 bit 0: o el 2, en 0xC00E
	and 001h		;0a8a
	jr z,L_0A91		;0a8c
	ld hl,0c00eh		;0a8e   ; el jugador 2
L_0A91:
	ld a,(hl)			;0a91   ; tres bytes BCD
	add a,c			;0a92   ; + C
	daa			;0a93   ; en decimal
	ld (hl),a			;0a94
	inc hl			;0a95
	ld a,(hl)			;0a96
	adc a,e			;0a97   ; + E con el acarreo
	daa			;0a98
	ld (hl),a			;0a99
	inc hl			;0a9a
	ld a,(hl)			;0a9b
	adc a,d			;0a9c   ; + D con el acarreo
	daa			;0a9d
	ld (hl),a			;0a9e
	and a			;0a9f   ; la cifra de las decenas de millar o mas: 10.000 puntos
	jr z,L_0AD2		;0aa0   ; la cifra alta es 0: sin vida extra
	push hl			;0aa2
	ld hl,0c006h		;0aa3   ; 0xC006: la vida extra ya dada a cada jugador (bit 0 y bit 1)
	ld a,(0c011h)		;0aa6   ; dos jugadores (bit 1) y le toca al 2 (bit 0)?
	and 003h		;0aa9
	cp 003h		;0aab
	jr nz,L_0AB7		;0aad
	bit 1,(hl)		;0aaf   ; el 2 ya la tiene
	jr nz,L_0AD1		;0ab1
	set 1,(hl)		;0ab3   ; se la da
	jr L_0ABD		;0ab5
L_0AB7:
	bit 0,(hl)		;0ab7   ; el 1 ya la tiene
	jr nz,L_0AD1		;0ab9
	set 0,(hl)		;0abb   ; se la da
L_0ABD:
	ld hl,0c02fh		;0abd   ; una vida mas en 0xC02F...
	inc (hl)			;0ac0   ; una vida mas
	push bc			;0ac1
	di			;0ac2
	ld hl,03ae1h		;0ac3   ; ...y se dibuja en el marcador
	call vidas		;0ac6
	ld hl,03ee1h		;0ac9   ; en las dos tablas de nombres
	call vidas		;0acc
	ei			;0acf
	pop bc			;0ad0
L_0AD1:
	pop hl			;0ad1
L_0AD2:
	ld a,(0c00ah)		;0ad2   ; supera el record de 0xC008?
	cp (hl)			;0ad5   ; la cifra alta
	jr c,L_0AE7		;0ad6   ; mayor: nuevo record
	ret nz			;0ad8   ; menor: nada
	dec hl			;0ad9
	ld a,(0c009h)		;0ada   ; la del medio
	cp (hl)			;0add
	jr c,L_0AE7		;0ade
	ret nz			;0ae0
	dec hl			;0ae1
	ld a,(0c008h)		;0ae2   ; la baja
	cp (hl)			;0ae5
	ret nc			;0ae6   ; no llega
L_0AE7:
	ld hl,0c00bh		;0ae7   ; el record es ahora el del jugador
	ld a,(0c011h)		;0aea
	and 001h		;0aed
	jr z,L_0AF4		;0aef
	ld hl,0c00eh		;0af1   ; el jugador 2
L_0AF4:
	ld de,0c008h		;0af4   ; al record (0xC008)
	push bc			;0af7
	ld bc,00003h		;0af8
	ldir		;0afb
	pop bc			;0afd
	ret			;0afe
anima_actor:		; Avanza la animacion del actor y pone los patrones en su hueco de sprites
	ld c,(ix+008h)		;0aff   ; (ix+8): bit 7 animando, bits 3-6 la secuencia, bits 0-2 el paso
	bit 7,c		;0b02
	ret z			;0b04   ; sin animar: nada
	ld a,(ix+009h)		;0b05   ; (ix+9) cuenta cuadros hasta (ix+0xA)
	cp (ix+00ah)		;0b08
	ret c			;0b0b   ; aun no toca
	ld (ix+009h),000h		;0b0c   ; la cuenta a cero
	ld a,c			;0b10   ; en el ultimo paso (ix+0xB)...
	and 007h		;0b11
	cp (ix+00bh)		;0b13   ; el ultimo paso de la secuencia?
	jr c,L_0B20		;0b16   ; no: el paso siguiente
	ld a,c			;0b18   ; ...vuelve al primero
	and 0f8h		;0b19
	ld (ix+008h),a		;0b1b   ; el paso a 0
	jr pon_patrones		;0b1e
L_0B20:
	inc (ix+008h)		;0b20   ; un paso mas
pon_patrones:		; Pone en el hueco de sprites los patrones y colores del paso actual de la animacion
	ld hl,00bc0h		;0b23   ; 0x0BC0: 16 bytes por personaje ((ix+0xD) and 3)...
	ld a,(ix+00dh)		;0b26   ; el personaje: bits 0-1 de (ix+0xD)
	and 003h		;0b29
	add a,a			;0b2b
	add a,a			;0b2c
	add a,a			;0b2d
	add a,a			;0b2e   ; por 16
	ld e,a			;0b2f
	ld d,000h		;0b30
	add hl,de			;0b32
	ld a,(ix+008h)		;0b33   ; ...y una palabra por secuencia
	and 078h		;0b36   ; la secuencia, bits 3-6...
	rra			;0b38   ; ...por 2: su palabra
	rra			;0b39
	ld e,a			;0b3a
	ld d,000h		;0b3b
	add hl,de			;0b3d
	ld e,(hl)			;0b3e   ; el puntero a la secuencia
	inc hl			;0b3f
	ld d,(hl)			;0b40
	ex de,hl			;0b41
	ld a,(hl)			;0b42   ; la secuencia: cuadros por paso...
	ld (ix+00ah),a		;0b43   ; (ix+0xA): cuadros por paso
	inc hl			;0b46
	ld a,(hl)			;0b47   ; ...el ultimo paso...
	ld (ix+00bh),a		;0b48   ; (ix+0xB): el ultimo paso
	inc hl			;0b4b
	ld a,(hl)			;0b4c   ; ...y si lleva uno o dos sprites (bit 2 de (ix+0xD))
	add a,a			;0b4d   ; el tercer byte al bit 2
	add a,a			;0b4e
	ld e,a			;0b4f
	ld a,(ix+00dh)		;0b50
	and 0fbh		;0b53   ; de (ix+0xD): uno o dos sprites
	or e			;0b55
	ld (ix+00dh),a		;0b56
	push hl			;0b59   ; HL: el tercer byte de la secuencia
	bit 2,(ix+00dh)		;0b5a   ; con dos sprites
	jr z,anima_un_sprite		;0b5e
	ld a,(ix+00bh)		;0b60
	inc a			;0b63   ; los pasos...
	add a,a			;0b64
	add a,a			;0b65   ; ...por 4 bytes: la mitad de la tabla
	ld e,a			;0b66
	ld d,000h		;0b67
	ld hl,00000h		;0b69   ; mirando a la izquierda ((ix+6) bit 2) se salta la mitad de la tabla
	bit 2,(ix+006h)		;0b6c
	jr z,L_0B73		;0b70
	add hl,de			;0b72   ; mirando a la izquierda: la segunda mitad
L_0B73:
	ex de,hl			;0b73
	pop hl			;0b74
	add hl,de			;0b75
	ld a,(ix+008h)		;0b76   ; el paso...
	and 007h		;0b79
	add a,a			;0b7b
	add a,a			;0b7c   ; ...por 4, mas 1
	inc a			;0b7d
	ld e,a			;0b7e
	ld d,000h		;0b7f
	add hl,de			;0b81   ; sus cuatro bytes
	ld a,(hl)			;0b82
	ld (iy+002h),a		;0b83   ; patron y color del primer sprite...
	inc hl			;0b86
	ld a,(hl)			;0b87
	ld (iy+003h),a		;0b88   ; color del primer sprite
	inc hl			;0b8b
	ld a,(hl)			;0b8c
	ld (iy+006h),a		;0b8d   ; ...y del segundo
	inc hl			;0b90
	ld a,(hl)			;0b91
	ld (iy+007h),a		;0b92   ; color del segundo
	ret			;0b95
anima_un_sprite:		; Igual con un solo sprite: patron y color
	ld a,(ix+00bh)		;0b96
	inc a			;0b99   ; los pasos...
	add a,a			;0b9a   ; ...por 2 bytes
	ld e,a			;0b9b
	ld d,000h		;0b9c
	ld hl,00000h		;0b9e
	bit 2,(ix+006h)		;0ba1
	jr z,L_0BA8		;0ba5
	add hl,de			;0ba7   ; a la izquierda: la segunda mitad
L_0BA8:
	ex de,hl			;0ba8
	pop hl			;0ba9
	add hl,de			;0baa
	ld a,(ix+008h)		;0bab   ; el paso...
	and 007h		;0bae
	add a,a			;0bb0   ; ...por 2, mas 1
	inc a			;0bb1
	ld e,a			;0bb2
	ld d,000h		;0bb3
	add hl,de			;0bb5
	ld a,(hl)			;0bb6
	ld (iy+002h),a		;0bb7   ; el patron
	inc hl			;0bba
	ld a,(hl)			;0bbb
	ld (iy+003h),a		;0bbc   ; el color
	ret			;0bbf

; ----------------------------------------------------------------------
; DATOS animaciones: Secuencias de animacion de los personajes (0x0AFF)
;   0x0bc0..0x0d99  (473 bytes)
DATA_animaciones:
	defb 0f0h,00bh,003h,00ch,00eh,00ch,019h,00ch,054h,00ch,05fh,00ch,06ah,00ch,075h,00ch	; 0bc0  ........T._.j.u.
	defb 0a0h,00ch,0b3h,00ch,0beh,00ch,0c9h,00ch,004h,00dh,00fh,00dh,01ah,00dh,025h,00dh	; 0bd0  ..............%.
	defb 050h,00dh,057h,00dh,05eh,00dh,065h,00dh,070h,00dh,07bh,00dh,086h,00dh,086h,00dh	; 0be0  P.W.^.e.p.{.....
	defb 005h,001h,001h,000h,00bh,02ch,006h,000h,00bh,028h,006h,018h,00bh,058h,006h,018h	; 0bf0  .....,...(...X..
	defb 00bh,054h,006h,005h,000h,001h,000h,00bh,030h,006h,018h,00bh,05ch,006h,005h,000h	; 0c00  .T......0...\...
	defb 001h,004h,00bh,034h,006h,01ch,00bh,060h,006h,005h,006h,001h,014h,00bh,048h,006h	; 0c10  ...4...`......H.
	defb 014h,00bh,044h,006h,008h,00bh,034h,006h,014h,00bh,044h,006h,014h,00bh,048h,006h	; 0c20  ..D...4...D...H.
	defb 014h,00bh,044h,006h,014h,00bh,048h,006h,024h,00bh,074h,006h,024h,00bh,070h,006h	; 0c30  ..D...H.$.t.$.p.
	defb 020h,00bh,060h,006h,024h,00bh,070h,006h,024h,00bh,074h,006h,024h,00bh,070h,006h	; 0c40   .`.$.p.$.t.$.p.
	defb 024h,00bh,074h,006h,005h,000h,001h,000h,00bh,038h,006h,018h,00bh,064h,006h,005h	; 0c50  $.t......8...d..
	defb 000h,001h,000h,00bh,03ch,006h,018h,00bh,068h,006h,005h,000h,001h,004h,00bh,040h	; 0c60  ....<...h......@
	defb 006h,01ch,00bh,06ch,006h,007h,004h,001h,00ch,00bh,04ch,006h,010h,00bh,050h,006h	; 0c70  ...l......L...P.
	defb 00ch,00bh,04ch,006h,010h,00bh,050h,006h,00ch,00bh,04ch,006h,00ch,00bh,04ch,006h	; 0c80  ..L...P...L...L.
	defb 010h,00bh,050h,006h,00ch,00bh,04ch,006h,010h,00bh,050h,006h,00ch,00bh,04ch,006h	; 0c90  ..P...L...P...L.
	defb 005h,001h,001h,078h,00bh,02ch,004h,078h,00bh,028h,004h,094h,00bh,058h,004h,094h	; 0ca0  ...x.,.x.(...X..
	defb 00bh,054h,004h,005h,000h,001h,078h,00bh,030h,004h,094h,00bh,05ch,004h,005h,000h	; 0cb0  .T....x.0...\...
	defb 001h,08ch,00bh,0a8h,004h,0a0h,00bh,0ach,004h,005h,006h,001h,090h,00bh,048h,004h	; 0cc0  ..............H.
	defb 090h,00bh,044h,004h,080h,00bh,034h,004h,090h,00bh,044h,004h,090h,00bh,048h,004h	; 0cd0  ..D...4...D...H.
	defb 090h,00bh,044h,004h,090h,00bh,048h,004h,0a4h,00bh,074h,004h,0a4h,00bh,070h,004h	; 0ce0  ..D...H...t...p.
	defb 09ch,00bh,060h,004h,0a4h,00bh,070h,004h,0a4h,00bh,074h,004h,0a4h,00bh,070h,004h	; 0cf0  ..`...p...t...p.
	defb 0a4h,00bh,074h,004h,005h,000h,001h,078h,00bh,038h,004h,094h,00bh,064h,004h,005h	; 0d00  ..t....x.8...d..
	defb 000h,001h,078h,00bh,03ch,004h,094h,00bh,068h,004h,005h,000h,001h,08ch,00bh,0a8h	; 0d10  ..x.<...h.......
	defb 004h,0a0h,00bh,0ach,004h,007h,004h,001h,084h,00bh,04ch,004h,088h,00bh,050h,004h	; 0d20  ..........L...P.
	defb 084h,00bh,04ch,004h,088h,00bh,050h,004h,084h,00bh,04ch,004h,084h,00bh,04ch,004h	; 0d30  ..L...P...L...L.
	defb 088h,00bh,050h,004h,084h,00bh,04ch,004h,088h,00bh,050h,004h,084h,00bh,04ch,004h	; 0d40  ..P...L...P...L.
	defb 005h,000h,000h,0ech,009h,0ech,009h,005h,000h,000h,0b0h,00fh,0b4h,00fh,005h,000h	; 0d50  ................
	defb 000h,0b8h,00bh,0b8h,00bh,005h,000h,001h,0bch,00bh,0c0h,004h,0bch,00bh,0c0h,004h	; 0d60  ................
	defb 005h,000h,001h,0c4h,005h,0c8h,005h,0cch,005h,0d0h,005h,005h,001h,000h,0e4h,00bh	; 0d70  ................
	defb 0e8h,00bh,0e4h,00bh,0e8h,00bh,005h,000h,003h,0d4h,007h,0d8h,007h,0dch,009h,0e0h	; 0d80  ................
	defb 009h,0d4h,007h,0d8h,007h,0dch,009h,0e0h,009h	; 0d90  .........

; ======================================================================
; CODIGO 0x0d99..0x0e33  (154 bytes)
; ======================================================================


persona_en_planta:		; Una persona (agente o enemigo) por la planta: puertas, escaleras, ascensor, saltos
	ld a,(ix+00eh)		;0d99   ; (ix+0xE) bits 7, 5 y 4: ocupado en otra cosa, solo el ascensor
	and 0b0h		;0d9c
	jr nz,L_0DB3		;0d9e   ; ocupado: solo el ascensor
	call suelo_huecos		;0da0   ; suelos, huecos y cabinas
	call sube_escalera		;0da3   ; subir o bajar por la escalera
	call en_ascensor		;0da6   ; el ascensor
	call entra_puerta		;0da9   ; entrar por una puerta
	call bajo_cabina		;0dac   ; una cabina encima
	call direcciones_libres		;0daf   ; que direcciones deja la planta
	ret			;0db2
L_0DB3:
	call en_ascensor		;0db3   ; solo el ascensor
	ret			;0db6
lee_suelo:		; Lee de la VRAM los tiles bajo y junto a la persona y los pasa a propiedades (0x0E33)
	call columna_vista		;0db7   ; la columna que se mira (0xC08D)
	call dir_persona		;0dba   ; HL = la direccion en la tabla de nombres
	ld b,007h		;0dbd   ; 7 filas de dos tiles...
	ld de,0c057h		;0dbf   ; ...a 0xC057, dejando un hueco entre cada dos
	bit 2,(ix+00dh)		;0dc2   ; con un solo sprite, o en estado 4, solo una fila
	jr z,lee_suelo_uno		;0dc6   ; un sprite: una fila
	ld a,(ix+018h)		;0dc8
	and 07fh		;0dcb   ; la lampara cayendo...
	cp 004h		;0dcd
	jr z,lee_suelo_uno		;0dcf   ; ...tambien una fila
L_0DD1:
	di			;0dd1   ; sin interrupciones mientras se lee la VRAM
L_0DD2:
	ld a,l			;0dd2   ; direccion de lectura (bit 6 a cero)
	out (0bfh),a		;0dd3   ; la direccion baja...
	ld a,h			;0dd5
	and 03fh		;0dd6   ; ...y la alta, sin bits de escritura
	out (0bfh),a		;0dd8
	ex (sp),hl			;0dda   ; tiempo para el VDP
	ex (sp),hl			;0ddb
	in a,(0beh)		;0ddc   ; el tile de la izquierda...
	ld (de),a			;0dde   ; a 0xC057, 0xC05B, 0xC05F...
	inc de			;0ddf
	inc de			;0de0
	in a,(0beh)		;0de1   ; ...y el de la derecha
	ld (de),a			;0de3   ; a 0xC059, 0xC05D, 0xC061...
	inc de			;0de4
	inc de			;0de5
	ld a,020h		;0de6   ; la fila de abajo, 32 tiles mas alla
	add a,l			;0de8
	ld l,a			;0de9
	ld a,h			;0dea
	adc a,000h		;0deb
	ld h,a			;0ded
	djnz L_0DD2		;0dee   ; las 7 filas
	ei			;0df0   ; interrupciones otra vez
	ld de,0c057h		;0df1   ; cada tile, sus dos bytes de propiedades (0x0E33)
	ld b,00eh		;0df4   ; 14 tiles
	bit 2,(ix+00dh)		;0df6
	jr z,L_0E2C		;0dfa   ; un sprite: 2
	ld a,(ix+018h)		;0dfc
	and 07fh		;0dff
	cp 004h		;0e01   ; la lampara: 2
	jr z,L_0E2C		;0e03
L_0E05:
	ld a,(de)			;0e05   ; el tile
	ld l,a			;0e06
	ld h,000h		;0e07
	add hl,hl			;0e09   ; por 2
	push bc			;0e0a
	ld bc,00e33h		;0e0b   ; la tabla 0x0E33
	add hl,bc			;0e0e
	ld bc,00002h		;0e0f   ; sus dos bytes sustituyen al tile y a su hueco
	ldir		;0e12
	pop bc			;0e14
	djnz L_0E05		;0e15   ; los 14
	call suelo_persona		;0e17   ; la propiedad que pisa
	ret			;0e1a
lee_suelo_uno:		; Un solo sprite: la fila de los pies, 30 tiles mas abajo
	ld b,001h		;0e1b
	ld de,0c05bh		;0e1d   ; a 0xC05B
	ld a,l			;0e20
	add a,01eh		;0e21   ; 30 tiles mas alla...
	ld l,a			;0e23
	ld a,h			;0e24
	adc a,000h		;0e25
	ld h,a			;0e27
	inc hl			;0e28   ; ...y 2 mas: la fila de abajo
	inc hl			;0e29
	jr L_0DD1		;0e2a
L_0E2C:
	ld b,002h		;0e2c
	ld de,0c05bh		;0e2e   ; a 0xC05B
	jr L_0E05		;0e31

; ----------------------------------------------------------------------
; DATOS tiles_propiedades: Dos bytes de propiedades por cada uno de los 256
;   tiles: suelo, pared, escalera, puerta
;   0x0e33..0x1033  (512 bytes)
DATA_tiles_propiedades:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e83  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0e93  ................
	defb 000h,00ch,000h,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ea3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0eb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ec3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ed3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ee3  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0ef3  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0f03  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0f13  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0f23  ................
	defb 000h,00ch,000h,000h,000h,011h,000h,000h,000h,011h,004h,019h,000h,008h,004h,008h	; 0f33  ................
	defb 004h,01ch,010h,00ch,000h,000h,000h,000h,010h,00ch,010h,001h,000h,000h,000h,000h	; 0f43  ................
	defb 000h,015h,000h,015h,000h,000h,000h,000h,000h,004h,004h,015h,004h,004h,000h,00ch	; 0f53  ................
	defb 080h,00ch,000h,00ch,081h,00ch,000h,019h,004h,018h,000h,00ch,000h,00ch,000h,00ch	; 0f63  ................
	defb 000h,008h,000h,00ch,004h,01ch,083h,00ch,000h,00ch,000h,011h,004h,00ch,000h,00ch	; 0f73  ................
	defb 000h,00ch,000h,00ch,000h,00ch,000h,00ch,082h,00ch,004h,00ch,000h,00ch,000h,00ch	; 0f83  ................
	defb 041h,01dh,041h,01ch,041h,01dh,040h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch	; 0f93  A.A.A.@.........
	defb 000h,00ch,004h,00ch,000h,01ch,000h,01ch,000h,01ch,004h,00ch,000h,00ch,000h,01ch	; 0fa3  ................
	defb 000h,00ch,000h,01ch,004h,01ch,000h,00ch,000h,00ch,022h,00ch,004h,00ch,000h,00ch	; 0fb3  ..........".....
	defb 000h,00ch,000h,00ch,000h,00ch,023h,00ch,004h,00ch,000h,01ch,000h,01ch,000h,01ch	; 0fc3  ......#.........
	defb 004h,00ch,000h,00ch,000h,01ch,000h,01ch,000h,01ch,004h,00ch,000h,00ch,000h,00ch	; 0fd3  ................
	defb 000h,010h,004h,00ch,000h,03ch,000h,00ch,002h,019h,003h,01dh,004h,008h,004h,004h	; 0fe3  .....<..........
	defb 002h,01dh,001h,01dh,000h,00ch,000h,00ch,000h,00ch,000h,00ch,000h,00ch,042h,01dh	; 0ff3  ..............B.
	defb 042h,00ch,042h,01dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1003  B.B.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,00ch,000h,00ch	; 1013  ............ ...
	defb 000h,008h,000h,008h,000h,004h,021h,00ch,000h,004h,000h,008h,000h,004h,000h,00ch	; 1023  ......!.........

; ======================================================================
; CODIGO 0x1033..0x1281  (590 bytes)
; ======================================================================


dir_persona:		; HL = la direccion en la tabla de nombres de la cabeza de la persona; (ix+0x14) la de los pies
	ld a,(iy+000h)		;1033   ; la fila: (Y + 3) / 8 por 32
	add a,003h		;1036   ; + 3...
	and 0f8h		;1038   ; ...redondeado a la fila (Y / 8 * 8)
	ld l,a			;103a
	ld h,000h		;103b
	add hl,hl			;103d   ; por 4: fila * 32
	add hl,hl			;103e
	ld c,003h		;103f   ; la columna, segun mire a un lado o al otro
	ld a,(0c08dh)		;1041
	and 004h		;1044
	jr nz,L_104A		;1046   ; mirando a la izquierda, +3
	ld c,004h		;1048   ; a la derecha, +4
L_104A:
	ld d,(iy+001h)		;104a   ; la X del sprite (o la del segundo sprite si esta agachado)
	bit 2,(ix+00eh)		;104d   ; saltando...
	jr z,L_105E		;1051
	ld a,(ix+018h)		;1053   ; ...y no es el agente...
	and 07fh		;1056
	dec a			;1058
	jr z,L_105E		;1059
	ld d,(iy+005h)		;105b   ; ...la X del segundo sprite
L_105E:
	ld a,d			;105e
	add a,c			;105f   ; X + 3 o 4...
	rrca			;1060   ; ...entre 8: la columna
	rrca			;1061
	rrca			;1062
	and 01fh		;1063
	ld e,a			;1065
	ld d,000h		;1066
	add hl,de			;1068   ; fila * 32 + columna
	ld de,03800h		;1069   ; sobre la tabla de nombres que se ve (la otra de 0xC001)
	ld a,(0c001h)		;106c
	cp 03ch		;106f   ; se dibuja en la 0x3C00: se ve la 0x3800
	jr z,L_1075		;1071
	ld d,03ch		;1073   ; si no, se ve la 0x3C00
L_1075:
	add hl,de			;1075
	push hl			;1076   ; cuatro filas mas abajo: los pies
	ld de,00080h		;1077   ; 4 filas (128 bytes) mas abajo
	add hl,de			;107a
	ld a,(0c08dh)		;107b
	and 004h		;107e   ; mirando a la derecha...
	jr z,L_1083		;1080
	inc hl			;1082   ; ...un tile mas alla
L_1083:
	ld (ix+014h),l		;1083   ; (ix+0x14/0x15): la direccion de los pies
	ld (ix+015h),h		;1086
	pop hl			;1089   ; HL: la cabeza
	ret			;108a
suelo_persona:		; (ix+0xC) = la propiedad del suelo que pisa la persona
	bit 2,(ix+00dh)		;108b   ; con un solo sprite, el tile de 0xC05C o 0xC05E
	jr z,L_10C2		;108f   ; un solo sprite
	ld a,(ix+018h)		;1091
	and 07fh		;1094
	cp 004h		;1096
	jr z,L_10C2		;1098   ; la lampara
	ld hl,0c067h		;109a   ; en el aire o saltando: 0xC067
	bit 0,(ix+00eh)		;109d   ; bit 0: aun no pisa
	jr nz,L_10D7		;10a1
	bit 5,(ix+00eh)		;10a3   ; bit 5: cayendo
	jr nz,L_10D7		;10a7
	ld hl,0c063h		;10a9   ; agachado: 0xC063
	bit 1,(ix+00eh)		;10ac   ; bit 1: agachado
	jr nz,L_10D7		;10b0
	ld hl,0c067h		;10b2
	ld a,(ix+018h)		;10b5   ; el agente de pie: tambien 0xC067
	and 07fh		;10b8
	dec a			;10ba
	jr z,L_10D7		;10bb   ; los enemigos de pie: 0xC05F
	ld hl,0c05fh		;10bd   ; de pie: 0xC05F
	jr L_10D7		;10c0
L_10C2:
	ld hl,0c05ch		;10c2
	ld a,(0c08dh)		;10c5   ; hacia donde mira
	and 004h		;10c8
	jr nz,L_10CE		;10ca   ; a la derecha, 0xC05C
	inc hl			;10cc   ; a la izquierda, 0xC05E
	inc hl			;10cd
L_10CE:
	ld a,(hl)			;10ce   ; el nibble alto
	rrca			;10cf
	rrca			;10d0
	rrca			;10d1
	rrca			;10d2
	and 00fh		;10d3
	jr L_10E0		;10d5
L_10D7:
	bit 2,(ix+006h)		;10d7   ; mirando a la derecha, el de la derecha
	jr z,L_10DF		;10db
	inc hl			;10dd   ; el de la derecha
	inc hl			;10de
L_10DF:
	ld a,(hl)			;10df
L_10E0:
	ld (ix+00ch),a		;10e0   ; (ix+0xC): la propiedad del suelo
	ret			;10e3
columna_vista:		; 0xC08D = el sentido en que mira o anda la persona
	bit 2,(ix+00eh)		;10e4
	jr z,L_10F1		;10e8   ; sin saltar, hacia donde mira
	ld a,(ix+007h)		;10ea   ; saltando, hacia donde va...
	and 00ch		;10ed
	jr nz,L_10F4		;10ef   ; ...si va hacia algun lado
L_10F1:
	ld a,(ix+006h)		;10f1
L_10F4:
	ld (0c08dh),a		;10f4
	ret			;10f7
direcciones_libres:		; Quita de (ix+7) las direcciones que la pared no deja
	bit 1,(ix+00eh)		;10f8
	ret nz			;10fc
	ld hl,0c068h		;10fd   ; lo que deja el tile de la cabeza (0xC068)
	bit 2,(ix+006h)		;1100
	jr z,L_1108		;1104   ; mirando a la izquierda: el de la izquierda
	inc hl			;1106
	inc hl			;1107
L_1108:
	ld a,(hl)			;1108
	and 00fh		;1109   ; bits 0-3: las direcciones que deja
	or 003h		;110b   ; arriba y abajo siempre
	ld c,(ix+007h)		;110d
	and c			;1110   ; lo que pide, menos lo que no deja
	ld (ix+007h),a		;1111
	ld hl,0c05ch		;1114   ; pared delante (bit 0 en 0xC05C, 0xC060 o 0xC064)?
	bit 3,(ix+006h)		;1117   ; andando a la derecha?
	jr z,L_111F		;111b
	inc hl			;111d   ; el de la derecha
	inc hl			;111e
L_111F:
	ld de,00004h		;111f   ; tres filas, de 4 en 4 bytes
	ld b,003h		;1122
L_1124:
	bit 0,(hl)		;1124   ; bit 0: pared
	jr nz,L_112C		;1126
	add hl,de			;1128
	djnz L_1124		;1129   ; las tres
	ret			;112b
L_112C:
	ld a,(ix+007h)		;112c   ; ...no se puede andar
	and 0f3h		;112f   ; sin izquierda ni derecha
	ld (ix+007h),a		;1131
	ret			;1134
sube_escalera:		; En el pie de una escalera y pulsando arriba o abajo, la persona la toma
	ld a,(ix+00eh)		;1135   ; ocupada en otra cosa: no
	and 00eh		;1138   ; agachado, saltando o fuera del suelo
	ret nz			;113a
	ld d,(ix+00ch)		;113b   ; (ix+0xC) bit 7: hay escalera
	bit 7,d		;113e
	ret z			;1140   ; sin escalera
	ld a,(0c04dh)		;1141   ; 0xC04D: los mandos que mueven a esta persona
	bit 1,d		;1144
	jr nz,L_114D		;1146   ; bit 1 de la escalera: baja
	and 001h		;1148   ; la de subida: arriba
	ret z			;114a   ; no pulsa
	jr L_1150		;114b
L_114D:
	and 002h		;114d   ; la de bajada: abajo
	ret z			;114f
L_1150:
	bit 7,(ix+010h)		;1150   ; ya en la escalera
	ret nz			;1154
	ld a,(ix+018h)		;1155
	and 07fh		;1158   ; el agente?
	dec a			;115a
	jr nz,L_1168		;115b   ; un enemigo: sin sonido
	ld a,093h		;115d   ; el agente: el sonido de la escalera...
	bit 1,d		;115f
	jr nz,L_1165		;1161   ; ...de subida (0x92) o de bajada (0x93)
	ld a,092h		;1163
L_1165:
	ld (0c2efh),a		;1165
L_1168:
	call al_centro		;1168   ; al centro del tile
	ld (ix+010h),080h		;116b   ; empieza
	ld (ix+00fh),009h		;116f   ; (ix+0xF): 9 cuadros por paso
	ld (ix+007h),001h		;1173   ; (ix+7) = 1: arriba
	ld a,(ix+00ch)		;1177   ; el sentido de la escalera
	and 001h		;117a   ; bit 0 de la escalera: a la derecha o a la izquierda
	inc a			;117c
	add a,a			;117d
	add a,a			;117e
	ld (ix+006h),a		;117f   ; hacia donde mira
	ret			;1182
en_ascensor:		; Si la persona esta en un ascensor, lo mueve con el mando o la espera
	ld (ix+01ah),0ffh		;1183   ; (ix+0x1A) = 0xFF: en ningun ascensor
	bit 6,(ix+010h)		;1187   ; bit 6: ya dentro
	jr nz,L_1192		;118b   ; ya dentro
	bit 6,(ix+00ch)		;118d   ; (ix+0xC) bit 6: el suelo es un ascensor
	ret z			;1191   ; no hay ascensor
L_1192:
	call ascensor_de_persona		;1192   ; que ascensor, por la columna
	ld l,(ix+00eh)		;1195   ; L: la postura
	ld a,(ix+018h)		;1198
	and 07fh		;119b
	dec a			;119d
	jp nz,enemigo_en_ascensor		;119e   ; un enemigo
	ld b,(ix+00ch)		;11a1   ; B: lo que pisa
	push ix		;11a4
	ld ix,0c260h		;11a6   ; IX: su ascensor
	add ix,de		;11aa
	ld c,(ix+001h)		;11ac   ; C: la espera del ascensor
	bit 6,(ix+003h)		;11af   ; ascensor sin pintar (bit 6)
	jr nz,L_121D		;11b3   ; sin pintar: arranca si esta en una planta
	ld a,(ix+002h)		;11b5   ; entre dos plantas: el ruido del ascensor (0x90)...
	and a			;11b8
	jr z,L_11C7		;11b9   ; parado en una planta: sin ruido
	ld a,(0c2efh)		;11bb   ; ...si no suena la musica 0x82
	cp 082h		;11be
	jr z,L_11C7		;11c0
	ld a,090h		;11c2
	ld (0c2efh),a		;11c4
L_11C7:
	ld a,b			;11c7   ; en las puertas de la cabina (0x10 o 0x42) no se mueve
	cp 010h		;11c8
	jr z,L_121D		;11ca   ; en la puerta de la cabina no
	cp 042h		;11cc
	jr z,L_121D		;11ce   ; en la cabina vacia no
	ld a,c			;11d0   ; solo en una planta
	and 007h		;11d1
	jr nz,L_1221		;11d3   ; entre plantas: nada
	ld a,(ix+003h)		;11d5   ; en un extremo (bits 2 y 3)...
	and 00ch		;11d8   ; bits 2-3: arriba o abajo del todo
	jr z,L_11F2		;11da   ; en medio
	ld a,(0c04dh)		;11dc   ; ...y pulsando hacia donde ya no va: se queda
	and 003h		;11df   ; lo que pulsa (arriba/abajo)
	ld b,a			;11e1
	ld a,(ix+003h)		;11e2   ; el extremo en el que esta...
	rrca			;11e5
	rrca			;11e6
	and 003h		;11e7   ; ...a los bits 0-1
	and b			;11e9   ; pide ir mas alla?
	jr z,L_11F2		;11ea
	ld (ix+001h),080h		;11ec   ; espera larga y nada
	jr L_1221		;11f0
L_11F2:
	ld a,l			;11f2   ; la postura del agente
	and 0b0h		;11f3
	jr nz,L_1216		;11f5   ; agachado o cayendo: no manda
	ld a,(0c04dh)		;11f7   ; pulsa arriba o abajo
	and 003h		;11fa
	jr z,L_1216		;11fc   ; sin pulsar
	ld b,a			;11fe   ; el ascensor va hacia alli...
	ld a,(ix+003h)		;11ff
	and 0fch		;1202   ; el sentido nuevo
	or b			;1204
	ld (ix+003h),a		;1205   ; (ix+3) bits 0-1
	ld a,(ix+001h)		;1208   ; ...enseguida
	and 007h		;120b   ; la espera a menos de 8
	ld (ix+001h),a		;120d
L_1210:
	set 7,(ix+003h)		;1210   ; bit 7: el agente va dentro y la vista le sigue
	jr L_1221		;1214   ; hecho
L_1216:
	ld a,c			;1216
	and 0f8h		;1217   ; la espera larga se acabo?
	jr z,L_1210		;1219   ; si: el ascensor sigue al agente
	jr L_1221		;121b
L_121D:
	ld a,c			;121d
	and a			;121e   ; sin espera
	jr z,L_1210		;121f   ; ...arranca con el
L_1221:
	pop ix		;1221
	ret			;1223
enemigo_en_ascensor:		; Un enemigo en un ascensor lo mueve hacia donde quiere ir
	ld h,000h		;1224   ; H = 0
	ld a,(0c17eh)		;1226   ; 0xC17E: el ascensor del agente (su (ix+0x1A))
	cp 0ffh		;1229
	jr z,L_123D		;122b   ; el agente no esta en ninguno
	cp (ix+01ah)		;122d
	jr nz,L_123D		;1230   ; el agente esta en otro
	ld a,(0c170h)		;1232   ; el agente esta en la cabina...
	cp 040h		;1235
	ret z			;1237   ; ...(0x40 o 0x41): el que manda es el
	cp 041h		;1238
	ret z			;123a
	ld h,001h		;123b   ; si no, H = 1: el agente va encima
L_123D:
	ld a,(ix+00ch)		;123d
	cp 042h		;1240   ; en la cabina vacia no
	ret z			;1242
	push ix		;1243
	ld ix,0c260h		;1245
	add ix,de		;1249   ; IX: su ascensor
	bit 6,(ix+003h)		;124b
	jr nz,L_1221		;124f   ; sin pintar
	ld a,(ix+001h)		;1251
	and 007h		;1254
	jr nz,L_1221		;1256   ; entre plantas
	ld a,l			;1258
	and 0b0h		;1259
	jr nz,L_1221		;125b   ; el enemigo agachado o cayendo
	ld a,(0c04dh)		;125d
	and 003h		;1260
	jr z,L_1221		;1262   ; su mando no pide nada
	ld b,a			;1264
	ld a,(ix+003h)		;1265
	and 0fch		;1268   ; el sentido nuevo
	or b			;126a
	ld (ix+003h),a		;126b
	ld a,(ix+001h)		;126e
	and 007h		;1271   ; la espera a menos de 8
	ld (ix+001h),a		;1273
	bit 0,h		;1276
	jr z,L_127E		;1278   ; el agente no va
	set 7,(ix+003h)		;127a   ; la vista sigue al agente
L_127E:
	pop ix		;127e
	ret			;1280

; ----------------------------------------------------------------------
; DATOS ascensor_columna: El ascensor de cada columna (0xFF ninguno, 0x0B o
;   0x0C: dos segun la altura)
;   0x1281..0x12a1  (32 bytes)
DATA_ascensor_columna:
	defb 0ffh,0ffh,00bh,00bh,00bh,0ffh,00ah,00ah,00ah,0ffh,009h,009h,009h,0ffh,00ch,00ch	; 1281  ................
	defb 00ch,0ffh,007h,007h,007h,0ffh,006h,006h,006h,0ffh,003h,003h,003h,0ffh,0ffh,0ffh	; 1291  ................

; ======================================================================
; CODIGO 0x12a1..0x131d  (124 bytes)
; ======================================================================


ascensor_de_persona:		; DE = desplazamiento de 13 bytes del ascensor bajo la persona; (ix+0x1A) su numero
	ld a,(ix+014h)		;12a1   ; la columna de los pies
	and 01fh		;12a4   ; de 0 a 31
	ld e,a			;12a6
	ld d,000h		;12a7
	ld hl,01281h		;12a9   ; la tabla 0x1281
	add hl,de			;12ac
	ld a,(hl)			;12ad
	cp 0ffh		;12ae   ; ninguno
	jr z,L_12E5		;12b0
	cp 00bh		;12b2   ; columna 0x0B: el 2 o el 5 segun la altura
	jr z,L_12D8		;12b4
	cp 00ch		;12b6   ; columna 0x0C: el 0, el 1, el 4 o el 8 segun la altura
	jr nz,L_12E5		;12b8
	call altura_persona		;12ba
	cp 060h		;12bd   ; por encima de 0x60: el 0
	jr c,L_12CD		;12bf
	cp 078h		;12c1   ; por encima de 0x78: el 1
	jr c,L_12D0		;12c3
	cp 096h		;12c5   ; por encima de 0x96: el 4
	jr c,L_12D4		;12c7
	ld a,008h		;12c9   ; si no, el 8
	jr L_12E5		;12cb
L_12CD:
	sub a			;12cd
	jr L_12E5		;12ce
L_12D0:
	ld a,001h		;12d0
	jr L_12E5		;12d2
L_12D4:
	ld a,004h		;12d4
	jr L_12E5		;12d6
L_12D8:
	call altura_persona		;12d8
	cp 084h		;12db   ; por encima de 0x84: el 2
	jr c,L_12E3		;12dd
	ld a,005h		;12df   ; si no, el 5
	jr L_12E5		;12e1
L_12E3:
	ld a,002h		;12e3
L_12E5:
	ld (ix+01ah),a		;12e5   ; por 13
	ld e,a			;12e8   ; A * 13 = A * 16 - A - 2A
	add a,a			;12e9
	ld d,a			;12ea
	add a,a			;12eb
	add a,a			;12ec
	add a,a			;12ed
	sub e			;12ee
	sub d			;12ef
	ld e,a			;12f0   ; DE = el desplazamiento
	ld d,000h		;12f1
	ret			;12f3
altura_persona:		; A = la planta (en pixeles / 8) de los pies de la persona, contada en el edificio
	ld h,(ix+015h)		;12f4   ; HL = (ix+0x14), la direccion de los pies
	ld l,(ix+014h)		;12f7
	ld de,03840h		;12fa
	ld a,(0c001h)		;12fd   ; la tabla que se ve...
	cp 03ch		;1300
	jr z,L_1306		;1302
	ld d,03ch		;1304   ; ...0x3C40 o 0x3840
L_1306:
	and a			;1306
	sbc hl,de		;1307   ; menos el principio de la vista
	ld a,h			;1309   ; la fila: H * 8...
	add a,a			;130a
	add a,a			;130b
	add a,a			;130c
	and 018h		;130d
	ld d,a			;130f   ; ...y los tres bits altos de L
	ld a,l			;1310
	rlca			;1311
	rlca			;1312
	rlca			;1313
	and 007h		;1314
	or d			;1316
	ld d,a			;1317   ; D = la fila en la vista
	ld a,(0c030h)		;1318   ; mas la vista
	add a,d			;131b
	ret			;131c

; ----------------------------------------------------------------------
; DATOS sin_uso_altura: CODIGO SIN USO (22 bytes): la segunda mitad de 0x12F4
;   repetida (sbc hl,de ... ret). Nadie salta a 0x131D: no aparece en ninguna
;   tabla ni en ningun call, jp o jr
;   0x131d..0x1333  (22 bytes)
DATA_sin_uso_altura:
	defb 0edh,052h,07ch,087h,087h,087h,0e6h,018h,057h,07dh,007h,007h,007h,0e6h,007h,0b2h	; 131d  .R|.....W}......
	defb 057h,03ah,030h,0c0h,082h,0c9h	; 132d

; ======================================================================
; CODIGO 0x1333..0x155f  (556 bytes)
; ======================================================================


bajo_cabina:		; La cabina baja sobre la persona: si la pilla de lleno queda aplastada; si solo de un lado, se aparta 4 pixeles
	bit 2,(ix+00eh)		;1333   ; con un solo sprite no
	ret nz			;1337
	ld a,(0c030h)		;1338   ; con la vista arriba del todo (menos de 0x0B) no
	cp 00bh		;133b
	ret c			;133d
	ld a,(ix+00ch)		;133e   ; 0x42: de pie sobre el techo de una cabina
	cp 042h		;1341
	jr z,contra_techo		;1343
	and a			;1345   ; 0: nada
	ret z			;1346
	cp 005h		;1347   ; en el suelo de una planta (1-4)
	ret nc			;1349   ; 5 o mas: otra cosa
	ld d,000h		;134a   ; D: bit 0 izquierda, bit 1 derecha
	ld a,(0c05bh)		;134c   ; el suelo de la cabina (0x41) a la altura del pecho, a la izquierda?
	cp 041h		;134f
	jr nz,L_1354		;1351
	inc d			;1353   ; bit 0
L_1354:
	ld a,(0c05dh)		;1354   ; y a la derecha?
	cp 041h		;1357
	jr nz,L_135D		;1359
	set 1,d		;135b   ; bit 1
L_135D:
	ld a,d			;135d
	and a			;135e
	ret z			;135f   ; ninguno: nada
	cp 003h		;1360   ; de lleno: aplastado
	jp z,bajo_cabina_lleno		;1362
	cp 001h		;1365   ; solo la izquierda?
	ld a,(iy+001h)		;1367   ; solo de un lado: se aparta 4 pixeles
	ld b,004h		;136a   ; B = +4
	jr z,L_1378		;136c
	and 007h		;136e
	cp 004h		;1370   ; la X en el tile: 4 justo...
	jr z,L_1394		;1372
	jr nc,L_13A4		;1374   ; ...mas: se ajusta
	jr L_1384		;1376   ; menos: se corre
L_1378:
	and 007h		;1378   ; solo la derecha
	cp 004h		;137a
	jr z,L_139D		;137c   ; en el centro justo
	cp 005h		;137e
	jr c,L_13A4		;1380   ; poco: se ajusta
	ld b,0fch		;1382   ; B = -4
L_1384:
	ld a,(iy+001h)		;1384   ; se corre 4 pixeles...
	add a,b			;1387
	ld (iy+001h),a		;1388   ; ...los dos sprites
	ld (iy+005h),a		;138b
	call lee_suelo		;138e   ; y mira otra vez
	jp bajo_cabina_lleno		;1391   ; aun asi: aplastado
L_1394:
	bit 2,(ix+006h)		;1394
	jp nz,bajo_cabina_lleno		;1398   ; mirando a la izquierda: aplastado
	jr L_13A4		;139b
L_139D:
	bit 3,(ix+006h)		;139d   ; mirando a la derecha?
	jp nz,bajo_cabina_lleno		;13a1   ; aplastado
L_13A4:
	ld a,(iy+001h)		;13a4   ; la X al principio del tile...
	and 0f8h		;13a7
	add a,b			;13a9   ; ...mas 4 o menos 4
	ld (iy+001h),a		;13aa
	ld (iy+005h),a		;13ad
	jp lee_suelo		;13b0   ; y mira otra vez
contra_techo:		; Sobre el techo de la cabina y con el techo de la planta (0x04) o una puerta al pecho: aplastado
	ld a,(0c05bh)		;13b3
	cp 004h		;13b6   ; el techo de la planta (4) a la izquierda?
	jr z,L_13C8		;13b8
	and 020h		;13ba   ; o una puerta (bit 5)?
	jr nz,L_13C8		;13bc
	ld a,(0c05dh)		;13be
	cp 004h		;13c1   ; a la derecha?
	jr z,L_13C8		;13c3
	and 020h		;13c5
	ret z			;13c7   ; nada: sigue
L_13C8:
	bit 0,(ix+00eh)		;13c8
	jr z,L_13DE		;13cc   ; aun no pisa
	ld a,(iy+000h)		;13ce   ; de pie: los sprites 8 mas abajo
	add a,008h		;13d1
	ld (iy+000h),a		;13d3
	ld a,(iy+004h)		;13d6
	add a,008h		;13d9
	ld (iy+004h),a		;13db
L_13DE:
	ld b,001h		;13de   ; B = 1, C = 0x95: un enemigo
	ld c,095h		;13e0
	ld a,(ix+018h)		;13e2
	and 07fh		;13e5
	dec a			;13e7   ; el agente?
	jr nz,L_13ED		;13e8
	dec b			;13ea   ; B = 0, C = 0x94
	ld c,094h		;13eb
L_13ED:
	ld a,(ix+00dh)		;13ed
	and 0fch		;13f0
	or b			;13f2   ; (ix+0xD) bits 0-1: el dibujo de aplastado
	ld (ix+00dh),a		;13f3
	ld a,c			;13f6
	ld (0c2efh),a		;13f7   ; el sonido
aplastado:		; Aplastado: los sprites se juntan y el ascensor se para
	ld a,(iy+000h)		;13fa
	add a,008h		;13fd   ; el de arriba baja 8...
	ld (iy+000h),a		;13ff
	ld a,(iy+004h)		;1402
	sub 008h		;1405   ; ...y el de abajo sube 8: queda la mitad
	ld (iy+004h),a		;1407
	bit 1,(ix+00eh)		;140a
	jr nz,aplastado_cuenta		;140e   ; agachado: sin parar el ascensor
	push ix		;1410   ; su ascensor se para (bit 6) y la vista deja de seguirle (bit 7)
	ld ix,0c260h		;1412   ; el ascensor de la persona...
	ld a,(ix+01ah)		;1416   ; ...(ix+0x1A)...
	ld e,a			;1419
	add a,a			;141a
	ld d,a			;141b
	add a,a			;141c
	add a,a			;141d
	add a,a			;141e
	sub e			;141f   ; ...por 13
	sub d			;1420
	ld e,a			;1421
	ld d,000h		;1422
	add ix,de		;1424
	set 6,(ix+003h)		;1426   ; parado
	res 7,(ix+003h)		;142a   ; y sin seguir al agente
	pop ix		;142e
aplastado_cuenta:		; (ix+0xE) = 0x40 durante 0x60 cuadros, con el dibujo 0xB8
	ld (ix+00eh),040h		;1430
	res 2,(ix+00dh)		;1434   ; un solo sprite
	ld (ix+007h),000h		;1438   ; quieto
	ld (ix+00fh),060h		;143c
	ld (ix+008h),0b8h		;1440   ; la animacion 0xB8
	ld a,(ix+018h)		;1444
	and 07fh		;1447
	dec a			;1449
	ret z			;144a   ; el agente: nada mas
	ld a,(0c17eh)		;144b   ; un enemigo aplastado por el ascensor en el que va el agente...
	cp (ix+01ah)		;144e   ; en el ascensor del agente?
	ret nz			;1451
	ld a,(0c170h)		;1452   ; y el agente...
	ld d,a			;1455
	and 040h		;1456   ; ...dentro de la cabina (0x40-0x43)...
	ret z			;1458
	ld a,d			;1459
	cp 042h		;145a   ; ...y no encima (0x42)
	ret z			;145c
	ld de,00003h		;145d   ; 300 puntos (00 03 00)
	ld c,000h		;1460
	call suma_puntos		;1462
	ret			;1465
bajo_cabina_lleno:		; Aplastado de lleno: 16 pixeles mas abajo y el ascensor parado
	ld b,001h		;1466
	ld c,095h		;1468
	ld a,(ix+018h)		;146a   ; el sonido: 0x94 el agente, 0x95 un enemigo
	and 07fh		;146d
	dec a			;146f
	jr nz,L_1476		;1470
	ld b,000h		;1472   ; el agente
	ld c,094h		;1474
L_1476:
	ld a,(ix+00dh)		;1476
	and 0fch		;1479
	or b			;147b
	ld (ix+00dh),a		;147c   ; el dibujo
	ld a,c			;147f
	ld (0c2efh),a		;1480   ; el sonido
	bit 1,(ix+00eh)		;1483
	jp nz,aplastado		;1487   ; agachado: como contra el techo
	ld a,(iy+000h)		;148a   ; 16 pixeles mas abajo
	add a,010h		;148d
	ld (iy+000h),a		;148f
	ld a,(ix+014h)		;1492   ; sus pies, 4 filas mas arriba en la tabla
	sub 080h		;1495
	ld (ix+014h),a		;1497
	call ascensor_de_persona		;149a   ; su ascensor...
	push ix		;149d
	ld ix,0c260h		;149f
	add ix,de		;14a3
	set 6,(ix+003h)		;14a5   ; ...parado
	res 7,(ix+003h)		;14a9   ; y sin seguir al agente
	pop ix		;14ad
	jp aplastado_cuenta		;14af   ; la cuenta
entra_puerta:		; Delante de una puerta y pulsando arriba: la persona entra
	bit 5,(ix+010h)		;14b2   ; ya entrando
	ret nz			;14b6
	ld a,(ix+00ch)		;14b7   ; (ix+0xC) bit 5: hay puerta
	ld c,a			;14ba
	and 020h		;14bb   ; la puerta?
	ret z			;14bd
	ld a,(ix+00eh)		;14be
	and 00eh		;14c1   ; agachado, saltando o en el aire: no
	ret nz			;14c3
	ld a,c			;14c4
	and 002h		;14c5   ; bit 1 de la puerta: solo para el agente
	ld d,(ix+018h)		;14c7
	ld a,d			;14ca
	jr z,L_14D3		;14cb   ; solo para enemigos
	and 07fh		;14cd
	dec a			;14cf
	jr nz,L_14D7		;14d0   ; un enemigo, en la del agente: no
	ret			;14d2
L_14D3:
	and 07fh		;14d3   ; la del agente...
	dec a			;14d5
	ret nz			;14d6   ; ...un enemigo no
L_14D7:
	ld a,(0c04dh)		;14d7   ; pulsa arriba
	and 001h		;14da
	ret z			;14dc   ; no pulsa arriba
	ld a,d			;14dd
	and 07fh		;14de
	dec a			;14e0
	jr nz,L_14EF		;14e1   ; un enemigo: sin sonido
	ld a,(0c2efh)		;14e3   ; el agente: el sonido de la puerta (0x86)
	cp 082h		;14e6
	jr z,L_14EF		;14e8   ; la muerte del agente no se corta
	ld a,086h		;14ea
	ld (0c2efh),a		;14ec
L_14EF:
	call al_centro		;14ef   ; al centro del tile
	ld d,(iy+001h)		;14f2   ; la X
	ld a,c			;14f5
	and 001h		;14f6   ; el lado de la puerta
	jr nz,L_14FF		;14f8
	ld a,d			;14fa
	sub 003h		;14fb   ; 3 a la izquierda...
	jr L_1502		;14fd
L_14FF:
	ld a,d			;14ff
	add a,003h		;1500   ; ...o 3 a la derecha
L_1502:
	ld (ix+011h),a		;1502   ; (ix+0x11/0x12): donde reaparece
	ld a,(iy+000h)		;1505
	ld (ix+012h),a		;1508   ; y la Y
	ld a,c			;150b
	and 001h		;150c
	inc a			;150e   ; mira hacia la puerta
	add a,a			;150f
	add a,a			;1510
	ld (ix+006h),a		;1511
	ld (ix+007h),a		;1514   ; y anda hacia ella
	ld (ix+000h),040h		;1517   ; velocidad 0.25
	set 7,(ix+008h)		;151b   ; animando
	ld (ix+010h),020h		;151f
	ld (ix+00fh),000h		;1523   ; la cuenta a cero
	ret			;1527
al_centro:		; Corre la X de la persona al centro del tile por el lado al que mira
	ld d,(iy+001h)		;1528
	ld a,(iy+001h)		;152b   ; la X dentro del tile
	and 007h		;152e
	ld b,a			;1530
	bit 3,(ix+006h)		;1531   ; mira a la derecha?
	jr nz,L_1540		;1535
	ld a,b			;1537
	cp 005h		;1538   ; a la izquierda: 5 o mas...
	ret c			;153a
	ld a,d			;153b
	add a,004h		;153c   ; ...4 mas
	jr L_1547		;153e
L_1540:
	ld a,b			;1540
	cp 004h		;1541   ; a la derecha: menos de 4...
	ret nc			;1543
	ld a,d			;1544
	sub 004h		;1545   ; ...4 menos
L_1547:
	ld (iy+001h),a		;1547
	ld (iy+005h),a		;154a   ; los dos sprites
	ret			;154d
en_escalera:		; Si la persona esta en la escalera, su paso segun (ix+0x10) and 0x0F (tabla 0x155F)
	bit 7,(ix+010h)		;154e
	ret z			;1552   ; no esta en la escalera
	ld a,(ix+010h)		;1553
	and 00fh		;1556   ; el paso
	ld de,0155fh		;1558   ; la tabla 0x155F
	call lee_puntero		;155b
	jp (hl)			;155e   ; al paso

; ----------------------------------------------------------------------
; DATOS pasos_escalera: Los 9 pasos de la escalera
;   0x155f..0x1571  (18 bytes)
DATA_pasos_escalera:
	defb 071h,015h,0c3h,015h,0c3h,015h,0c3h,015h,0c3h,015h,0c3h,015h,0c3h,015h,04ah,017h	; 155f  q.............J.
	defb 080h,017h	; 156f

; ======================================================================
; CODIGO 0x1571..0x15b3  (66 bytes)
; ======================================================================


escalera_entra:		; Paso 0: espera y desaparece para pasar al otro piso
	dec (ix+00fh)		;1571
	ret nz			;1574   ; aun no
	ld hl,015bbh		;1575   ; la tabla de los enemigos (0x15BB)
	ld a,(ix+00ch)		;1578   ; el tipo de escalera...
	and 003h		;157b
	add a,a			;157d   ; ...por 2
	ld e,a			;157e
	ld d,000h		;157f
	ld a,(ix+018h)		;1581
	and 07fh		;1584
	dec a			;1586
	jr nz,L_158C		;1587   ; un enemigo
	ld hl,015b3h		;1589   ; la del agente (0x15B3)
L_158C:
	add hl,de			;158c
	ld a,(hl)			;158d   ; (ix+0x11): la X de salida
	ld (ix+011h),a		;158e
	inc hl			;1591
	ld a,(hl)			;1592   ; (ix+0x12): la Y de salida, relativa
	add a,(iy+000h)		;1593
	ld (ix+012h),a		;1596
	ld (ix+007h),000h		;1599   ; quieto
	ld a,0feh		;159d   ; los sprites fuera de la pantalla (0xFE)
	ld (iy+001h),a		;159f
	ld (iy+005h),a		;15a2
	ld (iy+000h),a		;15a5
	ld (iy+004h),a		;15a8
	inc (ix+010h)		;15ab   ; al paso 1
	ld (ix+00fh),001h		;15ae   ; enseguida
	ret			;15b2

; ----------------------------------------------------------------------
; DATOS escalera_salida: Donde reaparece la persona, por tipo de escalera:
;   agente y enemigos
;   0x15b3..0x15c3  (16 bytes)
DATA_escalera_salida:
	defb 00ch,000h,0dch,000h,0bch,000h,02ch,000h,00ch,0d0h,0dch,0d0h,0bch,030h,02ch,030h	; 15b3  ......,......0,0

; ======================================================================
; CODIGO 0x15c3..0x1686  (195 bytes)
; ======================================================================


escalera_anda:		; Pasos 1-6: cada 8 cuadros redibuja la escalera de la planta
	dec (ix+00fh)		;15c3
	jr nz,escalera_espera		;15c6   ; entre pasos
	ld (ix+00fh),008h		;15c8   ; 8 cuadros por paso
	ld a,(ix+018h)		;15cc
	and 07fh		;15cf
	dec a			;15d1
	jr nz,L_15F2		;15d2   ; un enemigo
	ld bc,01686h		;15d4
	call escalera_tiles		;15d7
	ld hl,016eah		;15da   ; los tiles del agente en la escalera
	call escalera_dibujo		;15dd
	ld a,(ix+00ch)		;15e0   ; hacia donde va la escalera...
	and 003h		;15e3
	ld c,a			;15e5
	ld b,000h		;15e6
	ld hl,016e6h		;15e8   ; ...en la tabla 0x16E6
	add hl,bc			;15eb
	ld a,(hl)			;15ec
	ld (0c056h),a		;15ed   ; 0xC056: la vista sigue al agente por la escalera
	jr L_1608		;15f0
L_15F2:
	ld bc,016b6h		;15f2   ; el enemigo: tiles de 0x16B6 y 0x171A
	call escalera_tiles		;15f5
	ld hl,0171ah		;15f8   ; los tiles del enemigo
	call escalera_dibujo		;15fb
	jr L_1608		;15fe
escalera_espera:		; Entre dos pasos
	ld de,00000h		;1600
	call dentro_de_vista		;1603   ; aun dentro de la vista?
	jr L_160D		;1606
L_1608:
	ld hl,0c055h		;1608
	set 0,(hl)		;160b   ; redibujar
L_160D:
	set 7,(ix+00dh)		;160d   ; bit 7 de (ix+0xD): pintar este paso
	ret			;1611
escalera_tiles:		; DE = los tiles del paso, por tipo de escalera (12 bytes cada uno)
	ld a,(ix+00ch)		;1612
	and 003h		;1615   ; el tipo de escalera...
	add a,a			;1617   ; ...por 12
	add a,a			;1618
	ld l,a			;1619
	add a,a			;161a
	add a,l			;161b
	ld l,a			;161c
	ld h,000h		;161d
	ld a,(ix+010h)		;161f   ; el paso...
	and 00fh		;1622
	dec a			;1624
	add a,a			;1625   ; ...por 2
	ld e,a			;1626
	ld d,000h		;1627
	add hl,de			;1629
	add hl,bc			;162a
	ld e,(hl)			;162b   ; DE = el desplazamiento del paso
	inc hl			;162c
	ld d,(hl)			;162d
dentro_de_vista:		; Si HL cae fuera de la tabla de nombres que se ve, el actor desaparece (0x318D)
	call dir_en_tabla		;162e   ; la nueva direccion en la tabla que se dibuja
	ld e,l			;1631   ; DE: la direccion
	ld d,h			;1632
	ld bc,03800h		;1633   ; el final de la vista...
	push hl			;1636
	ld a,(0c001h)		;1637
	cp 038h		;163a
	jr z,L_1640		;163c
	ld b,03ch		;163e   ; ...en la tabla de 0x3C00
L_1640:
	ld hl,002c0h		;1640   ; 0x2C0 mas alla
	add hl,bc			;1643
	ld b,h			;1644
	ld c,l			;1645
	pop hl			;1646
	and a			;1647
	sbc hl,bc		;1648   ; pasado: fuera
	jr nc,L_165D		;164a
	ex de,hl			;164c   ; el principio...
	ld bc,03840h		;164d   ; ...0x40 mas alla
	ld a,(0c001h)		;1650
	cp 038h		;1653
	jr z,L_1659		;1655
	ld b,03ch		;1657
L_1659:
	and a			;1659
	sbc hl,bc		;165a   ; antes: fuera
	ret nc			;165c   ; dentro
L_165D:
	jp borra_actor		;165d
escalera_dibujo:		; (ix+0x16/0x17): el dibujo del paso, en la tabla de HL
	ld a,(ix+00ch)		;1660
	and 003h		;1663   ; el tipo de escalera...
	add a,a			;1665   ; ...por 4
	add a,a			;1666
	ld c,a			;1667
	ld b,000h		;1668
	add hl,bc			;166a
	ld a,(ix+010h)		;166b   ; el paso...
	and 00fh		;166e
	dec a			;1670
	rrca			;1671   ; ...entre 2...
	and 003h		;1672
	add a,a			;1674   ; ...por 16
	add a,a			;1675
	add a,a			;1676
	add a,a			;1677
	ld c,a			;1678
	ld b,000h		;1679
	add hl,bc			;167b
	ld (ix+016h),l		;167c   ; (ix+0x16/0x17): los tiles de este paso
	ld (ix+017h),h		;167f
	inc (ix+010h)		;1682   ; el paso siguiente
	ret			;1685

; ----------------------------------------------------------------------
; DATOS escalera_trozos: Tiles de los pasos de la escalera
;   0x1686..0x174a  (196 bytes)
DATA_escalera_trozos:
	defb 0bfh,0ffh,020h,000h,0dfh,0ffh,020h,000h,0dfh,0ffh,020h,000h,0c0h,0ffh,020h,000h	; 1686  .. ... ... ... .
	defb 0e1h,0ffh,020h,000h,0e1h,0ffh,020h,000h,0beh,0ffh,0e0h,0ffh,01fh,000h,0e0h,0ffh	; 1696  .. ... .........
	defb 01fh,000h,0e0h,0ffh,0c1h,0ffh,0e0h,0ffh,021h,000h,0e0h,0ffh,021h,000h,0e0h,0ffh	; 16a6  ........!...!...
	defb 09fh,0ffh,000h,000h,0bfh,0ffh,000h,000h,0bfh,0ffh,000h,000h,0a0h,0ffh,000h,000h	; 16b6  ................
	defb 0c1h,0ffh,000h,000h,0c1h,0ffh,000h,000h,0deh,0ffh,000h,000h,03fh,000h,000h,000h	; 16c6  ............?...
	defb 03fh,000h,000h,000h,0e1h,0ffh,000h,000h,041h,000h,000h,000h,041h,000h,000h,000h	; 16d6  ?.......A...A...
	defb 001h,001h,002h,002h,06ah,06bh,06ch,06dh,066h,067h,068h,069h,060h,061h,088h,088h	; 16e6  ....jklmfghi`a..
	defb 063h,064h,088h,088h,06ah,06bh,06ch,06dh,066h,067h,068h,069h,060h,061h,080h,062h	; 16f6  cd..jklmfghi`a.b
	defb 063h,064h,065h,080h,06ah,06bh,088h,088h,066h,067h,088h,088h,060h,061h,080h,062h	; 1706  cde.jk..fg..`a.b
	defb 063h,064h,065h,080h,078h,079h,07ah,07bh,074h,075h,076h,077h,06eh,06fh,088h,088h	; 1716  cde.xyz{tuvwno..
	defb 071h,072h,088h,088h,078h,079h,07ah,07bh,074h,075h,076h,077h,06eh,06fh,080h,070h	; 1726  qr..xyz{tuvwno.p
	defb 071h,072h,073h,080h,078h,079h,088h,088h,074h,075h,088h,088h,06eh,06fh,080h,070h	; 1736  qrs.xy..tu..no.p
	defb 071h,072h,073h,080h	; 1746

; ======================================================================
; CODIGO 0x174a..0x18e1  (407 bytes)
; ======================================================================


escalera_sale:		; Paso 7: la persona aparece en el otro piso
	dec (ix+00fh)		;174a
	ret nz			;174d   ; aun no
	ld a,(ix+011h)		;174e   ; reaparece en (ix+0x11), (ix+0x12)
	ld (iy+001h),a		;1751
	ld (iy+005h),a		;1754   ; los dos sprites
	ld a,(ix+012h)		;1757
	ld (iy+000h),a		;175a
	add a,010h		;175d   ; el de abajo, 16 mas abajo
	ld (iy+004h),a		;175f
	ld a,001h		;1762
	ld (0c055h),a		;1764   ; redibujar
	inc (ix+010h)		;1767   ; al paso 8
	ld (ix+007h),002h		;176a   ; anda hacia abajo...
	ld (ix+00fh),008h		;176e   ; ...8 cuadros
	ld a,(ix+00ch)		;1772   ; hacia el lado de la escalera
	and 001h		;1775
	inc a			;1777
	add a,a			;1778
	add a,a			;1779
	ld (ix+006h),a		;177a
	jp pon_patrones		;177d   ; sus patrones
escalera_fin:		; Paso 8: espera y vuelve a andar
	dec (ix+00fh)		;1780
	ret nz			;1783   ; aun no
	sub a			;1784
	ld (ix+007h),a		;1785   ; quieto y fuera de la escalera
	ld (ix+010h),a		;1788
	ret			;178b
pantalla_titulo:		; Apaga, borra la VRAM y carga los graficos del titulo
	call pausa_larga		;178c   ; una pausa
	call estado_vdp		;178f   ; baja la peticion del VDP
	call registros_vdp		;1792   ; los registros del VDP
	ld hl,00000h		;1795   ; los 16 KB de VRAM a cero
	ld bc,04000h		;1798
	sub a			;179b
	call llena_vram		;179c
	call graficos_titulo		;179f   ; los patrones y colores del titulo
	ld hl,069c0h		;17a2   ; los sprites, comprimidos
	ld de,01800h		;17a5
	ld bc,00800h		;17a8   ; 64 patrones de 16x16
	call descomprime		;17ab
	ld hl,03800h		;17ae   ; la tabla de nombres a espacios
	ld bc,00300h		;17b1   ; 768 tiles
	ld a,020h		;17b4
	call llena_vram		;17b6
	ld hl,03b00h		;17b9   ; los atributos de sprites a 0xF0 (fuera)
	ld bc,00080h		;17bc   ; los 128 bytes
	ld a,0f0h		;17bf
	call llena_vram		;17c1
	call pantalla_sin_int		;17c4   ; pantalla encendida, sin interrupcion
	ret			;17c7
graficos_partida:		; Los patrones (0x645C) y colores (0x6F12) de la partida en los tres tercios de la pantalla
	ld hl,0645ch		;17c8
	ld de,00000h		;17cb   ; el primer tercio
	ld bc,00800h		;17ce
	call descomprime		;17d1
	ld hl,0645ch		;17d4
	ld de,00800h		;17d7   ; el segundo
	ld bc,00800h		;17da
	call descomprime		;17dd
	ld hl,0645ch		;17e0
	ld de,01000h		;17e3   ; el tercero
	ld bc,00800h		;17e6
	call descomprime		;17e9
	ld hl,06f12h		;17ec
	ld de,02000h		;17ef   ; colores del primer tercio
	ld bc,00800h		;17f2
	call descomprime		;17f5
	ld hl,06f12h		;17f8
	ld de,02800h		;17fb   ; del segundo
	ld bc,00800h		;17fe
	call descomprime		;1801
	ld hl,06f12h		;1804
	ld de,03000h		;1807   ; del tercero
	ld bc,00800h		;180a
	call descomprime		;180d
	ret			;1810
graficos_titulo:		; Los patrones (0x6000) y colores (0x6ED2) del titulo en los tres tercios
	ld hl,06000h		;1811
	ld de,00000h		;1814   ; primer tercio
	ld bc,00800h		;1817
	call descomprime		;181a
	ld hl,06000h		;181d
	ld de,00800h		;1820   ; segundo
	ld bc,00800h		;1823
	call descomprime		;1826
	ld hl,06000h		;1829
	ld de,01000h		;182c   ; tercero
	ld bc,00800h		;182f
	call descomprime		;1832
	ld hl,06ed2h		;1835
	ld de,02000h		;1838   ; colores
	ld bc,00800h		;183b
	call descomprime		;183e
	ld hl,06ed2h		;1841
	ld de,02800h		;1844
	ld bc,00800h		;1847
	call descomprime		;184a
	ld hl,06ed2h		;184d
	ld de,03000h		;1850
	ld bc,00800h		;1853
	call descomprime		;1856
	ret			;1859
sprites_a_vram:		; Copia los 21 sprites de 0xC20C a 0x3B00 empezando cada cuadro 7 mas alla
	ld a,(0c091h)		;185a   ; 0xC091: el primero de este cuadro
	add a,a			;185d   ; por 4 bytes
	add a,a			;185e
	ld e,a			;185f
	ld d,000h		;1860
	ld hl,0c20ch		;1862   ; en la copia de 0xC20C
	add hl,de			;1865
	ex de,hl			;1866
	ld hl,03b00h		;1867   ; la tabla de atributos de sprites
	ld a,l			;186a
	out (0bfh),a		;186b
	ld a,h			;186d
	or 040h		;186e   ; escritura
	out (0bfh),a		;1870
	ex (sp),hl			;1872   ; tiempo para el VDP
	ex (sp),hl			;1873
	ld a,(0c091h)		;1874
	ld c,a			;1877
	ld b,015h		;1878   ; 21 sprites de 4 bytes
L_187A:
	push bc			;187a
	ld b,004h		;187b   ; 4 bytes
L_187D:
	ld a,(de)			;187d
	out (0beh),a		;187e   ; al VDP
	inc de			;1880
	djnz L_187D		;1881
	pop bc			;1883
	inc c			;1884   ; el siguiente
	ld a,c			;1885
	cp 015h		;1886
	jr z,L_189C		;1888   ; al pasar el ultimo, vuelta al primero
L_188A:
	djnz L_187A		;188a
	ld a,(0c091h)		;188c   ; el proximo cuadro, 7 mas alla: asi parpadean en vez de desaparecer
	add a,007h		;188f
	ld (0c091h),a		;1891   ; guarda
	cp 015h		;1894   ; da la vuelta en 21
	ret c			;1896
	sub a			;1897
	ld (0c091h),a		;1898
	ret			;189b
L_189C:
	ld de,0c20ch		;189c   ; vuelta al primero de la copia
	jr L_188A		;189f
marcador:		; Pinta las dos tablas de nombres: arriba los rotulos, abajo el marcador
	ld hl,03800h		;18a1
	call borra_dos_filas		;18a4   ; las filas de arriba de las dos tablas
	ld hl,03c00h		;18a7
	call borra_dos_filas		;18aa
	ld de,03ac0h		;18ad
	call pie_pantalla		;18b0   ; el pie, en las dos tablas
	ld de,03ec0h		;18b3
	call pie_pantalla		;18b6
	call pinta_edificio		;18b9   ; el edificio
	ld de,03800h		;18bc
	call rotulo_arriba		;18bf   ; el rotulo de arriba
	ld de,03c00h		;18c2
	call rotulo_arriba		;18c5
	ld hl,03ae1h		;18c8   ; las vidas, en las dos
	call vidas		;18cb
	ld hl,03ee1h		;18ce
	call vidas		;18d1
	ld hl,03afdh		;18d4   ; la ronda, en las dos
	call ronda_marcador		;18d7
	ld hl,03efdh		;18da
	call ronda_marcador		;18dd
	ret			;18e0

; ----------------------------------------------------------------------
; DATOS rotulo_jugadores: "   PLAYER-1 HI-SCORE PLAYER-2   "
;   0x18e1..0x1901  (32 bytes)
DATA_rotulo_jugadores:
	defb 020h,020h,020h,050h,04ch,041h,059h,045h,052h,02dh,031h,020h,048h,049h,02dh,053h	; 18e1     PLAYER-1 HI-S
	defb 043h,04fh,052h,045h,020h,050h,04ch,041h,059h,045h,052h,02dh,032h,020h,020h,020h	; 18f1  CORE PLAYER-2   

; ======================================================================
; CODIGO 0x1901..0x1b24  (547 bytes)
; ======================================================================


borra_dos_filas:		; 64 espacios desde HL
	ld bc,00040h		;1901
	ld a,020h		;1904
	jp llena_vram		;1906   ; espacios
pie_pantalla:		; Las dos filas del pie (0x719F)
	ld hl,0719fh		;1909
	ld bc,00040h		;190c
	jp copia_vram		;190f   ; 64 bytes
rotulo_arriba:		; El rotulo de los jugadores: entero con dos jugadores, solo 20 letras con uno
	ld hl,018e1h		;1912
	ld a,(0c011h)		;1915
	bit 1,a		;1918   ; dos jugadores?
	jr z,L_1921		;191a
	ld bc,00020h		;191c   ; entero
	jr L_1924		;191f
L_1921:
	ld bc,00014h		;1921   ; solo PLAYER-1 HI-SCORE
L_1924:
	jp copia_vram		;1924
vidas:		; Una figura por vida que queda, menos la que se juega
	ld a,(0c005h)		;1927
	and 081h		;192a   ; en la demostracion no
	ret nz			;192c
	ld de,0c02fh		;192d
	ld a,(de)			;1930
	dec a			;1931   ; menos la que se juega
	ret z			;1932   ; ninguna mas: nada
	ld c,a			;1933
	ld b,000h		;1934
	ld a,0e2h		;1936   ; el tile de la vida (0xE2)
	jp llena_vram		;1938
ronda_marcador:		; El numero de ronda en dos cifras
	call ronda_bcd		;193b
	ld a,d			;193e   ; las decenas...
	and a			;193f
	jr z,L_1948		;1940   ; ...si no son 0
	ld a,d			;1942
	add a,030h		;1943   ; en ASCII
	call pon_tile		;1945
L_1948:
	inc hl			;1948
	ld a,e			;1949   ; las unidades
	add a,030h		;194a
	jp pon_tile		;194c
nmi_pausa:		; El boton de pausa: cambia 0xC002 si han pasado 15 cuadros y se esta jugando
	push af			;194f
	ld a,(0c003h)		;1950   ; 15 cuadros desde la ultima vez
	cp 00fh		;1953
	jr c,L_1970		;1955   ; demasiado pronto
	sub a			;1957
	ld (0c003h),a		;1958   ; la cuenta a cero
	ld a,(0c004h)		;195b   ; en el titulo no
	and 080h		;195e
	jr nz,L_1970		;1960
	ld a,(0c005h)		;1962   ; ni en la demostracion
	and 081h		;1965
	jr nz,L_1970		;1967
	ld a,(0c002h)		;1969   ; pausa / sigue
	cpl			;196c   ; cambia
	ld (0c002h),a		;196d
L_1970:
	pop af			;1970   ; la NMI acaba con ei / ret
	ei			;1971
	ret			;1972
espera_pausa:		; En pausa calla el sonido y espera
	ld a,(0c002h)		;1973
	and a			;1976
	ret z			;1977   ; sin pausa
	call calla_sn76489		;1978   ; calla el sonido
L_197B:
	ld a,(0c002h)		;197b
	and a			;197e
	jr nz,L_197B		;197f   ; hasta que se quite la pausa
	ret			;1981
lee_mandos:		; Lee los mandos (con el teclado SK-1100, tambien las teclas)
	ld a,(0c000h)		;1982   ; 0xC000 distinto de 0: no hay teclado
	and a			;1985
	jr z,lee_teclado		;1986
	in a,(0dch)		;1988   ; 0xDC: arriba, abajo, izquierda, derecha y botones del mando 1
	ld c,a			;198a
	ld a,(0c011h)		;198b   ; dos jugadores en mandos distintos...
	and 003h		;198e
	cp 003h		;1990
	jr nz,L_199D		;1992   ; un jugador o le toca al 1
	in a,(0ddh)		;1994   ; ...el mando 2: sus bits de arriba y abajo estan en 0xDC bits 6-7
	rl c		;1996   ; los bits 6-7 de 0xDC (arriba y abajo del 2)...
	rla			;1998
	rl c		;1999   ; ...pasan a los bits 0-1 junto a los de 0xDD
	rla			;199b
	ld c,a			;199c
L_199D:
	ld a,c			;199d
	or 0c0h		;199e   ; bits 6 y 7: los dos botones juntos
	ld c,a			;19a0
	in a,(0dch)		;19a1   ; boton 1 del mando 1
	bit 4,a		;19a3   ; boton 1 pulsado (bit a 0)...
	jr nz,L_19A9		;19a5
	res 6,c		;19a7   ; ...bit 6: un boton
L_19A9:
	bit 5,a		;19a9   ; boton 2
	jr nz,L_19AF		;19ab
	res 6,c		;19ad
L_19AF:
	in a,(0ddh)		;19af   ; y los del mando 2
	bit 2,a		;19b1   ; boton 1 del mando 2
	jr nz,L_19B7		;19b3
	res 7,c		;19b5   ; bit 7
L_19B7:
	bit 3,a		;19b7   ; boton 2 del mando 2
	jr nz,L_19BD		;19b9
	res 7,c		;19bb
L_19BD:
	ld a,c			;19bd
	ret			;19be
lee_teclado:		; Con el teclado: la fila 7 son los mandos, y unas teclas hacen lo mismo
	ld a,(0c011h)		;19bf
	ld b,a			;19c2   ; B bit 0: le toca al jugador 2
	ld a,007h		;19c3   ; fila 7 del teclado: los mandos
	out (0deh),a		;19c5   ; la fila 7 del teclado...
	in a,(0dch)		;19c7   ; ...son los mandos
	ld c,a			;19c9
	bit 0,b		;19ca
	jr z,L_19D7		;19cc   ; jugador 1: el mando 1
	in a,(0ddh)		;19ce   ; jugador 2: el mando 2, en 0xDD...
	rl c		;19d0   ; ...con arriba y abajo en los bits 6-7 de 0xDC
	rla			;19d2
	rl c		;19d3
	rla			;19d5
	ld c,a			;19d6
L_19D7:
	ld a,c			;19d7
	or 0c0h		;19d8   ; bits 6 y 7 a 1: sin botones
	ld c,a			;19da
	ld a,007h		;19db
	out (0deh),a		;19dd   ; la fila 7 otra vez
	in a,(0dch)		;19df
	bit 4,a		;19e1   ; boton 1 del mando 1...
	jr nz,L_19E7		;19e3
	res 6,c		;19e5   ; ...bit 6
L_19E7:
	bit 5,a		;19e7   ; boton 2 del mando 1
	jr nz,L_19ED		;19e9
	res 6,c		;19eb
L_19ED:
	in a,(0ddh)		;19ed   ; los del mando 2
	bit 2,a		;19ef
	jr nz,L_19F5		;19f1
	res 7,c		;19f3   ; bit 7
L_19F5:
	bit 3,a		;19f5
	jr nz,L_19FB		;19f7
	res 7,c		;19f9
L_19FB:
	ld a,c			;19fb
	bit 0,b		;19fc   ; jugador 1 o 2: teclas distintas
	jr z,L_1A44		;19fe
	ld a,005h		;1a00
	out (0deh),a		;1a02   ; jugador 2: fila 5, bit 3 de 0xDD...
	in a,(0ddh)		;1a04
	bit 3,a		;1a06
	jr nz,L_1A0C		;1a08
	res 4,c		;1a0a   ; ...boton 1
L_1A0C:
	ld a,006h		;1a0c
	out (0deh),a		;1a0e   ; fila 6, bit 2 de 0xDD...
	in a,(0ddh)		;1a10
	bit 2,a		;1a12
	jr nz,L_1A18		;1a14
	res 5,c		;1a16   ; ...boton 2
L_1A18:
	ld a,001h		;1a18
	out (0deh),a		;1a1a   ; fila 1, bit 2 de 0xDC...
	in a,(0dch)		;1a1c
	bit 2,a		;1a1e
	jr nz,L_1A24		;1a20
	res 2,c		;1a22   ; ...izquierda
L_1A24:
	bit 3,a		;1a24   ; fila 1, bit 3...
	jr nz,L_1A2A		;1a26
	res 1,c		;1a28   ; ...abajo
L_1A2A:
	ld a,003h		;1a2a
	out (0deh),a		;1a2c   ; fila 3, bit 2...
	in a,(0dch)		;1a2e
	bit 2,a		;1a30
	jr nz,L_1A36		;1a32
	res 3,c		;1a34   ; ...derecha
L_1A36:
	ld a,002h		;1a36
	out (0deh),a		;1a38   ; fila 2, bit 1...
	in a,(0dch)		;1a3a
	bit 1,a		;1a3c
	jr nz,L_1A86		;1a3e
	res 0,c		;1a40   ; ...arriba
	jr L_1A86		;1a42
L_1A44:
	ld a,002h		;1a44
	out (0deh),a		;1a46   ; jugador 1: fila 2, bit 4...
	in a,(0dch)		;1a48
	bit 4,a		;1a4a
	jr nz,L_1A50		;1a4c
	res 4,c		;1a4e   ; ...boton 1
L_1A50:
	ld a,003h		;1a50
	out (0deh),a		;1a52   ; fila 3, bit 4...
	in a,(0dch)		;1a54
	bit 4,a		;1a56
	jr nz,L_1A5C		;1a58
	res 5,c		;1a5a   ; ...boton 2
L_1A5C:
	ld a,004h		;1a5c
	out (0deh),a		;1a5e   ; fila 4, bit 5...
	in a,(0dch)		;1a60
	bit 5,a		;1a62
	jr nz,L_1A68		;1a64
	res 1,c		;1a66   ; ...abajo
L_1A68:
	ld a,005h		;1a68
	out (0deh),a		;1a6a   ; fila 5, bit 5...
	in a,(0dch)		;1a6c
	bit 5,a		;1a6e
	jr nz,L_1A74		;1a70
	res 2,c		;1a72   ; ...izquierda
L_1A74:
	ld a,006h		;1a74
	out (0deh),a		;1a76   ; fila 6, bit 5...
	in a,(0dch)		;1a78
	bit 5,a		;1a7a
	jr nz,L_1A80		;1a7c
	res 3,c		;1a7e   ; ...derecha
L_1A80:
	bit 6,a		;1a80   ; fila 6, bit 6...
	jr nz,L_1A86		;1a82
	res 0,c		;1a84   ; ...arriba
L_1A86:
	ld a,002h		;1a86
	out (0deh),a		;1a88   ; las teclas de empezar: fila 2, bit 4...
	in a,(0dch)		;1a8a
	bit 4,a		;1a8c
	jr nz,L_1A92		;1a8e
	res 6,c		;1a90   ; ...bit 6 (un jugador)
L_1A92:
	ld a,003h		;1a92
	out (0deh),a		;1a94   ; fila 3, bit 4...
	in a,(0dch)		;1a96
	bit 4,a		;1a98
	jr nz,L_1A9E		;1a9a
	res 6,c		;1a9c   ; ...tambien bit 6
L_1A9E:
	ld a,005h		;1a9e
	out (0deh),a		;1aa0   ; fila 5, bit 3 de 0xDD...
	in a,(0ddh)		;1aa2
	bit 3,a		;1aa4
	jr nz,L_1AAA		;1aa6
	res 7,c		;1aa8   ; ...bit 7 (dos jugadores)
L_1AAA:
	ld a,006h		;1aaa
	out (0deh),a		;1aac   ; fila 6, bit 2 de 0xDD...
	in a,(0ddh)		;1aae
	bit 2,a		;1ab0
	jr nz,L_1AB6		;1ab2
	res 7,c		;1ab4   ; ...bit 7
L_1AB6:
	ld a,c			;1ab6   ; los mandos, a nivel bajo como el puerto
	ret			;1ab7
pausa_larga:		; Dos vueltas de 65535
	ld b,002h		;1ab8   ; dos vueltas
L_1ABA:
	ld de,0ffffh		;1aba   ; de 65535
L_1ABD:
	dec de			;1abd   ; una menos
	ld a,d			;1abe
	or e			;1abf
	jr nz,L_1ABD		;1ac0   ; hasta 0
	djnz L_1ABA		;1ac2   ; las dos
	ret			;1ac4
mira_teclado:		; Programa el 8255 del teclado y mira si contesta (0xC000 = 0: hay teclado)
	ld a,092h		;1ac5   ; el 8255: puerto A y B de entrada, C de salida
	out (0dfh),a		;1ac7   ; al control del 8255 (puerto 0xDF)
	xor a			;1ac9
	ld (0c000h),a		;1aca   ; 0xC000 = 0 de entrada
	out (0deh),a		;1acd   ; fila 0 al puerto C (0xDE)...
	in a,(0deh)		;1acf   ; ...y se lee de vuelta
	or a			;1ad1
	ret z			;1ad2   ; lee 0: hay 8255, hay teclado
	ld (0c000h),a		;1ad3   ; sin teclado el puerto no guarda nada: 0xC000 distinto de 0
	ret			;1ad6
espera_cuadro:		; Espera a la proxima interrupcion
	ld hl,0c04ch		;1ad7
	ld (hl),000h		;1ada   ; 0xC04C a cero...
L_1ADC:
	ld a,(hl)			;1adc   ; ...hasta que la interrupcion lo pone a 0xFF
	or a			;1add
	jr z,L_1ADC		;1ade
	ret			;1ae0
pantalla_sin_int:		; Registro 1 = 0xC2: pantalla encendida, sprites de 16x16, sin interrupcion
	push af			;1ae1
	ld a,0c2h		;1ae2
	out (0bfh),a		;1ae4   ; al VDP...
	ld a,081h		;1ae6   ; ...registro 1
	out (0bfh),a		;1ae8
	pop af			;1aea
	ret			;1aeb
pantalla_con_int:		; Registro 1 = 0xE2: pantalla encendida y con interrupcion
	push af			;1aec
	ld a,0e2h		;1aed
	out (0bfh),a		;1aef   ; el valor...
	ld a,081h		;1af1   ; ...al registro 1
	out (0bfh),a		;1af3
	pop af			;1af5
	ret			;1af6
pantalla_apagada:		; Registro 1 = 0x82: pantalla apagada
	push af			;1af7
	ld a,082h		;1af8
	out (0bfh),a		;1afa   ; el valor...
	ld a,081h		;1afc   ; ...al registro 1
	out (0bfh),a		;1afe
	pop af			;1b00
	ret			;1b01
llena_vram:		; Escribe A BC veces desde la direccion HL de la VRAM
	push de			;1b02
	ld d,a			;1b03   ; el valor
	call vram_escribe		;1b04   ; la direccion
	ex (sp),hl			;1b07   ; tiempo para el VDP
	ex (sp),hl			;1b08
L_1B09:
	ld a,d			;1b09
	out (0beh),a		;1b0a   ; una vez
	dec bc			;1b0c
	ld a,b			;1b0d
	or c			;1b0e
	jr nz,L_1B09		;1b0f   ; BC veces
	pop de			;1b11
	ret			;1b12
registros_vdp:		; Los 8 registros del VDP desde 0x1B24
	ld hl,01b24h		;1b13
	ld c,000h		;1b16   ; desde el registro 0
	ld e,008h		;1b18   ; ocho registros
L_1B1A:
	ld b,(hl)			;1b1a   ; el valor
	call registro_vdp		;1b1b   ; al registro C
	inc hl			;1b1e
	inc c			;1b1f
	dec e			;1b20
	jr nz,L_1B1A		;1b21   ; los 8
	ret			;1b23

; ----------------------------------------------------------------------
; DATOS regs_vdp: Graphics II: nombres 0x3800, colores 0x2000, patrones
;   0x0000, atributos 0x3B00, sprites 0x1800
;   0x1b24..0x1b2c  (8 bytes)
DATA_regs_vdp:
	defb 002h,080h,00eh,0ffh,003h,076h,003h,0f0h	; 1b24  .....v..

; ======================================================================
; CODIGO 0x1b2c..0x1bc6  (154 bytes)
; ======================================================================


vram_escribe:		; Direccion de escritura HL en el VDP
	push af			;1b2c
	ld a,l			;1b2d
	out (0bfh),a		;1b2e
	ld a,h			;1b30
	and 03fh		;1b31   ; los 14 bits...
	or 040h		;1b33   ; ...bit 6: escritura
	out (0bfh),a		;1b35
	pop af			;1b37
	ret			;1b38
registro_vdp:		; Registro C del VDP = B
	push hl			;1b39
	push bc			;1b3a
	ld a,b			;1b3b
	out (0bfh),a		;1b3c   ; el valor
	ld a,c			;1b3e
	or 080h		;1b3f   ; registro C con el bit 7
	out (0bfh),a		;1b41
	pop bc			;1b43   ; sin tocar nada
	pop hl			;1b44
	ret			;1b45
estado_vdp:		; Lee el estado del VDP
	in a,(0bfh)		;1b46   ; el estado (y la interrupcion atendida)
	ret			;1b48
copia_vram:		; Copia BC bytes de HL a la VRAM en DE
	ex de,hl			;1b49
	call vram_escribe		;1b4a   ; la direccion DE de escritura
	ex (sp),hl			;1b4d   ; tiempo para el VDP
	ex (sp),hl			;1b4e
L_1B4F:
	ld a,(de)			;1b4f   ; un byte...
	out (0beh),a		;1b50   ; ...al VDP
	inc de			;1b52
	dec bc			;1b53   ; BC veces
	ld a,b			;1b54
	or c			;1b55
	jr nz,L_1B4F		;1b56
	ret			;1b58
pon_tile:		; Escribe A en la direccion HL de la VRAM
	push af			;1b59
	call vram_escribe		;1b5a   ; la direccion
	ex (sp),hl			;1b5d   ; tiempo para el VDP
	ex (sp),hl			;1b5e
	pop af			;1b5f
	out (0beh),a		;1b60   ; el tile
	ret			;1b62
borra_actores:		; 0xC0A0-0xC20B a cero: los 13 actores
	ld hl,0c0a0h		;1b63
	ld de,0c0a1h		;1b66
	ld bc,0016bh		;1b69   ; 364 bytes
	ld (hl),000h		;1b6c
	ldir		;1b6e   ; a cero
	ret			;1b70
apaga_luces:		; A oscuras: pone negro el color de los 38 tiles de 0x1BC6 en los tres tercios
	ld hl,01bc6h		;1b71   ; la tabla de los 38 tiles
	ld b,026h		;1b74   ; 38
L_1B76:
	ld d,(hl)			;1b76   ; su sitio en la tabla de colores (alto y bajo)
	inc hl			;1b77
	ld e,(hl)			;1b78
	inc hl			;1b79
	ld a,(hl)			;1b7a   ; el color a oscuras
	push hl			;1b7b
	ld hl,02000h		;1b7c   ; en el primer tercio (0x2000)
	add hl,de			;1b7f
	pop de			;1b80
	push bc			;1b81
	ld bc,00008h		;1b82   ; los 8 bytes del tile
	call llena_vram		;1b85   ; del mismo color
	pop bc			;1b88
	inc de			;1b89   ; al siguiente de la tabla
	ex de,hl			;1b8a
	djnz L_1B76		;1b8b   ; los 38
	ld hl,01bc6h		;1b8d
	ld b,026h		;1b90
L_1B92:
	ld d,(hl)			;1b92   ; su sitio
	inc hl			;1b93
	ld e,(hl)			;1b94
	inc hl			;1b95
	ld a,(hl)			;1b96   ; el color
	push hl			;1b97
	ld hl,02800h		;1b98   ; en el segundo tercio
	add hl,de			;1b9b
	pop de			;1b9c
	push bc			;1b9d
	ld bc,00008h		;1b9e   ; 8 bytes
	call llena_vram		;1ba1   ; del mismo color
	pop bc			;1ba4
	inc de			;1ba5   ; la siguiente
	ex de,hl			;1ba6
	djnz L_1B92		;1ba7   ; los 38
	ld hl,01bc6h		;1ba9
	ld b,026h		;1bac
L_1BAE:
	ld d,(hl)			;1bae   ; su sitio
	inc hl			;1baf
	ld e,(hl)			;1bb0
	inc hl			;1bb1
	ld a,(hl)			;1bb2   ; el color
	push hl			;1bb3
	ld hl,03000h		;1bb4   ; en el tercer tercio
	add hl,de			;1bb7
	pop de			;1bb8
	push bc			;1bb9
	ld bc,00008h		;1bba   ; 8 bytes
	call llena_vram		;1bbd   ; del mismo color
	pop bc			;1bc0
	inc de			;1bc1   ; la siguiente
	ex de,hl			;1bc2
	djnz L_1BAE		;1bc3   ; los 38
	ret			;1bc5

; ----------------------------------------------------------------------
; DATOS tiles_luz: Los 38 tiles que se apagan con la lampara: posicion en la
;   tabla de colores (dos bytes) y color a oscuras
;   0x1bc6..0x1c38  (114 bytes)
DATA_tiles_luz:
	defb 003h,008h,0b0h,003h,010h,090h,003h,018h,0b0h,003h,028h,090h,003h,038h,0b0h,003h	; 1bc6  ..........(..8..
	defb 048h,090h,003h,050h,0b0h,003h,060h,090h,003h,078h,0a0h,003h,080h,040h,003h,088h	; 1bd6  H..P..`..x...@..
	defb 0a0h,003h,098h,040h,003h,0a8h,0a0h,003h,0b8h,040h,003h,0c0h,0a0h,003h,0d0h,040h	; 1be6  ...@.....@.....@
	defb 004h,030h,00fh,004h,0a0h,00fh,004h,0e8h,000h,004h,0f0h,000h,004h,0f8h,000h,005h	; 1bf6  .0..............
	defb 020h,000h,005h,028h,00fh,005h,038h,000h,005h,040h,000h,005h,048h,000h,005h,058h	; 1c06   ..(..8..@..H..X
	defb 000h,005h,070h,000h,005h,078h,000h,005h,0a0h,000h,005h,0a8h,000h,005h,0f0h,000h	; 1c16  ..p..x..........
	defb 006h,0d0h,000h,006h,0d8h,000h,007h,0e0h,000h,007h,0e8h,000h,007h,0f0h,000h,007h	; 1c26  ................
	defb 0f8h,000h	; 1c36

; ======================================================================
; CODIGO 0x1c38..0x1cdb  (163 bytes)
; ======================================================================


enciende_luces:		; Devuelve a los 38 tiles sus colores (0x1CDB) en los tres tercios
	push ix		;1c38
	ld hl,01cdbh		;1c3a   ; los colores con luz, comprimidos
	ld ix,01bc6h		;1c3d   ; la tabla de los 38
	ld b,026h		;1c41
L_1C43:
	ld d,(ix+000h)		;1c43   ; su sitio
	ld e,(ix+001h)		;1c46
	push bc			;1c49
	push hl			;1c4a
	ld hl,02000h		;1c4b   ; en el primer tercio
	add hl,de			;1c4e
	ex de,hl			;1c4f
	pop hl			;1c50
	ld bc,00008h		;1c51   ; 8 bytes
	call descomprime		;1c54   ; descomprimidos
	inc hl			;1c57   ; el siguiente trozo
	inc ix		;1c58   ; la entrada siguiente (3 bytes)
	inc ix		;1c5a
	inc ix		;1c5c
	pop bc			;1c5e
	djnz L_1C43		;1c5f   ; los 38
	ld hl,01cdbh		;1c61
	ld ix,01bc6h		;1c64
	ld b,026h		;1c68
L_1C6A:
	ld d,(ix+000h)		;1c6a   ; su sitio
	ld e,(ix+001h)		;1c6d
	push bc			;1c70
	push hl			;1c71
	ld hl,02800h		;1c72   ; en el segundo tercio
	add hl,de			;1c75
	ex de,hl			;1c76
	pop hl			;1c77
	ld bc,00008h		;1c78   ; 8 bytes
	call descomprime		;1c7b   ; descomprimidos
	inc hl			;1c7e
	inc ix		;1c7f   ; la entrada siguiente
	inc ix		;1c81
	inc ix		;1c83
	pop bc			;1c85
	djnz L_1C6A		;1c86   ; los 38
	ld hl,01cdbh		;1c88
	ld ix,01bc6h		;1c8b
	ld b,026h		;1c8f
L_1C91:
	ld d,(ix+000h)		;1c91   ; su sitio
	ld e,(ix+001h)		;1c94
	push bc			;1c97
	push hl			;1c98
	ld hl,03000h		;1c99   ; en el tercer tercio
	add hl,de			;1c9c
	ex de,hl			;1c9d
	pop hl			;1c9e
	ld bc,00008h		;1c9f   ; 8 bytes
	call descomprime		;1ca2   ; descomprimidos
	inc hl			;1ca5
	inc ix		;1ca6   ; la entrada siguiente
	inc ix		;1ca8
	inc ix		;1caa
	pop bc			;1cac
	djnz L_1C91		;1cad   ; los 38
	pop ix		;1caf
	ret			;1cb1
descomprime:		; Copia a la VRAM en DE BC bytes comprimidos de HL
	ex de,hl			;1cb2
	call vram_escribe		;1cb3   ; la direccion DE de escritura
	ex de,hl			;1cb6
L_1CB7:
	ld d,(hl)			;1cb7   ; la cuenta
	bit 7,d		;1cb8
	jr nz,L_1CCC		;1cba   ; bit 7: literales
	inc hl			;1cbc   ; el byte que se repite
	ld a,(hl)			;1cbd
L_1CBE:
	out (0beh),a		;1cbe   ; al VDP
	ld e,a			;1cc0   ; guarda el byte
	dec bc			;1cc1   ; uno menos del total
	ld a,c			;1cc2
	or b			;1cc3
	ret z			;1cc4   ; todo copiado
	ld a,e			;1cc5
	dec d			;1cc6   ; la cuenta
	jr nz,L_1CBE		;1cc7   ; D veces
L_1CC9:
	inc hl			;1cc9   ; el siguiente bloque
	jr L_1CB7		;1cca
L_1CCC:
	res 7,d		;1ccc   ; la cuenta de literales
L_1CCE:
	inc hl			;1cce
	ld a,(hl)			;1ccf   ; un literal
	out (0beh),a		;1cd0   ; al VDP
	dec bc			;1cd2
	ld a,c			;1cd3
	or b			;1cd4
	ret z			;1cd5   ; todo copiado
	dec d			;1cd6
	jr nz,L_1CCE		;1cd7   ; D literales
	jr L_1CC9		;1cd9

; ----------------------------------------------------------------------
; DATOS colores_luz: Los colores con luz de los 38 tiles, comprimidos
;   0x1cdb..0x1d51  (118 bytes)
DATA_colores_luz:
	defb 008h,0b2h,006h,092h,002h,022h,008h,0b2h,006h,092h,002h,022h,008h,0b2h,006h,092h	; 1cdb  ....."....."....
	defb 002h,022h,008h,0b2h,006h,092h,002h,022h,008h,0a2h,006h,042h,002h,022h,008h,0a2h	; 1ceb  ."....."...B."..
	defb 006h,042h,002h,022h,008h,0a2h,006h,042h,002h,022h,008h,0a2h,006h,042h,002h,022h	; 1cfb  .B."...B."...B."
	defb 008h,02fh,008h,02fh,008h,020h,008h,020h,008h,020h,006h,020h,002h,022h,008h,02fh	; 1d0b  ././. . . . ."./
	defb 008h,020h,008h,020h,008h,020h,008h,02fh,006h,020h,002h,022h,008h,022h,008h,055h	; 1d1b  . . . ./. .".".U
	defb 002h,055h,004h,05fh,082h,054h,055h,002h,055h,004h,05fh,082h,054h,055h,004h,042h	; 1d2b  .U._.TU.U._.TU.B
	defb 084h,044h,0b4h,04fh,02fh,004h,042h,004h,022h,002h,055h,004h,05fh,082h,054h,055h	; 1d3b  .D.O/.B.".U._.TU
	defb 008h,055h,008h,055h,008h,02fh	; 1d4b

; ======================================================================
; CODIGO 0x1d51..0x1e05  (180 bytes)
; ======================================================================


ronda_bcd:		; D:E = la ronda + 1 en dos cifras
	ld d,000h		;1d51
	ld a,(0c02eh)		;1d53   ; la ronda...
	inc a			;1d56   ; ...mas 1
	cp 00ah		;1d57   ; menos de 10: una cifra
	jr c,L_1D64		;1d59
L_1D5B:
	sub 00ah		;1d5b   ; restando 10...
	jr c,L_1D62		;1d5d
	inc d			;1d5f   ; ...se cuentan las decenas
	jr L_1D5B		;1d60
L_1D62:
	add a,00ah		;1d62   ; se ha pasado una vez
L_1D64:
	ld e,a			;1d64   ; E = las unidades
	ret			;1d65
estado_libre:		; Estado 0: actor libre, nada que hacer
	ret			;1d66
estado_agente:		; Estado 1, el agente: mandos, suelo, planta, el documento en la mano, escalera, puertas y choques
	bit 7,(ix+018h)		;1d67   ; vivo?
	jr z,agente_nace		;1d6b   ; no ha nacido aun
	ld a,(ix+010h)		;1d6d   ; entrando por una puerta o en la escalera: nada de mandos
	and 0a0h		;1d70   ; bits 7 y 5 de (ix+0x10)
	jr nz,agente_sigue		;1d72
	ld a,(0c04fh)		;1d74   ; los mandos del jugador...
	ld (0c04dh),a		;1d77   ; ...son los que mueven a esta persona (0xC04D)
	ld a,(0c050h)		;1d7a   ; y los del cuadro anterior (0xC04E)
	ld (0c04eh),a		;1d7d   ; (el boton se mira solo al pulsarlo)
	call mueve_persona		;1d80   ; anda, salta, se agacha o dispara
	ld a,(ix+018h)		;1d83   ; ha muerto en el intento?
	and a			;1d86
	ret z			;1d87   ; ha desaparecido
	call lee_suelo		;1d88   ; lo que pisa
	bit 6,(ix+00eh)		;1d8b   ; cayendo: nada mas
	ret nz			;1d8f   ; bajo un ascensor: nada mas
	call persona_en_planta		;1d90
agente_sigue:		; El documento recien recogido, la escalera, la puerta y los choques
	ld hl,0c08fh		;1d93   ; 0xC08F bit 7: acaba de recoger un documento (lo pone 0x4C10)
	bit 7,(hl)		;1d96   ; bit 7: documento en la mano
	call nz,documento_en_mano		;1d98
	call en_escalera		;1d9b   ; la escalera
	call en_puerta		;1d9e   ; la puerta
	call choques_agente		;1da1   ; toca algun enemigo?
	ret			;1da4
agente_nace:		; El agente entra en juego: sus dos sprites y su estado inicial
	ld a,(0c099h)		;1da5   ; 0xC099: reaparece tras perder una vida
	and a			;1da8
	jr nz,agente_reaparece		;1da9   ; si: en la X guardada
	ld a,(0c02eh)		;1dab   ; en la primera ronda...
	and a			;1dae   ; la ronda 1...
	jr z,agente_listo		;1daf   ; ...ya lo puso la entrada en la azotea
	call sprites_iniciales		;1db1   ; sus sprites en la azotea
	jr agente_listo		;1db4
agente_reaparece:		; Tras perder una vida, o al volver a las puertas, aparece en la X de 0xC04B
	call sprites_iniciales		;1db6
	ld a,(0c04bh)		;1db9   ; la X guardada
	ld (iy+001h),a		;1dbc   ; en los dos sprites
	ld (iy+005h),a		;1dbf
	sub a			;1dc2   ; hecho
	ld (0c099h),a		;1dc3   ; hecho
	set 2,(ix+00dh)		;1dc6   ; dos sprites
agente_listo:		; Velocidades y animacion iniciales; mira lo que pisa
	call actor_parado		;1dca   ; velocidad y postura
	call lee_suelo		;1dcd   ; lo que pisa
	call persona_en_planta		;1dd0   ; y lo que hace en la planta
	ret			;1dd3
sprites_iniciales:		; Los 8 bytes de 0x1E05 a su hueco de sprites (IY)
	push iy		;1dd4   ; DE = IY: su hueco de sprites
	pop de			;1dd6
	ld hl,01e05h		;1dd7   ; 8 bytes de 0x1E05
	ld bc,00008h		;1dda
	ldir		;1ddd
	ret			;1ddf
actor_parado:		; Velocidad 0.5 en los dos ejes, sin animacion, vivo, en el aire y mirando a la derecha
	sub a			;1de0
	ld (ix+001h),a		;1de1   ; la parte decimal de la velocidad X y la Y...
	ld (ix+004h),a		;1de4
	ld a,080h		;1de7   ; ...0.5 (0x80)
	ld (ix+000h),a		;1de9
	ld (ix+003h),a		;1dec
	ld (ix+008h),000h		;1def   ; sin animacion
	set 7,(ix+018h)		;1df3   ; vivo
	ld a,001h		;1df7   ; (ix+0xE) = 1: aun no pisa
	ld (ix+00eh),a		;1df9
	set 2,(ix+00dh)		;1dfc   ; dos sprites
	ld (ix+006h),008h		;1e00   ; mirando a la derecha
	ret			;1e04

; ----------------------------------------------------------------------
; DATOS agente_inicio: Los dos sprites del agente al empezar (Y, X, patron,
;   color) y otros dos fuera
;   0x1e05..0x1e15  (16 bytes)
DATA_agente_inicio:
	defb 051h,064h,000h,00bh,061h,064h,028h,006h,0feh,0feh,000h,00bh,0feh,0feh,028h,004h	; 1e05  Qd..ad(.......(.

; ======================================================================
; CODIGO 0x1e15..0x1f79  (356 bytes)
; ======================================================================


documento_en_mano:		; Tras recoger un documento, 127 cuadros: el papel (0xE4/0xE8) junto al agente y el 500 encima, parpadeando
	ld a,(0c08fh)		;1e15
	and 07fh		;1e18   ; la cuenta
	jr z,documento_fin		;1e1a   ; acabado
	ld a,(ix+00eh)		;1e1c   ; ocupado en otra cosa...
	and 0f6h		;1e1f   ; en el aire, agachado o saltando
	jr nz,documento_fin		;1e21
	ld a,(ix+010h)		;1e23   ; ...o en la escalera: se quita
	and 0c0h		;1e26   ; escalera o puerta
	jr nz,documento_fin		;1e28
	ld a,(ix+007h)		;1e2a   ; parado: el papel no se mueve
	and a			;1e2d
	jr z,documento_cuenta		;1e2e
	ld hl,0c25ah		;1e30   ; el dibujo del papel
	ld c,0e4h		;1e33   ; 0xE4 mirando a la izquierda...
	bit 3,(ix+006h)		;1e35   ; mirando a la izquierda: 0xE4
	jr nz,L_1E3D		;1e39
	ld c,0e8h		;1e3b   ; ...o 0xE8 a la derecha
L_1E3D:
	ld (hl),c			;1e3d   ; el patron
	ld a,(iy+005h)		;1e3e   ; la X del segundo sprite del agente
	ld (0c259h),a		;1e41
	ld a,(iy+004h)		;1e44   ; y su Y
	ld (0c258h),a		;1e47
documento_cuenta:		; Un cuadro menos; el 500 cambia de color cada 16
	ld hl,0c08fh		;1e4a
	dec (hl)			;1e4d   ; un cuadro menos
	bit 4,(hl)		;1e4e   ; el bit 4 alterna cada 16
	ld a,001h		;1e50
	ld hl,0c25fh		;1e52   ; 0xC25F: el color del 500
	jr z,L_1E59		;1e55
	ld a,009h		;1e57   ; blanco o negro
L_1E59:
	ld (hl),a			;1e59   ; negro o rojo: parpadea
	ret			;1e5a
documento_fin:		; Borra los dos sprites: el papel y el 500
	ld hl,0c258h		;1e5b
	ld de,0c259h		;1e5e   ; los 8 bytes de los dos sprites...
	ld bc,00007h		;1e61
	ld (hl),000h		;1e64   ; ...a cero
	ldir		;1e66
	xor a			;1e68
	ld (0c08fh),a		;1e69   ; sin documento
	ret			;1e6c
estado_bala_agente:		; Estados 2 y 6, la bala del agente: sale del arma y vuela hasta una pared o la lampara
	bit 7,(ix+018h)		;1e6d   ; ya volando?
	jr nz,bala_vuela		;1e71   ; ya en vuelo
	push ix		;1e73   ; guarda la bala
	ld ix,0c164h		;1e75   ; el agente (actor 7, 0xC164)
	call altura_arma		;1e79   ; C = la altura del arma segun la postura
	push iy		;1e7c
	ld iy,0c228h		;1e7e   ; sus sprites, en 0xC228
	ld e,(iy+005h)		;1e82   ; E = la X del segundo sprite del agente
	ld d,(iy+004h)		;1e85   ; D = su Y
	pop iy		;1e88
	ld a,e			;1e8a   ; la bala, a la altura del arma...
	add a,c			;1e8b   ; X + la altura del arma
	ld (iy+001h),a		;1e8c   ; la X de la bala
	ld a,d			;1e8f   ; ...y 8 por encima
	sub 008h		;1e90   ; la Y, 8 mas arriba
	ld (iy+000h),a		;1e92
	ld a,(ix+006h)		;1e95   ; hacia donde mira el agente
	pop ix		;1e98   ; la bala otra vez
	call bala_sale		;1e9a   ; en marcha
	jr bala_mira		;1e9d
bala_vuela:		; La bala ya ha chocado?
	bit 7,(ix+00eh)		;1e9f
	jp nz,bala_para		;1ea3   ; chocada: se para
bala_mira:		; Lo que hay delante de la bala
	call lee_suelo		;1ea6
	ld a,(ix+00eh)		;1ea9   ; ya chocada: se apaga
	and a			;1eac
	jp nz,bala_apaga		;1ead
	ld a,(ix+00ch)		;1eb0   ; propiedad 3: la lampara
	cp 003h		;1eb3   ; la lampara?
	jr z,bala_lampara		;1eb5
	ld hl,0c05ch		;1eb7   ; 0xC05C o 0xC05E segun hacia donde vaya
	bit 2,(ix+006h)		;1eba
	jr z,bala_derecha		;1ebe   ; mira a la derecha
	inc hl			;1ec0   ; el tile de la izquierda
	inc hl			;1ec1
	ld b,005h		;1ec2   ; B = +5
	ld a,(hl)			;1ec4   ; una pared (0x10)?
	and 0f0h		;1ec5   ; el nibble alto
	cp 010h		;1ec7   ; una pared
	jr z,bala_choca		;1ec9
	ld b,0fdh		;1ecb   ; B = -3
	jr bala_suelo		;1ecd
bala_derecha:		; Igual hacia la derecha
	ld b,0fbh		;1ecf   ; B = -5
	ld a,(hl)			;1ed1
	and 0f0h		;1ed2
	cp 010h		;1ed4
	jr z,bala_choca		;1ed6
	ld b,003h		;1ed8   ; B = +3
bala_suelo:		; Los suelos 1 a 3 tambien la paran
	ld a,(ix+00ch)		;1eda
	and 003h		;1edd   ; suelo 1-3?
	ret z			;1edf   ; no: sigue
bala_choca:		; El ruido del choque (0x89) y la bala se queda en el sitio
	ld a,(0c2efh)		;1ee0   ; si no suena la musica 0x82
	cp 082h		;1ee3
	jr z,L_1EEC		;1ee5   ; sin sonido con la musica 0x82
	ld a,089h		;1ee7
	ld (0c2efh),a		;1ee9
L_1EEC:
	ld a,(iy+001h)		;1eec   ; la X, pegada a la pared
	add a,b			;1eef
	ld (iy+001h),a		;1ef0
	jp bala_para		;1ef3   ; se para
bala_lampara:		; Le da a la lampara: si no esta ya a oscuras, cae
	ld a,(0c096h)		;1ef6   ; la planta ya a oscuras
	and a			;1ef9
	ret nz			;1efa   ; a oscuras ya
	ld a,(0c208h)		;1efb   ; 0xC208: la lampara ya cae
	and 07fh		;1efe
	ret nz			;1f00   ; la lampara ya cae
	call rompe_lampara		;1f01   ; su bit en 0xC032
	ld a,(iy+000h)		;1f04   ; la lampara: los sprites de 0xC250, a la altura de la bala
	ld (0c250h),a		;1f07   ; la Y de los dos sprites de la lampara
	ld (0c254h),a		;1f0a
	ld b,0f8h		;1f0d   ; 8 pixeles a un lado
	bit 2,(ix+006h)		;1f0f
	jr nz,L_1F17		;1f13
	ld b,008h		;1f15
L_1F17:
	ld a,(iy+001h)		;1f17
	add a,b			;1f1a
	ld (0c251h),a		;1f1b   ; la X
	ld (0c255h),a		;1f1e
	ld (iy+001h),a		;1f21   ; la bala se queda ahi
	push ix		;1f24
	ld ix,0c1f0h		;1f26   ; la lampara es el actor 12 (0xC1F0)
	ld (ix+006h),008h		;1f2a   ; cae hacia abajo
	ld (ix+007h),002h		;1f2e   ; hacia abajo
	sub a			;1f32
	ld (ix+001h),a		;1f33   ; velocidad 0.5
	ld (ix+004h),a		;1f36
	ld a,080h		;1f39
	ld (ix+000h),a		;1f3b
	ld (ix+003h),a		;1f3e
	ld a,(ix+00dh)		;1f41   ; dos sprites
	and 0fch		;1f44
	or 002h		;1f46
	ld (ix+00dh),a		;1f48
	ld (ix+008h),018h		;1f4b   ; la animacion 0x18
	push iy		;1f4f
	ld iy,0c250h		;1f51   ; sus sprites
	call pon_patrones		;1f55   ; pone sus patrones
	pop iy		;1f58
	ld (ix+018h),084h		;1f5a   ; estado 4 (cayendo), 0x40 cuadros
	ld (ix+00fh),040h		;1f5e
	pop ix		;1f62
	ld a,(0c2efh)		;1f64
	cp 082h		;1f67
	jr z,$+64		;1f69   ; si suena la 0x82, sin sonido
	ld a,08ah		;1f6b   ; el sonido 0x8A
	ld (0c2efh),a		;1f6d
	jr $+57		;1f70   ; y la bala se para (0x1FA9)
bala_apaga:		; La bala se apaga al acabar su cuenta
	dec (ix+00fh)		;1f72
	jp z,borra_actor		;1f75   ; al acabar desaparece
	ret			;1f78   ; aun no

; ----------------------------------------------------------------------
; DATOS bala_altura: La altura del arma segun la postura (de pie, agachado,
;   saltando), a la derecha y a la izquierda
;   0x1f79..0x1f83  (10 bytes)
DATA_bala_altura:
	defb 000h,00ah,00bh,000h,007h,000h,0f7h,0f6h,000h,0fah	; 1f79  ..........

; ======================================================================
; CODIGO 0x1f83..0x278a  (2055 bytes)
; ======================================================================


bala_sale:		; Pone la bala en marcha: velocidad 2 hacia (A), un sprite, sin animacion
	ld (ix+006h),a		;1f83   ; hacia donde mira el tirador
	ld (ix+007h),a		;1f86   ; y hacia alli va
	ld a,002h		;1f89   ; velocidad 2.0
	ld (ix+001h),a		;1f8b
	ld (ix+004h),a		;1f8e
	ld a,(ix+00dh)		;1f91   ; un sprite
	and 0fch		;1f94
	or 002h		;1f96
	ld (ix+00dh),a		;1f98
	set 7,(ix+018h)		;1f9b   ; viva
	sub a			;1f9f
	ld (ix+008h),a		;1fa0   ; sin animacion
	ld (ix+00eh),a		;1fa3   ; volando
	jp pon_patrones		;1fa6
bala_para:		; La bala se para: 16 cuadros y desaparece
	sub a			;1fa9
	ld (ix+007h),a		;1faa   ; quieta
	ld (ix+001h),a		;1fad
	ld (ix+004h),a		;1fb0
	ld a,(ix+00dh)		;1fb3   ; un sprite
	and 0fch		;1fb6
	or 002h		;1fb8
	ld (ix+00dh),a		;1fba
	ld (ix+008h),008h		;1fbd   ; el dibujo del impacto
	ld (ix+00eh),001h		;1fc1   ; chocada
	ld (ix+00fh),010h		;1fc5   ; 16 cuadros
	jp pon_patrones		;1fc9
altura_arma:		; C = la altura del arma de la persona IX segun su postura (tabla 0x1F79 o 0x1F7E)
	ld a,(ix+00eh)		;1fcc   ; la postura
	and 007h		;1fcf   ; bits 0-2
	ld l,a			;1fd1
	ld h,000h		;1fd2
	ld de,01f79h		;1fd4   ; a la derecha
	bit 2,(ix+006h)		;1fd7
	jr z,L_1FE0		;1fdb
	ld de,01f7eh		;1fdd   ; a la izquierda
L_1FE0:
	add hl,de			;1fe0
	ld c,(hl)			;1fe1   ; C = la altura
	ret			;1fe2
estado_bala_enemigo:		; Estados 3, 5 y 7, las balas de los enemigos: salen del enemigo 5 actores mas alla
	bit 7,(ix+018h)		;1fe3
	jr nz,bala_enemigo_vuela		;1fe7   ; ya volando
	push ix		;1fe9   ; su tirador: 5 actores despues (140 bytes)
	ld de,0008ch		;1feb   ; IX = el tirador
	add ix,de		;1fee
	call altura_arma		;1ff0   ; C = la altura de su arma
	push ix		;1ff3   ; que enemigo es: 0 a 3
	pop hl			;1ff5
	ld de,0c180h		;1ff6   ; que enemigo es (0-3)...
	and a			;1ff9
	sbc hl,de		;1ffa
	call actor_por_8		;1ffc   ; ...por 8
	push iy		;1fff   ; sus sprites, desde 0xC230
	ld iy,0c230h		;2001
	add iy,de		;2005   ; sus sprites
	ld e,(iy+005h)		;2007   ; E = la X del segundo sprite
	ld d,(iy+004h)		;200a   ; D = su Y
	pop iy		;200d
	ld a,e			;200f
	add a,c			;2010
	ld (iy+001h),a		;2011   ; la X de la bala
	ld e,0f8h		;2014   ; de pie la bala sale 8 mas arriba...
	bit 2,(ix+00eh)		;2016   ; agachado?
	jr z,L_201E		;201a   ; ...agachado, 3 mas abajo
	ld e,003h		;201c
L_201E:
	ld a,d			;201e
	add a,e			;201f
	ld (iy+000h),a		;2020   ; la Y de la bala
	ld a,(ix+006h)		;2023   ; hacia donde mira el tirador
	pop ix		;2026   ; la bala otra vez
	call bala_sale		;2028   ; en marcha
	jr bala_enemigo_mira		;202b
bala_enemigo_vuela:		; La bala ya ha chocado?
	bit 7,(ix+00eh)		;202d
	jp nz,bala_para		;2031   ; chocada: se para
bala_enemigo_mira:		; Lo que hay delante: pared o suelo la paran
	call lee_suelo		;2034
	ld a,(ix+00eh)		;2037   ; ya chocada...
	and a			;203a
	jp nz,bala_apaga		;203b   ; ...se apaga
	ld a,(ix+00ch)		;203e
	cp 003h		;2041   ; la lampara no la para
	ret z			;2043
	ld hl,0c05ch		;2044
	bit 2,(ix+006h)		;2047   ; mira a la derecha?
	jr z,bala_enemigo_derecha		;204b
	inc hl			;204d   ; el tile de la izquierda
	inc hl			;204e
	ld b,005h		;204f   ; B = +5
	ld a,(hl)			;2051
	and 0f0h		;2052   ; el nibble alto
	cp 010h		;2054   ; una pared
	jp z,bala_choca		;2056
	ld b,0fdh		;2059   ; B = -3
	jr bala_enemigo_suelo		;205b
bala_enemigo_derecha:		; Igual hacia la derecha
	ld b,0fbh		;205d   ; B = -5
	ld a,(hl)			;205f
	and 0f0h		;2060   ; el nibble alto
	cp 010h		;2062   ; una pared
	jp z,bala_choca		;2064
	ld b,003h		;2067   ; B = +3
bala_enemigo_suelo:		; El suelo 1 tambien la para
	ld a,(ix+00ch)		;2069
	cp 001h		;206c   ; el suelo 1
	jp z,bala_choca		;206e
	ret			;2071   ; sigue
estado_lampara:		; Estado 4, la lampara cayendo: 0x40 cuadros; a 0x30 un sonido y al acabar la planta a oscuras
	bit 7,(ix+00eh)		;2072
	jr nz,lampara_rompe		;2076   ; rota: apaga
	call lee_suelo		;2078   ; se sigue moviendo
	ld a,(ix+00fh)		;207b   ; la cuenta
	dec a			;207e   ; un cuadro menos
	ld (ix+00fh),a		;207f
	cp 030h		;2082   ; a 0x30...
	jr nz,L_2092		;2084
	ld a,(0c2efh)		;2086
	cp 082h		;2089   ; la muerte del agente no se corta
	jr z,L_2092		;208b
	ld a,097h		;208d   ; ...el sonido 0x97
	ld (0c2efh),a		;208f
L_2092:
	ld a,(ix+00fh)		;2092   ; al acabar...
	and a			;2095
	ret nz			;2096   ; aun cae
	ld a,(0c2efh)		;2097
	cp 082h		;209a   ; la musica 0x82 no se corta
	jr z,lampara_rompe		;209c
	ld a,098h		;209e   ; ...el golpe (0x98)
	ld (0c2efh),a		;20a0
lampara_rompe:		; Apaga las luces (0xC096 = 0x80) y la lampara desaparece
	ld a,080h		;20a3
	ld (0c096h),a		;20a5   ; bit 7: apagar (lo hace la interrupcion)
	jp borra_actor		;20a8   ; la lampara desaparece
estado_enemigo_0A:		; Estados 0x0A-0x12, los enemigos: cada uno con su forma de moverse y luego lo comun
	bit 7,(ix+018h)		;20ab   ; aun no ha salido
	jp z,enemigo_sale		;20af   ; aun no ha salido: por una puerta
	call piensa_0A		;20b2   ; su forma de andar
	jr enemigo_comun		;20b5   ; y lo comun
estado_enemigo_0B:		; Enemigo de estado 0x0B
	bit 7,(ix+018h)		;20b7
	jp z,enemigo_sale		;20bb   ; por una puerta
	call piensa_0B		;20be   ; su forma de pensar
	jr enemigo_comun		;20c1
estado_enemigo_0C:		; Enemigo de estado 0x0C
	bit 7,(ix+018h)		;20c3
	jp z,enemigo_sale		;20c7   ; por una puerta
	call piensa_0C		;20ca   ; su forma de pensar
	jr enemigo_comun		;20cd
estado_enemigo_0D:		; Enemigo de estado 0x0D
	bit 7,(ix+018h)		;20cf
	jp z,enemigo_sale		;20d3   ; por una puerta
	call piensa_0D		;20d6   ; su forma de pensar
	jr enemigo_comun		;20d9
estado_enemigo_0E:		; Enemigo de estado 0x0E
	bit 7,(ix+018h)		;20db
	jp z,enemigo_sale		;20df   ; por una puerta
	call piensa_0E		;20e2   ; su forma de pensar
	jr enemigo_comun		;20e5
estado_enemigo_0F:		; Enemigo de estado 0x0F
	bit 7,(ix+018h)		;20e7
	jp z,enemigo_sale		;20eb   ; por una puerta
	call piensa_0F		;20ee   ; su forma de pensar
	jr enemigo_comun		;20f1
estado_enemigo_10:		; Enemigo de estado 0x10
	bit 7,(ix+018h)		;20f3
	jp z,enemigo_sale		;20f7   ; por una puerta
	call piensa_10		;20fa   ; su forma de pensar
	jr enemigo_comun		;20fd
estado_enemigo_11:		; Enemigo de estado 0x11
	bit 7,(ix+018h)		;20ff
	jp z,enemigo_sale		;2103   ; por una puerta
	call piensa_11		;2106   ; su forma de pensar
	jr enemigo_comun		;2109
estado_enemigo_12:		; Enemigo de estado 0x12
	bit 7,(ix+018h)		;210b
	jp z,enemigo_sale		;210f   ; por una puerta
	call piensa_12		;2112   ; su forma de andar
enemigo_comun:		; Lo comun de los enemigos: su mando virtual, suelo, planta, escalera, balas y choques
	ld a,(ix+010h)		;2115   ; entrando por una puerta o en la escalera: sin mando
	and 0a0h		;2118   ; bits 7 y 5 de (ix+0x10)
	jr nz,enemigo_sigue		;211a
	ld a,(0c051h)		;211c   ; el mando virtual que ha decidido (0xC051)...
	ld (0c04dh),a		;211f   ; ...es el que mueve a la persona
	ld a,(0c052h)		;2122   ; y el del cuadro anterior (0xC052)
	ld (0c04eh),a		;2125
	call mueve_persona		;2128   ; anda, salta, se agacha o dispara, como el agente
	ld a,(ix+018h)		;212b   ; ha muerto en el intento?
	and a			;212e
	ret z			;212f   ; ha desaparecido
	call lee_suelo		;2130   ; lo que pisa
	bit 6,(ix+00eh)		;2133   ; cayendo: nada mas
	jr nz,L_2145		;2137   ; bajo un ascensor: nada mas
	call persona_en_planta		;2139
enemigo_sigue:		; Escalera, balas del agente y choque con el agente
	call en_escalera		;213c   ; la escalera
	call en_puerta		;213f   ; la puerta
	call choques_enemigo		;2142   ; le da una bala del agente?
L_2145:
	ret			;2145
enemigo_sale:		; Saca un enemigo por la puerta 0xC090 de las que se ven, sin contar las rojas
	ld a,(ix+018h)		;2146   ; guarda su estado...
	ld (0c08ch),a		;2149
	call borra_actor		;214c   ; ...mientras se limpia el actor...
	ld a,(0c08ch)		;214f   ; ...y lo devuelve
	ld (ix+018h),a		;2152
	ld a,(0c090h)		;2155   ; cuantas puertas buenas hay que pasar: 0xC090 + 1
	inc a			;2158
	ld (0c08dh),a		;2159
	xor a			;215c   ; 0xC08C: la puerta que se mira (0-117)
	ld (0c08ch),a		;215d
busca_puerta:		; Cada 16 puertas, la palabra de bits de puertas rojas de 0xC038
	and 00fh		;2160   ; cada 16 puertas
	jr nz,mira_puerta		;2162   ; dentro de la palabra
	ld a,(0c08ch)		;2164   ; la palabra de las 16 puertas siguientes
	ld hl,0c038h		;2167   ; las puertas rojas que quedan
	call palabra_bits		;216a
mira_puerta:		; El bit de esta puerta: las rojas no sirven
	and a			;216d
	add hl,hl			;216e   ; el bit sale por el acarreo
	jp c,otra_puerta		;216f   ; roja: no vale
	push hl			;2172
	push ix		;2173
	ld ix,0c073h		;2175   ; sus datos (fila, columna, lado) a 0xC073
	call datos_puerta		;2179   ; fila, columna y lado
	pop ix		;217c
	pop hl			;217e
	ld a,(0c030h)		;217f   ; esta en la vista? (filas 0x12 a 0x1F por debajo de la planta de arriba)
	sub 00dh		;2182   ; la fila de arriba de la vista
	ld c,a			;2184
	ld a,(0c073h)		;2185
	sub c			;2188   ; la fila de la puerta en la vista
	cp 012h		;2189
	jp c,otra_puerta		;218b   ; demasiado arriba
	cp 020h		;218e
	jp nc,otra_puerta		;2190   ; demasiado abajo
	ld a,(0c08dh)		;2193   ; una buena menos...
	dec a			;2196   ; una menos
	ld (0c08dh),a		;2197
	and a			;219a
	jr nz,otra_puerta		;219b   ; ...y es la que tocaba
	push hl			;219d
	call enemigo_en_puerta		;219e   ; el enemigo sale por ella
	pop hl			;21a1
	ret			;21a2   ; hecho
otra_puerta:		; A la puerta siguiente; tras las 118 el hueco queda libre
	ld a,(0c08ch)		;21a3
	inc a			;21a6
	ld (0c08ch),a		;21a7   ; la siguiente
	cp 076h		;21aa   ; hasta las 118
	jr nz,busca_puerta		;21ac
	ld (ix+018h),000h		;21ae   ; ninguna sirve: no sale
	ret			;21b2
enemigo_en_puerta:		; Pone al enemigo en la puerta de 0xC073: sprites, posicion, sentido y la puerta abriendose
	push iy		;21b3
	pop de			;21b5   ; DE = sus sprites
	ld hl,01e0dh		;21b6   ; los sprites de 0x1E0D (fuera de la pantalla)
	ld bc,00008h		;21b9   ; 8 bytes
	ldir		;21bc
	ld a,(0c030h)		;21be   ; la fila de la puerta, contada desde la vista...
	ld c,a			;21c1
	ld a,(0c073h)		;21c2
	sub c			;21c5
	add a,a			;21c6   ; ...por 8, menos 7: la Y
	add a,a			;21c7
	add a,a			;21c8
	sub 007h		;21c9   ; la Y del sprite (y la guardada)
	ld (ix+012h),a		;21cb
	ld (iy+000h),a		;21ce
	ld a,(0c074h)		;21d1   ; la columna por 8: la X
	add a,a			;21d4   ; por 8
	add a,a			;21d5
	add a,a			;21d6
	ld (ix+011h),a		;21d7   ; la X guardada
	ld a,(0c075h)		;21da   ; mira hacia fuera de la puerta
	cpl			;21dd   ; el lado de la puerta, al reves
	and 001h		;21de
	inc a			;21e0
	add a,a			;21e1
	add a,a			;21e2
	ld (ix+006h),a		;21e3   ; mira hacia fuera
	ld (ix+000h),040h		;21e6   ; velocidad X 0.25
	ld (ix+003h),080h		;21ea   ; velocidad Y 0.5
	xor a			;21ee
	ld (ix+001h),a		;21ef
	ld (ix+004h),a		;21f2
	ld (ix+008h),080h		;21f5   ; animando
	ld a,(ix+00dh)		;21f9   ; dos sprites
	and 0fch		;21fc   ; el dibujo del enemigo
	or 001h		;21fe
	ld (ix+00dh),a		;2200
	ld (ix+00eh),001h		;2203   ; en el suelo
	set 7,(ix+018h)		;2207   ; vivo
	call pon_patrones		;220b   ; sus patrones
	ld (iy+001h),0feh		;220e   ; aun escondido
	ld (iy+005h),0feh		;2212   ; escondido hasta que salga
	ld a,(0c030h)		;2216   ; la direccion de la puerta en la tabla de nombres
	ld c,a			;2219
	ld a,(0c073h)		;221a   ; la fila en la vista...
	sub c			;221d
	ld l,a			;221e
	ld h,000h		;221f
	add hl,hl			;2221   ; ...por 32
	add hl,hl			;2222
	add hl,hl			;2223
	add hl,hl			;2224
	add hl,hl			;2225
	ld a,(0c074h)		;2226   ; mas la columna
	ld e,a			;2229
	ld d,000h		;222a
	add hl,de			;222c
	ld de,03800h		;222d
	ld a,(0c001h)		;2230   ; en la tabla que se dibuja
	ld d,a			;2233
	add hl,de			;2234
	ld (ix+014h),l		;2235   ; (ix+0x14): donde pintar la puerta
	ld (ix+015h),h		;2238
	ld a,(0c075h)		;223b   ; la puerta, abierta hacia su lado
	add a,002h		;223e   ; la puerta abierta hacia su lado
	call puerta_dibujo		;2240
	ld (ix+010h),023h		;2243   ; (ix+0x10) = 0x23: saliendo por la puerta
	ld d,001h		;2247   ; tarda 1 en pensar...
	ld a,(0c02eh)		;2249   ; ...pero en la ronda 1, con tiempo...
	and a			;224c
	jr nz,L_225F		;224d   ; a partir de la segunda ronda: 1
	ld hl,0c049h		;224f
	bit 7,(hl)		;2252   ; pasado el tiempo: 1
	jr nz,L_225F		;2254
	ld a,(0c170h)		;2256   ; ...y sin el agente en el ascensor: 10
	and 040h		;2259   ; el agente en una cabina (0x40-0x43): 1
	jr nz,L_225F		;225b
	ld d,00ah		;225d
L_225F:
	ld (ix+01bh),d		;225f   ; (ix+0x1B): cuadros hasta la proxima decision
	call hueco_enemigo		;2262   ; su decision, a cero
	ld e,a			;2265
	ld d,000h		;2266
	ld hl,0c09ch		;2268   ; 0xC09C + hueco: su ultimo mando
	add hl,de			;226b
	xor a			;226c
	ld (hl),a			;226d
	ld (ix+00fh),0feh		;226e   ; (ix+0xF) = 0xFE
	ld (ix+01ah),0ffh		;2272   ; en ningun ascensor
	ret			;2276
piensa_0A:		; El enemigo 0x0A decide su mando virtual en su turno: tres tandas de reglas
	ld a,(ix+00eh)		;2277   ; cayendo o muerto: no piensa
	and 0f0h		;227a   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;227c
	ld a,(ix+010h)		;227d   ; entrando o en la escalera: mando vacio
	and 0a0h		;2280   ; en una puerta o en la escalera
	jr z,L_228B		;2282
	xor a			;2284
	ld (0c051h),a		;2285   ; sin mando
	jp guarda_mando		;2288
L_228B:
	call hueco_enemigo		;228b   ; solo en su turno (0xC09B and 3 = su hueco)...
	ld d,a			;228e   ; D = su hueco
	ld a,(0c09bh)		;228f
	and 003h		;2292
	cp d			;2294
	jp nz,mando_anterior		;2295
	dec (ix+01bh)		;2298   ; ...y cuando se acaba su espera
	jp nz,mando_anterior		;229b
	ld (ix+01bh),001h		;229e
	xor a			;22a2   ; mando vacio
	ld (0c051h),a		;22a3
	ld d,000h		;22a6   ; D = donde esta el agente: arriba, abajo
	call altura_agente		;22a8   ; donde esta el agente en vertical
	ld a,d			;22ab
	ld (0c08ch),a		;22ac   ; 0xC08C: la posicion relativa
	ld de,tanda_2_0A		;22af   ; primera tanda (la primera regla que se cumple salta a la siguiente)
	push de			;22b2
	call regla_escalera		;22b3   ; al pie de una escalera, la toma hacia el agente
	call regla_puerta_azar		;22b6   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	pop de			;22b9
tanda_2_0A:		; Segunda tanda de reglas del enemigo 0x0A
	ld de,tanda_3_0A		;22ba   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;22bd
	call regla_bordes		;22be   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_ascensor_agente		;22c1   ; con el agente en una cabina cerca de arriba, va hacia el ascensor
	call regla_media_vuelta		;22c4   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;22c7   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;22ca
tanda_3_0A:		; Tercera tanda de reglas del enemigo 0x0A
	ld de,guarda_mando		;22cb   ; al final, guardar el mando
	push de			;22ce
	call regla_dispara_a_veces		;22cf   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_vuelta		;22d2   ; en un suelo 1-3, con hueco delante, se da la vuelta o espera
	call regla_cabina_lejos		;22d5   ; dentro de la cabina, sale alejandose del agente
	call regla_cabina_vacia		;22d8   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;22db
guarda_mando:		; Guarda el mando decidido en 0xC09C + hueco
	call hueco_enemigo		;22dc   ; su hueco (0-3)
	ld e,a			;22df
	ld d,000h		;22e0
	ld hl,0c09ch		;22e2
	add hl,de			;22e5
	ld a,(0c051h)		;22e6
	ld (hl),a			;22e9
	ret			;22ea
mando_anterior:		; Fuera de su turno el enemigo repite su ultimo mando
	call hueco_enemigo		;22eb   ; su hueco (0-3)
	ld e,a			;22ee
	ld d,000h		;22ef
	ld hl,0c09ch		;22f1
	add hl,de			;22f4
	ld a,(hl)			;22f5
	ld (0c051h),a		;22f6   ; el mando virtual
	ret			;22f9
hueco_enemigo:		; A = el hueco del enemigo (0-3) segun su sitio en los sprites (desde 0xC230, de 8 en 8)
	push iy		;22fa
	pop hl			;22fc   ; HL = IY
	ld de,0c230h		;22fd   ; menos el primer hueco de enemigo
	and a			;2300
	sbc hl,de		;2301
	ld a,l			;2303   ; el desplazamiento...
	rra			;2304   ; ...entre 8
	rra			;2305
	rra			;2306
	and 003h		;2307   ; 0-3
	ret			;2309
piensa_0B:		; El enemigo 0x0B: tres tandas de reglas
	ld a,(ix+00eh)		;230a   ; la postura
	and 0f0h		;230d   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;230f
	ld a,(ix+010h)		;2310   ; en una puerta o en la escalera?
	and 0a0h		;2313
	jr z,piensa_0B_turno		;2315
	xor a			;2317
	ld (0c051h),a		;2318   ; el mando virtual
	jp guarda_mando		;231b   ; y se guarda
piensa_0B_turno:		; Su turno
	call hueco_enemigo		;231e   ; su hueco (0-3)
	ld d,a			;2321
	ld a,(0c09bh)		;2322   ; el turno
	and 003h		;2325
	cp d			;2327   ; le toca?
	jp nz,mando_anterior		;2328
	dec (ix+01bh)		;232b   ; su espera
	jp nz,mando_anterior		;232e
	ld (ix+01bh),001h		;2331   ; la espera minima
	xor a			;2335
	ld (0c051h),a		;2336   ; el mando virtual
	ld d,000h		;2339
	call altura_agente		;233b   ; donde esta el agente en vertical
	ld a,d			;233e
	ld (0c08ch),a		;233f   ; a 0xC08C
	ld de,tanda_2_0B		;2342   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2345
	call regla_escalera		;2346   ; al pie de una escalera, la toma hacia el agente
	call regla_agacha_azar		;2349   ; a veces, como la siguiente
	call regla_levanta_sin_balas		;234c   ; agachado y sin balas del agente volando: se levanta
	call regla_levanta_lejos		;234f   ; agachado y a otra altura que el agente: se levanta (arriba)
	call regla_puerta_azar		;2352   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	pop de			;2355
tanda_2_0B:		; Segunda tanda del 0x0B
	ld de,tanda_3_0B		;2356   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2359
	call regla_bordes		;235a   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;235d   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;2360   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;2363
tanda_3_0B:		; Tercera tanda del 0x0B
	ld de,guarda_mando		;2364   ; al final, guardar el mando
	push de			;2367
	call regla_dispara_si_balas		;2368   ; con balas del agente volando, dispara a la altura del agente
	call regla_dispara_ascensor		;236b   ; en un ascensor, a su altura de parada, dispara mirando al agente
	call regla_dispara_a_veces		;236e   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_cabina		;2371   ; con una cabina (0x41) delante, espera
	call regla_cabina		;2374   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;2377   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;237a
	jp guarda_mando		;237b   ; y se guarda
piensa_0C:		; El enemigo 0x0C: tres tandas de reglas
	ld a,(ix+00eh)		;237e   ; la postura
	and 0f0h		;2381   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;2383
	ld a,(ix+010h)		;2384   ; en una puerta o en la escalera?
	and 0a0h		;2387
	jr z,piensa_0C_turno		;2389
	xor a			;238b
	ld (0c051h),a		;238c   ; el mando virtual
	jp guarda_mando		;238f   ; y se guarda
piensa_0C_turno:		; Su turno
	call hueco_enemigo		;2392   ; su hueco (0-3)
	ld d,a			;2395
	ld a,(0c09bh)		;2396   ; el turno
	and 003h		;2399
	cp d			;239b   ; le toca?
	jp nz,mando_anterior		;239c
	dec (ix+01bh)		;239f   ; su espera
	jp nz,mando_anterior		;23a2
	ld (ix+01bh),001h		;23a5   ; la espera minima
	xor a			;23a9
	ld (0c051h),a		;23aa   ; el mando virtual
	ld d,000h		;23ad
	call altura_agente		;23af   ; donde esta el agente en vertical
	ld a,d			;23b2
	ld (0c08ch),a		;23b3   ; a 0xC08C
	ld de,tanda_2_0C		;23b6   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;23b9
	call regla_escalera		;23ba   ; al pie de una escalera, la toma hacia el agente
	call regla_agacha_bala		;23bd   ; de pie y con una bala del agente volando a su altura, se agacha
	call regla_levanta_ascensor		;23c0   ; agachado y con el agente subiendo o bajando: se levanta
	call regla_levanta_lejos		;23c3   ; agachado y a otra altura que el agente: se levanta (arriba)
	call regla_puerta_azar		;23c6   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	pop de			;23c9
tanda_2_0C:		; Segunda tanda del 0x0C
	ld de,tanda_3_0C		;23ca   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;23cd
	call regla_bordes		;23ce   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;23d1   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;23d4   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;23d7
tanda_3_0C:		; Tercera tanda del 0x0C
	ld de,guarda_mando		;23d8   ; al final, guardar el mando
	push de			;23db
	call regla_dispara_si_balas		;23dc   ; con balas del agente volando, dispara a la altura del agente
	call regla_dispara_ascensor		;23df   ; en un ascensor, a su altura de parada, dispara mirando al agente
	call regla_dispara_cerca		;23e2   ; a menos de 0x28 pixeles del agente, dispara a su altura
	call regla_dispara_a_veces		;23e5   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_borde		;23e8   ; con el borde (4) delante, espera
	call regla_cabina		;23eb   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;23ee   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;23f1
	jp guarda_mando		;23f2   ; y se guarda
piensa_0D:		; El enemigo 0x0D: tres tandas de reglas
	ld a,(ix+00eh)		;23f5   ; la postura
	and 0f0h		;23f8   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;23fa
	ld a,(ix+010h)		;23fb   ; en una puerta o en la escalera?
	and 0a0h		;23fe
	jr z,piensa_0D_turno		;2400
	xor a			;2402
	ld (0c051h),a		;2403   ; el mando virtual
	jp guarda_mando		;2406   ; y se guarda
piensa_0D_turno:		; Su turno
	call hueco_enemigo		;2409   ; su hueco (0-3)
	ld d,a			;240c
	ld a,(0c09bh)		;240d   ; el turno
	and 003h		;2410
	cp d			;2412   ; le toca?
	jp nz,mando_anterior		;2413
	dec (ix+01bh)		;2416   ; su espera
	jp nz,mando_anterior		;2419
	ld (ix+01bh),001h		;241c   ; la espera minima
	xor a			;2420
	ld (0c051h),a		;2421   ; el mando virtual
	ld d,000h		;2424
	call altura_agente		;2426   ; donde esta el agente en vertical
	ld a,d			;2429
	ld (0c08ch),a		;242a   ; a 0xC08C
	ld de,tanda_2_0D		;242d   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2430
	call regla_agacha_frente		;2431   ; de pie, a la altura del agente y mirandole, se agacha
	call regla_levanta		;2434   ; agachado y sin el agente delante: se levanta
	call regla_salta_bala		;2437   ; agachado y con una bala del agente cerca, salta
	call regla_salta_frente		;243a   ; agachado, lejos del agente y mirandole, salta
	call regla_escalera		;243d   ; al pie de una escalera, la toma hacia el agente
	call regla_puerta_azar		;2440   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	call regla_levanta_lejos		;2443   ; agachado y a otra altura que el agente: se levanta (arriba)
	pop de			;2446
tanda_2_0D:		; Segunda tanda del 0x0D
	ld de,tanda_3_0D		;2447   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;244a
	call regla_bordes		;244b   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;244e   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;2451   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;2454
tanda_3_0D:		; Tercera tanda del 0x0D
	ld de,guarda_mando		;2455   ; al final, guardar el mando
	push de			;2458
	call regla_dispara_si_balas		;2459   ; con balas del agente volando, dispara a la altura del agente
	call regla_dispara_saltando		;245c   ; saltando a la altura del agente, dispara
	call regla_dispara_ascensor		;245f   ; en un ascensor, a su altura de parada, dispara mirando al agente
	call regla_dispara_cerca		;2462   ; a menos de 0x28 pixeles del agente, dispara a su altura
	call regla_hueco_cabina		;2465   ; con una cabina (0x41) delante, espera
	call regla_cabina		;2468   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;246b   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;246e
	jp guarda_mando		;246f   ; y se guarda
piensa_0E:		; El enemigo 0x0E: tres tandas de reglas
	ld a,(ix+00eh)		;2472   ; la postura
	and 0f0h		;2475   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;2477
	ld a,(ix+010h)		;2478   ; en una puerta o en la escalera?
	and 0a0h		;247b
	jr z,piensa_0E_turno		;247d
	xor a			;247f
	ld (0c051h),a		;2480   ; el mando virtual
	jp guarda_mando		;2483   ; y se guarda
piensa_0E_turno:		; Su turno
	call hueco_enemigo		;2486   ; su hueco (0-3)
	ld d,a			;2489
	ld a,(0c09bh)		;248a   ; el turno
	and 003h		;248d
	cp d			;248f   ; le toca?
	jp nz,mando_anterior		;2490
	dec (ix+01bh)		;2493   ; su espera
	jp nz,mando_anterior		;2496
	ld (ix+01bh),001h		;2499   ; la espera minima
	xor a			;249d
	ld (0c051h),a		;249e   ; el mando virtual
	ld d,000h		;24a1
	call altura_agente		;24a3   ; donde esta el agente en vertical
	ld a,d			;24a6
	ld (0c08ch),a		;24a7   ; a 0xC08C
	ld de,tanda_2_0E		;24aa   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;24ad
	call regla_puerta_balas		;24ae   ; delante de una puerta (0x22 o 0x23) y con balas del agente, entra (arriba)
	call regla_escalera		;24b1   ; al pie de una escalera, la toma hacia el agente
	pop de			;24b4
tanda_2_0E:		; Segunda tanda del 0x0E
	ld de,tanda_3_0E		;24b5   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;24b8
	call regla_bordes		;24b9   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_ascensor_agente		;24bc   ; con el agente en una cabina cerca de arriba, va hacia el ascensor
	call regla_media_vuelta		;24bf   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;24c2   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;24c5
tanda_3_0E:		; Tercera tanda del 0x0E
	ld de,guarda_mando		;24c6   ; al final, guardar el mando
	push de			;24c9
	call regla_dispara_cerca		;24ca   ; a menos de 0x28 pixeles del agente, dispara a su altura
	call regla_dispara_a_veces		;24cd   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_espera		;24d0   ; en un suelo 1-3 con el borde (4) o un ascensor delante: espera
	call regla_cabina		;24d3   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;24d6   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;24d9
	jp guarda_mando		;24da   ; y se guarda
piensa_0F:		; El enemigo 0x0F: tres tandas de reglas
	ld a,(ix+00eh)		;24dd   ; la postura
	and 0f0h		;24e0   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;24e2
	ld a,(ix+010h)		;24e3   ; en una puerta o en la escalera?
	and 0a0h		;24e6
	jr z,piensa_0F_turno		;24e8
	xor a			;24ea
	ld (0c051h),a		;24eb   ; el mando virtual
	jp guarda_mando		;24ee   ; y se guarda
piensa_0F_turno:		; Su turno
	call hueco_enemigo		;24f1   ; su hueco (0-3)
	ld d,a			;24f4
	ld a,(0c09bh)		;24f5   ; el turno
	and 003h		;24f8
	cp d			;24fa   ; le toca?
	jp nz,mando_anterior		;24fb
	dec (ix+01bh)		;24fe   ; su espera
	jp nz,mando_anterior		;2501
	ld (ix+01bh),001h		;2504   ; la espera minima
	xor a			;2508
	ld (0c051h),a		;2509   ; el mando virtual
	ld d,000h		;250c
	call altura_agente		;250e   ; donde esta el agente en vertical
	ld a,d			;2511
	ld (0c08ch),a		;2512   ; a 0xC08C
	ld de,tanda_2_0F		;2515   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2518
	call regla_agacha_azar		;2519   ; a veces, como la siguiente
	call regla_levanta_sin_balas		;251c   ; agachado y sin balas del agente volando: se levanta
	call regla_levanta_lejos		;251f   ; agachado y a otra altura que el agente: se levanta (arriba)
	call regla_escalera		;2522   ; al pie de una escalera, la toma hacia el agente
	pop de			;2525
tanda_2_0F:		; Segunda tanda del 0x0F
	ld de,tanda_3_0F		;2526   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2529
	call regla_bordes		;252a   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;252d   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;2530   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;2533
tanda_3_0F:		; Tercera tanda del 0x0F
	ld de,guarda_mando		;2534   ; al final, guardar el mando
	push de			;2537
	call regla_dispara_si_balas		;2538   ; con balas del agente volando, dispara a la altura del agente
	call regla_dispara_a_veces		;253b   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_espera		;253e   ; en un suelo 1-3 con el borde (4) o un ascensor delante: espera
	call regla_cabina		;2541   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;2544   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;2547
	jp guarda_mando		;2548   ; y se guarda
piensa_10:		; El enemigo 0x10: tres tandas de reglas
	ld a,(ix+00eh)		;254b   ; la postura
	and 0f0h		;254e   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;2550
	ld a,(ix+010h)		;2551   ; en una puerta o en la escalera?
	and 0a0h		;2554
	jr z,piensa_10_turno		;2556
	xor a			;2558
	ld (0c051h),a		;2559   ; el mando virtual
	jp guarda_mando		;255c   ; y se guarda
piensa_10_turno:		; Su turno
	call hueco_enemigo		;255f   ; su hueco (0-3)
	ld d,a			;2562
	ld a,(0c09bh)		;2563   ; el turno
	and 003h		;2566
	cp d			;2568   ; le toca?
	jp nz,mando_anterior		;2569
	dec (ix+01bh)		;256c   ; su espera
	jp nz,mando_anterior		;256f
	ld (ix+01bh),001h		;2572   ; la espera minima
	xor a			;2576
	ld (0c051h),a		;2577   ; el mando virtual
	ld d,000h		;257a
	call altura_agente		;257c   ; donde esta el agente en vertical
	ld a,d			;257f
	ld (0c08ch),a		;2580   ; a 0xC08C
	ld de,tanda_2_10		;2583   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2586
	call regla_agacha_bala		;2587   ; de pie y con una bala del agente volando a su altura, se agacha
	call regla_agacha_frente_azar		;258a   ; una vez de cada cuatro, como la siguiente
	call regla_levanta_sin_balas		;258d   ; agachado y sin balas del agente volando: se levanta
	call regla_levanta_lejos		;2590   ; agachado y a otra altura que el agente: se levanta (arriba)
	call regla_escalera		;2593   ; al pie de una escalera, la toma hacia el agente
	call regla_puerta_azar		;2596   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	pop de			;2599
tanda_2_10:		; Segunda tanda del 0x10
	ld de,tanda_3_10		;259a   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;259d
	call regla_bordes		;259e   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;25a1   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;25a4   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;25a7
tanda_3_10:		; Tercera tanda del 0x10
	ld de,guarda_mando		;25a8   ; al final, guardar el mando
	push de			;25ab
	call regla_dispara_ascensor		;25ac   ; en un ascensor, a su altura de parada, dispara mirando al agente
	call regla_dispara_si_balas		;25af   ; con balas del agente volando, dispara a la altura del agente
	call regla_dispara_cerca		;25b2   ; a menos de 0x28 pixeles del agente, dispara a su altura
	call regla_dispara_a_veces		;25b5   ; una vez de cada ocho, a la altura del agente, dispara
	call regla_hueco_cabina		;25b8   ; con una cabina (0x41) delante, espera
	call regla_cabina		;25bb   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;25be   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;25c1
	jp guarda_mando		;25c2   ; y se guarda
piensa_11:		; El enemigo 0x11: tres tandas de reglas
	ld a,(ix+00eh)		;25c5   ; la postura
	and 0f0h		;25c8   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;25ca
	ld a,(ix+010h)		;25cb   ; en una puerta o en la escalera?
	and 0a0h		;25ce
	jr z,piensa_11_turno		;25d0
	xor a			;25d2
	ld (0c051h),a		;25d3   ; el mando virtual
	jp guarda_mando		;25d6   ; y se guarda
piensa_11_turno:		; Su turno
	call hueco_enemigo		;25d9   ; su hueco (0-3)
	ld d,a			;25dc
	ld a,(0c09bh)		;25dd   ; el turno
	and 003h		;25e0
	cp d			;25e2   ; le toca?
	jp nz,mando_anterior		;25e3
	dec (ix+01bh)		;25e6   ; su espera
	jp nz,mando_anterior		;25e9
	ld (ix+01bh),001h		;25ec   ; la espera minima
	xor a			;25f0
	ld (0c051h),a		;25f1   ; el mando virtual
	ld d,000h		;25f4
	call altura_agente		;25f6   ; donde esta el agente en vertical
	ld a,d			;25f9
	ld (0c08ch),a		;25fa   ; a 0xC08C
	ld de,tanda_2_11		;25fd   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2600
	call regla_agacha_frente_azar		;2601   ; una vez de cada cuatro, como la siguiente
	call regla_levanta		;2604   ; agachado y sin el agente delante: se levanta
	call regla_salta_frente		;2607   ; agachado, lejos del agente y mirandole, salta
	call regla_salta_bala		;260a   ; agachado y con una bala del agente cerca, salta
	call regla_escalera		;260d   ; al pie de una escalera, la toma hacia el agente
	call regla_puerta_azar		;2610   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	pop de			;2613
tanda_2_11:		; Segunda tanda del 0x11
	ld de,tanda_3_11		;2614   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2617
	call regla_bordes		;2618   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;261b   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;261e   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;2621
tanda_3_11:		; Tercera tanda del 0x11
	ld de,guarda_mando		;2622   ; al final, guardar el mando
	push de			;2625
	call regla_dispara_saltando		;2626   ; saltando a la altura del agente, dispara
	call regla_hueco_cabina		;2629   ; con una cabina (0x41) delante, espera
	call regla_cabina		;262c   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;262f   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;2632
	jp guarda_mando		;2633   ; y se guarda
piensa_12:		; El enemigo 0x12: tres tandas de reglas
	ld a,(ix+00eh)		;2636   ; la postura
	and 0f0h		;2639   ; herido, aplastado, cayendo o muerto: no piensa
	ret nz			;263b
	ld a,(ix+010h)		;263c   ; en una puerta o en la escalera?
	and 0a0h		;263f
	jr z,piensa_12_turno		;2641
	xor a			;2643
	ld (0c051h),a		;2644   ; el mando virtual
	jp guarda_mando		;2647   ; y se guarda
piensa_12_turno:		; Su turno
	call hueco_enemigo		;264a   ; su hueco (0-3)
	ld d,a			;264d
	ld a,(0c09bh)		;264e   ; el turno
	and 003h		;2651
	cp d			;2653   ; le toca?
	jp nz,mando_anterior		;2654
	dec (ix+01bh)		;2657   ; su espera
	jp nz,mando_anterior		;265a
	ld (ix+01bh),001h		;265d   ; la espera minima
	xor a			;2661
	ld (0c051h),a		;2662   ; el mando virtual
	ld d,000h		;2665
	call altura_agente		;2667   ; donde esta el agente en vertical
	ld a,d			;266a
	ld (0c08ch),a		;266b   ; a 0xC08C
	ld de,tanda_2_12		;266e   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;2671
	call regla_puerta_azar		;2672   ; delante de una puerta, a veces y si el agente no esta a su altura, entra
	call regla_agacha_frente		;2675   ; de pie, a la altura del agente y mirandole, se agacha
	call regla_levanta		;2678   ; agachado y sin el agente delante: se levanta
	call regla_salta_bala		;267b   ; agachado y con una bala del agente cerca, salta
	call regla_salta_frente		;267e   ; agachado, lejos del agente y mirandole, salta
	call regla_levanta_lejos		;2681   ; agachado y a otra altura que el agente: se levanta (arriba)
	call regla_escalera		;2684   ; al pie de una escalera, la toma hacia el agente
	pop de			;2687
tanda_2_12:		; Segunda tanda del 0x12
	ld de,tanda_3_12		;2688   ; la siguiente tanda: a donde salta la regla que se cumpla
	push de			;268b
	call regla_bordes		;268c   ; cerca de los bordes del edificio se da la vuelta hacia dentro
	call regla_media_vuelta		;268f   ; a veces, cerca del agente (8 pixeles) da media vuelta
	call regla_quieto_anda		;2692   ; parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	pop de			;2695
tanda_3_12:		; Tercera tanda del 0x12
	ld de,guarda_mando		;2696   ; al final, guardar el mando
	push de			;2699
	call regla_dispara_saltando		;269a   ; saltando a la altura del agente, dispara
	call regla_dispara_ascensor		;269d   ; en un ascensor, a su altura de parada, dispara mirando al agente
	call regla_dispara_cerca		;26a0   ; a menos de 0x28 pixeles del agente, dispara a su altura
	call regla_hueco_cabina		;26a3   ; con una cabina (0x41) delante, espera
	call regla_cabina		;26a6   ; dentro de la cabina (0x41): sube, baja o sale hacia el agente
	call regla_cabina_vacia		;26a9   ; en una cabina vacia (0x42) y abajo del todo, sale o espera
	pop de			;26ac
	jp guarda_mando		;26ad   ; y se guarda
regla_quieto_anda:		; Regla: parado en el suelo y sin subir ni bajar, echa a andar hacia un lado
	ld a,(ix+00eh)		;26b0   ; agachado o saltando: no
	and 006h		;26b3   ; agachado o saltando
	ret nz			;26b5
	ld a,(0c051h)		;26b6   ; ya va a subir o bajar: no
	and 003h		;26b9
	ret nz			;26bb
	ld a,(ix+00ch)		;26bc   ; en un suelo de planta (4 o mas)...
	cp 004h		;26bf
	ret c			;26c1
	and 040h		;26c2   ; ...que no sea ascensor
	ret nz			;26c4
	call lado_azar		;26c5   ; el lado, segun donde este
	jp pulsa		;26c8   ; lo pulsa y pasa a la tanda siguiente
regla_media_vuelta:		; Regla: a veces, cerca del agente (8 pixeles) da media vuelta
	ld a,r		;26cb   ; una vez de cada cuatro
	and 00ch		;26cd
	ret nz			;26cf
	ld a,(ix+00eh)		;26d0   ; la postura
	and 006h		;26d3   ; agachado o saltando
	ret nz			;26d5
	ld a,(ix+00ch)		;26d6   ; lo que pisa
	cp 004h		;26d9
	ret c			;26db
	and 040h		;26dc   ; bit 6: en un ascensor
	ret nz			;26de
	ld a,(0c229h)		;26df   ; la X del agente (0xC229)
	ld d,a			;26e2
	ld a,(iy+001h)		;26e3   ; su X
	sub d			;26e6
	jr nc,L_26EA		;26e7
	cpl			;26e9
L_26EA:
	cp 008h		;26ea   ; a menos de 8
	ret nc			;26ec
	ld a,r		;26ed   ; espera de 2 a 32 cuadros
	and 01eh		;26ef
	add a,002h		;26f1
	ld (ix+01bh),a		;26f3   ; la espera hasta que vuelva a pensar
	ld a,(ix+006h)		;26f6   ; hacia el otro lado
	cpl			;26f9
	and 00ch		;26fa
	jp pulsa		;26fc   ; lo pulsa y pasa a la tanda siguiente
regla_bordes:		; Regla: cerca de los bordes del edificio se da la vuelta hacia dentro
	ld a,(ix+00eh)		;26ff   ; la postura
	and 006h		;2702   ; agachado o saltando
	ret nz			;2704
	ld a,(ix+00ch)		;2705   ; lo que pisa
	and 040h		;2708   ; bit 6: en un ascensor
	ret nz			;270a
	call planta_persona		;270b   ; la planta en la que esta
	cp 053h		;270e   ; planta 0x53...
	jr z,bordes_53		;2710
	cp 050h		;2712   ; ...por debajo de la 0x50...
	jr c,bordes_bajas		;2714
	jr bordes_altas		;2716
bordes_53:		; Planta 0x53: en el centro (0x90-0xB7) elige lado al azar
	ld a,(iy+001h)		;2718   ; su X
	cp 00ah		;271b
	jr c,vuelve_derecha		;271d
	cp 0e7h		;271f
	jr nc,vuelve_izquierda		;2721
	cp 090h		;2723
	ret c			;2725
	cp 0b8h		;2726
	ret nc			;2728
	ld d,a			;2729
	ld a,r		;272a   ; un numero al azar
	and 007h		;272c
	add a,005h		;272e
	ld (ix+01bh),a		;2730   ; la espera hasta que vuelva a pensar
	ld a,d			;2733
	cp 0a4h		;2734
	jr c,L_2759		;2736
	jr L_2767		;2738
bordes_altas:		; Plantas 0x50 en adelante: solo los bordes de la pantalla
	ld a,(iy+001h)		;273a   ; su X
	cp 00ah		;273d
	jr c,vuelve_derecha		;273f
	cp 0e7h		;2741
	ret c			;2743
	jr vuelve_izquierda		;2744
bordes_bajas:		; Plantas de arriba: los bordes 0x30 y 0xC0
	ld a,(iy+001h)		;2746   ; su X
	cp 030h		;2749
	jr c,vuelve_derecha		;274b
	cp 0c0h		;274d
	ret c			;274f
vuelve_izquierda:		; Espera de 5 a 36 cuadros y a la izquierda
	ld a,r		;2750   ; un numero al azar
	and 01fh		;2752
	add a,005h		;2754
	ld (ix+01bh),a		;2756   ; la espera hasta que vuelva a pensar
L_2759:
	ld a,004h		;2759   ; izquierda
	jp pulsa		;275b   ; lo pulsa y pasa a la tanda siguiente
vuelve_derecha:		; Espera de 5 a 36 cuadros y a la derecha
	ld a,r		;275e   ; un numero al azar
	and 01fh		;2760
	add a,005h		;2762
	ld (ix+01bh),a		;2764   ; la espera hasta que vuelva a pensar
L_2767:
	ld a,008h		;2767   ; derecha
	jp pulsa		;2769   ; lo pulsa y pasa a la tanda siguiente
regla_agacha_frente_azar:		; Regla: una vez de cada cuatro, como la siguiente (se agacha)
	ld a,r		;276c   ; un numero al azar
	and 00ch		;276e
	ret nz			;2770
regla_agacha_frente:		; Regla: de pie, a la altura del agente y mirandole, se agacha
	bit 0,(ix+00eh)		;2771   ; de pie?
	ret z			;2775
	ld a,(0c08ch)		;2776   ; a la misma altura (0xC08C bits 0-1 a cero)
	and 003h		;2779
	ret nz			;277b
	ld d,000h		;277c   ; hacia donde esta el agente
	call lado_agente		;277e   ; D: el lado del agente
	ld a,d			;2781   ; le mira?
	and 00ch		;2782
	and (ix+006h)		;2784
	ret z			;2787
	jr $+56		;2788   ; se agacha (0x27C0)

; ----------------------------------------------------------------------
; DATOS sin_uso_regla: CODIGO SIN USO (27 bytes): una regla de enemigo (mira
;   la postura, lado_agente y mueve_agente) que ninguna tanda llama. El "jr"
;   de 0x2788 la salta y no hay call, jp ni puntero con 0x278A
;   0x278a..0x27a5  (27 bytes)
DATA_sin_uso_regla:
	defb 0ddh,0cbh,00eh,046h,0c8h,016h,000h,0cdh,061h,02bh,0cdh,0a5h,02bh,0cbh,052h,028h	; 278a  ...F....a+..+.R(
	defb 005h,0cbh,07ah,0c8h,018h,01ah,0cbh,072h,0c8h,018h,015h	; 279a  ..z....r...

; ======================================================================
; CODIGO 0x27a5..0x29e2  (573 bytes)
; ======================================================================


regla_agacha_azar:		; Regla: a veces, como la siguiente
	bit 0,(ix+00eh)		;27a5   ; de pie?
	ret z			;27a9
	ld a,r		;27aa   ; un numero al azar
	and 00eh		;27ac
	ret nz			;27ae
regla_agacha_bala:		; Regla: de pie y con una bala del agente volando a su altura, se agacha
	bit 0,(ix+00eh)		;27af   ; de pie?
	ret z			;27b3
	call balas_agente		;27b4   ; hay balas del agente volando?
	bit 0,a		;27b7
	ret z			;27b9
	ld a,(0c08ch)		;27ba   ; a su altura
	and 003h		;27bd
	ret nz			;27bf
agacha:		; Se agacha (abajo) si no esta en una escalera ni en un ascensor
	call escalera_lejos		;27c0   ; el agente al otro lado?
	and a			;27c3
	ret nz			;27c4
	ld a,(ix+00ch)		;27c5   ; lo que pisa
	and 040h		;27c8   ; bit 6: en un ascensor
	ret nz			;27ca
	ld (ix+01bh),005h		;27cb   ; espera 5 cuadros
	ld a,002h		;27cf   ; abajo
	jp pulsa		;27d1   ; lo pulsa y pasa a la tanda siguiente
regla_salta_bala:		; Regla: agachado y con una bala del agente cerca, salta
	bit 1,(ix+00eh)		;27d4   ; agachado
	ret z			;27d8
	ld a,(ix+00ch)		;27d9   ; no en la escalera (0x2A) ni fuera de una planta
	cp 02ah		;27dc
	ret z			;27de
	cp 004h		;27df
	ret c			;27e1
	ld a,(0c229h)		;27e2   ; a mas de 8 pixeles del agente
	ld d,a			;27e5
	ld a,(iy+001h)		;27e6   ; su X
	sub d			;27e9
	jr nc,L_27ED		;27ea
	cpl			;27ec
L_27ED:
	cp 008h		;27ed
	ret c			;27ef
	call bala_cerca		;27f0   ; una bala del agente a menos de 8 en X?
	bit 4,a		;27f3
	ret z			;27f5
	jr salta		;27f6
regla_salta_frente:		; Regla: agachado, lejos del agente y mirandole, salta
	bit 1,(ix+00eh)		;27f8   ; agachado?
	ret z			;27fc
	ld a,(ix+00ch)		;27fd   ; lo que pisa
	cp 02ah		;2800
	ret z			;2802
	cp 004h		;2803
	ret c			;2805
	ld a,r		;2806   ; una vez de cada dos
	and 008h		;2808
	ret nz			;280a
	ld a,(0c229h)		;280b   ; la X del agente
	ld d,a			;280e
	ld a,(iy+001h)		;280f   ; su X
	sub d			;2812
	jr nc,L_2816		;2813
	cpl			;2815
L_2816:
	cp 008h		;2816
	ret c			;2818
	ld d,000h		;2819
	call lado_agente		;281b   ; D: el lado del agente
	ld a,d			;281e
	and 00ch		;281f
	and (ix+006h)		;2821
	ret z			;2824
salta:		; Salta (boton 2) si esta a la altura del agente y fuera de la escalera
	ld a,(0c08ch)		;2825   ; donde esta el agente en vertical
	and 003h		;2828
	ret nz			;282a
	call escalera_lejos		;282b   ; el agente al otro lado?
	and a			;282e
	ret nz			;282f
	ld (ix+01bh),005h		;2830   ; espera 5 cuadros
	ld a,020h		;2834   ; boton 2: salta
	jp pulsa		;2836   ; lo pulsa y pasa a la tanda siguiente
regla_levanta_ascensor:		; Regla: agachado y con el agente subiendo o bajando: se levanta
	bit 1,(ix+00eh)		;2839   ; agachado?
	ret z			;283d
	ld a,(0c051h)		;283e   ; lo ya decidido
	and 002h		;2841
	ret nz			;2843
	ld a,(0c08ch)		;2844   ; donde esta el agente en vertical
	ld d,a			;2847
	call mueve_agente		;2848   ; D: hacia donde anda y se mueve el agente
	ld a,d			;284b
	and 003h		;284c
	ret nz			;284e
	bit 2,d		;284f
	jr nz,levanta_si_baja		;2851
	bit 7,d		;2853
	ret z			;2855
	jr levanta		;2856
levanta_si_baja:		; El agente baja
	bit 6,d		;2858
	ret z			;285a
	jr levanta		;285b
regla_levanta_lejos:		; Regla: agachado y a otra altura que el agente: se levanta (arriba)
	bit 1,(ix+00eh)		;285d   ; agachado?
	ret z			;2861
	ld a,(0c051h)		;2862   ; lo ya decidido
	and 002h		;2865
	ret nz			;2867
	ld a,(0c08ch)		;2868   ; donde esta el agente en vertical
	and 003h		;286b
	ret z			;286d
	jr levanta		;286e
regla_levanta:		; Regla: agachado y sin el agente delante: se levanta
	bit 1,(ix+00eh)		;2870   ; agachado?
	ret z			;2874
	ld a,(0c051h)		;2875   ; lo ya decidido
	and 002h		;2878
	ret nz			;287a
	ld a,(0c08ch)		;287b   ; donde esta el agente en vertical
	and 003h		;287e
	jr nz,levanta		;2880
	call escalera_lejos		;2882   ; el agente al otro lado?
	and a			;2885
	jr nz,levanta		;2886
	ld d,000h		;2888
	call lado_agente		;288a   ; D: el lado del agente
	ld a,d			;288d
	and 00ch		;288e
	and (ix+006h)		;2890
	ret nz			;2893
	jr levanta		;2894
regla_levanta_sin_balas:		; Regla: agachado y sin balas del agente volando: se levanta
	bit 1,(ix+00eh)		;2896   ; agachado?
	ret z			;289a
	ld a,(0c051h)		;289b   ; lo ya decidido
	and 002h		;289e
	ret nz			;28a0
	ld a,(0c08ch)		;28a1   ; donde esta el agente en vertical
	and 003h		;28a4
	ret nz			;28a6
	call balas_agente		;28a7   ; balas del agente volando?
	bit 0,a		;28aa
	ret nz			;28ac
levanta:		; Arriba, si no esta en un ascensor
	ld a,(ix+00ch)		;28ad   ; lo que pisa
	and 040h		;28b0   ; bit 6: en un ascensor
	ret nz			;28b2
	ld a,001h		;28b3   ; arriba
	jp pulsa		;28b5   ; lo pulsa y pasa a la tanda siguiente
regla_dispara_saltando:		; Regla: saltando a la altura del agente, dispara
	bit 2,(ix+00eh)		;28b8   ; saltando?
	ret z			;28bc
	ld a,(0c08ch)		;28bd   ; donde esta el agente en vertical
	and 003h		;28c0
	ret nz			;28c2
	jr dispara		;28c3
regla_dispara_a_veces:		; Regla: una vez de cada ocho, a la altura del agente, dispara
	ld a,r		;28c5   ; un numero al azar
	and 00eh		;28c7
	ret nz			;28c9
	jr dispara_si_altura		;28ca
regla_dispara_si_balas:		; Regla: con balas del agente volando, dispara a la altura del agente
	call balas_agente		;28cc   ; balas del agente volando?
	bit 0,a		;28cf
	ret z			;28d1
	jr dispara_si_altura		;28d2
regla_dispara_cerca:		; Regla: a menos de 0x28 pixeles del agente, dispara a su altura
	ld a,(0c229h)		;28d4   ; la X del agente
	ld b,(iy+001h)		;28d7   ; su X
	sub b			;28da
	jr nc,L_28DE		;28db
	cpl			;28dd
L_28DE:
	sub 028h		;28de
	ret nc			;28e0
dispara_si_altura:		; A la altura del agente...
	ld a,(0c08ch)		;28e1   ; donde esta el agente en vertical
	and 003h		;28e4
	ret nz			;28e6
	jr dispara_mirando		;28e7
regla_dispara_ascensor:		; Regla: en un ascensor, a su altura de parada, dispara mirando al agente
	call en_parada		;28e9
	and a			;28ec
	ret nz			;28ed
	ld a,(0c02eh)		;28ee   ; en las rondas 1 a 3 espera 5 cuadros
	cp 003h		;28f1
	jr nc,dispara_mirando		;28f3
	ld (ix+01bh),005h		;28f5   ; la espera hasta que vuelva a pensar
dispara_mirando:		; Si mira hacia el agente...
	ld d,000h		;28f9
	call lado_agente		;28fb   ; D: el lado del agente
	ld a,d			;28fe
	and 00ch		;28ff
	xor (ix+006h)		;2901
	ret nz			;2904
dispara:		; Boton 1, salvo en la escalera o con el agente entrando por una puerta
	call escalera_lejos		;2905   ; el agente al otro lado?
	and a			;2908
	ret nz			;2909
	ld a,(0c174h)		;290a   ; el agente entrando por una puerta (0xC174 bit 5)
	and 020h		;290d
	ret nz			;290f
	ld a,010h		;2910   ; boton 1: dispara
	jp pulsa		;2912   ; lo pulsa y pasa a la tanda siguiente
regla_puerta_balas:		; Regla: delante de una puerta (0x22 o 0x23) y con balas del agente, entra (arriba)
	ld a,(0c08ch)		;2915   ; donde esta el agente en vertical
	and 003h		;2918
	ret nz			;291a
	ld a,(ix+00ch)		;291b   ; lo que pisa
	cp 022h		;291e
	jr z,L_2925		;2920
	cp 023h		;2922
	ret nz			;2924
L_2925:
	call balas_agente		;2925   ; balas del agente volando?
	bit 0,a		;2928
	ret z			;292a
	jr entra		;292b
regla_puerta_azar:		; Regla: delante de una puerta, a veces y si el agente no esta a su altura, entra
	ld a,(ix+00ch)		;292d   ; lo que pisa
	cp 022h		;2930
	jr z,L_2937		;2932
	cp 023h		;2934
	ret nz			;2936
L_2937:
	ld a,r		;2937   ; un numero al azar
	and 00ch		;2939
	ret nz			;293b
	ld a,(0c08ch)		;293c   ; donde esta el agente en vertical
	and 002h		;293f
	ret z			;2941
entra:		; Arriba: entra por la puerta
	ld a,001h		;2942   ; arriba
	jp pulsa		;2944   ; lo pulsa y pasa a la tanda siguiente
regla_hueco_vuelta:		; Regla: en un suelo 1-3, con hueco delante, se da la vuelta o espera
	ld a,(ix+00ch)		;2947   ; lo que pisa
	cp 004h		;294a
	ret nc			;294c
	and a			;294d
	ret z			;294e
	ld a,(ix+00eh)		;294f   ; la postura
	and 004h		;2952
	ret nz			;2954
	call delante_pies		;2955   ; lo que hay delante de sus pies
	and 040h		;2958   ; bit 6: en un ascensor
	ret nz			;295a
	ld a,r		;295b   ; a veces espera 40 cuadros...
	and 00ch		;295d
	jr nz,hueco_vuelta		;295f
	xor a			;2961   ; mando vacio
	ld (0c051h),a		;2962   ; en el mando virtual
	ld (ix+01bh),028h		;2965   ; la espera hasta que vuelva a pensar
	ld a,(ix+006h)		;2969   ; hacia donde mira
	jp pulsa		;296c   ; lo pulsa y pasa a la tanda siguiente
hueco_vuelta:		; ...y si no, de 2 a 16 cuadros hacia el otro lado
	ld a,r		;296f   ; un numero al azar
	and 00eh		;2971
	add a,002h		;2973
	ld (ix+01bh),a		;2975   ; la espera hasta que vuelva a pensar
	xor a			;2978   ; mando vacio
	ld (0c051h),a		;2979   ; en el mando virtual
	ld a,(ix+006h)		;297c   ; hacia donde mira
	cpl			;297f
	and 00ch		;2980
	jp pulsa		;2982   ; lo pulsa y pasa a la tanda siguiente
regla_hueco_espera:		; Regla: en un suelo 1-3 con el borde (4) o un ascensor delante: espera
	ld a,(ix+00ch)		;2985   ; lo que pisa
	cp 004h		;2988
	ret nc			;298a
	and a			;298b
	ret z			;298c
	ld a,(ix+00eh)		;298d   ; la postura
	and 004h		;2990
	ret nz			;2992
	call delante_pies		;2993   ; lo que tiene delante de los pies
	cp 004h		;2996
	jr z,hueco_borde		;2998
	and 040h		;299a   ; bit 6: en un ascensor
	ret z			;299c
	jr hueco_espera		;299d
hueco_borde:		; Al borde de la pantalla no
	ld a,(iy+001h)		;299f   ; su X
	cp 010h		;29a2
	ret c			;29a4
hueco_espera:		; Espera 5 cuadros y sigue hacia donde mira
	xor a			;29a5   ; mando vacio
	ld (0c051h),a		;29a6   ; en el mando virtual
	ld (ix+01bh),005h		;29a9   ; la espera hasta que vuelva a pensar
	ld a,(ix+006h)		;29ad   ; hacia donde mira
	jp pulsa		;29b0   ; lo pulsa y pasa a la tanda siguiente
regla_hueco_cabina:		; Regla: con una cabina (0x41) delante, espera
	ld a,(ix+00ch)		;29b3   ; lo que pisa
	cp 004h		;29b6
	ret nc			;29b8
	and a			;29b9
	ret z			;29ba
	ld a,(ix+00eh)		;29bb   ; la postura
	and 004h		;29be
	ret nz			;29c0
	call delante_pies		;29c1   ; lo que tiene delante de los pies
	cp 004h		;29c4
	jr z,hueco_borde		;29c6
	cp 041h		;29c8
	ret nz			;29ca
	jr hueco_espera		;29cb
regla_hueco_borde:		; Regla: con el borde (4) delante, espera
	ld a,(ix+00ch)		;29cd   ; lo que pisa
	cp 004h		;29d0
	ret nc			;29d2
	and a			;29d3
	ret z			;29d4
	ld a,(ix+00eh)		;29d5   ; la postura
	and 004h		;29d8
	ret nz			;29da
	call delante_pies		;29db   ; lo que tiene delante de los pies
	cp 004h		;29de
	jr hueco_borde		;29e0

; ----------------------------------------------------------------------
; DATOS sin_uso_cabina: CODIGO SIN USO (5 bytes): "cp 0x42 / ret nz / jr
;   0x29A5". En 0x29E0 el programador puso "jr" donde las reglas hermanas
;   (0x29C6) llevan "jr z": la regla 0x29CD salta siempre a 0x299F y estos
;   bytes no se ejecutan nunca
;   0x29e2..0x29e7  (5 bytes)
DATA_sin_uso_cabina:
	defb 0feh,042h,0c0h,018h,0beh	; 29e2

; ======================================================================
; CODIGO 0x29e7..0x2f67  (1408 bytes)
; ======================================================================


regla_cabina_vacia:		; Regla: en una cabina vacia (0x42) y abajo del todo, sale o espera
	ld a,(ix+00ch)		;29e7   ; lo que pisa
	cp 042h		;29ea
	ret nz			;29ec
	call planta_persona		;29ed   ; la planta: de la 0x17 en adelante
	cp 017h		;29f0
	ret c			;29f2
	ld (ix+01bh),00ah		;29f3   ; la espera hasta que vuelva a pensar
	ld a,r		;29f7   ; a veces sale...
	and 008h		;29f9
	jr nz,cabina_espera		;29fb
	xor a			;29fd   ; mando vacio
	ld (0c051h),a		;29fe   ; en el mando virtual
	ld a,(ix+006h)		;2a01   ; hacia donde mira
	cpl			;2a04
	and 00ch		;2a05
	jp pulsa		;2a07   ; lo pulsa y pasa a la tanda siguiente
cabina_espera:		; ...y si no, se queda
	xor a			;2a0a   ; mando vacio
	jp pulsa		;2a0b   ; lo pulsa y pasa a la tanda siguiente
regla_cabina:		; Regla: dentro de la cabina (0x41): sube, baja o sale hacia el agente
	ld a,(ix+00ch)		;2a0e   ; lo que pisa
	cp 041h		;2a11
	ret nz			;2a13
	call planta_persona		;2a14   ; en el sotano: sube
	cp 0c6h		;2a17
	jr nc,cabina_sube		;2a19
	ld a,(0c030h)		;2a1b   ; la vista arriba del todo: baja
	cp 00ch		;2a1e
	jr c,cabina_baja		;2a20
	call sentido_ascensor		;2a22   ; el ascensor parado?
	and a			;2a25
	jr nz,cabina_sale		;2a26
	ld a,(0c08ch)		;2a28   ; donde esta el agente en vertical
	and 003h		;2a2b
	jp nz,pulsa		;2a2d
cabina_sale:		; Sale de la cabina hacia el agente
	ld (ix+01bh),007h		;2a30   ; la espera hasta que vuelva a pensar
	xor a			;2a34   ; mando vacio
	ld (0c051h),a		;2a35   ; en el mando virtual
	ld d,000h		;2a38
	call lado_agente		;2a3a   ; D: el lado del agente
	ld a,d			;2a3d
	and 00ch		;2a3e
	jp pulsa		;2a40   ; lo pulsa y pasa a la tanda siguiente
cabina_sube:		; Sube
	xor a			;2a43   ; mando vacio
	ld (0c051h),a		;2a44   ; en el mando virtual
	ld a,001h		;2a47   ; arriba
	jp pulsa		;2a49   ; lo pulsa y pasa a la tanda siguiente
cabina_baja:		; Baja
	xor a			;2a4c   ; mando vacio
	ld (0c051h),a		;2a4d   ; en el mando virtual
	ld a,004h		;2a50   ; izquierda
	jp pulsa		;2a52   ; lo pulsa y pasa a la tanda siguiente
regla_cabina_lejos:		; Regla: dentro de la cabina, sale alejandose del agente
	ld a,(ix+00ch)		;2a55   ; lo que pisa
	cp 041h		;2a58
	ret nz			;2a5a
	call planta_persona		;2a5b   ; su planta
	cp 0c6h		;2a5e
	jr nc,cabina_sube		;2a60
	ld a,(0c030h)		;2a62   ; la vista
	cp 00ch		;2a65
	jr c,cabina_baja		;2a67
	call sentido_ascensor		;2a69
	and a			;2a6c
	jr nz,cabina_sale		;2a6d
	ld a,(0c08ch)		;2a6f   ; donde esta el agente en vertical
	and 003h		;2a72
	jp nz,pulsa		;2a74
	ld (ix+01bh),007h		;2a77   ; la espera hasta que vuelva a pensar
	xor a			;2a7b   ; mando vacio
	ld (0c051h),a		;2a7c   ; en el mando virtual
	ld d,000h		;2a7f
	call lado_agente		;2a81   ; D: el lado del agente
	ld a,d			;2a84
	cpl			;2a85
	and 00ch		;2a86
	jp pulsa		;2a88   ; lo pulsa y pasa a la tanda siguiente
sentido_ascensor:		; A = el sentido del ascensor de la persona ((ix+3) bits 2-3); 0 si no esta en ninguno
	ld a,(ix+01ah)		;2a8b   ; su ascensor
	inc a			;2a8e   ; 0xFF: en ninguno...
	ret z			;2a8f   ; ...A = 0
	dec a			;2a90   ; el numero
	ld e,a			;2a91   ; por 13
	add a,a			;2a92
	ld d,a			;2a93
	add a,a			;2a94
	add a,a			;2a95
	add a,a			;2a96
	sub e			;2a97
	sub d			;2a98
	ld l,a			;2a99
	ld h,000h		;2a9a
	ld de,0c263h		;2a9c   ; su (ix+3) (0xC260 + 3)
	add hl,de			;2a9f
	ld a,(hl)			;2aa0   ; los bits del sentido
	rra			;2aa1   ; bits 2-3...
	rra			;2aa2
	and 003h		;2aa3   ; ...a 0-1
	ret			;2aa5
regla_escalera:		; Regla: al pie de una escalera, la toma hacia el agente
	bit 7,(ix+00ch)		;2aa6
	ret z			;2aaa
	ld a,(0c08ch)		;2aab   ; el agente esta mas arriba...
	bit 0,a		;2aae
	jr nz,escalera_arriba		;2ab0   ; ...o mas abajo
	bit 1,a		;2ab2
	jr nz,escalera_abajo		;2ab4
	call escalera_lejos		;2ab6   ; el agente al otro lado?
	and a			;2ab9
	ret z			;2aba
	call planta_persona		;2abb   ; su planta
	cp 053h		;2abe
	jr z,escalera_abajo		;2ac0
escalera_arriba:		; Escalera de subida (0x80 o 0x81)
	ld a,(ix+00ch)		;2ac2   ; lo que pisa
	cp 080h		;2ac5
	jr z,L_2ACC		;2ac7
	cp 081h		;2ac9
	ret nz			;2acb
L_2ACC:
	ld a,(iy+000h)		;2acc   ; su Y
	cp 081h		;2acf
	jr nz,sube_escalera_regla		;2ad1
	call planta_persona		;2ad3   ; su planta
	cp 059h		;2ad6
	jr nz,sube_escalera_regla		;2ad8
	call lado_53		;2ada
	jr nz,escalera_no		;2add
sube_escalera_regla:		; Sube (arriba)
	ld (ix+01bh),008h		;2adf   ; la espera hasta que vuelva a pensar
	ld a,001h		;2ae3   ; arriba
	jp pulsa		;2ae5   ; lo pulsa y pasa a la tanda siguiente
escalera_no:		; Ya esta donde debe: anda hacia el agente y no mira mas reglas
	ld (ix+01bh),046h		;2ae8   ; la espera hasta que vuelva a pensar
	ld d,000h		;2aec
	call lado_agente		;2aee   ; D: el lado del agente
	ld a,d			;2af1
	and 00ch		;2af2
	ld hl,0c051h		;2af4
	or (hl)			;2af7
	ld (hl),a			;2af8
	pop hl			;2af9   ; quita la vuelta de la regla y la de la tanda
	pop hl			;2afa
	jp guarda_mando		;2afb
escalera_abajo:		; Escalera de bajada (0x82 o 0x83)
	ld a,(ix+00ch)		;2afe   ; lo que pisa
	cp 082h		;2b01
	jr z,L_2B08		;2b03
	cp 083h		;2b05
	ret nz			;2b07
L_2B08:
	ld a,(iy+000h)		;2b08   ; su Y
	cp 021h		;2b0b
	jr nz,baja_escalera_regla		;2b0d
	call planta_persona		;2b0f   ; su planta
	cp 059h		;2b12
	jr nz,baja_escalera_regla		;2b14
	call lado_5F		;2b16
	jr nz,escalera_no		;2b19
baja_escalera_regla:		; Baja (abajo)
	ld (ix+01bh),008h		;2b1b   ; la espera hasta que vuelva a pensar
	ld a,002h		;2b1f   ; abajo
	jp pulsa		;2b21   ; lo pulsa y pasa a la tanda siguiente
regla_ascensor_agente:		; Regla: con el agente en una cabina cerca de arriba, va hacia el ascensor
	ld a,r		;2b24   ; un numero al azar
	and 008h		;2b26
	ret nz			;2b28
	ld a,(0c030h)		;2b29   ; la vista
	cp 043h		;2b2c
	ret nc			;2b2e
	ld a,(ix+00ch)		;2b2f   ; lo que pisa
	cp 004h		;2b32
	ret c			;2b34
	and 040h		;2b35   ; bit 6: en un ascensor
	ret nz			;2b37
	ld a,(0c170h)		;2b38   ; lo que pisa el agente
	cp 041h		;2b3b
	ret nz			;2b3d
	ld a,(0c08ch)		;2b3e   ; donde esta el agente en vertical
	and 003h		;2b41
	ret z			;2b43
	ld d,004h		;2b44
	ld a,(iy+001h)		;2b46   ; su X
	cp 080h		;2b49
	jr nc,hacia_ascensor		;2b4b
	cp 044h		;2b4d
	jr nc,hacia_ascensor_fin		;2b4f
	jr hacia_derecha		;2b51
hacia_ascensor:		; El lado segun la X
	cp 0a0h		;2b53
	jr nc,hacia_ascensor_fin		;2b55
hacia_derecha:		; A la derecha
	ld d,008h		;2b57
hacia_ascensor_fin:		; Espera 8 cuadros y anda
	ld (ix+01bh),008h		;2b59   ; la espera hasta que vuelva a pensar
	ld a,d			;2b5d
	jp pulsa		;2b5e   ; lo pulsa y pasa a la tanda siguiente
lado_agente:		; D bit 3 si el agente esta a la derecha, bit 2 si a la izquierda
	ld b,(iy+001h)		;2b61   ; su X
	ld a,(0c229h)		;2b64   ; la X del agente
	sub b			;2b67
	ret z			;2b68
	jr c,agente_izquierda		;2b69
	set 3,d		;2b6b
	ret			;2b6d
agente_izquierda:		; A la izquierda
	set 2,d		;2b6e
	ret			;2b70
altura_agente:		; D bit 1 si el agente esta mas arriba, bit 0 si esta 16 o mas por debajo
	ld a,(iy+000h)		;2b71   ; su Y
	ld c,a			;2b74
	ld a,(ix+00eh)		;2b75   ; agachado se mira 8 mas arriba...
	bit 1,a		;2b78
	jr z,L_2B80		;2b7a
	ld a,0f8h		;2b7c
	jr L_2B86		;2b7e
L_2B80:
	bit 2,a		;2b80   ; ...saltando, 16
	jr z,L_2B88		;2b82
	ld a,0f0h		;2b84
L_2B86:
	add a,c			;2b86
	ld c,a			;2b87
L_2B88:
	ld a,(0c228h)		;2b88   ; la Y del agente (0xC228)...
	ld b,a			;2b8b
	ld a,(0c172h)		;2b8c   ; ...8 mas abajo si esta agachado
	bit 1,a		;2b8f
	jr z,L_2B97		;2b91
	ld a,0f8h		;2b93
	add a,b			;2b95
	ld b,a			;2b96
L_2B97:
	ld a,c			;2b97   ; la Y de la persona menos la del agente
	sub b			;2b98
	ret z			;2b99   ; a la misma altura
	jr nc,L_2B9F		;2b9a
	set 1,d		;2b9c   ; el agente mas arriba
	ret			;2b9e
L_2B9F:
	cp 010h		;2b9f   ; mas de 16 por debajo?
	ret c			;2ba1
	set 0,d		;2ba2   ; el agente mas abajo
	ret			;2ba4
mueve_agente:		; D: bits 7-6 hacia donde anda el agente, bits 5-4 si sube o baja
	ld a,(0c16ah)		;2ba5
	bit 3,a		;2ba8
	jr z,L_2BB0		;2baa
	set 7,d		;2bac
	jr L_2BB6		;2bae
L_2BB0:
	bit 2,a		;2bb0
	jr z,L_2BB6		;2bb2
	set 6,d		;2bb4
L_2BB6:
	ld a,(0c16bh)		;2bb6
	bit 1,a		;2bb9
	jr z,L_2BC0		;2bbb
	set 5,d		;2bbd
	ret			;2bbf
L_2BC0:
	bit 0,a		;2bc0
	ret z			;2bc2
	set 4,d		;2bc3
	ret			;2bc5
en_parada:		; A = 0 si la persona esta a la altura de una parada del ascensor
	ld a,(iy+000h)		;2bc6   ; su Y
	bit 6,(ix+00ch)		;2bc9
	jr nz,L_2BD4		;2bcd
	sub 061h		;2bcf
	ret z			;2bd1
	jr L_2BD7		;2bd2
L_2BD4:
	sub 059h		;2bd4
	ret z			;2bd6
L_2BD7:
	ld a,0ffh		;2bd7
	ret			;2bd9
balas_agente:		; A bit 0: hay alguna bala del agente volando (actores 0-2)
	ld c,000h		;2bda
	ld b,003h		;2bdc
	ld de,0001ch		;2bde
	ld hl,0c0b8h		;2be1
L_2BE4:
	ld a,(hl)			;2be4   ; el estado de la bala
	and a			;2be5
	jr nz,L_2BED		;2be6   ; vuela
	add hl,de			;2be8   ; la siguiente
	djnz L_2BE4		;2be9   ; las 3
	ld a,c			;2beb   ; A = 0
	ret			;2bec
L_2BED:
	set 0,c		;2bed   ; A bit 0: alguna vuela
	ld a,c			;2bef
	ret			;2bf0
bala_cerca:		; A bit 4: una bala del agente a menos de 8 pixeles en X
	call balas_agente		;2bf1   ; balas del agente volando?
	bit 0,a		;2bf4
	ret z			;2bf6
	ld c,a			;2bf7
	ld b,003h		;2bf8
	ld hl,0c20ch		;2bfa
	ld de,00004h		;2bfd
L_2C00:
	push bc			;2c00
	ld a,(hl)			;2c01
	ld b,(iy+001h)		;2c02   ; su X
	sub b			;2c05
	pop bc			;2c06
	jr nc,L_2C0A		;2c07
	cpl			;2c09
L_2C0A:
	sub 008h		;2c0a
	jr c,L_2C13		;2c0c
	add hl,de			;2c0e
	djnz L_2C00		;2c0f
	xor a			;2c11   ; A = 0: ninguna cerca
	ret			;2c12
L_2C13:
	set 4,c		;2c13
	ld a,c			;2c15
	ret			;2c16
lado_azar:		; Hacia que lado andar: espera 5 y elige segun la planta, la X y el agente
	ld (ix+01bh),005h		;2c17   ; la espera hasta que vuelva a pensar
	ld a,r		;2c1b   ; un numero al azar
	and 006h		;2c1d   ; agachado o saltando
	jr z,L_2C74		;2c1f
	ld a,(0c08ch)		;2c21   ; donde esta el agente en vertical
	and 003h		;2c24
	jr nz,L_2C34		;2c26
	call escalera_lejos		;2c28   ; el agente al otro lado?
	and a			;2c2b
	jr z,L_2C6B		;2c2c
	bit 0,a		;2c2e
	jr nz,L_2C68		;2c30
	jr L_2C65		;2c32
L_2C34:
	call planta_persona		;2c34   ; su planta
	cp 050h		;2c37   ; por encima de 0x50
	jr c,L_2C51		;2c39
	cp 062h		;2c3b   ; 0x50-0x61
	jr c,L_2C5E		;2c3d
	cp 06eh		;2c3f   ; 0x62-0x6D
	jr c,L_2C51		;2c41
	cp 080h		;2c43   ; 0x6E-0x7F
	jr c,L_2C65		;2c45
	cp 08ch		;2c47   ; 0x80-0x8B
	jr c,L_2C68		;2c49
	cp 09eh		;2c4b   ; 0x8C-0x9D
	jr c,L_2C5E		;2c4d
	jr L_2C51		;2c4f   ; mas abajo
L_2C51:
	ld a,(iy+001h)		;2c51   ; su X
	cp 080h		;2c54
	jr nc,L_2C5B		;2c56
	ld a,008h		;2c58   ; derecha
	ret			;2c5a
L_2C5B:
	ld a,004h		;2c5b   ; izquierda
	ret			;2c5d
L_2C5E:
	ld a,(iy+001h)		;2c5e   ; su X
	cp 080h		;2c61
	jr nc,L_2C68		;2c63
L_2C65:
	ld a,004h		;2c65   ; izquierda
	ret			;2c67
L_2C68:
	ld a,008h		;2c68   ; derecha
	ret			;2c6a
L_2C6B:
	ld d,000h		;2c6b
	call lado_agente		;2c6d   ; D: el lado del agente
	ld a,d			;2c70
	and 00ch		;2c71
	ret			;2c73
L_2C74:
	xor a			;2c74   ; A = 0: ningun lado
	ret			;2c75
escalera_lejos:		; A = 0 si la persona y el agente estan del mismo lado en la planta 0x53 o 0x5F
	call planta_persona		;2c76   ; su planta
	cp 053h		;2c79
	jr z,lado_53		;2c7b
	cp 05fh		;2c7d
	jr z,lado_5F		;2c7f
	xor a			;2c81   ; A = 0: no hay escalera de por medio
	ret			;2c82
lado_53:		; Planta 0x53: el corte en X 0xA0
	ld e,000h		;2c83
	ld a,(iy+001h)		;2c85   ; su X
	cp 0a0h		;2c88
	jr c,L_2C8E		;2c8a
	set 0,e		;2c8c
L_2C8E:
	ld a,(0c229h)		;2c8e   ; la X del agente
	cp 0a0h		;2c91
	jr c,L_2CAD		;2c93
	set 1,e		;2c95
	jr L_2CAD		;2c97
lado_5F:		; Planta 0x5F: el corte en X 0x78
	ld e,000h		;2c99
	ld a,(iy+001h)		;2c9b   ; su X
	cp 078h		;2c9e
	jr c,L_2CA4		;2ca0
	set 0,e		;2ca2
L_2CA4:
	ld a,(0c229h)		;2ca4   ; la X del agente
	cp 078h		;2ca7
	jr c,L_2CAD		;2ca9
	set 1,e		;2cab
L_2CAD:
	ld a,e			;2cad
	and a			;2cae
	ret z			;2caf
	cp 003h		;2cb0
	ret nz			;2cb2
	xor a			;2cb3   ; A = 0: los dos del mismo lado
	ret			;2cb4
planta_persona:		; A = la planta de la persona en filas del edificio (la vista mas la Y / 8)
	ld a,(iy+000h)		;2cb5   ; su Y
	rra			;2cb8
	rra			;2cb9
	rra			;2cba
	and 01fh		;2cbb
	ld e,a			;2cbd
	bit 1,(ix+00eh)		;2cbe   ; agachado?
	jr z,L_2CC7		;2cc2
	dec e			;2cc4
	jr L_2CCF		;2cc5
L_2CC7:
	bit 2,(ix+00eh)		;2cc7   ; saltando?
	jr z,L_2CCF		;2ccb
	dec e			;2ccd
	dec e			;2cce
L_2CCF:
	ld a,(0c030h)		;2ccf   ; la vista
	add a,e			;2cd2
	ret			;2cd3
delante_pies:		; A = la propiedad del tile delante de los pies (lee la VRAM)
	ld d,(iy+000h)		;2cd4
	bit 2,(ix+00eh)		;2cd7   ; saltando?
	jr z,L_2CE0		;2cdb
	ld d,(iy+004h)		;2cdd
L_2CE0:
	ld a,d			;2ce0   ; la Y
	add a,023h		;2ce1   ; mas 0x23: la fila de debajo de los pies
	and 0f8h		;2ce3   ; a la fila
	ld l,a			;2ce5
	ld h,000h		;2ce6
	add hl,hl			;2ce8   ; por 32
	add hl,hl			;2ce9
	ld c,003h		;2cea   ; mirando a la izquierda, +3
	ld a,(ix+006h)		;2cec   ; hacia donde mira
	and 004h		;2cef
	jr nz,L_2CF5		;2cf1
	ld c,004h		;2cf3   ; a la derecha, +4
L_2CF5:
	ld a,(iy+001h)		;2cf5   ; su X
	add a,c			;2cf8   ; mas la X
	rrca			;2cf9   ; entre 8
	rrca			;2cfa
	rrca			;2cfb
	and 01fh		;2cfc
	ld e,a			;2cfe   ; la columna
	ld d,000h		;2cff
	add hl,de			;2d01   ; fila * 32 + columna
	ld de,03800h		;2d02
	ld a,(0c001h)		;2d05   ; la tabla que se ve
	cp 03ch		;2d08
	jr z,L_2D0E		;2d0a
	ld d,03ch		;2d0c   ; la otra
L_2D0E:
	add hl,de			;2d0e   ; sobre la tabla
	di			;2d0f   ; sin interrupciones mientras se lee la VRAM
	ld de,0c067h		;2d10   ; a 0xC067
	ld a,l			;2d13
	out (0bfh),a		;2d14   ; la direccion de lectura
	ld a,h			;2d16
	out (0bfh),a		;2d17
	ex (sp),hl			;2d19   ; tiempo para el VDP
	ex (sp),hl			;2d1a
	in a,(0beh)		;2d1b   ; el tile de la izquierda
	ld (de),a			;2d1d
	inc de			;2d1e
	inc de			;2d1f
	in a,(0beh)		;2d20   ; el de la derecha
	ld (de),a			;2d22
	ei			;2d23
	ld a,(ix+006h)		;2d24   ; hacia donde mira
	and 004h		;2d27   ; mira a la izquierda?
	jr z,L_2D2D		;2d29
	dec de			;2d2b   ; el de la izquierda
	dec de			;2d2c
L_2D2D:
	ld a,(de)			;2d2d   ; sus propiedades (0x0E33)
	ld l,a			;2d2e   ; el tile
	ld h,000h		;2d2f
	add hl,hl			;2d31   ; por 2
	ld bc,00e33h		;2d32   ; en la tabla de propiedades
	add hl,bc			;2d35
	ld a,(hl)			;2d36   ; su primer byte
	ret			;2d37
pulsa:		; Anade A al mando virtual (0xC051) y salta a la siguiente tanda de reglas
	ld hl,0c051h		;2d38
	or (hl)			;2d3b
	ld (hl),a			;2d3c
	pop hl			;2d3d   ; quita la vuelta de la regla: el ret va a la direccion de la tanda
	ret			;2d3e
mueve_persona:		; Con el mando de 0xC04D: salta, anda, se agacha, se levanta y dispara
	ld a,(ix+00eh)		;2d3f   ; (ix+0xE) bit 7 o 4: herido o muerto
	and 090h		;2d42   ; bit 7 o bit 4
	jp nz,herido		;2d44
	ld a,(ix+00eh)		;2d47   ; bit 6: bajo un ascensor
	bit 6,a		;2d4a   ; bit 6
	jp nz,bajo_ascensor		;2d4c
	bit 5,a		;2d4f   ; bit 5: cayendo
	jp nz,cayendo		;2d51   ; bit 5
	ld a,(0c04dh)		;2d54   ; B: el mando
	ld b,a			;2d57
	call boton_salto		;2d58   ; el boton 2: salto
	ld a,(ix+00eh)		;2d5b
	and a			;2d5e   ; sin postura (aun no pisa): nada
	ret z			;2d5f
	bit 2,a		;2d60   ; bit 2: saltando
	jr nz,L_2D72		;2d62   ; saltando
	bit 1,a		;2d64   ; bit 1: agachado
	jr nz,L_2D6D		;2d66   ; agachado
	call de_pie		;2d68   ; de pie
	jr L_2D75		;2d6b   ; y el disparo
L_2D6D:
	call agachado		;2d6d
	jr L_2D75		;2d70
L_2D72:
	call en_salto		;2d72
L_2D75:
	ld a,(ix+018h)		;2d75   ; el boton 1: el agente...
	and 07fh		;2d78
	dec a			;2d7a   ; el agente?
	jp nz,dispara_enemigo		;2d7b   ; un enemigo
	jp dispara_agente		;2d7e   ; ...o un enemigo disparan
en_salto:		; Durante el salto: el agente sigue la curva; el enemigo, tumbado, se levanta
	ld a,(ix+018h)		;2d81
	and 07fh		;2d84   ; el agente?
	dec a			;2d86
	jr z,salto_agente		;2d87
	dec (ix+00fh)		;2d89   ; el enemigo cuenta...
	ret nz			;2d8c   ; aun tumbado
	ld a,(iy+000h)		;2d8d   ; ...y se pone de pie otra vez, 16 pixeles a un lado
	sub 008h		;2d90   ; el de arriba sube 8...
	ld (iy+000h),a		;2d92
	ld a,(iy+004h)		;2d95
	add a,008h		;2d98   ; ...el de abajo baja 8
	ld (iy+004h),a		;2d9a
	ld e,010h		;2d9d   ; a un lado 16
	bit 2,(ix+006h)		;2d9f
	jr nz,L_2DA7		;2da3
	ld e,0f0h		;2da5   ; o al otro
L_2DA7:
	ld a,(iy+001h)		;2da7
	add a,e			;2daa
	ld (iy+001h),a		;2dab   ; la X nueva
	ld (ix+008h),008h		;2dae   ; la animacion de agachado
	ld (ix+007h),000h		;2db2   ; quieto
	ld (ix+00eh),002h		;2db6   ; agachado
	jr velocidad_normal		;2dba
salto_agente:		; El agente: el salto dura (ix+0xF) cuadros
	dec (ix+00fh)		;2dbc
	jr nz,salto_curva		;2dbf   ; en el aire
	ld (ix+008h),000h		;2dc1   ; al aterrizar, si pulsa a un lado sigue andando
	ld a,b			;2dc5
	and 00ch		;2dc6   ; pulsa a un lado?
	jr z,aterriza		;2dc8
	ld (ix+006h),a		;2dca   ; hacia alli mira
	ld (ix+008h),080h		;2dcd   ; y anda
aterriza:		; De pie otra vez
	ld (ix+007h),a		;2dd1
	ld (ix+00eh),001h		;2dd4   ; de pie
velocidad_normal:		; Velocidad 0.5 y los patrones
	sub a			;2dd8
	ld (ix+004h),a		;2dd9   ; velocidad 0.5 en X e Y
	ld (ix+001h),a		;2ddc
	ld a,080h		;2ddf
	ld (ix+003h),a		;2de1
	ld (ix+000h),a		;2de4
	jp pon_patrones		;2de7   ; y sus patrones
salto_curva:		; La velocidad del salto segun su paso (0x2F67)
	call curva_salto		;2dea   ; la velocidad Y de este paso
	ld a,(ix+00fh)		;2ded   ; a mitad del salto...
	cp 014h		;2df0   ; el paso 0x14...
	jr nz,L_2DFC		;2df2
	ld a,(ix+007h)		;2df4   ; ...empieza a bajar
	xor 003h		;2df7   ; ...arriba pasa a abajo
	ld (ix+007h),a		;2df9
L_2DFC:
	ld a,b			;2dfc   ; en el aire puede cambiar de lado
	and 00ch		;2dfd   ; pulsa a un lado?
	ret z			;2dff
	ld (ix+006h),a		;2e00   ; gira
	jp pon_patrones		;2e03
agachado:		; Agachado: arriba le levanta; a un lado, solo gira
	bit 0,b		;2e06
	jr nz,levanta_persona		;2e08   ; arriba: se levanta
	ld a,b			;2e0a
	and 00ch		;2e0b
	jr z,agachado_quieto		;2e0d   ; sin lado: quieto
	ld (ix+006h),a		;2e0f   ; gira agachado
	call pon_patrones		;2e12   ; sus patrones
agachado_quieto:		; No se mueve
	ld (ix+007h),000h		;2e15
	ret			;2e19
levanta_persona:		; Se levanta, andando si pulsa a un lado
	ld (ix+008h),000h		;2e1a   ; sin animar
	ld a,b			;2e1e
	and 00ch		;2e1f
	jr z,L_2E2A		;2e21   ; sin lado
	ld (ix+006h),a		;2e23   ; mira...
	ld (ix+008h),080h		;2e26   ; ...y anda
L_2E2A:
	ld (ix+007h),a		;2e2a
	ld (ix+00eh),001h		;2e2d   ; de pie
	ld a,(iy+000h)		;2e31
	sub 008h		;2e34   ; el de arriba 8 mas arriba
	ld (iy+000h),a		;2e36
	add a,010h		;2e39   ; el de abajo 16 por debajo
	ld (iy+004h),a		;2e3b
	jp pon_patrones		;2e3e
de_pie:		; De pie: anda, se para o se agacha (abajo)
	ld a,b			;2e41
	and 00ch		;2e42
	jr nz,anda		;2e44   ; a un lado: anda
	ld a,(ix+00ch)		;2e46   ; en la escalera de bajada...
	and 082h		;2e49   ; escalera de bajada (0x82, 0x83)
	cp 082h		;2e4b
	jr z,parado		;2e4d   ; no se agacha
	bit 6,(ix+00ch)		;2e4f   ; ...o en un ascensor que no sea la cabina vacia: no se agacha
	jr z,agacha_si_abajo		;2e53   ; sin ascensor
	ld a,(ix+00ch)		;2e55
	cp 042h		;2e58   ; en el ascensor solo sobre el techo
	jr nz,parado		;2e5a
agacha_si_abajo:		; Abajo: se agacha
	bit 1,b		;2e5c
	jr nz,agacha_persona		;2e5e   ; abajo: se agacha
parado:		; Sin mando: parado, la animacion en su primer paso
	ld (ix+007h),000h		;2e60
	ld a,(ix+008h)		;2e64   ; el primer paso de la animacion
	and 078h		;2e67
	ld (ix+008h),a		;2e69
	jp pon_patrones		;2e6c
agacha_persona:		; Agachado: 8 pixeles mas abajo
	ld (ix+008h),008h		;2e6f   ; la animacion de agachado
	ld (ix+00eh),002h		;2e73   ; agachado
	ld (ix+007h),000h		;2e77
	ld a,(iy+000h)		;2e7b
	add a,008h		;2e7e   ; el de arriba 8 mas abajo
	ld (iy+000h),a		;2e80
	add a,010h		;2e83   ; el de abajo, 16 por debajo
	ld (iy+004h),a		;2e85
	jp pon_patrones		;2e88
anda:		; Anda hacia donde pulsa; el agente, con el ruido de los pasos (0x8D)
	ld (ix+006h),a		;2e8b
	ld (ix+007h),a		;2e8e   ; y hacia alli
	set 7,(ix+008h)		;2e91   ; animando
	ld a,(ix+018h)		;2e95
	and 07fh		;2e98
	dec a			;2e9a
	ret nz			;2e9b   ; un enemigo: sin ruido
	ld a,(0c2efh)		;2e9c
	cp 082h		;2e9f
	ret z			;2ea1   ; sin pasos durante la muerte
	ld a,08dh		;2ea2
	ld (0c2efh),a		;2ea4   ; los pasos
	ret			;2ea7
boton_salto:		; Boton 2 recien pulsado: salta
	bit 2,(ix+00eh)		;2ea8   ; ya saltando
	ret nz			;2eac   ; ya en el aire
	bit 5,b		;2ead
	ret z			;2eaf   ; sin boton 2
	ld a,(0c04eh)		;2eb0   ; solo al pulsar, no mientras se mantiene
	and 020h		;2eb3   ; ya pulsado antes
	ret nz			;2eb5
	ld a,(ix+018h)		;2eb6   ; el enemigo solo si esta agachado
	and 07fh		;2eb9
	dec a			;2ebb
	jr z,L_2EC5		;2ebc   ; el agente
	bit 1,(ix+00eh)		;2ebe
	ret z			;2ec2   ; de pie: no
	jr salta_persona		;2ec3
L_2EC5:
	ld a,(0c030h)		;2ec5   ; el agente en las plantas de arriba no
	cp 00bh		;2ec8   ; la vista arriba del todo
	ret c			;2eca
salta_persona:		; El salto: 0x29 cuadros
	ld a,b			;2ecb   ; a un lado?
	and 00ch		;2ecc
	jr z,L_2ED3		;2ece
	ld (ix+006h),a		;2ed0   ; hacia alli mira
L_2ED3:
	or 001h		;2ed3   ; sube...
	ld (ix+007h),a		;2ed5   ; ...y hacia el lado
	ld (ix+00fh),029h		;2ed8   ; 41 pasos
	ld (ix+008h),010h		;2edc   ; la animacion del salto
	call pon_patrones		;2ee0
	ld a,(ix+018h)		;2ee3
	and 07fh		;2ee6
	dec a			;2ee8
	jr z,salta_agente		;2ee9   ; el agente
	ld (ix+007h),000h		;2eeb   ; el enemigo se tumba: 8 abajo y 16 a un lado
	ld a,(iy+000h)		;2eef   ; el de arriba 8 abajo
	add a,008h		;2ef2
	ld (iy+000h),a		;2ef4
	ld a,(iy+004h)		;2ef7   ; el de abajo 8 arriba
	sub 008h		;2efa
	ld (iy+004h),a		;2efc
	ld e,0f0h		;2eff   ; 16 a un lado
	bit 2,(ix+006h)		;2f01
	jr nz,tumba		;2f05
	ld e,010h		;2f07   ; o al otro
tumba:		; La nueva X
	ld a,(iy+001h)		;2f09
	add a,e			;2f0c
	ld (iy+001h),a		;2f0d   ; la X
	jr en_el_aire		;2f10   ; en el aire
salta_agente:		; El agente: el sonido del salto (0x8B)
	ld a,(0c2efh)		;2f12
	cp 082h		;2f15
	jr z,L_2F1E		;2f17   ; sin sonido durante la muerte
	ld a,08bh		;2f19
	ld (0c2efh),a		;2f1b   ; el salto
L_2F1E:
	bit 0,(ix+00eh)		;2f1e   ; de pie, sube 8
	jr nz,en_el_aire		;2f22   ; agachado: ya esta abajo
	ld a,(iy+000h)		;2f24
	sub 008h		;2f27   ; de pie: sube 8
	ld (iy+000h),a		;2f29
	add a,010h		;2f2c   ; el segundo 16 por debajo
	ld (iy+004h),a		;2f2e
en_el_aire:		; (ix+0xE) = 4: en el aire
	ld (ix+00eh),004h		;2f31
	ld a,(ix+00ch)		;2f35   ; saltando dentro de una cabina (0x41 o 0x42)...
	cp 041h		;2f38   ; dentro de la cabina...
	jr z,salto_cabina		;2f3a
	cp 042h		;2f3c   ; ...o en su techo
	jr z,salto_cabina		;2f3e
	res 5,(ix+00dh)		;2f40   ; no
	ret			;2f44
salto_cabina:		; ...bit 5 de (ix+0xD)
	set 5,(ix+00dh)		;2f45
	ret			;2f49
curva_salto:		; La velocidad Y del paso (ix+0xF) del salto, de la tabla 0x2F67
	ld a,(ix+00fh)		;2f4a
	add a,a			;2f4d   ; por 2
	ld l,a			;2f4e
	ld h,000h		;2f4f
	ld de,02f67h		;2f51   ; la tabla 0x2F67
	add hl,de			;2f54
	ld a,(hl)			;2f55   ; la parte entera
	ld (ix+001h),000h		;2f56   ; X: 0
	ld (ix+004h),a		;2f5a   ; Y: la entera
	inc hl			;2f5d
	ld a,(hl)			;2f5e   ; la decimal
	ld (ix+000h),0d0h		;2f5f   ; X decimal 0xD0
	ld (ix+003h),a		;2f63   ; Y decimal
	ret			;2f66

; ----------------------------------------------------------------------
; DATOS curva_salto_d: Velocidad vertical en cada uno de los 41 pasos del
;   salto
;   0x2f67..0x2fb9  (82 bytes)
DATA_curva_salto_d:
	defb 000h,000h,002h,000h,002h,000h,002h,000h,002h,000h,001h,000h,001h,000h,001h,000h	; 2f67  ................
	defb 001h,000h,000h,080h,000h,080h,000h,080h,000h,080h,000h,040h,000h,040h,000h,040h	; 2f77  ...........@.@.@
	defb 000h,040h,000h,020h,000h,020h,000h,020h,000h,020h,000h,020h,000h,020h,000h,020h	; 2f87  .@. . . . . . . 
	defb 000h,020h,000h,040h,000h,040h,000h,040h,000h,040h,000h,080h,000h,080h,000h,080h	; 2f97  . .@.@.@.@......
	defb 000h,080h,001h,000h,001h,000h,001h,000h,001h,000h,002h,000h,002h,000h,002h,000h	; 2fa7  ................
	defb 002h,000h	; 2fb7

; ======================================================================
; CODIGO 0x2fb9..0x321a  (609 bytes)
; ======================================================================


dispara_agente:		; Boton 1 recien pulsado: una bala del agente si hay alguna libre (actores 0-2)
	bit 3,(ix+00eh)		;2fb9   ; ya disparando: cuenta
	jp nz,fin_disparo		;2fbd   ; con la pose: cuenta
	ld a,(0c04dh)		;2fc0   ; boton 1
	and 010h		;2fc3
	ret z			;2fc5   ; no
	ld a,(0c04eh)		;2fc6   ; solo al pulsar
	and 010h		;2fc9   ; ya pulsado
	ret nz			;2fcb
	push ix		;2fcc
	ld b,003h		;2fce   ; 3 balas
	ld hl,0c0b8h		;2fd0   ; los tres huecos de bala del agente
	ld de,0001ch		;2fd3   ; 28 bytes
L_2FD6:
	bit 7,(hl)		;2fd6   ; bit 7 del estado: ocupada
	jr z,bala_libre		;2fd8
	add hl,de			;2fda
	djnz L_2FD6		;2fdb   ; las 3
	pop ix		;2fdd   ; todas volando: no dispara
	ret			;2fdf
bala_libre:		; Una libre: estado 2 y el sonido del disparo (0x87)
	ld de,00018h		;2fe0   ; la direccion del actor
	and a			;2fe3
	sbc hl,de		;2fe4
	push hl			;2fe6
	pop ix		;2fe7
	ld (ix+018h),002h		;2fe9   ; estado 2: bala del agente
	ld a,(0c2efh)		;2fed
	cp 082h		;2ff0
	jr z,pose_disparo		;2ff2   ; sin sonido durante la muerte
	ld a,087h		;2ff4
	ld (0c2efh),a		;2ff6
	jr pose_disparo		;2ff9
dispara_enemigo:		; Boton 1 del enemigo: su bala es el actor 5 antes
	bit 3,(ix+00eh)		;2ffb
	jp nz,fin_disparo		;2fff   ; con la pose: cuenta
	ld a,(0c04dh)		;3002
	and 010h		;3005   ; boton 1
	ret z			;3007
	ld a,(0c04eh)		;3008
	and 010h		;300b   ; ya pulsado
	ret nz			;300d
	push ix		;300e
	pop hl			;3010
	ld de,00074h		;3011   ; 0x74 + 0x18 bytes antes: el actor de su bala
	and a			;3014   ; 0x74 antes...
	sbc hl,de		;3015
	bit 7,(hl)		;3017   ; ...su bala aun vuela?
	ret nz			;3019
	ld de,00018h		;301a   ; 0x18 mas: el principio del actor
	and a			;301d
	sbc hl,de		;301e
	push ix		;3020
	push hl			;3022
	pop ix		;3023   ; IX = la bala
	ld (ix+018h),003h		;3025   ; estado 3: bala enemiga
	ld a,(0c2efh)		;3029
	cp 082h		;302c
	jr z,pose_disparo		;302e   ; sin sonido durante la muerte
	ld a,088h		;3030   ; el sonido 0x88
	ld (0c2efh),a		;3032   ; el disparo
pose_disparo:		; 5 cuadros con el brazo extendido
	pop ix		;3035
	set 3,(ix+00eh)		;3037   ; bit 3: la pose
	ld (ix+013h),005h		;303b   ; 5 cuadros
	ld a,(ix+008h)		;303f
	and 078h		;3042
	add a,020h		;3044   ; la animacion de disparo (+0x20)
	ld (ix+008h),a		;3046
	jp pon_patrones		;3049
fin_disparo:		; Acaba la pose de disparo
	dec (ix+013h)		;304c
	ret nz			;304f   ; aun
	res 3,(ix+00eh)		;3050   ; sin pose
	ld a,(ix+008h)		;3054
	sub 020h		;3057   ; la animacion normal
	ld (ix+008h),a		;3059
	jp pon_patrones		;305c
herido:		; Herido: cae o muere al acabar la cuenta
	bit 7,(ix+00eh)		;305f
	jr nz,tocado		;3063   ; bit 7: recien tocado
	dec (ix+00fh)		;3065
	jr nz,cae_suelo		;3068   ; aun cae
muere:		; Se acaba: el agente deja 0xC099 = 1 (vida perdida), el enemigo da un sonido
	ld a,(ix+018h)		;306a
	and 07fh		;306d   ; el agente?
	dec a			;306f
	jr nz,enemigo_muere		;3070
	ld a,001h		;3072
	ld (0c099h),a		;3074   ; 0xC099 = 1
	call borra_actor		;3077   ; desaparece
	ret			;307a   ; ya
enemigo_muere:		; El sonido 0x96
	ld a,(0c2efh)		;307b
	cp 082h		;307e
	jr z,L_3087		;3080   ; sin sonido durante la muerte
	ld a,096h		;3082
	ld (0c2efh),a		;3084
L_3087:
	call borra_actor		;3087   ; desaparece
	ret			;308a
tocado:		; Tocado: cae 50 cuadros con la musica de muerte (0x82) si es el agente
	ld a,(ix+00eh)		;308b
	bit 1,a		;308e
	jr nz,tocado_agachado		;3090   ; agachado
	bit 2,a		;3092
	jr z,cae_muerto		;3094   ; de pie: cae
	ld a,(ix+018h)		;3096
	and 07fh		;3099
	dec a			;309b
	jr z,cae_muerto		;309c   ; el agente saltando: cae
	ld a,(iy+000h)		;309e   ; el enemigo tumbado: arriba 16...
	sub 010h		;30a1
	ld (iy+000h),a		;30a3
	ld e,010h		;30a6   ; ...y 16 a un lado
	bit 2,(ix+006h)		;30a8
	jr nz,L_30B0		;30ac
	ld e,0f0h		;30ae
L_30B0:
	ld a,(iy+001h)		;30b0
	add a,e			;30b3
	ld (iy+001h),a		;30b4   ; la X
	jr cae_muerto		;30b7
tocado_agachado:		; Agachado: se pone de pie para caer
	ld a,(iy+000h)		;30b9
	sub 008h		;30bc
	ld (iy+000h),a		;30be   ; el de arriba 8 mas arriba
	add a,010h		;30c1   ; el de abajo 16 por debajo
	ld (iy+004h),a		;30c3
cae_muerto:		; (ix+0xE) = 0x10, 50 cuadros, la animacion 0x98
	ld (ix+00eh),010h		;30c6
	ld (ix+007h),000h		;30ca   ; quieto
	ld (ix+00fh),032h		;30ce   ; 50 cuadros
	ld (ix+008h),098h		;30d2   ; la animacion de caer
	ld a,(ix+018h)		;30d6
	and 07fh		;30d9
	dec a			;30db
	ret nz			;30dc   ; un enemigo: sin musica
	ld a,082h		;30dd   ; la musica de la muerte del agente
	ld (0c2efh),a		;30df   ; la musica de la muerte
	ret			;30e2
cae_suelo:		; A los 15 cuadros queda tendido: un solo sprite
	ld a,(ix+00fh)		;30e3
	cp 00fh		;30e6   ; a los 15 cuadros...
	ret nz			;30e8
	ld a,(iy+000h)		;30e9
	add a,008h		;30ec   ; ...el de arriba baja 8...
	ld (iy+000h),a		;30ee
	sub a			;30f1
	ld (iy+004h),a		;30f2   ; ...y el de abajo se borra
	ld (iy+005h),a		;30f5
	ld (iy+006h),a		;30f8
	ld (iy+007h),a		;30fb
	ld a,(ix+00dh)		;30fe
	and 0fch		;3101
	or 002h		;3103   ; un solo sprite
	ld (ix+00dh),a		;3105
	ld (ix+008h),010h		;3108   ; tendido
	jp pon_patrones		;310c
cayendo:		; Cayendo por el hueco: al tocar fondo o la planta 0x90, muere
	ld a,(ix+00ch)		;310f
	ld c,a			;3112
	and 0e7h		;3113   ; cae mientras no pise nada
	jr nz,se_estrella		;3115
	ld a,(iy+000h)		;3117
	cp 090h		;311a   ; hasta la Y 0x90
	ret c			;311c
se_estrella:		; (ix+0xE) = 0x80: muerto
	ld (ix+00eh),080h		;311d
	ld (ix+007h),000h		;3121   ; quieto
	ret			;3125
bajo_ascensor:		; Bajo un ascensor: lo para y le da la vuelta mientras dura la cuenta
	dec (ix+00fh)		;3126
	jp z,bajo_ascensor_muere		;3129   ; se acabo
	ld hl,0c09ah		;312c   ; 0xC09A: solo una persona por cuadro
	bit 7,(hl)		;312f   ; ya lo ha hecho otro este cuadro
	ret nz			;3131
	set 7,(hl)		;3132   ; lo hace este
	call ascensor_de_persona		;3134   ; su ascensor...
	push iy		;3137   ; su ascensor
	ld iy,0c260h		;3139
	add iy,de		;313d
	set 6,(iy+003h)		;313f   ; ...marcado (bit 6)
	ld a,(iy+001h)		;3143
	and 007h		;3146   ; entre plantas: nada
	jr nz,bajo_ascensor_fin		;3148
	ld a,(iy+003h)		;314a   ; en una planta da la vuelta
	xor 003h		;314d   ; en una planta: da la vuelta
	ld (iy+003h),a		;314f
	ld a,(iy+001h)		;3152
	and 007h		;3155
	ld (iy+001h),a		;3157   ; sin espera larga
	ld a,(ix+018h)		;315a
	and 07fh		;315d
	dec a			;315f
	jr z,bajo_ascensor_fin		;3160   ; el agente: nada mas
	ld a,(0c17eh)		;3162   ; si era el del agente, la vista le sigue
	cp (ix+01ah)		;3165   ; un enemigo en el ascensor del agente...
	jr nz,bajo_ascensor_fin		;3168
	set 7,(iy+003h)		;316a   ; ...la vista sigue
bajo_ascensor_fin:		; Ya no esta en ningun ascensor
	pop iy		;316e
	ld (ix+01ah),0ffh		;3170   ; sin ascensor
	ret			;3174
bajo_ascensor_muere:		; Fin de la cuenta: suelta el ascensor y muere
	call ascensor_de_persona		;3175
	ld (ix+01ah),0ffh		;3178   ; sin ascensor
	push iy		;317c
	ld iy,0c260h		;317e
	add iy,de		;3182
	res 6,(iy+003h)		;3184   ; el ascensor sigue
	pop iy		;3188
	jp muere		;318a   ; y muere
borra_actor:		; El actor desaparece: sus 28 bytes y sus sprites (4 u 8 bytes) a cero
	ld a,(ix+00dh)		;318d   ; cuantos sprites tiene, antes de borrarlo
	push ix		;3190   ; los 28 bytes de IX...
	pop hl			;3192   ; HL = IX
	ld e,l			;3193
	ld d,h			;3194
	inc de			;3195   ; DE = IX + 1
	ld (hl),000h		;3196   ; ...a cero
	ld bc,0001bh		;3198   ; 27 bytes mas
	ldir		;319b   ; a cero
	push iy		;319d   ; y su hueco de sprites
	pop hl			;319f   ; HL = IY
	ld e,l			;31a0
	ld d,h			;31a1
	inc de			;31a2
	ld (hl),000h		;31a3   ; el primero a cero
	bit 2,a		;31a5   ; con dos sprites, 8 bytes
	jr nz,borra_dos_sprites		;31a7   ; dos sprites
	ld bc,00003h		;31a9   ; con uno, 4
	jr borra_hueco		;31ac   ; uno
borra_dos_sprites:		; Ocho bytes
	ld bc,00007h		;31ae
borra_hueco:		; Borra los sprites
	ldir		;31b1   ; a cero
	ret			;31b3

; ----------------------------------------------------------------------
; =====  Motor de sonido (SN76489)  =====
; ----------------------------------------------------------------------
sonido_cuadro:		; Cada cuadro: atiende la peticion de 0xC2EF, silencia lo que tapan los efectos y toca los 5 canales
	call peticion_sonido		;31b4   ; la peticion pendiente
	call tapa_musica		;31b7   ; los canales de efectos tapan los de musica
	ld ix,0c2f1h		;31ba   ; 5 canales de 28 bytes desde 0xC2F1
	ld b,005h		;31be   ; 5 canales
L_31C0:
	push bc			;31c0   ; guarda la cuenta
	bit 7,(ix+000h)		;31c1   ; bit 7: el canal suena
	call nz,canal_cuadro		;31c5   ; un cuadro del canal
	ld de,0001ch		;31c8   ; 28 bytes
	add ix,de		;31cb
	pop bc			;31cd   ; los 5
	djnz L_31C0		;31ce
	ret			;31d0
tapa_musica:		; Un efecto activo en los canales 3-4 calla (bit 2) el canal de musica 56 bytes antes
	ld c,000h		;31d1
	ld b,003h		;31d3   ; tres vueltas
	ld hl,0c329h		;31d5   ; empieza en 0xC345 (el canal 3)
	ld de,0001ch		;31d8   ; 28 bytes
L_31DB:
	add hl,de			;31db   ; al canal siguiente
	bit 7,(hl)		;31dc   ; el efecto suena?
	jp nz,tapa_canal		;31de   ; suena: tapa
	push hl			;31e1
	push de			;31e2
	or a			;31e3
	ld de,00038h		;31e4   ; el canal de musica que comparte...
	sbc hl,de		;31e7   ; 56 bytes antes
	res 2,(hl)		;31e9   ; ...vuelve a sonar
	jp tapa_sigue		;31eb   ; y sigue
tapa_canal:		; ...o se calla mientras suena el efecto
	push hl			;31ee
	push de			;31ef
	or a			;31f0
	ld de,00038h		;31f1   ; 56 bytes antes
	sbc hl,de		;31f4
	set 2,(hl)		;31f6   ; bit 2: no escribe en el SN76489
tapa_sigue:		; Siguiente canal (la tercera vuelta mira 0xC37D, pasado el ultimo canal)
	pop de			;31f8
	pop hl			;31f9
	djnz L_31DB		;31fa   ; las tres
	ret			;31fc
peticion_sonido:		; 0xC2EF: 0x81-0x9D pone una musica o un efecto; otro valor calla todo; 0x80 nada
	ld a,(0c2efh)		;31fd   ; la peticion
	bit 7,a		;3200   ; sin el bit 7: silencio
	jp z,calla_todo		;3202   ; sin bit 7: calla todo
	cp 09eh		;3205   ; de 0x9E en adelante: silencio
	jp nc,calla_todo		;3207   ; 0x9E o mas: calla todo
	sub 080h		;320a   ; 0x80: nada pendiente
	ret z			;320c   ; 0x80: nada
	ld c,a			;320d   ; el numero, 1-29
	ld b,000h		;320e
	ld hl,0321ah		;3210   ; la tabla de las 29 ordenes (0x321A)
	add hl,bc			;3213   ; HL = 0x321A + 2 * C
	add hl,bc			;3214
	ld a,(hl)			;3215   ; la direccion
	inc hl			;3216
	ld h,(hl)			;3217
	ld l,a			;3218   ; en HL
	jp (hl)			;3219   ; a la orden

; ----------------------------------------------------------------------
; DATOS orden_80: El puntero de la orden 0x80, que nunca se usa (0x320C sale
;   antes)
;   0x321a..0x321c  (2 bytes)
DATA_orden_80:
	defb 043h,034h	; 321a

; ----------------------------------------------------------------------
; DATOS ordenes_sonido: Las 29 ordenes del motor de sonido, de 0x81 a 0x9D
;   0x321c..0x3256  (58 bytes)
DATA_ordenes_sonido:
	defb 056h,032h,062h,032h,073h,032h,07fh,032h,08bh,032h,097h,032h,0aeh,032h,0beh,032h	; 321c  V2b2s2.2.2.2.2.2
	defb 0c1h,032h,0d9h,032h,0f1h,032h,001h,033h,011h,033h,029h,033h,03ah,033h,046h,033h	; 322c  .2.2.2.3.3)3:3F3
	defb 058h,033h,064h,033h,076h,033h,088h,033h,099h,033h,0abh,033h,0c1h,033h,0d3h,033h	; 323c  X3d3v3.3.3.3.3.3
	defb 0e5h,033h,0fch,033h,005h,034h,017h,034h,020h,034h	; 324c  .3.3.4.4 4

; ======================================================================
; CODIGO 0x3256..0x354c  (758 bytes)
; ======================================================================


son_81:		; 0x81: la musica de la partida (0x3820, tres canales)
	call calla_todo		;3256   ; calla todo
	ld hl,03820h		;3259   ; la musica...
	ld de,0c2f1h		;325c   ; ...desde el canal 0
	jp carga_canales		;325f   ; a cargar
son_82:		; 0x82: la musica de la muerte del agente (0x3928); bit 0 de 0xC2F0
	call calla_todo		;3262   ; calla lo que sonaba
	ld hl,0c2f0h		;3265   ; 0xC2F0 bit 0: suena una musica que no se corta
	set 0,(hl)		;3268   ; se apunta en 0xC2F0
	ld hl,03928h		;326a   ; su cabecera
	ld de,0c2f1h		;326d   ; desde el canal 0
	jp carga_canales		;3270   ; a cargar
son_83:		; 0x83: musica 0x396E
	call calla_todo		;3273   ; calla lo que sonaba
	ld hl,0396eh		;3276   ; su cabecera
	ld de,0c2f1h		;3279   ; desde el canal 0
	jp carga_canales		;327c   ; a cargar
son_84:		; 0x84: musica 0x39C8
	call calla_todo		;327f   ; calla lo que sonaba
	ld hl,039c8h		;3282   ; su cabecera
	ld de,0c2f1h		;3285   ; desde el canal 0
	jp carga_canales		;3288   ; a cargar
son_85:		; 0x85: el aviso de tiempo (0x3A18)
	call calla_todo		;328b   ; calla lo que sonaba
	ld hl,03a18h		;328e   ; su cabecera
	ld de,0c2f1h		;3291   ; desde el canal 0
	jp carga_canales		;3294   ; a cargar
son_86:		; 0x86: la puerta (0x3A72), salvo durante la 0x82
	ld hl,0c2f0h		;3297   ; con la musica 0x82 no hay efecto
	bit 0,(hl)		;329a   ; la muerte del agente?
	jp nz,peticion_hecha		;329c   ; suena algo mas importante: se descarta
	set 1,(hl)		;329f   ; 0xC2F0 bit 1: suena la puerta
	ld a,0ffh		;32a1   ; calla el ruido (canal 3, volumen 15)
	out (07fh),a		;32a3   ; al SN76489
	ld hl,03a72h		;32a5   ; en el canal 3 (0xC345)
	ld de,0c345h		;32a8   ; en el canal 3
	jp carga_canales		;32ab   ; a cargar
son_87:		; 0x87: el disparo del agente (0x3A8D), en el canal 4
	call hay_efecto		;32ae   ; con otro efecto importante sonando, nada
	ld a,0dfh		;32b1   ; calla el canal 2 del SN76489
	out (07fh),a		;32b3   ; al SN76489
	ld hl,03a8dh		;32b5   ; en el canal 4 (0xC361)
	ld de,0c361h		;32b8   ; en el canal 4
	jp carga_canales		;32bb   ; a cargar
son_88:		; 0x88: el disparo de un enemigo, el mismo que 0x87
	jp son_87		;32be   ; igual que el disparo del agente
son_89:		; 0x89: la bala choca (0x3AB8)
	ld hl,0c2f0h		;32c1   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;32c4   ; lo que suena
	and 007h		;32c5   ; con 0x82, la puerta u otro de prioridad no suena
	jp nz,peticion_hecha		;32c7   ; suena algo mas importante: se descarta
	set 3,(hl)		;32ca   ; 0xC2F0 bit 3
	ld a,0dfh		;32cc   ; volumen 15 en el canal 2
	out (07fh),a		;32ce   ; al SN76489
	ld hl,03ab8h		;32d0   ; su cabecera
	ld de,0c361h		;32d3   ; en el canal 4
	jp carga_canales		;32d6   ; a cargar
son_8A:		; 0x8A: la lampara empieza a caer (0x3AC8)
	ld hl,0c2f0h		;32d9   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;32dc   ; lo que suena
	and 007h		;32dd   ; lo que le tapa
	jp nz,peticion_hecha		;32df   ; suena algo mas importante: se descarta
	set 3,(hl)		;32e2   ; se apunta en 0xC2F0
	ld a,0dfh		;32e4   ; volumen 15 en el canal 2
	out (07fh),a		;32e6   ; al SN76489
	ld hl,03ac8h		;32e8   ; su cabecera
	ld de,0c361h		;32eb   ; en el canal 4
	jp carga_canales		;32ee   ; a cargar
son_8B:		; 0x8B: el salto (0x3ADB)
	call hay_efecto		;32f1   ; otro efecto sonando?
	ld a,0ffh		;32f4   ; volumen 15 en el ruido
	out (07fh),a		;32f6   ; al SN76489
	ld hl,03adbh		;32f8   ; su cabecera
	ld de,0c361h		;32fb   ; en el canal 4
	jp carga_canales		;32fe   ; a cargar
son_8C:		; 0x8C: efecto 0x3AF2 en el canal 3
	call hay_efecto		;3301   ; otro efecto sonando?
	ld a,0dfh		;3304   ; volumen 15 en el canal 2
	out (07fh),a		;3306   ; al SN76489
	ld hl,03af2h		;3308   ; su cabecera
	ld de,0c345h		;330b   ; en el canal 3
	jp carga_canales		;330e   ; a cargar
son_8D:		; 0x8D: los pasos del agente (0x3B1B), si no suena nada mas
	ld hl,0c2f0h		;3311   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;3314   ; lo que suena
	and 08fh		;3315   ; cualquier otro efecto lo tapa
	jp nz,peticion_hecha		;3317   ; suena algo mas importante: se descarta
	set 7,(hl)		;331a   ; 0xC2F0 bit 7: pasos
	ld a,0ffh		;331c   ; volumen 15 en el ruido
	out (07fh),a		;331e   ; al SN76489
	ld hl,03b1bh		;3320   ; su cabecera
	ld de,0c361h		;3323   ; en el canal 4
	jp carga_canales		;3326   ; a cargar
son_8E:		; 0x8E: musica 0x3B28 que no se corta (bit 0)
	call calla_todo		;3329   ; calla lo que sonaba
	ld hl,0c2f0h		;332c   ; 0xC2F0: lo que esta sonando
	set 0,(hl)		;332f   ; se apunta en 0xC2F0
	ld hl,03b28h		;3331   ; su cabecera
	ld de,0c2f1h		;3334   ; desde el canal 0
	jp carga_canales		;3337   ; a cargar
son_8F:		; 0x8F: la musica de pasado el tiempo (0x3B5E)
	call calla_todo		;333a   ; calla lo que sonaba
	ld hl,03b5eh		;333d   ; su cabecera
	ld de,0c2f1h		;3340   ; desde el canal 0
	jp carga_canales		;3343   ; a cargar
son_90:		; 0x90: el ascensor (0x3B51)
	ld hl,0c2f0h		;3346   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;3349   ; si no suenan 0x82, la puerta ni los bits 4 y 7
	and 09fh		;334a   ; lo que le tapa
	jp nz,peticion_hecha		;334c   ; suena algo mas importante: se descarta
	ld hl,03b51h		;334f   ; su cabecera
	ld de,0c345h		;3352   ; en el canal 3
	jp carga_canales		;3355   ; a cargar
son_91:		; 0x91: musica 0x3DFB
	call calla_todo		;3358   ; calla lo que sonaba
	ld hl,03dfbh		;335b   ; su cabecera
	ld de,0c2f1h		;335e   ; desde el canal 0
	jp carga_canales		;3361   ; a cargar
son_92:		; 0x92: la escalera de subida (0x3B71)
	ld hl,0c2f0h		;3364   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;3367   ; lo que suena
	and 003h		;3368   ; lo que le tapa
	jp nz,peticion_hecha		;336a   ; suena algo mas importante: se descarta
	ld hl,03b71h		;336d   ; su cabecera
	ld de,0c345h		;3370   ; en el canal 3
	jp carga_canales		;3373   ; a cargar
son_93:		; 0x93: la escalera de bajada (0x3B84)
	ld hl,0c2f0h		;3376   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;3379   ; lo que suena
	and 003h		;337a   ; lo que le tapa
	jp nz,peticion_hecha		;337c   ; suena algo mas importante: se descarta
	ld hl,03b84h		;337f   ; su cabecera
	ld de,0c345h		;3382   ; en el canal 3
	jp carga_canales		;3385   ; a cargar
son_94:		; 0x94: el agente aplastado (0x3B97), musica que no se corta
	call calla_todo		;3388   ; calla lo que sonaba
	ld hl,0c2f0h		;338b   ; 0xC2F0: lo que esta sonando
	set 0,(hl)		;338e   ; se apunta en 0xC2F0
	ld hl,03b97h		;3390   ; su cabecera
	ld de,0c2f1h		;3393   ; desde el canal 0
	jp carga_canales		;3396   ; a cargar
son_95:		; 0x95: un enemigo aplastado (0x3BC3)
	call hay_efecto_prio		;3399   ; la muerte o la puerta sonando?
	set 2,(hl)		;339c   ; 0xC2F0 bit 2
	ld a,0ffh		;339e   ; volumen 15 en el ruido
	out (07fh),a		;33a0   ; al SN76489
	ld hl,03bc3h		;33a2   ; su cabecera
	ld de,0c345h		;33a5   ; en el canal 3
	jp carga_canales		;33a8   ; a cargar
son_96:		; 0x96: un enemigo muere (0x3C00)
	ld hl,0c2f0h		;33ab   ; 0xC2F0: lo que esta sonando
	ld a,(hl)			;33ae   ; lo que suena
	and 007h		;33af   ; lo que le tapa
	jp nz,peticion_hecha		;33b1   ; suena algo mas importante: se descarta
	ld a,0ffh		;33b4   ; volumen 15 en el ruido
	out (07fh),a		;33b6   ; al SN76489
	ld hl,03c00h		;33b8   ; su cabecera
	ld de,0c345h		;33bb   ; en el canal 3
	jp carga_canales		;33be   ; a cargar
son_97:		; 0x97: la lampara a media caida (0x3C17)
	call hay_efecto_prio		;33c1   ; la muerte o la puerta sonando?
	set 2,(hl)		;33c4   ; se apunta en 0xC2F0
	ld a,0ffh		;33c6   ; volumen 15 en el ruido
	out (07fh),a		;33c8   ; al SN76489
	ld hl,03c17h		;33ca   ; su cabecera
	ld de,0c361h		;33cd   ; en el canal 4
	jp carga_canales		;33d0   ; a cargar
son_98:		; 0x98: la lampara llega al suelo (0x3C25)
	call hay_efecto_prio		;33d3   ; la muerte o la puerta sonando?
	set 2,(hl)		;33d6   ; se apunta en 0xC2F0
	ld a,0dfh		;33d8   ; volumen 15 en el canal 2
	out (07fh),a		;33da   ; al SN76489
	ld hl,03c25h		;33dc   ; su cabecera
	ld de,0c345h		;33df   ; en el canal 3
	jp carga_canales		;33e2   ; a cargar
son_99:		; 0x99: efecto 0x3C6E en el canal 3
	ld hl,0c2f0h		;33e5   ; 0xC2F0: lo que esta sonando
	bit 0,(hl)		;33e8   ; la muerte del agente?
	jp nz,peticion_hecha		;33ea   ; suena algo mas importante: se descarta
	set 1,(hl)		;33ed   ; se apunta en 0xC2F0
	ld a,0ffh		;33ef   ; volumen 15 en el ruido
	out (07fh),a		;33f1   ; al SN76489
	ld hl,03c6eh		;33f3   ; su cabecera
	ld de,0c345h		;33f6   ; en el canal 3
	jp carga_canales		;33f9   ; a cargar
son_9A:		; 0x9A: efecto 0x3CBE en el canal 3
	ld hl,03cbeh		;33fc   ; su cabecera
	ld de,0c345h		;33ff   ; en el canal 3
	jp carga_canales		;3402   ; a cargar
son_9B:		; 0x9B: efecto 0x3C8C; calla el canal 0 de musica
	ld hl,0c2f1h		;3405
	ld a,09fh		;3408   ; canal 0 del SN76489 a volumen 15
	out (07fh),a		;340a   ; al SN76489
	set 2,(hl)		;340c   ; el canal 0 de musica se calla
	ld hl,03c8ch		;340e   ; su cabecera
	ld de,0c345h		;3411   ; en el canal 3
	jp carga_canales		;3414   ; a cargar
son_9C:		; 0x9C: efecto 0x3CA8
	ld hl,03ca8h		;3417   ; su cabecera
	ld de,0c345h		;341a   ; en el canal 3
	jp carga_canales		;341d   ; a cargar
son_9D:		; 0x9D: musica 0x3CD8
	call calla_todo		;3420   ; calla lo que sonaba
	ld hl,03cd8h		;3423   ; su cabecera
	ld de,0c2f1h		;3426   ; desde el canal 0
carga_canales:		; Carga N canales desde la cabecera de HL: 9 bytes de cada uno y el resto preparado
	ld b,(hl)			;3429   ; el primer byte: cuantos canales
	inc hl			;342a   ; el primer canal
L_342B:
	push bc			;342b   ; los 9 bytes: estado, canal del SN76489, tempo, puntero, transporte, envolventes y volumen
	ld bc,00009h		;342c   ; 9 bytes
	ldir		;342f   ; de la cabecera al canal
	ld a,01ch		;3431   ; +9: la pila de llamadas empieza al final (28)
	ld (de),a			;3433   ; +9 = 0x1C
	inc de			;3434
	ld a,001h		;3435   ; +0xA: la nota dura 1 (empieza ya)
	ld (de),a			;3437   ; +0xA = 1
	inc de			;3438
	xor a			;3439   ; el resto a cero
	ld b,011h		;343a   ; 17 bytes a cero
L_343C:
	ld (de),a			;343c
	inc de			;343d
	djnz L_343C		;343e   ; los 17
	pop bc			;3440
	djnz L_342B		;3441   ; los N canales
peticion_hecha:		; 0xC2EF = 0x80: peticion atendida
	ld a,080h		;3443
	ld (0c2efh),a		;3445   ; 0xC2EF = 0x80
	ret			;3448
hay_efecto:		; Si suena 0x82 o un efecto de los bits 1-3, la peticion se descarta
	ld hl,0c2f0h		;3449
	ld a,(hl)			;344c
	and 00fh		;344d   ; la muerte, la puerta o los bits 2-3?
	jp nz,descarta		;344f   ; si: se descarta
	ret			;3452
hay_efecto_prio:		; Si suena 0x82 o la puerta, la peticion se descarta
	ld hl,0c2f0h		;3453
	ld a,(hl)			;3456
	and 003h		;3457   ; la muerte o la puerta?
	jp nz,descarta		;3459
	ret			;345c
descarta:		; Sale de la orden sin cargar nada
	pop hl			;345d   ; quita la vuelta de la orden
	jp peticion_hecha		;345e
canal_cuadro:		; Un cuadro de un canal: cuenta la nota, lee la siguiente, aplica deslizamiento y envolventes
	ld e,(ix+00ch)		;3461   ; (ix+0xC): cuadros que lleva la nota
	ld d,(ix+00dh)		;3464   ; +1
	inc de			;3467
	ld (ix+00ch),e		;3468
	ld (ix+00dh),d		;346b
	ld l,(ix+00ah)		;346e   ; (ix+0xA): lo que dura
	ld h,(ix+00bh)		;3471   ; la duracion
	or a			;3474
	sbc hl,de		;3475   ; se acabo?
	call z,nota_siguiente		;3477   ; se acabo: la nota siguiente
	ld e,(ix+010h)		;347a   ; (ix+0x10): la frecuencia de la nota
	ld d,(ix+011h)		;347d   ; DE = la frecuencia
	ld a,e			;3480   ; frecuencia 0: silencio
	or d			;3481   ; 0?
	jr nz,nota_suena		;3482   ; suena
	ld (ix+016h),00fh		;3484   ; volumen 15 (callado)
	jp escribe_volumen		;3488   ; solo el volumen
nota_suena:		; Con deslizamiento (bit 5) la frecuencia va hacia (ix+0x14)
	bit 5,(ix+000h)		;348b
	jr nz,desliza		;348f   ; con deslizamiento
	ld a,(ix+006h)		;3491   ; (ix+6): envolvente de tono
	or a			;3494   ; con envolvente de tono
	jr nz,con_tono		;3495
	ld (ix+012h),e		;3497   ; sin ella, la frecuencia de la nota
	ld (ix+013h),d		;349a   ; la frecuencia tal cual
	jp volumen		;349d
envolvente_n:		; HL = el puntero A-1 de la tabla HL
	dec a			;34a0
	ld c,a			;34a1   ; A - 1...
	ld b,000h		;34a2
	add hl,bc			;34a4   ; ...por 2
	add hl,bc			;34a5
	ld a,(hl)			;34a6   ; la palabra
	inc hl			;34a7
	ld h,(hl)			;34a8
	ld l,a			;34a9
	ret			;34aa
con_tono:		; La envolvente de tono 0x3EF6 mueve la frecuencia
	ld hl,03ef6h		;34ab   ; la tabla de las envolventes de tono
	call envolvente_n		;34ae   ; su pasos
	call env_ton_paso		;34b1   ; un paso
	jr volumen		;34b4   ; y el volumen
desliza:		; Deslizamiento: frecuencia = destino + diferencia * (1 - transcurrido / duracion)
	push de			;34b6   ; la nota de partida
	ld l,(ix+014h)		;34b7   ; (ix+0x14): el destino
	ld h,(ix+015h)		;34ba   ; el destino
	or a			;34bd
	sbc hl,de		;34be   ; la diferencia
	push af			;34c0   ; con su signo
	ld a,l			;34c1
	jp p,L_34C7		;34c2   ; positiva
	neg		;34c5   ; en valor absoluto
L_34C7:
	ld h,a			;34c7   ; H = la diferencia
	ld e,(ix+00ch)		;34c8   ; diferencia por cuadros transcurridos...
	call multiplica		;34cb   ; por lo que lleva sonando
	ld e,(ix+00ah)		;34ce   ; ...entre la duracion
	call divide		;34d1   ; entre lo que dura
	ld e,a			;34d4   ; DE = el resultado
	ld d,000h		;34d5
	pop af			;34d7   ; con su signo
	ld a,e			;34d8
	jp p,desliza_pon		;34d9   ; positivo
	neg		;34dc   ; negado...
	jr z,desliza_pon		;34de
	dec d			;34e0   ; ...con signo
	ld e,a			;34e1
desliza_pon:		; La frecuencia del cuadro
	pop hl			;34e2   ; el destino
	add hl,de			;34e3   ; mas la parte
	ex de,hl			;34e4
	ld (ix+012h),e		;34e5   ; la frecuencia del cuadro
	ld (ix+013h),d		;34e8
	ld a,(ix+006h)		;34eb   ; con envolvente de tono
	or a			;34ee
	jp nz,con_tono		;34ef
volumen:		; El volumen: fijo (ix+8) o con la envolvente (ix+7) de 0x3EA2
	ld a,(ix+007h)		;34f2   ; (ix+7): envolvente de volumen
	or a			;34f5
	jr nz,con_volumen		;34f6   ; con envolvente
	ld a,(ix+008h)		;34f8   ; sin envolvente: el volumen tal cual
	cpl			;34fb   ; el volumen como atenuacion
	and 00fh		;34fc
	ld (ix+016h),a		;34fe   ; (ix+0x16)
	jr escribe_tono		;3501
con_volumen:		; Con envolvente
	res 7,a		;3503   ; sin el bit 7
	ld hl,03ea2h		;3505   ; la tabla de envolventes de volumen
	call envolvente_n		;3508
	call env_vol_paso		;350b   ; un paso
escribe_tono:		; Escribe la frecuencia en el SN76489 (dos bytes), salvo con el bit 6
	bit 6,(ix+000h)		;350e
	jr nz,escribe_volumen		;3512   ; bit 6: el ruido usa otra frecuencia
	ld a,(ix+001h)		;3514   ; el canal del SN76489
	and 00fh		;3517   ; el canal
	ld c,a			;3519
	ld b,000h		;351a
	ld hl,0354ch		;351c   ; 0x354C: el byte de cabecera de su tono
	add hl,bc			;351f
	ld c,(hl)			;3520   ; C = el primer byte de su tono
	ld a,(ix+012h)		;3521   ; los 4 bits bajos de la frecuencia
	and 00fh		;3524   ; los 4 bits bajos de la frecuencia
	or c			;3526
	call al_sn76489		;3527   ; primer byte
	ld a,(ix+012h)		;352a   ; y los 6 altos
	and 0f0h		;352d   ; los 4 bits altos del byte bajo
	or (ix+013h)		;352f   ; mas el alto
	rrca			;3532   ; a su sitio: los 6 bits altos
	rrca			;3533
	rrca			;3534
	rrca			;3535
	call al_sn76489		;3536   ; segundo byte
escribe_volumen:		; Escribe la atenuacion del canal (0x3550)
	ld a,(ix+001h)		;3539
	and 00fh		;353c
	ld c,a			;353e   ; el canal
	ld b,000h		;353f
	ld hl,03550h		;3541   ; la tabla de volumen
	add hl,bc			;3544
	ld a,(hl)			;3545
	or (ix+016h)		;3546   ; con la atenuacion
	jp al_sn76489		;3549   ; al SN76489

; ----------------------------------------------------------------------
; DATOS latch_sn76489: Primer byte de tono (0x80, 0xA0, 0xC0, 0xC0) y de
;   volumen (0x90, 0xB0, 0xD0, 0xF0) de los canales 0-3
;   0x354c..0x3554  (8 bytes)
DATA_latch_sn76489:
	defb 080h,0a0h,0c0h,0c0h,090h,0b0h,0d0h,0f0h	; 354c  ........

; ======================================================================
; CODIGO 0x3554..0x35b2  (94 bytes)
; ======================================================================


env_vol_vuelve:		; La envolvente vuelve al paso A
	ld (ix+00eh),a		;3554
env_vol_paso:		; Un paso de la envolvente de volumen: dos pasos por byte, un nibble cada uno
	push hl			;3557
	ld a,(ix+00eh)		;3558   ; el paso
	srl a		;355b   ; el paso / 2: el byte
	push af			;355d   ; el nibble que toca
	ld c,a			;355e
	ld b,000h		;355f
	add hl,bc			;3561   ; en la envolvente
	pop af			;3562
	ld a,(hl)			;3563   ; el byte
	pop hl			;3564   ; HL otra vez
	jr c,env_vol_suma		;3565   ; paso impar: el nibble bajo
	rrca			;3567   ; paso par: el alto
	rrca			;3568   ; el nibble alto
	rrca			;3569
	rrca			;356a
	or a			;356b   ; 0: vuelve al principio
	jr z,env_vol_vuelve		;356c   ; 0: vuelve al principio
	cp 010h		;356e   ; 1: se queda en este paso
	jr nz,L_3577		;3570   ; no es 1
	dec (ix+00eh)		;3572   ; 1: se queda
	jr env_vol_paso		;3575
L_3577:
	cp 020h		;3577   ; 2: fin, silencio
	jr z,env_vol_cero		;3579   ; 2: fin
env_vol_suma:		; El nibble se suma al volumen del canal
	inc (ix+00eh)		;357b   ; paso siguiente
	or 0f0h		;357e   ; con signo (-16 a -1)
	add a,(ix+008h)		;3580   ; mas el volumen
	inc a			;3583   ; mas 1
	jr c,env_vol_pon		;3584   ; sin pasarse
env_vol_cero:		; Saturado: el minimo
	xor a			;3586   ; si se pasa, 0
env_vol_pon:		; (ix+0x16): la atenuacion
	cpl			;3587   ; a atenuacion
	and 00fh		;3588
	ld (ix+016h),a		;358a   ; guarda
	ret			;358d
env_ton_vuelve:		; La envolvente de tono vuelve al paso A
	ld (ix+00fh),a		;358e
env_ton_paso:		; Un paso de la envolvente de tono, igual que el volumen
	push hl			;3591
	ld a,(ix+00fh)		;3592   ; el paso
	srl a		;3595   ; entre 2
	push af			;3597
	ld c,a			;3598   ; el byte
	ld b,000h		;3599
	add hl,bc			;359b
	pop af			;359c
	ld a,(hl)			;359d   ; el nibble
	pop hl			;359e
	jr c,$+22		;359f   ; impar: el bajo
	rrca			;35a1   ; par: el alto
	rrca			;35a2
	rrca			;35a3
	rrca			;35a4
	or a			;35a5
	jp z,env_ton_vuelve		;35a6   ; 0: vuelve
	cp 010h		;35a9   ; 1: se queda
	jr nz,$+10		;35ab   ; si no, a sumar (salta tambien el fin)
	dec (ix+00fh)		;35ad   ; se queda
	jr env_ton_paso		;35b0

; ----------------------------------------------------------------------
; DATOS sin_uso_env_ton: CODIGO SIN USO (3 bytes): "cp 0x20 / ret z", el fin
;   de la envolvente de tono. El "jr nz" de 0x35AB salta tres bytes mas alla y
;   nunca llega aqui (en la de volumen, 0x3577, si se mira)
;   0x35b2..0x35b5  (3 bytes)
DATA_sin_uso_env_ton:
	defb 0feh,020h,0c8h	; 35b2

; ======================================================================
; CODIGO 0x35b5..0x3672  (189 bytes)
; ======================================================================


env_ton_suma:		; El nibble se resta de la frecuencia
	inc (ix+00fh)		;35b5   ; paso siguiente
	cpl			;35b8   ; la cantidad
	and 00fh		;35b9
	ld l,a			;35bb
	ld h,000h		;35bc
	ex de,hl			;35be   ; DE = la frecuencia
	add hl,de			;35bf   ; mas la cantidad
	ld (ix+012h),l		;35c0   ; la nueva
	ld (ix+013h),h		;35c3
	ret			;35c6
nota_siguiente:		; Lee la musica: notas, duraciones y ordenes (0xE0 en adelante)
	ld e,(ix+003h)		;35c7   ; el puntero de la musica
	ld d,(ix+004h)		;35ca
L_35CD:
	ld a,(de)			;35cd   ; el byte siguiente
	inc de			;35ce   ; uno mas
	cp 0e0h		;35cf   ; 0xE0 o mas: una orden
	jp nc,orden_musica		;35d1   ; una orden
	bit 3,(ix+000h)		;35d4   ; bit 3: frecuencias directas
	jr nz,frec_directa		;35d8   ; frecuencias directas
	or a			;35da   ; bit 7: una nota; si no, una duracion
	jp p,nota_tempo		;35db   ; una duracion
	sub 080h		;35de   ; 0x80: silencio
	jr z,L_35E5		;35e0   ; silencio: frecuencia 0
	add a,(ix+005h)		;35e2   ; mas el transporte
L_35E5:
	ld hl,0376fh		;35e5   ; la tabla de frecuencias 0x376F
	ld c,a			;35e8   ; la nota
	ld b,000h		;35e9
	add hl,bc			;35eb   ; por 2
	add hl,bc			;35ec
	ld a,(hl)			;35ed   ; la frecuencia
	ld (ix+010h),a		;35ee
	inc hl			;35f1
	ld a,(hl)			;35f2
	ld (ix+011h),a		;35f3
	bit 5,(ix+000h)		;35f6   ; con deslizamiento...
	jr z,sin_duracion		;35fa   ; sin deslizamiento
	ld a,(de)			;35fc   ; ...la nota de destino
	inc de			;35fd   ; la nota de destino
	sub 080h		;35fe   ; sin el bit 7
	add a,(ix+005h)		;3600   ; mas el transporte
	ld hl,0376fh		;3603   ; la tabla
	ld c,a			;3606
	ld b,000h		;3607
	add hl,bc			;3609
	add hl,bc			;360a
	ld a,(hl)			;360b   ; su frecuencia
	ld (ix+014h),a		;360c
	inc hl			;360f
	ld a,(hl)			;3610
	ld (ix+015h),a		;3611
nota_duracion:		; El byte de duracion
	ld a,(de)			;3614   ; la duracion
L_3615:
	inc de			;3615   ; uno mas
nota_tempo:		; Duracion por tempo (ix+2): los cuadros de la nota
	push de			;3616
	ld h,a			;3617   ; H = la duracion
	ld e,(ix+002h)		;3618   ; E = el tempo
	call multiplica		;361b   ; por el tempo
	pop de			;361e
	ld (ix+00ah),l		;361f   ; los cuadros que dura
	ld (ix+00bh),h		;3622
nota_empieza:		; Envolventes y cuenta a cero
	xor a			;3625   ; envolventes al principio
	ld (ix+00eh),a		;3626
	ld (ix+00fh),a		;3629
	ld (ix+003h),e		;362c   ; el puntero
	ld (ix+004h),d		;362f
	xor a			;3632
	ld (ix+00ch),a		;3633   ; cuadros sonando a cero
	ld (ix+00dh),a		;3636
	ret			;3639
frec_directa:		; Frecuencia en dos bytes (alto, bajo) en vez de nota
	ld (ix+011h),a		;363a   ; el byte alto de la frecuencia
	ld a,(de)			;363d   ; el bajo
	inc de			;363e
	ld (ix+010h),a		;363f
	bit 5,(ix+000h)		;3642   ; con deslizamiento...
	jr z,nota_duracion		;3646
	ld a,(de)			;3648   ; ...el destino, alto...
	inc de			;3649
	ld (ix+015h),a		;364a
	ld a,(de)			;364d   ; ...y bajo
	inc de			;364e
	ld (ix+014h),a		;364f
	jr nota_duracion		;3652
sin_duracion:		; Si no lleva duracion, la de la nota anterior
	ld a,(de)			;3654   ; el byte siguiente
	or a			;3655   ; una duracion?
	jp p,L_3615		;3656   ; si
	jr nota_empieza		;3659   ; no: se repite la anterior
orden_musica:		; Las 15 ordenes de 0xE0 a 0xEE (tabla 0x3672)
	ld hl,orden_hecha		;365b   ; al acabar, el byte siguiente
	push hl			;365e   ; la vuelta
	and 01fh		;365f   ; la orden 0-14
	ld hl,03672h		;3661   ; la tabla
	ld c,a			;3664
	ld b,000h		;3665
	add hl,bc			;3667   ; por 2
	add hl,bc			;3668
	ld a,(hl)			;3669   ; la direccion
	inc hl			;366a
	ld h,(hl)			;366b
	ld l,a			;366c
	jp (hl)			;366d   ; a la orden
orden_hecha:		; Sigue leyendo
	inc de			;366e   ; el byte siguiente
	jp L_35CD		;366f   ; a seguir leyendo

; ----------------------------------------------------------------------
; DATOS ordenes_musica: Las 15 ordenes: EE transporte, E0 tempo, E1 volumen,
;   E2 fin, E3 ruido, E4 env. volumen, E5 salto, E6-E7 deslizar, E8-E9
;   frecuencia directa, EA llamada, EB vuelta, EC repeticion, ED env. tono
;   0x3672..0x3690  (30 bytes)
DATA_ordenes_musica:
	defb 098h,036h,09dh,036h,0e1h,036h,0a2h,036h,0b9h,036h,0c3h,036h,0c9h,036h,0cfh,036h	; 3672  .6.6.6.6.6.6.6.6
	defb 0d5h,036h,0dbh,036h,0f3h,036h,00eh,037h,021h,037h,0beh,036h,090h,036h	; 3682  .6.6.6.7!7.6.6

; ======================================================================
; CODIGO 0x3690..0x376b  (219 bytes)
; ======================================================================


o_transporte:		; 0xEE: suma al transporte
	ld a,(de)			;3690   ; el valor
	add a,(ix+005h)		;3691
	ld (ix+005h),a		;3694   ; se suma
	ret			;3697
o_tempo:		; 0xE0: tempo
	ld a,(de)			;3698
	ld (ix+002h),a		;3699   ; el tempo
	ret			;369c
o_volumen:		; 0xE1: volumen
	ld a,(de)			;369d
	ld (ix+008h),a		;369e   ; el volumen
	ret			;36a1
o_ruido:		; 0xE3: el control del ruido; con la frecuencia del canal 2, este canal no escribe tono
	ld a,(de)			;36a2   ; el valor
	or 0e0h		;36a3   ; al registro de ruido
	push af			;36a5
	call al_sn76489		;36a6   ; al SN76489
	pop af			;36a9
	or 0fch		;36aa   ; las dos frecuencias bajas: ruido a la frecuencia del canal 2
	inc a			;36ac   ; frecuencia del canal 2 (las dos a 1)?
	jr nz,ruido_propio		;36ad
	res 6,(ix+000h)		;36af   ; no: este canal escribe tono
	ret			;36b3
ruido_propio:		; Bit 6: este canal no escribe tono
	set 6,(ix+000h)		;36b4   ; si: no escribe tono
	ret			;36b8
o_env_volumen:		; 0xE4: envolvente de volumen
	ld a,(de)			;36b9
	ld (ix+007h),a		;36ba   ; la envolvente de volumen
	ret			;36bd
o_env_tono:		; 0xED: envolvente de tono
	ld a,(de)			;36be
	ld (ix+006h),a		;36bf   ; la envolvente de tono
	ret			;36c2
o_salto:		; 0xE5: salta a la direccion que sigue
	ex de,hl			;36c3
	ld e,(hl)			;36c4   ; la direccion nueva
	inc hl			;36c5
	ld d,(hl)			;36c6
	dec de			;36c7   ; uno menos (orden_hecha suma uno)
	ret			;36c8
o_desliza:		; 0xE6: deslizamiento
	set 5,(ix+000h)		;36c9   ; bit 5
	dec de			;36cd   ; (sin parametro)
	ret			;36ce
o_no_desliza:		; 0xE7: sin deslizamiento
	res 5,(ix+000h)		;36cf   ; sin deslizamiento
	dec de			;36d3
	ret			;36d4
o_directa:		; 0xE8: frecuencias directas
	set 3,(ix+000h)		;36d5   ; bit 3
	dec de			;36d9
	ret			;36da
o_no_directa:		; 0xE9: notas
	res 3,(ix+000h)		;36db   ; sin frecuencias directas
	dec de			;36df
	ret			;36e0
o_fin:		; 0xE2: fin del canal; con el 0, fin de la musica
	call calla_canal		;36e1   ; callado
	xor a			;36e4   ; el canal...
	ld (ix+000h),a		;36e5   ; ...parado
	ld (0c2f0h),a		;36e8   ; 0xC2F0 a cero: nada sonando
	ld hl,0c2f1h		;36eb   ; el canal 0 de musica vuelve a escribir
	res 2,(hl)		;36ee   ; el canal 0 vuelve a sonar
	pop hl			;36f0   ; sale tambien de nota_siguiente
	pop hl			;36f1   ; sale de nota_siguiente...
	ret			;36f2
o_llamada:		; 0xEA: llama a una subrutina de la musica (la vuelta en la pila del canal)
	ld a,(de)			;36f3   ; la direccion de la subrutina
	ld c,a			;36f4
	inc de			;36f5
	ld a,(de)			;36f6
	ld b,a			;36f7
	push bc			;36f8   ; guardada
	push ix		;36f9
	pop hl			;36fb   ; HL = IX
	dec (ix+009h)		;36fc   ; la pila del canal baja 2
	ld c,(ix+009h)		;36ff
	dec (ix+009h)		;3702
	ld b,000h		;3705
	add hl,bc			;3707   ; su hueco
	ld (hl),d			;3708   ; la vuelta
	dec hl			;3709
	ld (hl),e			;370a
	pop de			;370b   ; a la subrutina
	dec de			;370c   ; (orden_hecha suma uno)
	ret			;370d
o_vuelve:		; 0xEB: vuelve de la subrutina
	push ix		;370e
	pop hl			;3710
	ld c,(ix+009h)		;3711   ; la pila del canal
	ld b,000h		;3714
	add hl,bc			;3716
	ld e,(hl)			;3717   ; la vuelta
	inc hl			;3718
	ld d,(hl)			;3719
	inc (ix+009h)		;371a   ; sube 2
	inc (ix+009h)		;371d
	ret			;3720
o_repite:		; 0xEC: repite N veces el salto (contadores en +0x17)
	ld a,(de)			;3721   ; el contador (0-4)
	inc de			;3722
	add a,017h		;3723   ; en +0x17
	ld c,a			;3725
	ld b,000h		;3726
	push ix		;3728
	pop hl			;372a
	add hl,bc			;372b   ; su sitio
	ld a,(hl)			;372c
	or a			;372d   ; ya contando
	jr nz,repite_cuenta		;372e
	ld a,(de)			;3730   ; la cuenta inicial
	ld (hl),a			;3731
repite_cuenta:		; Una vez menos
	inc de			;3732   ; el destino
	dec (hl)			;3733   ; una menos
	jp nz,o_salto		;3734   ; quedan: salta
	inc de			;3737   ; acabado: sigue detras
	ret			;3738
calla_canal:		; Volumen 15 en el canal
	ld a,(ix+001h)		;3739
	and 00fh		;373c   ; el canal
	ld c,a			;373e
	ld b,000h		;373f
	ld hl,03550h		;3741   ; su byte de volumen
	add hl,bc			;3744
	ld a,(hl)			;3745
	or 00fh		;3746   ; a 15
al_sn76489:		; Escribe A en el SN76489 si el canal no esta tapado (bit 2)
	bit 2,(ix+000h)		;3748
	ret nz			;374c   ; tapado: no se escribe
	out (07fh),a		;374d   ; al SN76489
	ret			;374f
calla_todo:		; Los 5 canales a cero y el SN76489 callado
	ld hl,0c2f1h		;3750
	ld de,0c2f2h		;3753   ; los 5 canales
	ld bc,0008bh		;3756   ; 140 bytes
	ld (hl),000h		;3759   ; a cero
	ldir		;375b   ; 0xC2F1-0xC37C
calla_sn76489:		; Los cuatro volumenes a 15 (0x376B)
	ld hl,0376bh		;375d   ; los cuatro silencios
	ld c,07fh		;3760   ; al puerto 0x7F
	ld b,004h		;3762
	otir		;3764   ; los 4
	xor a			;3766   ; nada sonando
	ld (0c2f0h),a		;3767   ; nada sonando
	ret			;376a

; ----------------------------------------------------------------------
; DATOS silencio_sn76489: Volumen 15 en los canales 0, 1, 2 y el ruido
;   0x376b..0x376f  (4 bytes)
DATA_silencio_sn76489:
	defb 09fh,0bfh,0dfh,0ffh	; 376b

; ----------------------------------------------------------------------
; DATOS frecuencias: Periodo del SN76489 de cada nota: 0x3FF (La de 110 Hz) y
;   subiendo por semitonos
;   0x376f..0x3801  (146 bytes)
DATA_frecuencias:
	defb 000h,000h,0ffh,003h,0c7h,003h,090h,003h,05dh,003h,02dh,003h,0ffh,002h,0d4h,002h	; 376f  ........].-.....
	defb 0abh,002h,085h,002h,061h,002h,03fh,002h,01eh,002h,000h,002h,0e3h,001h,0c8h,001h	; 377f  ....a.?.........
	defb 0afh,001h,096h,001h,080h,001h,06ah,001h,056h,001h,043h,001h,030h,001h,01fh,001h	; 378f  ......j.V.C.0...
	defb 00fh,001h,000h,001h,0f2h,000h,0e4h,000h,0d7h,000h,0cbh,000h,0c0h,000h,0b5h,000h	; 379f  ................
	defb 0abh,000h,0a1h,000h,098h,000h,090h,000h,088h,000h,080h,000h,079h,000h,072h,000h	; 37af  ............y.r.
	defb 06ch,000h,066h,000h,060h,000h,05bh,000h,055h,000h,051h,000h,04ch,000h,048h,000h	; 37bf  l.f.`.[.U.Q.L.H.
	defb 044h,000h,040h,000h,03ch,000h,039h,000h,036h,000h,033h,000h,030h,000h,02dh,000h	; 37cf  D.@.<.9.6.3.0.-.
	defb 02bh,000h,028h,000h,026h,000h,024h,000h,022h,000h,020h,000h,01eh,000h,01ch,000h	; 37df  +.(.&.$.". .....
	defb 01bh,000h,019h,000h,018h,000h,016h,000h,015h,000h,014h,000h,013h,000h,012h,000h	; 37ef  ................
	defb 011h,000h	; 37ff

; ======================================================================
; CODIGO 0x3801..0x3820  (31 bytes)
; ======================================================================


multiplica:		; HL = H * E
	ld d,000h		;3801   ; D = 0, L = 0
	ld l,d			;3803
	ld b,008h		;3804   ; 8 bits
L_3806:
	add hl,hl			;3806   ; desplaza
	jr nc,L_380A		;3807   ; bit a 1...
	add hl,de			;3809   ; ...suma E
L_380A:
	djnz L_3806		;380a   ; los 8
	ret			;380c
divide:		; A = HL / E, negado
	ld b,008h		;380d   ; 8 bits
L_380F:
	adc hl,hl		;380f   ; desplaza
	ld a,h			;3811
	jr c,L_3817		;3812   ; cabe
	cp e			;3814   ; cabe?
	jr c,L_381A		;3815
L_3817:
	sub e			;3817   ; resta
	ld h,a			;3818
	or a			;3819
L_381A:
	djnz L_380F		;381a   ; los 8
	ld a,l			;381c   ; el cociente
	rla			;381d
	cpl			;381e   ; negado
	ret			;381f

; ----------------------------------------------------------------------
; DATOS son_81: Orden 0x81, la musica de la partida: 3 canales (9 bytes cada
;   uno) y sus notas
;   0x3820..0x3928  (264 bytes)

; ----------------------------------------------------------------------
; =====  Musica y efectos: datos del motor de sonido  =====
; ----------------------------------------------------------------------
DATA_son_81:
	defb 003h,080h,020h,004h,03ch,038h,003h,001h,001h,00dh,080h,021h,004h,0afh,038h,003h	; 3820  .. .<8.....!..8.
	defb 000h,002h,00bh,080h,022h,004h,0d1h,038h,003h,002h,001h,00bh,080h,003h,09bh,09bh	; 3830  ...."..8........
	defb 080h,0eah,071h,038h,098h,003h,094h,006h,080h,09bh,003h,09bh,080h,0eah,071h,038h	; 3840  ..q8..........q8
	defb 098h,003h,094h,006h,080h,003h,0eah,08ah,038h,0a4h,004h,0a5h,002h,080h,004h,0a4h	; 3850  ........8.......
	defb 002h,0a0h,004h,09bh,002h,0a0h,09eh,09bh,09fh,004h,0a0h,00eh,080h,006h,0e5h,03ch	; 3860  ...............<
	defb 038h,098h,006h,09bh,09dh,003h,09eh,09dh,09bh,09ah,09bh,006h,094h,09bh,003h,09bh	; 3870  8...............
	defb 080h,098h,006h,09bh,09dh,003h,09eh,09dh,09bh,0ebh,091h,002h,094h,096h,098h,004h	; 3880  ................
	defb 099h,002h,098h,004h,099h,002h,09bh,004h,099h,002h,098h,004h,094h,002h,098h,004h	; 3890  ................
	defb 099h,002h,098h,004h,09bh,006h,09bh,002h,09bh,09dh,09fh,0a0h,080h,004h,0ebh,080h	; 38a0  ................
	defb 003h,098h,098h,080h,080h,027h,098h,003h,098h,080h,080h,024h,0e1h,00eh,083h,003h	; 38b0  .....'.....$....
	defb 0e1h,00bh,098h,098h,080h,080h,027h,098h,003h,098h,080h,080h,048h,080h,0e5h,0afh	; 38c0  ......'.....H...
	defb 038h,080h,003h,094h,094h,080h,0eah,00eh,039h,08fh,003h,08ch,08ah,08ch,006h,094h	; 38d0  8.......9.......
	defb 003h,094h,080h,0eah,00eh,039h,08fh,003h,08ch,08ah,088h,080h,006h,088h,0e4h,004h	; 38e0  .....9..........
	defb 083h,088h,083h,088h,083h,088h,083h,088h,0e1h,009h,0e4h,003h,088h,00ch,0e4h,001h	; 38f0  ................
	defb 088h,088h,004h,0e1h,00ch,088h,00eh,080h,006h,0e1h,00bh,0e5h,0d1h,038h,08ch,006h	; 3900  .............8..
	defb 08fh,091h,003h,092h,091h,08fh,08eh,08ch,08ah,088h,006h,094h,003h,094h,080h,08ch	; 3910  ................
	defb 006h,08fh,091h,003h,092h,091h,08fh,0ebh	; 3920  ........

; ----------------------------------------------------------------------
; DATOS son_82: Orden 0x82, la muerte del agente: 2 canales (9 bytes cada uno)
;   y sus notas
;   0x3928..0x396e  (70 bytes)
DATA_son_82:
	defb 002h,080h,020h,001h,03bh,039h,003h,000h,005h,00ch,080h,021h,001h,04bh,039h,0f7h	; 3928  .. .;9.....!.K9.
	defb 000h,005h,00dh,0b1h,008h,0b1h,0b1h,0b2h,00ah,0b2h,0eah,056h,039h,0e4h,002h,080h	; 3938  ...........V9...
	defb 00ch,0b3h,0e2h,080h,02ch,0eah,056h,039h,0e4h,002h,080h,00ch,0bah,0e2h,0ach,008h	; 3948  ....,.V9........
	defb 0adh,0ach,0adh,0aeh,0afh,0aeh,0afh,0b0h,006h,0b1h,0b0h,004h,0b1h,0b2h,0b3h,003h	; 3958  ................
	defb 0b2h,0b1h,0b0h,0afh,0b0h,0ebh	; 3968

; ----------------------------------------------------------------------
; DATOS son_83: Orden 0x83, la entrada en la azotea: 3 canales (9 bytes cada
;   uno) y sus notas
;   0x396e..0x39c8  (90 bytes)
DATA_son_83:
	defb 003h,080h,020h,002h,08ah,039h,003h,001h,001h,00dh,080h,021h,002h,096h,039h,0f7h	; 396e  .. ..9.....!..9.
	defb 000h,001h,00ch,080h,022h,002h,0a8h,039h,003h,000h,001h,00ch,0eah,0b8h,039h,0a1h	; 397e  ...."..9......9.
	defb 006h,0a0h,02ah,0e0h,004h,0e5h,03ch,038h,0eah,0b8h,039h,0a8h,006h,0a7h,02ah,0eeh	; 398e  ..*...<8..9...*.
	defb 00ch,0e0h,004h,0e4h,002h,0e1h,00bh,0e5h,0afh,038h,0eah,0b8h,039h,0a8h,006h,0a7h	; 399e  .........8..9...
	defb 02ah,0e0h,004h,0edh,002h,0e1h,00bh,0e5h,0d1h,038h,099h,006h,09ah,003h,09bh,09ch	; 39ae  *........8......
	defb 004h,080h,002h,09dh,00ch,09ch,006h,09bh,09ah,0ebh	; 39be  ..........

; ----------------------------------------------------------------------
; DATOS son_84: Orden 0x84, GAME OVER: 2 canales (9 bytes cada uno) y sus
;   notas
;   0x39c8..0x3a18  (80 bytes)
DATA_son_84:
	defb 002h,080h,020h,002h,0dbh,039h,003h,000h,002h,00eh,080h,021h,002h,0dbh,039h,0f7h	; 39c8  .. ..9.....!..9.
	defb 000h,002h,00eh,09bh,004h,09ah,09bh,09ch,09bh,09ch,09dh,09ch,09dh,0edh,002h,09eh	; 39d8  ................
	defb 002h,09dh,09eh,09fh,09eh,09fh,0e4h,004h,0a5h,002h,0a4h,0a3h,0a2h,0a1h,0a0h,0e1h	; 39e8  ................
	defb 00dh,09fh,09eh,09dh,0e1h,00ch,09ch,09bh,09ah,0e1h,00ah,099h,098h,097h,0e1h,009h	; 39f8  ................
	defb 096h,095h,094h,0e1h,008h,093h,092h,0e1h,007h,091h,090h,0e1h,006h,08fh,08eh,0e2h	; 3a08  ................

; ----------------------------------------------------------------------
; DATOS son_85: Orden 0x85, el aviso de tiempo: 2 canales (9 bytes cada uno) y
;   sus notas
;   0x3a18..0x3a72  (90 bytes)
DATA_son_85:
	defb 002h,080h,020h,002h,02bh,03ah,003h,000h,007h,009h,080h,021h,002h,051h,03ah,0f7h	; 3a18  .. .+:.....!.Q:.
	defb 002h,007h,009h,0eah,05bh,03ah,0e4h,002h,0a3h,003h,0a2h,0a1h,0a0h,09fh,006h,09ah	; 3a28  ....[:..........
	defb 0ech,000h,002h,030h,03ah,0a6h,003h,0a5h,0a4h,0a3h,0a1h,006h,0a3h,09fh,006h,09ah	; 3a38  ...0:...........
	defb 003h,09bh,09ch,09dh,09eh,09fh,0e5h,030h,03ah,0eah,05bh,03ah,0e1h,00dh,0e4h,006h	; 3a48  .......0:.[:....
	defb 0e5h,030h,03ah,0e6h,09ah,0a3h,012h,0e1h,00ah,09ah,0a3h,012h,0e1h,00bh,09ah,0a3h	; 3a58  .0:.............
	defb 012h,0e1h,00ch,09ah,0a3h,012h,0e7h,080h,006h,0ebh	; 3a68  ..........

; ----------------------------------------------------------------------
; DATOS son_86: Orden 0x86, la puerta: 2 canales (9 bytes cada uno) y sus
;   notas
;   0x3a72..0x3a8d  (27 bytes)
DATA_son_86:
	defb 002h,080h,021h,002h,085h,03ah,003h,000h,006h,00dh,080h,022h,002h,085h,03ah,0f7h	; 3a72  ..!..:....."..:.
	defb 002h,006h,00eh,099h,005h,09ch,09bh,09eh,09dh,008h,0e2h	; 3a82  ...........

; ----------------------------------------------------------------------
; DATOS son_87: Orden 0x87, el disparo: 1 canal (9 bytes cada uno) y sus notas
;   0x3a8d..0x3ab8  (43 bytes)
DATA_son_87:
	defb 001h,088h,023h,001h,097h,03ah,003h,000h,000h,00fh,0e3h,007h,000h,030h,003h,0e1h	; 3a8d  ..#..:.......0..
	defb 00eh,000h,018h,004h,0e1h,00ch,000h,016h,003h,0e1h,00ah,000h,014h,001h,0e1h,009h	; 3a9d  ................
	defb 000h,012h,002h,0e1h,008h,0e4h,009h,000h,010h,010h,0e2h	; 3aad  ...........

; ----------------------------------------------------------------------
; DATOS son_89: Orden 0x89, la bala choca: 1 canal (9 bytes cada uno) y sus
;   notas
;   0x3ab8..0x3ac8  (16 bytes)
DATA_son_89:
	defb 001h,088h,023h,001h,0c2h,03ah,003h,000h,005h,00fh,0e3h,007h,000h,010h,010h,0e2h	; 3ab8  ..#..:..........

; ----------------------------------------------------------------------
; DATOS son_8A: Orden 0x8A, el impacto: 1 canal (9 bytes cada uno) y sus notas
;   0x3ac8..0x3adb  (19 bytes)
DATA_son_8A:
	defb 001h,088h,023h,001h,0d2h,03ah,003h,000h,005h,00fh,0e3h,007h,000h,008h,001h,000h	; 3ac8  ..#..:..........
	defb 048h,00eh,0e2h	; 3ad8

; ----------------------------------------------------------------------
; DATOS son_8B: Orden 0x8B, el salto: 1 canal (9 bytes cada uno) y sus notas
;   0x3adb..0x3af2  (23 bytes)
DATA_son_8B:
	defb 001h,080h,022h,001h,0e5h,03ah,003h,000h,004h,00fh,09dh,00ch,0e4h,003h,09eh,003h	; 3adb  .."..:..........
	defb 0a0h,0a2h,0e4h,004h,0a4h,015h,0e2h	; 3aeb

; ----------------------------------------------------------------------
; DATOS son_8C: Orden 0x8C, el golpe: 2 canales (9 bytes cada uno) y sus notas
;   0x3af2..0x3b1b  (41 bytes)
DATA_son_8C:
	defb 002h,080h,021h,001h,005h,03bh,003h,000h,005h,00fh,088h,023h,001h,00ch,03bh,003h	; 3af2  ..!..;.....#..;.
	defb 000h,005h,00fh,084h,001h,083h,082h,081h,00eh,0e2h,0e3h,007h,000h,048h,001h,000h	; 3b02  .............H..
	defb 050h,001h,000h,058h,001h,000h,068h,00eh,0e2h	; 3b12  P..X..h..

; ----------------------------------------------------------------------
; DATOS son_8D: Orden 0x8D, los pasos: 1 canal (9 bytes cada uno) y sus notas
;   0x3b1b..0x3b28  (13 bytes)
DATA_son_8D:
	defb 001h,080h,022h,001h,025h,03bh,003h,000h,008h,00eh,0a3h,008h,0e2h	; 3b1b  ..".%;.......

; ----------------------------------------------------------------------
; DATOS son_8E: Orden 0x8E, el agente cae por el hueco: 2 canales (9 bytes
;   cada uno) y sus notas
;   0x3b28..0x3b51  (41 bytes)
DATA_son_8E:
	defb 002h,080h,020h,001h,03bh,03bh,003h,002h,000h,00ah,080h,021h,001h,03bh,03bh,007h	; 3b28  .. .;;.....!.;;.
	defb 002h,000h,00ah,0a5h,008h,0e1h,00bh,0a4h,0e1h,00ch,0a3h,0e1h,00dh,0a2h,0e1h,00fh	; 3b38  ................
	defb 0a1h,0a0h,006h,09fh,0e4h,001h,09eh,014h,0e2h	; 3b48  .........

; ----------------------------------------------------------------------
; DATOS son_90: Orden 0x90, el ascensor: 1 canal (9 bytes cada uno) y sus
;   notas
;   0x3b51..0x3b5e  (13 bytes)
DATA_son_90:
	defb 001h,080h,021h,001h,05bh,03bh,006h,001h,000h,00ah,08dh,008h,0e2h	; 3b51  ..!.[;.......

; ----------------------------------------------------------------------
; DATOS son_8F: Orden 0x8F, pasado el tiempo (con las notas de 0x85): 2
;   canales (9 bytes cada uno) y sus notas
;   0x3b5e..0x3b71  (19 bytes)
DATA_son_8F:
	defb 002h,080h,020h,002h,030h,03ah,003h,000h,002h,00ch,080h,021h,002h,030h,03ah,0f7h	; 3b5e  .. .0:.....!.0:.
	defb 002h,006h,00dh	; 3b6e

; ----------------------------------------------------------------------
; DATOS son_92: Orden 0x92, la escalera de subida: 1 canal (9 bytes cada uno)
;   y sus notas
;   0x3b71..0x3b84  (19 bytes)
DATA_son_92:
	defb 001h,0a0h,021h,001h,07bh,03bh,006h,003h,003h,00ch,08ah,08ch,014h,0e7h,0e4h,000h	; 3b71  ..!.{;..........
	defb 08ch,03ah,0e2h	; 3b81

; ----------------------------------------------------------------------
; DATOS son_93: Orden 0x93, la escalera de bajada: 1 canal (9 bytes cada uno)
;   y sus notas
;   0x3b84..0x3b97  (19 bytes)
DATA_son_93:
	defb 001h,0a0h,021h,001h,08eh,03bh,006h,003h,003h,00ch,08ch,08ah,014h,0e7h,0e4h,000h	; 3b84  ..!..;..........
	defb 08ah,03ah,0e2h	; 3b94

; ----------------------------------------------------------------------
; DATOS son_94: Orden 0x94, el agente aplastado: 2 canales (9 bytes cada uno)
;   y sus notas
;   0x3b97..0x3bc3  (44 bytes)
DATA_son_94:
	defb 002h,080h,020h,002h,0aah,03bh,003h,003h,001h,00fh,080h,021h,002h,0aah,03bh,006h	; 3b97  .. ..;.....!..;.
	defb 003h,000h,00eh,081h,003h,0e6h,081h,085h,005h,0e7h,0ech,000h,006h,0aah,03bh,083h	; 3ba7  ..............;.
	defb 002h,084h,085h,091h,090h,001h,08fh,0e4h,002h,084h,00eh,0e2h	; 3bb7  ............

; ----------------------------------------------------------------------
; DATOS son_95: Orden 0x95, un enemigo aplastado: 2 canales (9 bytes cada uno)
;   y sus notas
;   0x3bc3..0x3c00  (61 bytes)
DATA_son_95:
	defb 002h,088h,021h,001h,0d6h,03bh,003h,002h,004h,00eh,088h,022h,001h,0ebh,03bh,005h	; 3bc3  ..!..;....."..;.
	defb 002h,004h,00eh,003h,0ffh,003h,0e1h,00dh,003h,090h,003h,0e1h,00ch,003h,0d0h,006h	; 3bd3  ................
	defb 0e1h,00eh,0ech,000h,006h,0d6h,03bh,0e2h,003h,0f0h,003h,0e1h,00dh,003h,088h,003h	; 3be3  ......;.........
	defb 0e1h,00ch,003h,0c0h,006h,0e1h,00eh,0ech,000h,006h,0ebh,03bh,0e2h	; 3bf3  ...........;.

; ----------------------------------------------------------------------
; DATOS son_96: Orden 0x96, un enemigo muere: 2 canales (9 bytes cada uno) y
;   sus notas
;   0x3c00..0x3c17  (23 bytes)
DATA_son_96:
	defb 002h,0a0h,021h,001h,013h,03ch,003h,000h,001h,00eh,0a0h,022h,001h,013h,03ch,003h	; 3c00  ..!..<....."..<.
	defb 000h,001h,000h,0a5h,0a6h,003h,0e2h	; 3c10

; ----------------------------------------------------------------------
; DATOS son_97: Orden 0x97, la lampara a media caida: 1 canal (9 bytes cada
;   uno) y sus notas
;   0x3c17..0x3c25  (14 bytes)
DATA_son_97:
	defb 001h,0a0h,022h,001h,021h,03ch,003h,000h,003h,00eh,0a5h,099h,030h,0e2h	; 3c17  ..".!<......0.

; ----------------------------------------------------------------------
; DATOS son_98: Orden 0x98, la lampara llega al suelo: 2 canales (9 bytes cada
;   uno) y sus notas
;   0x3c25..0x3c6e  (73 bytes)
DATA_son_98:
	defb 002h,088h,021h,001h,038h,03ch,003h,000h,001h,00fh,088h,023h,001h,065h,03ch,003h	; 3c25  ..!.8<.....#.e<.
	defb 000h,009h,00fh,000h,010h,006h,0e1h,00eh,000h,008h,004h,000h,00ah,004h,000h,00ch	; 3c35  ................
	defb 004h,000h,010h,004h,000h,014h,004h,000h,018h,004h,000h,01ch,004h,0e1h,00ch,000h	; 3c45  ................
	defb 020h,005h,0e1h,00ah,000h,024h,005h,0e1h,008h,000h,028h,005h,000h,02ah,005h,0e2h	; 3c55   ....$....(..*..
	defb 0e3h,007h,000h,010h,01ch,000h,000h,01ah,0e2h	; 3c65  .........

; ----------------------------------------------------------------------
; DATOS son_99: Orden 0x99, el documento: 2 canales (9 bytes cada uno) y sus
;   notas
;   0x3c6e..0x3c8c  (30 bytes)
DATA_son_99:
	defb 002h,080h,021h,003h,081h,03ch,004h,000h,002h,00fh,080h,022h,003h,081h,03ch,008h	; 3c6e  ..!..<....."..<.
	defb 000h,002h,00eh,0a5h,002h,0a5h,0a5h,0a5h,006h,0a5h,002h,0a5h,006h,0e2h	; 3c7e  ..............

; ----------------------------------------------------------------------
; DATOS son_9B: Orden 0x9B, de vuelta a las puertas: 2 canales (9 bytes cada
;   uno) y sus notas
;   0x3c8c..0x3ca8  (28 bytes)
DATA_son_9B:
	defb 002h,080h,021h,001h,09fh,03ch,003h,002h,007h,00dh,080h,022h,001h,09fh,03ch,004h	; 3c8c  ..!..<....."..<.
	defb 002h,007h,00ch,09ch,00ch,0e4h,000h,09ch,00ah,0e5h,0a3h,03ch	; 3c9c  ...........<

; ----------------------------------------------------------------------
; DATOS son_9C: Orden 0x9C, la llegada a la puerta: 2 canales (9 bytes cada
;   uno) y sus notas
;   0x3ca8..0x3cbe  (22 bytes)
DATA_son_9C:
	defb 002h,080h,021h,001h,0bbh,03ch,003h,002h,009h,00dh,080h,022h,001h,0bbh,03ch,004h	; 3ca8  ..!..<....."..<.
	defb 002h,009h,00ch,09ch,01eh,0e2h	; 3cb8

; ----------------------------------------------------------------------
; DATOS son_9A: Orden 0x9A, la bonificacion: 1 canal (9 bytes cada uno) y sus
;   notas
;   0x3cbe..0x3cd8  (26 bytes)
DATA_son_9A:
	defb 001h,080h,021h,001h,0c8h,03ch,003h,000h,004h,00dh,0b6h,004h,0b8h,006h,0ech,000h	; 3cbe  ..!..<..........
	defb 00ah,0c8h,03ch,0b6h,004h,0e1h,00ch,0b8h,00ch,0e2h	; 3cce  ..<.......

; ----------------------------------------------------------------------
; DATOS son_9D: Orden 0x9D, el coche: 3 canales (9 bytes cada uno) y sus notas
;   0x3cd8..0x3dfb  (291 bytes)
DATA_son_9D:
	defb 003h,0a8h,020h,001h,0f4h,03ch,003h,000h,000h,00ch,0a8h,021h,001h,04bh,03dh,003h	; 3cd8  .. ..<.....!.K=.
	defb 000h,000h,00ch,0a8h,023h,001h,0a2h,03dh,003h,000h,000h,00fh,0eah,01dh,03dh,0ech	; 3ce8  ....#..=......=.
	defb 000h,002h,0f4h,03ch,003h,0f8h,003h,0e8h,006h,003h,0d8h,003h,0c8h,006h,003h,0b8h	; 3cf8  ...<............
	defb 003h,0a8h,006h,003h,098h,003h,088h,008h,003h,078h,003h,058h,09ch,0e4h,009h,003h	; 3d08  .........x.X....
	defb 058h,003h,050h,020h,0e2h,003h,0f8h,003h,0e8h,002h,003h,0d8h,003h,0b8h,002h,003h	; 3d18  X.P ............
	defb 0a8h,003h,078h,002h,003h,068h,003h,048h,002h,003h,048h,003h,048h,003h,003h,058h	; 3d28  ..x..h.H..H.H..X
	defb 003h,078h,002h,003h,088h,003h,0a8h,002h,003h,0b8h,003h,0d8h,002h,003h,0d8h,003h	; 3d38  .x..............
	defb 0e0h,005h,0ebh,0eah,074h,03dh,0ech,000h,002h,04bh,03dh,003h,0f0h,003h,0e0h,006h	; 3d48  ....t=...K=.....
	defb 003h,0d0h,003h,0c0h,006h,003h,0b0h,003h,0a0h,006h,003h,090h,003h,080h,008h,003h	; 3d58  ................
	defb 070h,003h,050h,09ch,0e4h,009h,003h,050h,003h,04ch,020h,0e2h,003h,0f0h,003h,0e0h	; 3d68  p.P....P.L .....
	defb 002h,003h,0d0h,003h,0b0h,002h,003h,0a0h,003h,070h,002h,003h,060h,003h,040h,002h	; 3d78  .........p..`.@.
	defb 003h,040h,003h,040h,003h,003h,050h,003h,070h,002h,003h,080h,003h,0a0h,002h,003h	; 3d88  .@.@..P.p.......
	defb 0b0h,003h,0d0h,002h,003h,0d0h,003h,0d8h,005h,0ebh,0e3h,003h,0eah,0cdh,03dh,0ech	; 3d98  ..............=.
	defb 000h,002h,0a2h,03dh,000h,0f0h,000h,0e0h,006h,000h,0d0h,000h,0c0h,006h,000h,0b0h	; 3da8  ...=............
	defb 000h,0a0h,006h,000h,090h,000h,080h,008h,000h,070h,000h,050h,09ch,0e4h,009h,000h	; 3db8  .........p.P....
	defb 050h,000h,04ch,020h,0e2h,000h,0f0h,000h,0e0h,002h,000h,0d0h,000h,0b0h,002h,000h	; 3dc8  P.L ............
	defb 0a0h,000h,070h,002h,000h,060h,000h,040h,002h,000h,040h,000h,040h,003h,000h,050h	; 3dd8  ..p..`.@..@.@..P
	defb 000h,070h,002h,000h,080h,000h,0a0h,002h,000h,0b0h,000h,0d0h,002h,000h,0d0h,000h	; 3de8  .p..............
	defb 0d8h,005h,0ebh	; 3df8

; ----------------------------------------------------------------------
; DATOS son_91: Orden 0x91, el titulo: 3 canales (9 bytes cada uno) y sus
;   notas
;   0x3dfb..0x3ea2  (167 bytes)
DATA_son_91:
	defb 003h,080h,020h,008h,017h,03eh,000h,000h,006h,00dh,080h,021h,008h,064h,03eh,000h	; 3dfb  .. ..>.....!.d>.
	defb 000h,006h,009h,080h,022h,008h,069h,03eh,000h,000h,009h,00ch,080h,001h,099h,003h	; 3e0b  ....".i>........
	defb 09ch,002h,09eh,0ech,000h,002h,017h,03eh,080h,010h,09eh,002h,0a1h,0a3h,0a5h,080h	; 3e1b  .......>........
	defb 001h,0a8h,002h,0aah,001h,0a5h,002h,080h,0a5h,002h,0a3h,0a1h,0a0h,080h,001h,0a1h	; 3e2b  ................
	defb 002h,0a0h,001h,09eh,014h,0a5h,002h,0a3h,0a1h,0a0h,080h,001h,0a1h,002h,0a0h,001h	; 3e3b  ................
	defb 080h,004h,099h,001h,09ch,080h,002h,09eh,001h,09fh,080h,002h,0a0h,001h,0a3h,080h	; 3e4b  ................
	defb 002h,0a5h,001h,0a8h,080h,002h,0aah,008h,0e2h,080h,002h,0e5h,017h,03eh,08dh,001h	; 3e5b  .............>..
	defb 08dh,002h,08dh,001h,090h,002h,094h,0ech,000h,004h,069h,03eh,086h,001h,086h,002h	; 3e6b  ..........i>....
	defb 086h,001h,089h,002h,08dh,0ech,000h,004h,077h,03eh,086h,001h,086h,002h,086h,001h	; 3e7b  ........w>......
	defb 08dh,002h,092h,0ech,000h,004h,085h,03eh,08dh,001h,08dh,080h,002h,0ech,000h,004h	; 3e8b  .......>........
	defb 093h,03eh,0e4h,006h,08dh,008h,0e2h	; 3e9b

; ----------------------------------------------------------------------
; DATOS env_volumen: Las 9 envolventes de volumen (orden 0xE4)
;   0x3ea2..0x3eb4  (18 bytes)
DATA_env_volumen:
	defb 0b4h,03eh,0bbh,03eh,0c3h,03eh,0c7h,03eh,0d1h,03eh,0d8h,03eh,0dfh,03eh,0e5h,03eh	; 3ea2  .>.>.>.>.>.>.>.>
	defb 0e7h,03eh	; 3eb2

; ----------------------------------------------------------------------
; DATOS env_volumen_d: Pasos de las envolventes de volumen: un nibble por paso
;   (0 vuelve, 1 se queda, 2 acaba)
;   0x3eb4..0x3ef6  (66 bytes)
DATA_env_volumen_d:
	defb 0ffh,0ffh,0edh,0cbh,0a9h,088h,001h,0ffh,0edh,0cbh,0a9h,087h,065h,043h,001h,0abh	; 3eb4  ............eC..
	defb 0cdh,0efh,001h,0deh,0ffh,0eeh,0edh,0cah,098h,077h,065h,043h,001h,0ffh,0dch,0a9h	; 3ec4  .........weC....
	defb 087h,054h,032h,002h,0deh,0ffh,0edh,0cbh,0a9h,088h,001h,088h,09ah,0bch,0deh,0ffh	; 3ed4  .T2.............
	defb 001h,0f7h,002h,0ffh,0ffh,0eeh,0ddh,0cch,0bbh,0aah,099h,088h,077h,066h,055h,044h	; 3ee4  ............wfUD
	defb 033h,001h	; 3ef4

; ----------------------------------------------------------------------
; DATOS env_tono: Las 3 envolventes de tono (orden 0xED)
;   0x3ef6..0x3efc  (6 bytes)
DATA_env_tono:
	defb 0fch,03eh,001h,03fh,007h,03fh	; 3ef6

; ----------------------------------------------------------------------
; DATOS env_tono_d: Pasos de las envolventes de tono
;   0x3efc..0x3f0e  (18 bytes)
DATA_env_tono_d:
	defb 0fdh,0cbh,0bch,0deh,000h,0fdh,0cah,088h,0ach,0dfh,000h,0ffh,0ffh,0ffh,055h,055h	; 3efc  ..............UU
	defb 000h,0ffh	; 3f0c

; ======================================================================
; CODIGO 0x3f0e..0x3fc3  (181 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Choques  =====
; ----------------------------------------------------------------------
choques_agente:		; El agente contra las balas enemigas y, si salta, contra los enemigos (la patada)
	push ix		;3f0e   ; guarda IX
	push iy		;3f10   ; guarda IY
	ld iy,0c0f4h		;3f12   ; las 4 balas enemigas: actores 3-6 (0xC0F4)
	ld b,004h		;3f16
	ld a,(ix+00eh)		;3f18   ; herido o muerto: nada
	and 090h		;3f1b
	jr nz,choques_fin		;3f1d
	ld a,(ix+010h)		;3f1f   ; entrando por una puerta o en la escalera: nada
	and 0a0h		;3f22
	jr nz,choques_fin		;3f24
choque_bala_enemiga:		; Bala viva y volando: toca al agente?
	ld a,(iy+018h)		;3f26
	and a			;3f29   ; libre
	jr z,L_3F35		;3f2a
	ld a,(iy+00eh)		;3f2c   ; ya chocada
	and a			;3f2f
	jr nz,L_3F35		;3f30
	call bala_toca_agente		;3f32   ; la caja de choque
L_3F35:
	ld de,0001ch		;3f35   ; la siguiente bala
	add iy,de		;3f38   ; IY al siguiente
	djnz choque_bala_enemiga		;3f3a
	bit 2,(ix+00eh)		;3f3c   ; solo saltando...
	jr z,choques_fin		;3f40
	ld b,004h		;3f42   ; ...mira los 4 enemigos
	ld iy,0c180h		;3f44
choque_enemigo:		; Un enemigo vivo que no este en la escalera ni saliendo por una puerta
	ld a,(iy+018h)		;3f48
	and a			;3f4b
	jr z,choque_siguiente		;3f4c
	ld c,(iy+010h)		;3f4e   ; (iy+0x10)
	bit 7,c		;3f51
	jr nz,choque_siguiente		;3f53
	bit 5,c		;3f55   ; saliendo por la puerta (0x22-0x24): no se le puede dar
	jr z,patada		;3f57
	ld a,c			;3f59
	cp 022h		;3f5a
	jr c,patada		;3f5c
	cp 025h		;3f5e
	jr c,choque_siguiente		;3f60
patada:		; Toca al enemigo?
	call toca_enemigo		;3f62
choque_siguiente:		; Siguiente enemigo
	ld de,0001ch		;3f65   ; 28 bytes por actor
	add iy,de		;3f68   ; IY al siguiente
	djnz choque_enemigo		;3f6a
choques_fin:		; Fin
	pop iy		;3f6c   ; recupera IY
	pop ix		;3f6e   ; recupera IX
	ret			;3f70
bala_toca_agente:		; Caja de la bala contra el agente segun su postura (0x3FC3); si toca, la bala se apaga y el agente cae
	push ix		;3f71   ; guarda IX
	push iy		;3f73   ; guarda IY
	ld c,(ix+00eh)		;3f75   ; la postura del agente
	ld ix,0c228h		;3f78   ; IX: los sprites del agente (0xC228)
	push iy		;3f7c   ; que bala es...
	pop hl			;3f7e
	ld de,0c0f4h		;3f7f
	and a			;3f82
	sbc hl,de		;3f83   ; menos el primero
	call actor_por_4		;3f85   ; ...y su sprite: 4 bytes cada una desde 0xC218
	ld iy,0c218h		;3f88
	add iy,de		;3f8c   ; IY al siguiente
	ld hl,03fc3h		;3f8e   ; 0x3FC3: la caja segun la postura, 4 bytes
	ld a,c			;3f91
	and 007h		;3f92
	add a,a			;3f94
	add a,a			;3f95
	ld e,a			;3f96
	ld d,000h		;3f97
	add hl,de			;3f99
	call toca_caja		;3f9a   ; toca?
	pop iy		;3f9d   ; recupera IY
	pop ix		;3f9f   ; recupera IX
	and a			;3fa1
	ret z			;3fa2
	set 7,(iy+00eh)		;3fa3   ; la bala se apaga
	bit 2,(ix+00eh)		;3fa7   ; saltando, cae por el aire
	jr z,agente_herido		;3fab
	ld (ix+00eh),020h		;3fad   ; (ix+0xE) = 0x20: cayendo
	ld (ix+007h),002h		;3fb1
	ld (ix+004h),001h		;3fb5
	ld (ix+003h),000h		;3fb9
	ret			;3fbd
agente_herido:		; De pie: herido (bit 7)
	set 7,(ix+00eh)		;3fbe
	ret			;3fc2

; ----------------------------------------------------------------------
; DATOS caja_agente: La caja de choque del agente segun su postura: arriba,
;   alto, izquierda, ancho
;   0x3fc3..0x3fd7  (20 bytes)
DATA_caja_agente:
	defb 000h,000h,000h,000h,000h,018h,007h,0f2h,000h,010h,007h,0f2h,000h,000h,000h,000h	; 3fc3  ................
	defb 000h,010h,007h,0f2h	; 3fd3

; ======================================================================
; CODIGO 0x3fd7..0x4057  (128 bytes)
; ======================================================================


actor_por_4:		; DE = (L / 28) * 4: el sprite de 4 bytes del actor L
	ld e,000h		;3fd7
	ld a,l			;3fd9
	and a			;3fda
	jr z,L_3FE5		;3fdb
L_3FDD:
	inc e			;3fdd   ; uno mas
	sub 01ch		;3fde   ; menos 28
	jr nz,L_3FDD		;3fe0   ; hasta llegar
	ld a,e			;3fe2   ; el numero...
	add a,a			;3fe3   ; ...por 4
	add a,a			;3fe4
L_3FE5:
	ld e,a			;3fe5   ; DE
	ld d,000h		;3fe6
	ret			;3fe8
actor_por_8:		; DE = (L / 28) * 8: el sprite de 8 bytes del actor L
	ld e,000h		;3fe9   ; E = 0
	ld a,l			;3feb   ; L: la distancia
	and a			;3fec
	jr z,L_3FF8		;3fed   ; el primero
L_3FEF:
	inc e			;3fef   ; uno mas
	sub 01ch		;3ff0   ; menos 28
	jr nz,L_3FEF		;3ff2
	ld a,e			;3ff4   ; el numero...
	add a,a			;3ff5   ; ...por 8
	add a,a			;3ff6
	add a,a			;3ff7
L_3FF8:
	ld e,a			;3ff8   ; DE
	ld d,000h		;3ff9
	ret			;3ffb
toca_enemigo:		; El agente en el aire contra el enemigo IY: 150 puntos (200 a oscuras)
	push ix		;3ffc   ; guarda IX
	push iy		;3ffe   ; guarda IY
	ld c,(iy+00eh)		;4000   ; el enemigo tumbado no cuenta
	bit 2,c		;4003
	ld a,000h		;4005
	jr nz,L_402E		;4007
	ld ix,0c228h		;4009   ; los sprites del agente
	push iy		;400d   ; que enemigo es...
	pop hl			;400f
	ld de,0c180h		;4010
	and a			;4013
	sbc hl,de		;4014   ; menos el primero
	call actor_por_8		;4016   ; ...y sus sprites, desde 0xC230
	ld iy,0c230h		;4019
	add iy,de		;401d   ; IY al siguiente
	ld a,c			;401f   ; la caja segun su postura (0x4057)
	and 003h		;4020
	add a,a			;4022
	add a,a			;4023
	ld e,a			;4024
	ld d,000h		;4025
	ld hl,04057h		;4027
	add hl,de			;402a
	call toca_caja		;402b   ; toca?
L_402E:
	pop iy		;402e   ; recupera IY
	pop ix		;4030   ; recupera IX
	and a			;4032
	ret z			;4033
	set 7,(iy+00eh)		;4034   ; el enemigo, herido
	ld a,(0c2efh)		;4038   ; la peticion de sonido pendiente
	cp 082h		;403b   ; la muerte del agente? (no se corta)
	jr z,L_4044		;403d
	ld a,08ch		;403f   ; el golpe (0x8C)
	ld (0c2efh),a		;4041   ; pide el sonido
L_4044:
	ld de,00001h		;4044   ; 150 puntos (BCD 00 01 50)...
	ld c,050h		;4047
	ld a,(0c096h)		;4049   ; a oscuras?
	and a			;404c
	jr z,L_4054		;404d
	ld de,00002h		;404f   ; ...o 200 con la planta a oscuras
	ld c,000h		;4052
L_4054:
	jp suma_puntos		;4054   ; a sumar

; ----------------------------------------------------------------------
; DATOS caja_enemigo: La caja de choque del enemigo segun su postura
;   0x4057..0x4067  (16 bytes)
DATA_caja_enemigo:
	defb 000h,000h,000h,000h,0f0h,028h,00ch,0e8h,0f0h,020h,00ch,0e8h,000h,000h,000h,000h	; 4057  .....(... ......

; ======================================================================
; CODIGO 0x4067..0x4123  (188 bytes)
; ======================================================================


choques_enemigo:		; El enemigo IX contra las 3 balas del agente y contra la lampara que cae
	push ix		;4067   ; guarda IX
	push iy		;4069   ; guarda IY
	ld iy,0c0a0h		;406b   ; las balas del agente: actores 0-2 (0xC0A0)
	ld b,003h		;406f
	ld a,(ix+00eh)		;4071   ; herido o muerto: nada
	and 090h		;4074
	jr nz,choques_enemigo_fin		;4076
	ld c,(ix+010h)		;4078   ; en la escalera...
	bit 7,c		;407b
	jr nz,choques_enemigo_fin		;407d
	bit 5,c		;407f   ; ...o saliendo por una puerta: nada
	jr z,choque_bala_agente		;4081
	ld a,c			;4083
	cp 022h		;4084
	jr c,choque_bala_agente		;4086
	cp 025h		;4088
	jr c,choques_enemigo_fin		;408a
choque_bala_agente:		; Bala del agente viva y volando: toca?
	ld a,(iy+018h)		;408c
	and a			;408f
	jr z,choque_bala_sigue		;4090
	ld a,(iy+00eh)		;4092   ; ya chocada
	and a			;4095
	jr nz,choque_bala_sigue		;4096
	call bala_toca_enemigo		;4098
choque_bala_sigue:		; Siguiente bala
	ld de,0001ch		;409b   ; 28 bytes por actor
	add iy,de		;409e   ; IY al siguiente
	djnz choque_bala_agente		;40a0
	ld iy,0c1f0h		;40a2   ; la lampara (actor 12, 0xC1F0) cayendo?
	ld a,(iy+018h)		;40a6
	and a			;40a9
	jr z,choques_enemigo_fin		;40aa
	call lampara_toca		;40ac   ; le cae encima?
choques_enemigo_fin:		; Fin
	pop iy		;40af   ; recupera IY
	pop ix		;40b1   ; recupera IX
	ret			;40b3
bala_toca_enemigo:		; Caja de la bala contra el enemigo segun su postura (0x4123): 100 puntos (150 a oscuras)
	push ix		;40b4   ; guarda IX
	push iy		;40b6   ; guarda IY
	ld c,(ix+00eh)		;40b8
	bit 2,c		;40bb   ; saltando y mirando a la derecha, otra caja
	jr z,L_40C6		;40bd
	bit 2,(ix+006h)		;40bf
	jr nz,L_40C6		;40c3
	inc c			;40c5
L_40C6:
	push iy		;40c6   ; que bala es: su sprite desde 0xC20C
	pop hl			;40c8
	ld de,0c0a0h		;40c9
	and a			;40cc
	sbc hl,de		;40cd   ; menos el primero
	call actor_por_4		;40cf   ; DE: su sitio en los sprites (4 bytes)
	ld iy,0c20ch		;40d2
	add iy,de		;40d6   ; IY al siguiente
	push ix		;40d8   ; que enemigo: sus sprites desde 0xC230
	pop hl			;40da
	ld de,0c180h		;40db
	and a			;40de
	sbc hl,de		;40df   ; menos el primero
	call actor_por_8		;40e1   ; DE: su sitio en los sprites (8 bytes)
	ld ix,0c230h		;40e4
	add ix,de		;40e8   ; IX al siguiente
	ld hl,04123h		;40ea   ; 0x4123: la caja segun la postura
	ld a,c			;40ed
	and 007h		;40ee
	add a,a			;40f0
	add a,a			;40f1
	ld e,a			;40f2
	ld d,000h		;40f3
	add hl,de			;40f5
	call toca_caja		;40f6   ; toca?
	pop iy		;40f9   ; recupera IY
	pop ix		;40fb   ; recupera IX
	and a			;40fd
	ret z			;40fe
	set 7,(iy+00eh)		;40ff   ; la bala se apaga...
	set 7,(ix+00eh)		;4103   ; ...y el enemigo, herido
	ld a,(0c2efh)		;4107   ; la peticion de sonido pendiente
	cp 082h		;410a   ; la muerte del agente? (no se corta)
	jr z,L_4113		;410c
	ld a,08ah		;410e   ; el impacto (0x8A)
	ld (0c2efh),a		;4110   ; pide el sonido
L_4113:
	ld de,00001h		;4113   ; 100 puntos...
	ld c,000h		;4116
	ld a,(0c096h)		;4118   ; a oscuras?
	and a			;411b
	jr z,L_4120		;411c
	ld c,050h		;411e   ; ...o 150 a oscuras
L_4120:
	jp suma_puntos		;4120   ; a sumar

; ----------------------------------------------------------------------
; DATOS caja_bala: La caja de choque de la bala del agente contra el enemigo,
;   segun su postura
;   0x4123..0x413b  (24 bytes)
DATA_caja_bala:
	defb 000h,000h,000h,000h,000h,018h,007h,0f2h,000h,010h,007h,0f2h,000h,000h,000h,000h	; 4123  ................
	defb 000h,008h,018h,0e8h,000h,008h,002h,0e6h	; 4133  ........

; ======================================================================
; CODIGO 0x413b..0x4189  (78 bytes)
; ======================================================================


lampara_toca:		; La lampara cae sobre el enemigo IX: 300 puntos
	push ix		;413b   ; guarda IX
	push iy		;413d   ; guarda IY
	ld c,(ix+00eh)		;413f
	ld iy,0c250h		;4142   ; los sprites de la lampara (0xC250)
	push ix		;4146   ; guarda IX
	pop hl			;4148
	ld de,0c180h		;4149
	and a			;414c
	sbc hl,de		;414d   ; menos el primero
	call actor_por_8		;414f   ; DE: su sitio en los sprites (8 bytes)
	ld ix,0c230h		;4152
	add ix,de		;4156   ; IX al siguiente
	ld hl,04189h		;4158   ; la caja (0x4189)
	ld a,c			;415b
	and 007h		;415c
	add a,a			;415e
	add a,a			;415f
	ld e,a			;4160
	ld d,000h		;4161
	add hl,de			;4163
	call toca_caja		;4164   ; toca?
	pop iy		;4167   ; recupera IY
	pop ix		;4169   ; recupera IX
	and a			;416b
	ret z			;416c
	set 7,(iy+00eh)		;416d   ; la lampara se apaga
	set 7,(ix+00eh)		;4171   ; el enemigo, herido
	ld a,(0c2efh)		;4175   ; la peticion de sonido pendiente
	cp 082h		;4178   ; la muerte del agente? (no se corta)
	jr z,L_4181		;417a
	ld a,08ch		;417c   ; el golpe (0x8C)
	ld (0c2efh),a		;417e   ; pide el sonido
L_4181:
	ld de,00003h		;4181   ; 300 puntos
	ld c,000h		;4184
	jp suma_puntos		;4186   ; a sumar

; ----------------------------------------------------------------------
; DATOS caja_lampara: La caja de choque de la lampara contra el enemigo, segun
;   su postura
;   0x4189..0x419d  (20 bytes)
DATA_caja_lampara:
	defb 000h,000h,000h,000h,0f8h,020h,007h,0ech,0f8h,018h,007h,0ech,000h,000h,000h,000h	; 4189  ..... ..........
	defb 0eeh,008h,007h,0ech	; 4199

; ======================================================================
; CODIGO 0x419d..0x4288  (235 bytes)
; ======================================================================


toca_caja:		; A = 1 si el sprite IY cae en la caja de HL alrededor del sprite IX
	ld a,(ix+000h)		;419d   ; arriba: la Y de IX mas el primer byte
	add a,(hl)			;41a0
	cp (iy+000h)		;41a1   ; IY por debajo?
	jr nc,no_toca		;41a4
	inc hl			;41a6
	add a,(hl)			;41a7   ; abajo: mas el alto
	cp (iy+000h)		;41a8   ; IY por encima?
	jr c,no_toca		;41ab
	inc hl			;41ad
	ld a,(ix+001h)		;41ae   ; izquierda: la X de IX mas el tercer byte
	add a,(hl)			;41b1
	cp (iy+001h)		;41b2   ; IY a la derecha?
	jr c,no_toca		;41b5
	inc hl			;41b7
	add a,(hl)			;41b8   ; derecha: mas el ancho
	jr nc,si_toca		;41b9   ; pasado el borde de la pantalla, vale
	cp (iy+001h)		;41bb
	jr nc,no_toca		;41be
si_toca:		; Toca
	ld a,001h		;41c0
	ret			;41c2
no_toca:		; No toca
	sub a			;41c3
	ret			;41c4

; ----------------------------------------------------------------------
; =====  Entrada en la azotea (ronda 1)  =====
; ----------------------------------------------------------------------
entrada_azotea:		; Ronda 1: el agente cruza la azotea hasta el primer ascensor y baja con el
	ld hl,0c004h		;41c5   ; 0xC004 bit 0: la entrada
	set 0,(hl)		;41c8   ; bit 0: redibujar
	ld hl,04288h		;41ca   ; los sprites del agente de 0x4288
	ld de,0c228h		;41cd
	ld bc,00008h		;41d0
	ldir		;41d3
	ld ix,0c164h		;41d5   ; el agente (actor 7)...
	call actor_parado		;41d9   ; ...parado
	ld (ix+007h),008h		;41dc   ; anda a la derecha
	ld (ix+008h),080h		;41e0   ; animando
	set 6,(ix+010h)		;41e4   ; sin mandos (como en una puerta)
	ld ix,0c260h		;41e8   ; el primer ascensor...
	set 2,(ix+003h)		;41ec   ; ...arriba y para pintar...
	set 4,(ix+003h)		;41f0
	ld a,00dh		;41f4   ; ...en la planta 0x0D
	ld (ix+004h),a		;41f6
	ld (ix+000h),a		;41f9
	call dibuja_ascensores		;41fc   ; lo pinta
	ld hl,0c055h		;41ff   ; 0xC055: lo que hay que pintar
	set 0,(hl)		;4202   ; bit 0: redibujar
	call redibuja		;4204   ; la pantalla
	call pantalla_con_int		;4207   ; se enciende
	ld a,083h		;420a   ; la musica de entrada (0x83)
	ld (0c2efh),a		;420c   ; pide el sonido
	ld iy,0c228h		;420f   ; el agente y sus sprites
	ld ix,0c164h		;4213
	call pon_patrones		;4217   ; sus patrones
azotea_anda:		; Anda hasta la X 0x74
	call mueve_actor		;421a   ; se mueve
	call anima_actor		;421d   ; anima
	call fin_cuadro		;4220   ; espera al proximo cuadro
	ld a,(iy+001h)		;4223
	cp 074h		;4226   ; en el ascensor?
	jr c,azotea_anda		;4228
	ld a,(ix+008h)		;422a   ; se para
	and 0f8h		;422d
	ld (ix+008h),a		;422f
	call pon_patrones		;4232   ; sus patrones
	call fin_cuadro		;4235   ; un cuadro
	call pausa_larga		;4238   ; y una pausa
azotea_ascensor:		; El ascensor baja con el agente dentro hasta la planta 0x13
	call mueve_ascensores		;423b   ; el ascensor se mueve
	call dibuja_ascensores		;423e   ; y se pinta
	ld a,(0c263h)		;4241   ; 0xC263 bit 4: ha dado un paso
	and 010h		;4244
	jr z,azotea_cuadro		;4246
	ld iy,0c228h		;4248   ; el agente...
	ld ix,0c164h		;424c
	ld (ix+004h),008h		;4250   ; ...baja con el a velocidad 8 por cuadro
	ld (ix+003h),000h		;4254
	set 1,(ix+007h)		;4258   ; hacia abajo
	call mueve_actor		;425c   ; se mueve
azotea_cuadro:		; Un cuadro
	call redibuja		;425f   ; pinta lo que haya cambiado
	call fin_cuadro		;4262   ; espera al cuadro siguiente
	ld hl,0c16bh		;4265   ; 0xC16B: sin direcciones
	ld (hl),000h		;4268
	ld a,(0c260h)		;426a   ; el ascensor en la planta 0x13...
	cp 013h		;426d
	jr nz,azotea_ascensor		;426f
	ld a,(0c261h)		;4271   ; ...y con la espera en 0x78?
	cp 078h		;4274
	jr nz,azotea_ascensor		;4276
	ld hl,0c264h		;4278   ; su planta de arriba pasa a ser la 0x13
	ld (hl),013h		;427b
	ld hl,0c17ch		;427d   ; 0xC17C bit 7
	res 7,(hl)		;4280
	ld hl,0c004h		;4282   ; fin de la entrada
	res 0,(hl)		;4285
	ret			;4287

; ----------------------------------------------------------------------
; DATOS agente_azotea: Los dos sprites del agente al entrar en la azotea
;   0x4288..0x4290  (8 bytes)
DATA_agente_azotea:
	defb 021h,030h,000h,00bh,031h,030h,028h,006h	; 4288  !0..10(.

; ======================================================================
; CODIGO 0x4290..0x4476  (486 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Fin de la vida o de la ronda  =====
; ----------------------------------------------------------------------
fin_de_vida:		; La vista llega al sotano o el agente muere: coche, vuelta a las puertas rojas o vida perdida
	ld hl,0c004h		;4290   ; 0xC004 bit 7: fuera de la partida
	set 7,(hl)		;4293
	ld hl,0c0a0h		;4295   ; los actores 0-6 a cero
	ld de,0c0a1h		;4298
	ld (hl),000h		;429b
	ld bc,000c3h		;429d
	ldir		;42a0
	ld hl,0c180h		;42a2   ; los enemigos y la lampara a cero
	ld de,0c181h		;42a5
	ld (hl),000h		;42a8
	ld bc,0008ch		;42aa
	ldir		;42ad
	ld hl,0c20ch		;42af   ; los sprites de balas a cero
	ld de,0c20dh		;42b2
	ld (hl),000h		;42b5
	ld bc,0001bh		;42b7
	ldir		;42ba
	ld hl,0c230h		;42bc   ; los de enemigos y lampara a cero
	ld de,0c231h		;42bf
	ld (hl),000h		;42c2
	ld bc,0002fh		;42c4
	ldir		;42c7
	ld a,(0c099h)		;42c9   ; el agente ha muerto...
	and a			;42cc
	jp nz,vida_perdida		;42cd
	ld a,(0c172h)		;42d0   ; ...o esta herido: vida perdida
	and 010h		;42d3
	jp nz,vida_perdida		;42d5
	ld a,(0c172h)		;42d8   ; en el aire...
	and 004h		;42db
	jr z,al_sotano		;42dd
	ld a,051h		;42df   ; ...se le pone en el suelo (Y 0x51)
	ld (0c228h),a		;42e1
	add a,010h		;42e4
	ld (0c22ch),a		;42e6
al_sotano:		; El agente en el sotano: el ascensor del sotano baja con el
	call calla_todo		;42e9   ; sin musica
	call ascensor_sotano		;42ec   ; el ascensor del sotano...
	set 1,(ix+003h)		;42ef   ; ...baja
sotano_baja:		; Un cuadro de la bajada
	call mueve_ascensores		;42f3   ; los ascensores
	call dibuja_ascensores		;42f6   ; se pintan
	call puertas_en_vista		;42f9
	call ascensor_sotano		;42fc   ; ha llegado abajo...
	ld a,(ix+000h)		;42ff
	cp (ix+005h)		;4302
	jr nz,L_430E		;4305
	ld a,(ix+001h)		;4307   ; ...y se ha parado?
	cp 078h		;430a
	jr z,sotano_llega		;430c
L_430E:
	bit 4,(ix+003h)		;430e   ; ha dado un paso?
	jr z,sotano_cuadro		;4312
	ld iy,0c228h		;4314   ; el agente baja con el
	ld ix,0c164h		;4318
	ld (ix+004h),008h		;431c   ; 8 pixeles
	sub a			;4320
	ld (ix+003h),a		;4321
	ld (ix+008h),a		;4324
	call pon_patrones		;4327   ; sus patrones
	ld (ix+007h),002h		;432a   ; hacia abajo
	call mueve_actor		;432e   ; se mueve
	call anima_actor		;4331   ; se anima
sotano_cuadro:		; Pinta y espera
	call redibuja		;4334   ; pinta lo que haya cambiado
	call fin_cuadro		;4337   ; espera al cuadro siguiente
	sub a			;433a   ; sin direcciones
	ld (0c16bh),a		;433b
	jp sotano_baja		;433e
sotano_llega:		; Abajo: si quedan puertas rojas por abrir, vuelve a por ellas; si no, al coche
	call pausa_larga		;4341   ; una pausa
	ld ix,0c164h		;4344
	ld iy,0c228h		;4348
	ld hl,0c038h		;434c   ; las 16 bytes de puertas rojas que quedan
	ld b,010h		;434f
L_4351:
	ld a,(hl)			;4351
	and a			;4352
	jp nz,vuelve_a_puertas		;4353   ; alguna sin abrir: de vuelta arriba
	inc hl			;4356
	djnz L_4351		;4357
	xor a			;4359   ; sin aviso de tiempo pendiente
	ld (0c007h),a		;435a
	ld (ix+004h),000h		;435d   ; el agente anda hacia el coche
	ld a,080h		;4361
	ld (ix+003h),a		;4363
	ld (ix+008h),a		;4366
	set 7,(ix+018h)		;4369   ; vivo, de pie
	ld (ix+00eh),001h		;436d
	ld a,004h		;4371   ; hacia la izquierda
	ld (ix+006h),a		;4373
	ld (ix+007h),a		;4376
al_coche:		; Anda hasta la X 0x24 con el ruido de los pasos
	ld a,08dh		;4379
	ld (0c2efh),a		;437b   ; pide el sonido
	call fin_cuadro		;437e   ; un cuadro
	call mueve_actor		;4381   ; se mueve
	call anima_actor		;4384   ; se anima
	ld a,(iy+001h)		;4387   ; en el coche?
	cp 024h		;438a
	jr nc,al_coche		;438c
	ld (ix+007h),005h		;438e   ; salta: arriba y a la izquierda
	ld (ix+00eh),004h		;4392
	ld (ix+00fh),029h		;4396
	ld (ix+008h),090h		;439a   ; la animacion del salto
	call pon_patrones		;439e   ; sus patrones
	ld a,08bh		;43a1   ; el sonido del salto
	ld (0c2efh),a		;43a3   ; pide el sonido
salta_al_coche:		; El salto hasta caer en el coche
	call fin_cuadro		;43a6   ; espera al cuadro siguiente
	call en_salto		;43a9
	call mueve_actor		;43ac   ; se mueve
	call anima_actor		;43af   ; se anima
	ld a,(ix+00fh)		;43b2   ; a media curva...
	cp 014h		;43b5
	jr nc,salta_al_coche		;43b7
	res 2,(ix+007h)		;43b9   ; ...deja de ir a la izquierda
	ld (ix+006h),008h		;43bd
	bit 2,(ix+00eh)		;43c1   ; hasta que aterriza
	jr nz,salta_al_coche		;43c5
	call borra_actor		;43c7   ; el agente desaparece: va en el coche
	ld a,09dh		;43ca   ; la musica del coche (0x9D)
	ld (0c2efh),a		;43cc   ; pide el sonido
	di			;43cf   ; cuatro tiles vacios (0x80) en dos filas de las dos tablas de nombres
	ld hl,03a41h		;43d0
	call borra_cuatro		;43d3
	ld hl,03e41h		;43d6
	call borra_cuatro		;43d9
	ld hl,03a61h		;43dc
	call borra_cuatro		;43df
	ld hl,03e61h		;43e2
	call borra_cuatro		;43e5
	ld hl,04486h		;43e8   ; el dibujo del coche al patron de sprite 0x1F60
	ld de,01f60h		;43eb
	ld bc,00020h		;43ee
	call copia_vram		;43f1
	ei			;43f4   ; interrupciones otra vez
	ld hl,04476h		;43f5   ; los cuatro sprites del coche (0x4476)
	ld de,0c228h		;43f8
	ld bc,00010h		;43fb
	ldir		;43fe
	ld a,020h		;4400   ; 32 cuadros...
	ld (0c08ch),a		;4402
	ld de,00004h		;4405   ; ...4 bytes por sprite
coche_bota:		; El coche bota: sus 4 sprites suben y bajan un pixel cada cuadro
	call fin_cuadro		;4408   ; espera al cuadro siguiente
	ld b,004h		;440b
	ld hl,0c228h		;440d   ; la Y de los cuatro
L_4410:
	ld a,(0c08ch)		;4410
	bit 1,a		;4413   ; cada dos cuadros cambia de sentido
	jr nz,coche_baja		;4415
	dec (hl)			;4417
	jr coche_sigue		;4418
coche_baja:		; Un pixel abajo
	inc (hl)			;441a
coche_sigue:		; Al siguiente sprite
	add hl,de			;441b   ; el siguiente sprite
	djnz L_4410		;441c   ; los 4
	ld a,(0c08ch)		;441e   ; un cuadro menos
	dec a			;4421
	ld (0c08ch),a		;4422
	jr nz,coche_bota		;4425   ; los 32
coche_se_va:		; El coche se va a la derecha hasta salir; por el camino, la bonificacion
	call fin_cuadro		;4427   ; espera al cuadro siguiente
	ld hl,0c229h		;442a   ; la X del primero
	ld a,(hl)			;442d
	and a			;442e
	jr z,ronda_hecha		;442f   ; fuera de la pantalla: fin
	ld b,004h		;4431
	ld de,00004h		;4433
L_4436:
	inc (hl)			;4436   ; un pixel a la derecha
	call z,borra_sprite_coche		;4437   ; el sprite que sale por la derecha se borra
	add hl,de			;443a
	djnz L_4436		;443b
	call bonificacion		;443d   ; la bonificacion segun la X
	jr coche_se_va		;4440
borra_cuatro:		; Cuatro tiles 0x80 (vacios) en la VRAM desde HL
	ld bc,00004h		;4442
	ld a,080h		;4445
	jp llena_vram		;4447
ronda_hecha:		; Coche fuera: la ronda siguiente
	di			;444a   ; sin interrupciones
	ld hl,044a6h		;444b   ; el dibujo de la bala otra vez (0x44A6)
	ld de,01f60h		;444e
	ld bc,00020h		;4451
	call copia_vram		;4454
	call pausa_larga		;4457   ; una pausa
	pop hl			;445a   ; quita la vuelta: no vuelve a la partida
	ld a,(0c02eh)		;445b   ; la ronda siguiente
	inc a			;445e
	ld (0c02eh),a		;445f
	ld a,00dh		;4462   ; la vista arriba del todo
	ld (0c030h),a		;4464
	jp ronda_desde_cero		;4467
borra_sprite_coche:		; Un sprite del coche fuera de la pantalla: Y, X, patron y color a cero
	dec hl			;446a   ; la Y
	sub a			;446b
	ld (hl),a			;446c   ; a cero
	inc hl			;446d
	ld (hl),a			;446e   ; la X
	inc hl			;446f
	ld (hl),a			;4470   ; el patron
	inc hl			;4471
	ld (hl),a			;4472   ; el color
	dec hl			;4473   ; HL como estaba
	dec hl			;4474
	ret			;4475

; ----------------------------------------------------------------------
; DATOS sprites_coche: Los cuatro sprites del coche: Y, X, patron y color
;   0x4476..0x4486  (16 bytes)
DATA_sprites_coche:
	defb 091h,008h,0fch,009h,091h,018h,0ech,009h,091h,008h,0f0h,007h,091h,018h,0f4h,007h	; 4476  ................

; ----------------------------------------------------------------------
; DATOS dibujo_coche: El patron de sprite del coche (32 bytes a 0x1F60)
;   0x4486..0x44a6  (32 bytes)
DATA_dibujo_coche:
	defb 000h,000h,000h,080h,000h,000h,000h,000h,0ffh,0ffh,0feh,000h,000h,0fch,0fch,000h	; 4486  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0fch,01ch,01fh,0cch,0cch,00fh,000h	; 4496  ................

; ----------------------------------------------------------------------
; DATOS dibujo_bala: El dibujo de la bala (0xEC), para devolverlo a 0x1F60 al
;   acabar el coche
;   0x44a6..0x44c6  (32 bytes)
DATA_dibujo_bala:
	defb 000h,000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,000h,000h,000h,000h	; 44a6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h	; 44b6  ................

; ======================================================================
; CODIGO 0x44c6..0x4551  (139 bytes)
; ======================================================================


bonificacion:		; Al pasar el coche: el rotulo y los puntos, 1.000 por ronda
	ld hl,0c229h		;44c6
	ld c,(hl)			;44c9
	ld a,c			;44ca
	cp 048h		;44cb   ; antes de 0x48 nada
	ret c			;44cd
	call z,son_bonificacion		;44ce   ; en 0x48 el sonido 0x9A
	cp 080h		;44d1   ; en 0x80 los puntos
	jr z,puntos_ronda		;44d3
	cp 088h		;44d5   ; en 0x88 la otra cifra
	jr z,cifra_unidades		;44d7
	cp 0b0h		;44d9   ; de 0xB0 en adelante nada
	ret nc			;44db
	and 007h		;44dc   ; cada 8 pixeles...
	ret nz			;44de
	ld a,c			;44df   ; ...un trozo del rotulo (0x4551)
	sub 048h		;44e0
	rrca			;44e2
	rrca			;44e3
	and 01fh		;44e4
	ld e,a			;44e6
	rrca			;44e7
	ld c,a			;44e8
	ld d,000h		;44e9
	ld hl,04551h		;44eb
	add hl,de			;44ee
rotulo_coche:		; Dos tiles (uno debajo de otro) en la tabla de nombres que se ve
	push hl			;44ef
	ld hl,03800h		;44f0   ; fila 0x289: bajo el coche
	ld de,00289h		;44f3
	ld a,(0c001h)		;44f6   ; la tabla de nombres que se dibuja
	cp 038h		;44f9
	jr nz,L_4501		;44fb
	ld a,03ch		;44fd
	jr L_4503		;44ff
L_4501:
	ld a,038h		;4501
L_4503:
	ld h,a			;4503
	add hl,de			;4504
	ld e,c			;4505
	ld d,000h		;4506
	add hl,de			;4508
	pop de			;4509   ; sin interrupciones
	di			;450a   ; sin interrupciones
	ld a,(de)			;450b
	call pon_tile		;450c   ; el de arriba
	ld bc,00020h		;450f
	add hl,bc			;4512
	inc de			;4513
	ld a,(de)			;4514
	call pon_tile		;4515   ; el de abajo
	ei			;4518   ; interrupciones otra vez
	ret			;4519
son_bonificacion:		; El sonido de la bonificacion (0x9A)
	ld a,09ah		;451a
	ld (0c2efh),a		;451c   ; pide el sonido
	ld a,c			;451f
	ret			;4520
puntos_ronda:		; 1.000 puntos por la ronda: la ronda + 1 en BCD, en la cifra de los millares
	call ronda_bcd		;4521   ; D:E = la ronda + 1
	push de			;4524
	ld a,e			;4525   ; la cifra baja, a los millares
	add a,a			;4526
	add a,a			;4527
	add a,a			;4528
	add a,a			;4529
	ld e,a			;452a
	ld c,000h		;452b
	call suma_puntos		;452d   ; a sumar
	pop de			;4530
	ld a,e			;4531   ; la cifra baja, para luego
	ld (0c08ch),a		;4532
	ld c,007h		;4535   ; la cifra de las decenas...
	ld a,d			;4537
	and a			;4538
	jr z,cifra_vacia		;4539
cifra_coche:		; Los dos tiles de la cifra A (0x456B)
	add a,a			;453b   ; por 2
	ld l,a			;453c
	ld h,000h		;453d
	ld de,0456bh		;453f   ; los tiles de la cifra
	add hl,de			;4542
	jr rotulo_coche		;4543
cifra_vacia:		; Sin decenas: un hueco (0x457F)
	ld hl,0457fh		;4545   ; el hueco
	jr rotulo_coche		;4548
cifra_unidades:		; Y la de las unidades, en la columna 8
	ld a,(0c08ch)		;454a   ; la cifra baja
	ld c,008h		;454d   ; en la columna 8
	jr cifra_coche		;454f

; ----------------------------------------------------------------------
; DATOS rotulo_bonus: Los tiles del rotulo de la bonificacion, de dos en dos
;   0x4551..0x4581  (48 bytes)
DATA_rotulo_bonus:
	defb 020h,020h,000h,010h,001h,011h,002h,012h,003h,013h,004h,014h,020h,020h,005h,015h	; 4551    ..........  ..
	defb 005h,015h,005h,015h,005h,015h,005h,015h,020h,020h,005h,015h,006h,016h,007h,017h	; 4561  ........  ......
	defb 008h,018h,009h,019h,00ah,01ah,00bh,01bh,00ch,01ch,00dh,01dh,00eh,01eh,020h,020h	; 4571  ..............  

; ======================================================================
; CODIGO 0x4581..0x477b  (506 bytes)
; ======================================================================


vuelve_a_puertas:		; Quedan puertas rojas: el agente salta del ascensor y la vista sube hasta la primera que falta
	ld hl,0c261h		;4581   ; los 11 ascensores, sin espera
	ld de,0000dh		;4584   ; 13 bytes por ascensor
	ld b,00bh		;4587
L_4589:
	ld (hl),000h		;4589
	add hl,de			;458b
	djnz L_4589		;458c
	ld a,(ix+006h)		;458e   ; mirando hacia donde miraba
	and 00ch		;4591
	ld (ix+006h),a		;4593
	ld (ix+007h),001h		;4596   ; arriba
	ld (ix+00eh),004h		;459a   ; el salto
	ld (ix+00fh),029h		;459e
	ld (ix+008h),010h		;45a2
	call pon_patrones		;45a6   ; sus patrones
	ld a,08bh		;45a9   ; su sonido
	ld (0c2efh),a		;45ab   ; pide el sonido
salto_puertas:		; El salto
	call en_salto		;45ae
	call mueve_actor		;45b1   ; se mueve
	call anima_actor		;45b4   ; se anima
	call fin_cuadro		;45b7   ; espera al cuadro siguiente
	bit 2,(ix+00eh)		;45ba
	jr nz,salto_puertas		;45be
	call pausa_larga		;45c0   ; una pausa
	ld a,09bh		;45c3   ; el sonido de volver (0x9B)
	ld (0c2efh),a		;45c5   ; pide el sonido
	call borra_actor		;45c8   ; el agente desaparece
	call primera_roja		;45cb   ; la primera puerta roja sin abrir, a 0xC073
	ld c,001h		;45ce   ; cada 6 cuadros la vista sube una planta
	ld a,(0c074h)		;45d0   ; la columna de la puerta, para luego
	push af			;45d3
	ld a,(0c073h)		;45d4   ; la fila de la puerta, menos una
	dec a			;45d7
	ld b,a			;45d8
vista_a_puerta:		; Sube la vista de 8 en 8 hasta la fila de la puerta
	dec c			;45d9
	jp nz,vista_espera		;45da
	ld c,006h		;45dd   ; 6 cuadros por paso
	ld a,(0c030h)		;45df   ; la vista, una fila arriba
	dec a			;45e2
	cp b			;45e3   ; en la fila de la puerta?
	jp z,vista_llega		;45e4
	ld (0c030h),a		;45e7
	ld a,001h		;45ea   ; cambiar de tabla de nombres
	ld (0c055h),a		;45ec
	push bc			;45ef   ; y redibujar lo que se ve
	call mueve_ascensores		;45f0   ; los ascensores
	call dibuja_ascensores		;45f3   ; se pintan
	call puertas_en_vista		;45f6
	call lamparas_en_vista		;45f9
	call redibuja		;45fc   ; pinta lo que haya cambiado
	pop bc			;45ff
	jr vista_cuadro		;4600
vista_espera:		; Entre paso y paso
	call mueve_ascensores		;4602   ; los ascensores
vista_cuadro:		; Un cuadro con la interrupcion
	ld a,0ffh		;4605
	ld (0c053h),a		;4607
	ei			;460a   ; interrupciones otra vez
	push bc			;460b
	call espera_cuadro		;460c
	pop bc			;460f
	jp vista_a_puerta		;4610
vista_llega:		; Llega: el agente reaparece en la columna de la puerta y sigue la partida
	call mueve_ascensores		;4613   ; los ascensores
	call dibuja_ascensores		;4616   ; se pintan
	ld a,09ch		;4619   ; el sonido de llegada (0x9C)
	ld (0c2efh),a		;461b   ; pide el sonido
	pop af			;461e   ; la columna de la puerta...
	pop hl			;461f
	ld iy,0c228h		;4620
	add a,a			;4624   ; ...por 8: la X donde aparece el agente
	add a,a			;4625
	add a,a			;4626
	ld (0c04bh),a		;4627
	call limpia_partida		;462a   ; todo listo para seguir
	ld a,081h		;462d   ; la musica de la partida
	ld (0c2efh),a		;462f   ; pide el sonido
	ld hl,0c007h		;4632   ; y se mira el aviso de tiempo
	set 0,(hl)		;4635   ; bit 0: redibujar
	jp a_jugar		;4637
vida_perdida:		; El agente ha muerto: una vida menos; sin vidas, se acaba; con dos jugadores, cambia de turno
	call fin_cuadro		;463a   ; espera al cuadro siguiente
	call pausa_larga		;463d   ; una pausa
	call pausa_larga		;4640   ; una pausa
	pop hl			;4643   ; quita la vuelta
	ld a,(0c02fh)		;4644   ; una vida menos...
	dec a			;4647
	jr z,sin_vidas		;4648   ; ...si quedan
	ld (0c02fh),a		;464a
	ld a,(0c030h)		;464d   ; la vista al principio de su planta...
	add a,005h		;4650
	cp 013h		;4652   ; ...entre 0x13...
	jr c,vista_arriba		;4654
	cp 0a3h		;4656   ; ...y 0xA3
	jr nc,vista_abajo		;4658
	sub 00dh		;465a   ; en pasos de 6
	ld b,000h		;465c
L_465E:
	sub 006h		;465e
	jr c,vista_planta		;4660
	inc b			;4662
	jr L_465E		;4663
sin_vidas:		; Sin vidas: GAME OVER; si el otro jugador tiene vidas, le toca
	call game_over		;4665
	ld a,(0c013h)		;4668   ; el otro jugador tiene vidas?
	and a			;466b
	jp z,fin_de_partida		;466c
	call cambia_jugador		;466f   ; intercambia los datos de los jugadores
	ld hl,0c012h		;4672   ; los datos de este, a cero
	ld de,0c013h		;4675
	ld (hl),000h		;4678
	ld bc,0001bh		;467a
	ldir		;467d
	ld a,(0c011h)		;467f   ; el otro jugador
	xor 001h		;4682
	ld (0c011h),a		;4684
	jr sigue_vida		;4687
vista_arriba:		; La vista arriba: 0x0D
	ld a,00dh		;4689
	jr cambia_turno		;468b
vista_abajo:		; La vista abajo: 0xA3
	ld a,0a3h		;468d
	jr cambia_turno		;468f
vista_planta:		; La planta, en pasos de 6 desde 0x0D
	ld c,006h		;4691
	sub a			;4693
L_4694:
	add a,c			;4694
	djnz L_4694		;4695
	add a,00dh		;4697
cambia_turno:		; Con dos jugadores, el turno pasa al otro si tiene vidas
	ld (0c030h),a		;4699
	ld a,(0c011h)		;469c   ; dos jugadores?
	bit 1,a		;469f
	jr z,sigue_vida		;46a1
	ld a,(0c013h)		;46a3   ; el otro tiene vidas?
	and a			;46a6
	jr z,sigue_vida		;46a7
	ld a,(0c011h)		;46a9   ; cambia de jugador
	xor 001h		;46ac
	ld (0c011h),a		;46ae
	call cambia_jugador		;46b1   ; y de datos
	ld a,(0c02fh)		;46b4   ; la primera vez del jugador 2 (tres vidas y sin puntos)...
	cp 003h		;46b7
	jr nz,sigue_vida		;46b9
	ld a,(0c011h)		;46bb
	bit 0,a		;46be
	jr z,sigue_vida		;46c0
	ld hl,0c00eh		;46c2   ; ...empieza su ronda desde el principio
	ld b,003h		;46c5
L_46C7:
	ld a,(hl)			;46c7
	and a			;46c8
	jr nz,sigue_vida		;46c9
	inc hl			;46cb
	djnz L_46C7		;46cc
ronda_desde_cero:		; Borra las puertas rojas y el resto del estado de la ronda y monta otra
	ld hl,0c032h		;46ce
	ld de,0c033h		;46d1
	ld (hl),000h		;46d4
	ld bc,0006dh		;46d6
	ldir		;46d9
	call calla_todo		;46db   ; sin musica
	ld a,081h		;46de   ; la musica de la partida
	ld (0c2efh),a		;46e0   ; pide el sonido
	jp ronda_nueva		;46e3
sigue_vida:		; El agente vuelve a la X 0x64 y sigue la ronda
	ld a,064h		;46e6
	ld (0c04bh),a		;46e8
	call limpia_partida		;46eb   ; todo listo
	ld a,081h		;46ee   ; la musica de la partida
	ld (0c2efh),a		;46f0   ; pide el sonido
	ld a,(0c049h)		;46f3   ; antes del bloque 59 no hay aviso
	cp 03bh		;46f6
	jp c,vida_nueva		;46f8
	ld hl,0c007h		;46fb   ; si ya ha pasado, el aviso otra vez
	set 0,(hl)		;46fe   ; bit 0: redibujar
	jp vida_nueva		;4700
limpia_partida:		; 0xC04C-0xC09F a cero y 0xC099 = 1 (el agente reaparece)
	ld hl,0c04ch		;4703   ; 0xC04C-0xC09F...
	ld de,0c04dh		;4706
	ld (hl),000h		;4709   ; ...a cero
	ld bc,00053h		;470b
	ldir		;470e
	ld a,001h		;4710   ; el agente reaparece
	ld (0c099h),a		;4712
	ret			;4715
fin_de_partida:		; Sin vidas en ninguno: todo a cero y al titulo
	xor a			;4716   ; sin vidas extra dadas
	ld (0c006h),a		;4717
	ld (0c007h),a		;471a
	ld hl,0c012h		;471d   ; 0xC012-0xC3FF a cero
	ld de,0c013h		;4720
	ld (hl),000h		;4723
	ld bc,003edh		;4725
	ldir		;4728
	ld sp,0c400h		;472a   ; la pila, de nuevo
	call pantalla_titulo		;472d
	jp partida_nueva		;4730   ; al titulo
game_over:		; "1UP GAME OVER" o "2UP GAME OVER" en la fila 12 y su musica (0x84)
	di			;4733   ; pantalla apagada
	call pantalla_apagada		;4734
	ld hl,03800h		;4737   ; la fila 12, columna 8
	ld de,00188h		;473a
	ld a,(0c001h)		;473d   ; la tabla de nombres que se dibuja
	cp 038h		;4740
	jr nz,L_4748		;4742
	ld a,03ch		;4744
	jr L_474A		;4746
L_4748:
	ld a,038h		;4748
L_474A:
	ld h,a			;474a
	add hl,de			;474b
	ex de,hl			;474c
	ld a,(0c011h)		;474d   ; el jugador 1...
	and 001h		;4750
	jr nz,game_over_2		;4752
	ld bc,0000fh		;4754   ; ...su rotulo
	ld hl,0477bh		;4757
	jr game_over_pon		;475a
game_over_2:		; ...o el del jugador 2
	ld bc,0000fh		;475c
	ld hl,0478ah		;475f
game_over_pon:		; Al tile
	call copia_vram		;4762
	ei			;4765   ; interrupciones otra vez
	call pantalla_con_int		;4766   ; pantalla encendida
	ld a,084h		;4769   ; la musica del fin (0x84)
	ld (0c2efh),a		;476b   ; pide el sonido
	call pausa_larga		;476e   ; cuatro pausas largas
	call pausa_larga		;4771   ; una pausa
	call pausa_larga		;4774   ; una pausa
	call pausa_larga		;4777   ; una pausa
	ret			;477a

; ----------------------------------------------------------------------
; DATOS rotulo_game_over: " 1UP GAME OVER  2UP GAME OVER "
;   0x477b..0x4799  (30 bytes)
DATA_rotulo_game_over:
	defb 020h,031h,055h,050h,020h,047h,041h,04dh,045h,020h,04fh,056h,045h,052h,020h,020h	; 477b   1UP GAME OVER  
	defb 032h,055h,050h,020h,047h,041h,04dh,045h,020h,04fh,056h,045h,052h,020h	; 478b  2UP GAME OVER 

; ======================================================================
; CODIGO 0x4799..0x487f  (230 bytes)
; ======================================================================


cambia_jugador:		; Intercambia los 28 bytes de 0xC012 (el otro jugador) con los de 0xC02E (el que juega)
	ld b,01ch		;4799
	ld hl,0c012h		;479b
	ld de,0c02eh		;479e
L_47A1:
	ld a,(de)			;47a1   ; un byte del que juega
	ld c,(hl)			;47a2   ; y del otro
	ld (hl),a			;47a3   ; cambiados
	ld a,c			;47a4
	ld (de),a			;47a5
	inc de			;47a6
	inc hl			;47a7
	djnz L_47A1		;47a8   ; los 28
	ret			;47aa
primera_roja:		; 0xC073 = la primera puerta roja que queda (fila, columna, lado), una fila mas arriba
	xor a			;47ab
	ld (0c08ch),a		;47ac
	ld (0c08dh),a		;47af
	ld ix,0c073h		;47b2   ; a 0xC073
L_47B6:
	and 00fh		;47b6   ; cada 16 puertas...
	jr nz,L_47C3		;47b8
	ld a,(0c08dh)		;47ba   ; ...su palabra de bits
	ld hl,0c038h		;47bd
	call palabra_bits		;47c0   ; la palabra de bits
L_47C3:
	ld a,(0c08ch)		;47c3
	inc a			;47c6
	ld (0c08ch),a		;47c7
	add hl,hl			;47ca   ; el bit de esta puerta
	jr c,roja_encontrada		;47cb   ; roja: es esta
	ld a,(0c08dh)		;47cd   ; la siguiente
	inc a			;47d0
	ld (0c08dh),a		;47d1
	cp 076h		;47d4   ; hasta las 118
	jr nz,L_47B6		;47d6
	ret			;47d8
roja_encontrada:		; Sus datos, con la fila 11 mas arriba
	ld a,(0c08ch)		;47d9
	dec a			;47dc
	ld (0c08ch),a		;47dd
	call datos_puerta		;47e0   ; sus datos
	ld a,(ix-003h)		;47e3
	sub 00bh		;47e6
	ld (ix-003h),a		;47e8
	ret			;47eb
fin_cuadro:		; Avisa a la interrupcion y espera al cuadro siguiente
	ld a,0ffh		;47ec
	ld (0c053h),a		;47ee
	ei			;47f1   ; interrupciones otra vez
	jp espera_cuadro		;47f2

; ----------------------------------------------------------------------
; =====  Puertas rojas y lamparas  =====
; ----------------------------------------------------------------------
puertas_en_vista:		; Al redibujar: las puertas rojas que quedan en la vista, a 0xC073 (hasta 3, fila, columna y lado)
	ld hl,0c055h		;47f5   ; solo si hay que redibujar
	bit 0,(hl)		;47f8
	ret z			;47fa
	ld ix,0c073h		;47fb   ; la lista, a 0xFF
	ld hl,0c073h		;47ff
	ld de,0c074h		;4802
	ld bc,00008h		;4805
	ld (hl),0ffh		;4808
	ldir		;480a
	ld c,000h		;480c   ; la primera puerta de la vista y cuantas mirar
	call rango_puertas		;480e
	ld a,(0c08ch)		;4811   ; su palabra de bits
	and 0f0h		;4814
	ld hl,0c038h		;4816
	call palabra_bits		;4819   ; la palabra de bits
	ld a,(0c08ch)		;481c   ; se corre hasta su bit
	and 00fh		;481f
	and a			;4821
	jr z,puerta_mira		;4822
	ld b,a			;4824
L_4825:
	add hl,hl			;4825
	djnz L_4825		;4826
	jr puerta_mira		;4828
puerta_palabra:		; Cada 16 puertas, la palabra siguiente
	and 00fh		;482a
	jr nz,puerta_mira		;482c
	ld a,(0c08ch)		;482e
	ld hl,0c038h		;4831
	call palabra_bits		;4834   ; la palabra de bits
puerta_mira:		; El bit de la puerta: si es roja, a la lista
	add hl,hl			;4837
	jp nc,puerta_sigue		;4838
	push hl			;483b
	call datos_puerta		;483c   ; sus datos a la lista
	pop hl			;483f
puerta_sigue:		; Una menos que mirar
	ld a,(0c08dh)		;4840
	dec a			;4843
	ld (0c08dh),a		;4844
	ret z			;4847
	ld a,(0c08ch)		;4848   ; la siguiente puerta
	inc a			;484b
	ld (0c08ch),a		;484c
	cp 076h		;484f   ; hasta las 118
	jr nz,puerta_palabra		;4851
	ret			;4853
rango_puertas:		; 0xC08C la primera puerta que puede verse y 0xC08D cuantas, segun la vista (tabla 0x487F)
	ld a,(0c030h)		;4854   ; la vista en filas de 6 desde la 13
	sub 00dh		;4857
	ld c,000h		;4859
	jr c,rango_lee		;485b
	cp 048h		;485d   ; pasada la 0x48, la segunda mitad de la tabla
	jr c,rango_divide		;485f
	ld c,00ch		;4861
	sub 048h		;4863
rango_divide:		; Entre 6
	ld e,006h		;4865
L_4867:
	inc c			;4867   ; una planta mas
	sub e			;4868   ; menos 6
	jr nc,L_4867		;4869
	dec c			;486b   ; una de mas
	ld a,c			;486c   ; por 2
	add a,a			;486d
	ld c,a			;486e
rango_lee:		; Los dos bytes de la tabla
	ld b,000h		;486f   ; en la tabla 0x487F
	ld hl,0487fh		;4871
	add hl,bc			;4874
	ld a,(hl)			;4875   ; la primera puerta
	ld (0c08ch),a		;4876
	inc hl			;4879
	ld a,(hl)			;487a   ; cuantas
	ld (0c08dh),a		;487b
	ret			;487e

; ----------------------------------------------------------------------
; DATOS rango_puertas_d: Primera puerta y cuantas, para cada tramo de la vista
;   0x487f..0x48bd  (62 bytes)
DATA_rango_puertas_d:
	defb 000h,00ch,000h,010h,004h,010h,008h,010h,00ch,010h,010h,010h,014h,010h,018h,010h	; 487f  ................
	defb 01ch,010h,020h,010h,024h,012h,028h,012h,02ch,013h,030h,014h,036h,015h,03ah,017h	; 488f  .. .$.(.,.0.6.:.
	defb 03fh,017h,044h,016h,04bh,013h,051h,013h,056h,014h,05ah,010h,05eh,00eh,064h,00ah	; 489f  ?.D.K.Q.V.Z.^.d.
	defb 06ah,006h,06ah,008h,06ch,008h,06eh,008h,070h,006h,072h,004h,074h,002h	; 48af  j.j.l.n.p.r.t.

; ======================================================================
; CODIGO 0x48bd..0x48ed  (48 bytes)
; ======================================================================


palabra_bits:		; HL = la palabra de bits (16 puertas o lamparas) de la tabla HL para el numero A
	rra			;48bd   ; A / 16 * 2: el desplazamiento
	rra			;48be   ; /8
	rra			;48bf
	and 01eh		;48c0   ; par: la palabra
	ld c,a			;48c2
	ld b,000h		;48c3
	add hl,bc			;48c5   ; en la tabla
	ld e,(hl)			;48c6
	inc hl			;48c7
	ld d,(hl)			;48c8
	ex de,hl			;48c9   ; HL = la palabra
	ret			;48ca
datos_puerta:		; Copia a IX la fila y la columna de la puerta 0xC08C y su lado (bit 7 del tercer byte)
	ld a,(0c08ch)		;48cb   ; la puerta por 3
	ld l,a			;48ce
	ld h,000h		;48cf
	ld e,l			;48d1
	ld d,h			;48d2
	add hl,hl			;48d3
	add hl,de			;48d4
	ld de,048edh		;48d5
	add hl,de			;48d8
	push ix		;48d9   ; guarda IX
	pop de			;48db
	ld bc,00002h		;48dc   ; fila y columna
	ldir		;48df
	ld a,(hl)			;48e1   ; el lado
	rlca			;48e2
	and 001h		;48e3
	ld (de),a			;48e5
	inc ix		;48e6   ; IX a la siguiente entrada
	inc ix		;48e8
	inc ix		;48ea
	ret			;48ec

; ----------------------------------------------------------------------
; DATOS puertas: Las 118 puertas del edificio: fila, columna y lado (bit 7) +
;   su numero de bit (bits 0-6)
;   0x48ed..0x4a4f  (354 bytes)
DATA_puertas:
	defb 018h,007h,000h,018h,00ah,001h,018h,013h,082h,018h,016h,083h,01eh,007h,004h,01eh	; 48ed  ................
	defb 00ah,005h,01eh,013h,086h,01eh,016h,087h,024h,007h,008h,024h,00ah,009h,024h,013h	; 48fd  ........$..$..$.
	defb 08ah,024h,016h,08bh,02ah,007h,00ch,02ah,00ah,00dh,02ah,013h,08eh,02ah,016h,08fh	; 490d  .$..*..*..*..*..
	defb 030h,007h,010h,030h,00ah,011h,030h,013h,092h,030h,016h,093h,036h,007h,014h,036h	; 491d  0..0..0..0..6..6
	defb 00ah,015h,036h,013h,096h,036h,016h,097h,03ch,007h,018h,03ch,00ah,019h,03ch,013h	; 492d  ..6..6..<..<..<.
	defb 09ah,03ch,016h,09bh,042h,007h,01ch,042h,00ah,01dh,042h,013h,09eh,042h,016h,09fh	; 493d  .<..B..B..B..B..
	defb 048h,007h,020h,048h,00ah,021h,048h,013h,0a2h,048h,016h,0a3h,04eh,007h,024h,04eh	; 494d  H. H.!H..H..N.$N
	defb 00ah,025h,04eh,013h,0a6h,04eh,016h,0a7h,054h,007h,028h,054h,00ah,029h,054h,013h	; 495d  .%N..N..T.(T.)T.
	defb 0aah,054h,016h,0abh,05ah,007h,02ch,05ah,00ah,02dh,05ah,013h,0aeh,05ah,016h,0afh	; 496d  .T..Z.,Z.-Z..Z..
	defb 060h,007h,030h,060h,00ah,031h,060h,00dh,032h,060h,010h,0b3h,060h,013h,0b4h,060h	; 497d  `.0`.1`.2`..`..`
	defb 016h,0b5h,066h,007h,036h,066h,00ah,037h,066h,013h,0b8h,066h,016h,0b9h,06ch,004h	; 498d  ..f.6f.7f..f..l.
	defb 03ah,06ch,007h,03bh,06ch,00ah,03ch,06ch,013h,0bdh,06ch,016h,0beh,072h,007h,03fh	; 499d  :l.;l.<l..l..r.?
	defb 072h,00ah,040h,072h,013h,0c1h,072h,016h,0c2h,072h,019h,0c3h,078h,007h,044h,078h	; 49ad  r.@r..r..r..x.Dx
	defb 00ah,045h,078h,00dh,046h,078h,010h,0c7h,078h,013h,0c8h,078h,016h,0c9h,078h,019h	; 49bd  .Ex.Fx..x..x..x.
	defb 0cah,07eh,007h,04bh,07eh,00ah,04ch,07eh,00dh,04dh,07eh,010h,0ceh,07eh,013h,0cfh	; 49cd  .~.K~.L~.M~..~..
	defb 07eh,016h,0d0h,084h,004h,051h,084h,007h,052h,084h,00ah,053h,084h,013h,0d4h,084h	; 49dd  ~....Q..R..S....
	defb 016h,0d5h,08ah,007h,056h,08ah,00ah,057h,08ah,013h,0d8h,08ah,016h,0d9h,090h,007h	; 49ed  ....V..W........
	defb 05ah,090h,00ah,05bh,090h,013h,0dch,090h,016h,0ddh,096h,007h,05eh,096h,00ah,05fh	; 49fd  Z..[........^.._
	defb 096h,00dh,060h,096h,010h,0e1h,096h,013h,0e2h,096h,016h,0e3h,09ch,007h,064h,09ch	; 4a0d  ..`...........d.
	defb 00ah,065h,09ch,00dh,066h,09ch,010h,0e7h,09ch,013h,0e8h,09ch,016h,0e9h,0a8h,003h	; 4a1d  .e..f...........
	defb 06ah,0a8h,01ah,0ebh,0aeh,003h,06ch,0aeh,01ah,0edh,0b4h,003h,06eh,0b4h,01ah,0efh	; 4a2d  j.....l.....n...
	defb 0bah,003h,070h,0bah,01ah,0f1h,0c0h,003h,072h,0c0h,01ah,0f3h,0c6h,003h,074h,0c6h	; 4a3d  ..p.....r.....t.
	defb 01ah,0f5h	; 4a4d

; ======================================================================
; CODIGO 0x4a4f..0x4a6d  (30 bytes)
; ======================================================================


en_puerta:		; Si la persona esta entrando o saliendo por una puerta, el paso segun (ix+0x10) and 7
	bit 7,(ix+00eh)		;4a4f   ; herido: deja la puerta
	jr z,L_4A5E		;4a53
	ld (ix+010h),000h		;4a55
	res 6,(ix+00dh)		;4a59
	ret			;4a5d
L_4A5E:
	ld a,(ix+010h)		;4a5e   ; bit 5: en una puerta
	bit 5,a		;4a61
	ret z			;4a63
	and 007h		;4a64   ; el paso: 0x20-0x26
	ld de,04a6dh		;4a66
	call lee_puntero		;4a69
	jp (hl)			;4a6c

; ----------------------------------------------------------------------
; DATOS pasos_puerta: Los 7 pasos de la puerta
;   0x4a6d..0x4a7b  (14 bytes)
DATA_pasos_puerta:
	defb 07ch,04ah,09fh,04ah,041h,04bh,065h,04bh,07bh,04ah,0c5h,04bh,03bh,04ch	; 4a6d  |J.JAKeK{J.K;L

; ======================================================================
; CODIGO 0x4a7b..0x4ade  (99 bytes)
; ======================================================================


puerta_nada:		; Paso 4: nada
	ret			;4a7b
puerta_llega:		; Paso 0: ante la puerta 32 cuadros; luego se vuelve hacia ella
	ld a,(ix+00fh)		;4a7c
	inc a			;4a7f
	ld (ix+00fh),a		;4a80
	cp 020h		;4a83
	ret nz			;4a85
	ld a,(ix+006h)		;4a86   ; mira hacia la puerta
	xor 00ch		;4a89
	ld (ix+006h),a		;4a8b
	ld (ix+007h),000h		;4a8e
	res 7,(ix+008h)		;4a92
	ld (ix+010h),021h		;4a96   ; al paso 1
	ld (ix+00fh),000h		;4a9a
	ret			;4a9e
puerta_abre:		; Paso 1: abre la puerta, entra andando y al cuadro 0x24 desaparece
	ld a,(ix+00fh)		;4a9f
	inc a			;4aa2
	ld (ix+00fh),a		;4aa3
	cp 001h		;4aa6
	jr z,puerta_dibuja		;4aa8   ; en el cuadro 1 se abre
	cp 010h		;4aaa
	jr z,puerta_entra		;4aac   ; en el 16 echa a andar
	cp 024h		;4aae
	jr z,puerta_dentro		;4ab0   ; en el 0x24 ya esta dentro
	jr puerta_pinta		;4ab2
puerta_entra:		; Anda hacia dentro
	ld a,(ix+006h)		;4ab4
	ld (ix+007h),a		;4ab7
	set 7,(ix+008h)		;4aba
	jr puerta_pinta		;4abe
puerta_dibuja:		; Pinta la puerta abierta y pide redibujar
	call puerta_abierta		;4ac0
	ld hl,0c055h		;4ac3   ; 0xC055: lo que hay que pintar
	set 0,(hl)		;4ac6   ; bit 0: redibujar
puerta_tapa:		; Bit 6 de (ix+0xD): tapada por la puerta
	set 6,(ix+00dh)		;4ac8
	ret			;4acc
puerta_dentro:		; Al paso 2
	ld (ix+010h),022h		;4acd
	ld (ix+00fh),000h		;4ad1
	ret			;4ad5
puerta_pinta:		; Repinta la puerta en la tabla de nombres que toca
	ld de,00000h		;4ad6
	call dir_en_tabla		;4ad9
	jr puerta_tapa		;4adc

; ----------------------------------------------------------------------
; DATOS puerta_tiles: Los tiles de la puerta abierta: 4 por tipo y por lado
;   0x4ade..0x4afe  (32 bytes)
DATA_puerta_tiles:
	defb 0c9h,0cdh,0cah,0ceh,0cah,0cfh,0cch,0d0h,0d2h,0d6h,0d3h,0d7h,0d4h,0d7h,0d5h,0d9h	; 4ade  ................
	defb 0b6h,0bah,0b7h,0bbh,0b7h,0bch,0b9h,0bdh,0bfh,0c3h,0c0h,0c4h,0c1h,0c4h,0c2h,0c6h	; 4aee  ................

; ======================================================================
; CODIGO 0x4afe..0x4d2a  (556 bytes)
; ======================================================================


dir_en_tabla:		; (ix+0x14) = la misma direccion + DE pero en la tabla de nombres que se dibuja
	ld l,(ix+014h)		;4afe
	ld h,(ix+015h)		;4b01
	add hl,de			;4b04
	ld de,03800h		;4b05
	ld a,h			;4b08
	cp 03ch		;4b09
	jr c,L_4B0F		;4b0b
	ld d,03ch		;4b0d   ; la tabla de arriba (0x3C00)?
L_4B0F:
	and a			;4b0f
	sbc hl,de		;4b10   ; menos el primero
	ld a,(0c001h)		;4b12   ; la que toca
	ld d,a			;4b15
	add hl,de			;4b16
	ld (ix+014h),l		;4b17
	ld (ix+015h),h		;4b1a
	ret			;4b1d
puerta_abierta:		; El dibujo de la puerta abierta hacia su lado
	ld de,0ff9fh		;4b1e   ; una fila arriba y un tile a un lado
	bit 0,(ix+00ch)		;4b21
	jr nz,L_4B28		;4b25
	inc de			;4b27
L_4B28:
	call dir_en_tabla		;4b28
	ld a,(ix+00ch)		;4b2b
puerta_dibujo:		; (ix+0x16) = los tiles de la puerta segun A (0x4ADE)
	and 003h		;4b2e   ; el tipo
	add a,a			;4b30   ; por 8
	add a,a			;4b31
	add a,a			;4b32
	ld c,a			;4b33
	ld b,000h		;4b34
	ld hl,04adeh		;4b36   ; en la tabla
	add hl,bc			;4b39
	ld (ix+016h),l		;4b3a   ; (ix+0x16/0x17)
	ld (ix+017h),h		;4b3d
	ret			;4b40
puerta_escondido:		; Paso 2: dentro; el enemigo desaparece y el agente espera
	ld a,0feh		;4b41   ; los sprites fuera
	ld (iy+001h),a		;4b43
	ld (iy+005h),a		;4b46
	ld (ix+000h),040h		;4b49   ; quieto
	ld (ix+007h),000h		;4b4d
	ld a,(ix+018h)		;4b51   ; el agente...
	and 07fh		;4b54
	dec a			;4b56
	jr z,puerta_espera		;4b57
	jp borra_actor		;4b59   ; ...el enemigo se va
puerta_espera:		; Al paso 3
	ld (ix+010h),023h		;4b5c
	ld (ix+00fh),000h		;4b60
	ret			;4b64
puerta_sale:		; Paso 3: el agente sale al pulsar hacia fuera tras 32 cuadros (o a los 256)
	ld a,(ix+00fh)		;4b65
	inc a			;4b68
	ld (ix+00fh),a		;4b69
	jr z,puerta_fuera		;4b6c   ; a los 256 sale solo
	cp 020h		;4b6e   ; antes de 32 no
	ret c			;4b70
	ld a,(ix+018h)		;4b71   ; el agente...
	and 07fh		;4b74
	dec a			;4b76
	jr nz,puerta_fuera		;4b77
	ld a,(ix+006h)		;4b79   ; ...sale cuando pulsa hacia fuera
	xor 00ch		;4b7c
	ld c,a			;4b7e
	ld a,(0c04fh)		;4b7f
	and 00ch		;4b82
	and c			;4b84
	ret z			;4b85
puerta_fuera:		; Sale: hacia fuera, en su sitio y con la puerta abierta
	ld a,(ix+006h)		;4b86
	xor 00ch		;4b89
	ld (ix+006h),a		;4b8b
	ld (ix+007h),a		;4b8e
	set 7,(ix+008h)		;4b91
	ld a,(ix+012h)		;4b95   ; (ix+0x12): la Y guardada
	ld (iy+000h),a		;4b98
	add a,010h		;4b9b
	ld (iy+004h),a		;4b9d
	ld a,(ix+011h)		;4ba0   ; (ix+0x11): la X
	ld (iy+001h),a		;4ba3
	ld (iy+005h),a		;4ba6
	ld (ix+000h),080h		;4ba9   ; velocidad 0.5
	set 6,(ix+00dh)		;4bad
	ld de,00000h		;4bb1
	call dir_en_tabla		;4bb4   ; la puerta abierta
	ld hl,0c055h		;4bb7   ; 0xC055: lo que hay que pintar
	set 0,(hl)		;4bba   ; bit 0: redibujar
	ld (ix+010h),025h		;4bbc   ; al paso 5
	ld (ix+00fh),000h		;4bc0
	ret			;4bc4
puerta_cierra:		; Paso 5: a los 10 cuadros cierra la puerta
	ld a,(ix+00fh)		;4bc5   ; la cuenta
	inc a			;4bc8
	ld (ix+00fh),a		;4bc9
	cp 00ah		;4bcc   ; a los 10
	jr z,puerta_cerrada		;4bce
	ld de,00000h		;4bd0   ; la puerta en su sitio
	call dir_en_tabla		;4bd3
	set 6,(ix+00dh)		;4bd6   ; tapado
	ret			;4bda
puerta_cerrada:		; Cerrada: el agente recibe el documento
	ld a,(ix+006h)		;4bdb   ; se da la vuelta
	xor 00ch		;4bde
	ld (ix+006h),a		;4be0
	ld (ix+007h),a		;4be3
	ld de,00000h		;4be6
	call dir_en_tabla		;4be9
	ld hl,0c055h		;4bec   ; 0xC055: lo que hay que pintar
	set 0,(hl)		;4bef   ; bit 0: redibujar
	res 6,(ix+00dh)		;4bf1   ; ya no tapado
	ld (ix+010h),026h		;4bf5   ; al paso 6
	ld (ix+00fh),000h		;4bf9
	ld a,(ix+018h)		;4bfd   ; solo el agente:
	and 07fh		;4c00
	dec a			;4c02
	ret nz			;4c03
	ld a,(0c2efh)		;4c04   ; la peticion de sonido pendiente
	cp 082h		;4c07   ; la muerte del agente? (no se corta)
	jr z,L_4C10		;4c09
	ld a,099h		;4c0b   ; el sonido del documento (0x99)
	ld (0c2efh),a		;4c0d   ; pide el sonido
L_4C10:
	ld hl,0c08fh		;4c10   ; 0xC08F = 0xFF: el documento en la mano 127 cuadros
	ld (hl),0ffh		;4c13
	ld hl,0c25bh		;4c15   ; color 0xB (amarillo) para el papel
	ld (hl),00bh		;4c18
	ld hl,0c25ch		;4c1a   ; el 500, sobre el agente
	ld c,00ch		;4c1d
	bit 2,(ix+006h)		;4c1f
	jr z,quinientos_pon		;4c23
	ld c,0f4h		;4c25
quinientos_pon:		; La Y y la X del 500, sobre el agente
	ld a,(iy+000h)		;4c27
	sub 008h		;4c2a
	ld (hl),a			;4c2c
	ld a,(iy+001h)		;4c2d
	inc hl			;4c30
	add a,c			;4c31
	ld (hl),a			;4c32
	inc hl			;4c33
	ld a,0f8h		;4c34   ; el dibujo 0xF8: 500
	ld (hl),a			;4c36
	inc hl			;4c37
	ld (hl),009h		;4c38   ; color 9
	ret			;4c3a
puerta_fin:		; Paso 6: a los 16 cuadros acaba; el agente gana 500 puntos y la puerta deja de ser roja
	ld a,(ix+00fh)		;4c3b
	inc a			;4c3e
	ld (ix+00fh),a		;4c3f
	cp 010h		;4c42
	ret nz			;4c44
	sub a			;4c45   ; fuera de la puerta
	ld (ix+010h),a		;4c46
	ld (ix+007h),a		;4c49
	ld (ix+000h),080h		;4c4c
	ld a,(ix+018h)		;4c50   ; el agente...
	and 07fh		;4c53
	dec a			;4c55
	ret nz			;4c56
	ld de,00005h		;4c57   ; ...500 puntos
	ld c,000h		;4c5a
	call suma_puntos		;4c5c   ; a sumar
	ld h,(ix+015h)		;4c5f   ; la direccion de la puerta...
	ld l,(ix+014h)		;4c62
	ld de,03800h		;4c65
	ld a,h			;4c68
	cp 03ch		;4c69
	jr c,L_4C6F		;4c6b
	ld d,03ch		;4c6d
L_4C6F:
	call L_1306		;4c6f   ; ...su fila en el edificio
	ld d,a			;4c72
	ld a,l			;4c73   ; y su columna
	and 01fh		;4c74
	ld e,a			;4c76
	ld hl,048edh		;4c77   ; la busca entre las 118 puertas
	ld bc,00076h		;4c7a
busca_entrada:		; Compara la fila
	ld a,d			;4c7d
	cp (hl)			;4c7e
	jr z,busca_columna		;4c7f
	inc hl			;4c81
busca_sigue:		; La siguiente entrada
	inc hl			;4c82
	inc hl			;4c83
	djnz busca_entrada		;4c84
	ret			;4c86
busca_columna:		; Compara la columna
	inc hl			;4c87
	ld a,e			;4c88
	cp (hl)			;4c89
	jr nz,busca_sigue		;4c8a
	inc hl			;4c8c
	ld a,(hl)			;4c8d   ; el numero de bit de la puerta
	and 07fh		;4c8e
	ld c,a			;4c90
	and 00fh		;4c91   ; la mascara con su bit a cero (0x4E29)
	add a,a			;4c93
	ld e,a			;4c94
	ld d,000h		;4c95
	ld hl,04e29h		;4c97
	add hl,de			;4c9a
	ld d,(hl)			;4c9b
	inc hl			;4c9c
	ld e,(hl)			;4c9d
	ld a,c			;4c9e   ; la palabra de 0xC038
	ld hl,0c038h		;4c9f
	rra			;4ca2
	rra			;4ca3
	rra			;4ca4
	and 01eh		;4ca5
	ld c,a			;4ca7
	ld b,000h		;4ca8
	add hl,bc			;4caa
	ld a,(hl)			;4cab   ; el bit a cero: la puerta ya no es roja
	and e			;4cac
	ld (hl),a			;4cad
	inc hl			;4cae
	ld a,(hl)			;4caf
	and d			;4cb0
	ld (hl),a			;4cb1
	ld hl,0c055h		;4cb2   ; redibujar
	set 0,(hl)		;4cb5   ; bit 0: redibujar
	ret			;4cb7
lamparas_en_vista:		; Al redibujar: las lamparas rotas de la vista, a 0xC07C (tabla 0x4D2A)
	ld hl,0c055h		;4cb8   ; 0xC055: lo que hay que pintar
	bit 0,(hl)		;4cbb
	ret z			;4cbd
	ld a,0ffh		;4cbe   ; la lista a 0xFF
	ld b,010h		;4cc0
	ld hl,0c07ch		;4cc2
L_4CC5:
	ld (hl),a			;4cc5
	inc hl			;4cc6
	djnz L_4CC5		;4cc7
	ld ix,0c07ch		;4cc9   ; la primera lampara de la vista
	call rango_lamparas		;4ccd
	ld a,(0c08ch)		;4cd0   ; la palabra de bits de 0xC032
	and 0f0h		;4cd3
	ld hl,0c032h		;4cd5
	call palabra_bits		;4cd8   ; la palabra de bits
	ld a,(0c08ch)		;4cdb
	and 00fh		;4cde
	and a			;4ce0
	jr z,lampara_mira		;4ce1
	ld b,a			;4ce3
lampara_corre:		; Hasta su bit
	add hl,hl			;4ce4
	djnz lampara_corre		;4ce5
	jr lampara_mira		;4ce7
lampara_palabra:		; Cada 16, la palabra siguiente
	and 00fh		;4ce9
	jr nz,lampara_mira		;4ceb
	ld hl,0c032h		;4ced
	ld a,(0c08ch)		;4cf0
	call palabra_bits		;4cf3   ; la palabra de bits
lampara_mira:		; El bit: encendida (1) se salta; rota (0), a la lista
	and a			;4cf6
	add hl,hl			;4cf7
	jp c,lampara_sigue		;4cf8
	push hl			;4cfb
	ld hl,04d2ah		;4cfc   ; sus dos primeros bytes (fila y columna)
	ld a,(0c08ch)		;4cff
	ld d,a			;4d02
	add a,a			;4d03
	add a,d			;4d04
	ld e,a			;4d05
	ld d,000h		;4d06
	add hl,de			;4d08
	push ix		;4d09   ; guarda IX
	pop de			;4d0b
	ld bc,00002h		;4d0c
	ldir		;4d0f
	inc ix		;4d11
	inc ix		;4d13
	pop hl			;4d15
lampara_sigue:		; La siguiente, hasta 8 o las 36
	ld a,(0c08dh)		;4d16   ; cuantas quedan
	dec a			;4d19
	ld (0c08dh),a		;4d1a
	ret z			;4d1d   ; todas
	ld a,(0c08ch)		;4d1e   ; la siguiente
	inc a			;4d21
	ld (0c08ch),a		;4d22
	cp 024h		;4d25   ; hasta las 36
	jr nz,lampara_palabra		;4d27
	ret			;4d29

; ----------------------------------------------------------------------
; DATOS lamparas: Las 36 lamparas: fila, columna y numero de bit
;   0x4d2a..0x4d96  (108 bytes)
DATA_lamparas:
	defb 016h,009h,000h,016h,015h,001h,01ch,009h,002h,01ch,015h,003h,022h,009h,004h,022h	; 4d2a  ............".."
	defb 015h,005h,028h,009h,006h,028h,015h,007h,02eh,009h,008h,02eh,015h,009h,034h,009h	; 4d3a  ..(..(........4.
	defb 00ah,034h,015h,00bh,03ah,009h,00ch,03ah,015h,00dh,040h,009h,00eh,040h,015h,00fh	; 4d4a  .4..:..:..@..@..
	defb 046h,009h,010h,046h,015h,011h,04ch,009h,012h,04ch,015h,013h,052h,009h,014h,000h	; 4d5a  F..F..L..L..R...
	defb 000h,000h,058h,009h,016h,058h,015h,017h,05eh,009h,018h,05eh,015h,019h,064h,009h	; 4d6a  ..X..X..^..^..d.
	defb 01ah,064h,015h,01bh,06ah,009h,01ch,06ah,015h,01dh,08eh,009h,01eh,08eh,015h,01fh	; 4d7a  .d..j..j........
	defb 094h,009h,020h,094h,015h,021h,09ah,009h,022h,09ah,015h,023h	; 4d8a  .. ..!.."..#

; ======================================================================
; CODIGO 0x4d96..0x4dbe  (40 bytes)
; ======================================================================


rango_lamparas:		; 0xC08C la primera lampara que puede verse (tabla 0x4DBE), y se miran 8
	ld a,(0c030h)		;4d96   ; la vista
	sub 00dh		;4d99
	ld c,000h		;4d9b
	jr c,L_4DAE		;4d9d
	cp 048h		;4d9f
	jr c,L_4DA7		;4da1
	ld c,00ch		;4da3
	sub 048h		;4da5
L_4DA7:
	ld e,006h		;4da7
L_4DA9:
	sub e			;4da9   ; entre 6
	inc c			;4daa
	jr nc,L_4DA9		;4dab
	dec c			;4dad   ; una de mas
L_4DAE:
	ld b,000h		;4dae   ; en la tabla 0x4DBE
	ld hl,04dbeh		;4db0
	add hl,bc			;4db3
	ld a,(hl)			;4db4   ; la primera lampara
	ld (0c08ch),a		;4db5
	ld a,008h		;4db8   ; se miran 8
	ld (0c08dh),a		;4dba
	ret			;4dbd

; ----------------------------------------------------------------------
; DATOS rango_lamparas_d: La primera lampara para cada tramo de la vista
;   0x4dbe..0x4ddd  (31 bytes)
DATA_rango_lamparas_d:
	defb 000h,000h,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch	; 4dbe  ................
	defb 01ch,01ch,01ch,01ch,01ch,01eh,020h,022h,022h,022h,022h,022h,022h,022h,022h	; 4dce  ...... """"""""

; ======================================================================
; CODIGO 0x4ddd..0x4e29  (76 bytes)
; ======================================================================


rompe_lampara:		; La bala ha dado a una lampara: busca cual por su fila y su lado, y borra su bit en 0xC032
	ld a,(iy+000h)		;4ddd   ; la fila de la bala en el edificio
	add a,008h		;4de0
	rrca			;4de2
	rrca			;4de3
	rrca			;4de4
	and 01fh		;4de5
	ld d,a			;4de7
	ld a,(0c030h)		;4de8   ; la vista
	add a,d			;4deb
	ld hl,04d2ah		;4dec   ; entre las 36
	ld b,024h		;4def
L_4DF1:
	cp (hl)			;4df1   ; la fila?
	jr z,lampara_hallada		;4df2
	inc hl			;4df4   ; la siguiente lampara
	inc hl			;4df5
	inc hl			;4df6
	djnz L_4DF1		;4df7   ; las 36
	jr L_4E28		;4df9   ; ninguna
lampara_hallada:		; La de la derecha si la X pasa de 0x80
	inc hl			;4dfb   ; el tercer byte
	inc hl			;4dfc
	ld c,(hl)			;4dfd   ; C = su numero
	ld a,(iy+001h)		;4dfe   ; la X de la bala
	cp 080h		;4e01   ; la izquierda
	jr c,lampara_bit		;4e03
	inc c			;4e05   ; la de la derecha
lampara_bit:		; Su mascara (0x4E29) y su palabra
	ld a,c			;4e06
	and 00fh		;4e07   ; el bit dentro de la palabra
	add a,a			;4e09   ; por 2
	ld e,a			;4e0a
	ld d,000h		;4e0b
	ld hl,04e29h		;4e0d   ; la mascara (0x4E29)
	add hl,de			;4e10
	ld d,(hl)			;4e11   ; D = el byte alto
	inc hl			;4e12
	ld e,(hl)			;4e13   ; E = el bajo
	ld hl,0c032h		;4e14   ; las lamparas (0xC032)
	ld a,c			;4e17
	rra			;4e18   ; el numero / 16...
	rra			;4e19
	rra			;4e1a
	and 01eh		;4e1b   ; ...por 2
	ld c,a			;4e1d
	ld b,000h		;4e1e
	add hl,bc			;4e20   ; su palabra
	ld a,(hl)			;4e21   ; el bit a cero: rota
	and e			;4e22   ; el bit a cero...
	ld (hl),a			;4e23   ; ...en el byte bajo
	inc hl			;4e24
	ld a,(hl)			;4e25
	and d			;4e26   ; y en el alto
	ld (hl),a			;4e27   ; rota
L_4E28:
	ret			;4e28

; ----------------------------------------------------------------------
; DATOS mascaras: Las 16 mascaras de un bit a cero, de 0x7FFF a 0xFFFE
;   0x4e29..0x4e49  (32 bytes)
DATA_mascaras:
	defb 07fh,0ffh,0bfh,0ffh,0dfh,0ffh,0efh,0ffh,0f7h,0ffh,0fbh,0ffh,0fdh,0ffh,0feh,0ffh	; 4e29  ................
	defb 0ffh,07fh,0ffh,0bfh,0ffh,0dfh,0ffh,0efh,0ffh,0f7h,0ffh,0fbh,0ffh,0fdh,0ffh,0feh	; 4e39  ................

; ======================================================================
; CODIGO 0x4e49..0x5398  (1359 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Suelos, huecos y cabinas  =====
; ----------------------------------------------------------------------
suelo_huecos:		; La persona y el suelo: aterriza, pasa a una cabina, cae por un hueco o anda por la cabina
	call columna_vista		;4e49   ; hacia donde mira
	bit 2,(ix+00eh)		;4e4c   ; saltando: el aterrizaje
	jp nz,aterriza_salto		;4e50
	bit 6,(ix+010h)		;4e53   ; ya en una cabina...
	jp nz,cabina_anda		;4e57
	bit 6,(ix+00ch)		;4e5a   ; ...o el suelo es una cabina
	jp nz,cabina_anda		;4e5e
	ld a,(ix+00ch)		;4e61   ; lo que pisa
	ld c,a			;4e64
	and 0a0h		;4e65   ; escalera o puerta: nada
	jp nz,sin_espera		;4e67
	bit 4,c		;4e6a   ; bit 4: pared
	jr nz,cae_hueco		;4e6c
	ld a,c			;4e6e   ; 0: aire, cae
	and a			;4e6f
	jr z,cae_hueco		;4e70
	and 003h		;4e72   ; bits 0-1: el borde de un hueco
	jr z,sin_espera		;4e74
	ld c,a			;4e76
	ld a,(ix+007h)		;4e77   ; anda hacia el?
	rrca			;4e7a
	rrca			;4e7b
	and c			;4e7c
	jr z,sin_espera		;4e7d
	ld hl,0c067h		;4e7f   ; el tile de los pies
	call tile_lado		;4e82
	bit 2,a		;4e85   ; bit 2: sigue habiendo suelo
	ret nz			;4e87
	ld (ix+007h),000h		;4e88   ; se para
	and 003h		;4e8c
	jr nz,borde_hueco		;4e8e
	ld hl,0c06bh		;4e90   ; los dos tiles bajo los pies
	ld b,002h		;4e93
	call tiles_columna		;4e95
	ld a,c			;4e98
	cp 010h		;4e99   ; 0x10 delante: espera antes de caer
	jr z,espera_borde		;4e9b
	ld a,c			;4e9d
	cp 040h		;4e9e   ; 0x40: la cabina, nada
	jr z,sin_espera		;4ea0
	set 6,(ix+010h)		;4ea2   ; si no, pasa a la cabina
	jp cabina_sigue		;4ea6
borde_hueco:		; En el borde de tipo 3, solo si acaba de pulsar hacia el
	ld a,c			;4ea9   ; el borde
	cp 003h		;4eaa   ; tipo 3?
	jr nz,a_cabina		;4eac
	ld a,(0c04eh)		;4eae   ; el mando anterior
	and 00ch		;4eb1
	ld b,a			;4eb3
	ld a,(0c04dh)		;4eb4   ; el de ahora
	and 00ch		;4eb7
	xor b			;4eb9   ; acaba de pulsar?
	ret z			;4eba   ; no: nada
a_cabina:		; Pasa a la cabina
	set 6,(ix+010h)		;4ebb   ; a la cabina
	jp al_centro_tile		;4ebf   ; al centro
espera_borde:		; Ante la pared: 32 cuadros de espera (bit 4 de (ix+0x10))
	bit 4,(ix+010h)		;4ec2
	jr nz,cuenta_borde		;4ec6   ; ya esperando
	set 4,(ix+010h)		;4ec8   ; empieza a esperar
	ld (ix+019h),020h		;4ecc   ; 32 cuadros
	ret			;4ed0
sin_espera:		; Sin espera
	res 4,(ix+010h)		;4ed1   ; sin espera
	ret			;4ed5
cuenta_borde:		; Un cuadro menos
	dec (ix+019h)		;4ed6   ; un cuadro menos
	ret nz			;4ed9
cae_hueco:		; Cae por el hueco: 8 pixeles al lado, 16 abajo y estado de caida
	ld c,0f8h		;4eda
	ld a,(0c08dh)		;4edc
	and 004h		;4edf
	jr nz,L_4EE5		;4ee1
	ld c,008h		;4ee3
L_4EE5:
	ld a,(iy+001h)		;4ee5   ; la X, hacia el hueco
	add a,c			;4ee8
	ld (iy+001h),a		;4ee9
	ld (iy+005h),a		;4eec
	ld a,(iy+000h)		;4eef   ; la Y, 16 mas abajo
	add a,010h		;4ef2
	ld (iy+000h),a		;4ef4
	add a,010h		;4ef7
	ld (iy+004h),a		;4ef9
	call lee_suelo		;4efc   ; lo que pisa
	ld (ix+00eh),020h		;4eff   ; (ix+0xE) = 0x20: cayendo
	ld (ix+007h),002h		;4f03   ; hacia abajo, velocidad 2
	ld (ix+004h),002h		;4f07
	ld (ix+003h),000h		;4f0b
	ld a,(ix+018h)		;4f0f   ; el agente...
	and 07fh		;4f12
	dec a			;4f14
	ret nz			;4f15
	ld a,(0c2efh)		;4f16   ; la peticion de sonido pendiente
	cp 082h		;4f19   ; la muerte del agente? (no se corta)
	ret z			;4f1b
	ld a,08eh		;4f1c   ; ...con el sonido de la caida (0x8E)
	ld (0c2efh),a		;4f1e   ; pide el sonido
	ret			;4f21
aterriza_salto:		; Saltando: si baja a una planta o a una cabina, aterriza
	ld a,(iy+000h)		;4f22   ; por encima de 0x45 no
	cp 045h		;4f25
	jr c,aterriza_mira		;4f27
	ld a,(ix+00ch)		;4f29   ; sobre la pared (0x10) o la cabina vacia (0x42)...
	cp 010h		;4f2c
	jr z,L_4F34		;4f2e
	cp 042h		;4f30
	jr nz,aterriza_mira		;4f32
L_4F34:
	ld a,(0c057h)		;4f34   ; ...con el borde (4) arriba: aterriza
	cp 004h		;4f37
	jr z,aterrizado		;4f39
	ld a,(0c059h)		;4f3b
	cp 004h		;4f3e
	jr z,aterrizado		;4f40
aterriza_mira:		; Los pies sobre la cabina (0x41) o el borde (4)?
	ld a,(0c05bh)		;4f42   ; a la altura del pecho, a la izquierda
	cp 041h		;4f45   ; el suelo de la cabina?
	jr z,aterriza_centro		;4f47
	cp 004h		;4f49   ; el techo de la planta?
	jr z,aterriza_pared		;4f4b
	ld a,(0c05dh)		;4f4d   ; a la derecha
	cp 041h		;4f50
	jr z,aterriza_centro		;4f52
	cp 004h		;4f54
	jr nz,anda_cabina		;4f56
aterriza_pared:		; Sobre la pared o la cabina vacia: aterriza
	ld a,(ix+00ch)		;4f58   ; lo que pisa
	cp 010h		;4f5b   ; el cable?
	jr z,aterrizado		;4f5d
	cp 042h		;4f5f   ; el techo de la cabina?
	jr z,aterrizado		;4f61
	jr anda_cabina		;4f63
aterriza_centro:		; Sobre la cabina: solo en el centro del tile, sin suelo y quieto o andando
	ld a,(iy+001h)		;4f65   ; la X
	and 007h		;4f68   ; en el tile
	cp 004h		;4f6a   ; en el centro?
	jr nz,aterrizado		;4f6c
	ld a,(ix+00ch)		;4f6e   ; sin suelo
	and a			;4f71
	jr nz,aterrizado		;4f72
	ld a,(ix+007h)		;4f74   ; andando?
	and 00ch		;4f77
	ret z			;4f79
aterrizado:		; De pie en la planta: Y 0x51, velocidad 0.5 y X al centro del tile
	ld (ix+00eh),001h		;4f7a   ; de pie
	xor a			;4f7e   ; sin animacion
	ld (ix+008h),a		;4f7f
	ld (ix+00fh),a		;4f82
	ld (ix+007h),a		;4f85
	ld (ix+000h),080h		;4f88   ; velocidad 0.5
	ld (ix+003h),080h		;4f8c
	ld (ix+001h),a		;4f90
	ld (ix+004h),a		;4f93
	ld (iy+000h),051h		;4f96   ; la Y de la planta: 0x51 y 0x61
	ld (iy+004h),061h		;4f9a   ; la Y del de abajo
	ld (ix+005h),a		;4f9e   ; sin decimales
	ld a,(iy+001h)		;4fa1   ; la X al centro
	and 0f8h		;4fa4   ; la X al tile...
	add a,004h		;4fa6   ; ...mas 4
	ld (iy+001h),a		;4fa8
	ld (iy+005h),a		;4fab
	call lee_suelo		;4fae   ; lo que pisa
	ld (ix+019h),001h		;4fb1   ; espera 1
	ret			;4fb5
anda_cabina:		; Andando: lo que hay delante (cabina, puertas de la cabina, pared)
	ld a,(ix+007h)		;4fb6
	and 00ch		;4fb9
	ret z			;4fbb
	ld hl,0c05bh		;4fbc   ; los tres tiles de delante
	ld b,003h		;4fbf
	call tiles_columna		;4fc1
	bit 6,(ix+010h)		;4fc4   ; ya en la cabina
	jp nz,en_cabina		;4fc8
	ld a,c			;4fcb   ; la cabina vacia (0x42)...
	cp 042h		;4fcc
	jp z,para_en_pared		;4fce
	cp 052h		;4fd1   ; ...la puerta de la cabina (0x52)...
	jp z,cabina_puerta_mira		;4fd3
	cp 041h		;4fd6   ; ...la cabina con alguien (0x41)...
	jp z,cabina_mira		;4fd8
	cp 051h		;4fdb   ; ...0x51...
	jp z,para_en_pared		;4fdd
	cp 040h		;4fe0   ; ...la cabina 0x40
	jp z,dentro_cabina		;4fe2
	cp 010h		;4fe5   ; la pared?
	jp nz,ante_pared		;4fe7
	ld hl,0c067h		;4fea   ; los de la cabeza
	ld b,003h		;4fed
	call tiles_columna		;4fef
	ld a,c			;4ff2
	cp 010h		;4ff3
	jp z,ante_pared		;4ff5
	cp 052h		;4ff8
	jr z,a_ascensor		;4ffa
	cp 042h		;4ffc
	jr z,a_ascensor		;4ffe
	and 014h		;5000
	ret nz			;5002
	ld a,c			;5003
	and 003h		;5004
	cp 003h		;5006
	jr z,cabina_quieto		;5008
	jp dentro_cabina		;500a
a_ascensor:		; Entra en el ascensor: al centro de la cabina
	ld a,(ix+007h)		;500d
	and 003h		;5010
	ld (ix+007h),a		;5012
	call planta_ascensor		;5015   ; la planta del ascensor
	ld c,0f8h		;5018
	ld a,(0c08dh)		;501a
	and 004h		;501d
	jr nz,L_5023		;501f
	ld c,008h		;5021
L_5023:
	ld a,(iy+001h)		;5023
	add a,c			;5026
	and 0fch		;5027
	ld (iy+001h),a		;5029
	ld (iy+005h),a		;502c
	call lee_suelo		;502f   ; lo que pisa
	ld (ix+002h),000h		;5032   ; sin decimales
	call espera_ascensores		;5036   ; todos los ascensores esperan
	set 6,(ix+010h)		;5039   ; dentro (bit 6)
	res 5,(ix+00dh)		;503d
	ret			;5041
cabina_puerta_mira:		; La puerta de la cabina: entra si dentro hay hueco
	ld hl,0c05dh		;5042   ; el tile de la cabeza
	call tile_lado		;5045
	cp 042h		;5048   ; el techo de la cabina?
	jp z,para_en_pared		;504a   ; no cabe
	and a			;504d   ; aire?
	jp z,para_en_pared		;504e
	ld hl,0c05fh		;5051   ; el de mas abajo
	call tile_lado		;5054
	cp 042h		;5057   ; el techo?
	jp z,para_en_pared		;5059
	and a			;505c   ; aire?
	jp z,para_en_pared		;505d
cabina_quieto:		; Sin subir ni bajar
	ld a,(ix+007h)		;5060   ; sin izquierda ni derecha
	and 003h		;5063
	ld (ix+007h),a		;5065
	jr dentro_cabina		;5068
cabina_mira:		; La cabina ocupada
	ld hl,0c05dh		;506a   ; el tile de la cabeza
	call tile_lado		;506d
	cp 041h		;5070   ; el suelo de la cabina?
	jp z,para_en_pared		;5072
	and a			;5075   ; aire?
	jp z,para_en_pared		;5076
	ld hl,0c05fh		;5079   ; el de abajo
	call tile_lado		;507c
	cp 041h		;507f   ; el suelo?
	jp z,para_en_pared		;5081
	and a			;5084   ; aire?
	jp z,para_en_pared		;5085
dentro_cabina:		; Dentro del ascensor
	call planta_ascensor		;5088   ; la planta y la vista
	call al_centro_mira		;508b   ; al centro
	call espera_ascensores		;508e   ; todos los ascensores esperan
	set 6,(ix+010h)		;5091   ; dentro
	res 5,(ix+00dh)		;5095   ; sin salto
	ret			;5099
ante_pared:		; Ante una pared: espera o se para segun la cabeza
	ld hl,0c063h		;509a   ; los tiles de 0xC063
	ld a,(0c08dh)		;509d
	and 008h		;50a0   ; hacia la derecha?
	jr z,L_50A6		;50a2
	inc hl			;50a4
	inc hl			;50a5
L_50A6:
	ld a,(ix+00fh)		;50a6   ; la cuenta
	cp 001h		;50a9
	jr c,L_50B1		;50ab   ; a 0: a 32
	ld (ix+019h),020h		;50ad   ; 32 cuadros
L_50B1:
	cp 010h		;50b1   ; 16 o mas...
	jr nc,pared_cabeza		;50b3
	bit 5,(ix+00dh)		;50b5   ; bit 5 de (ix+0xD): saltando en una cabina
	jr nz,salto_cabina_fin		;50b9   ; saltando dentro
	ld a,(hl)			;50bb   ; el tile
	cp 010h		;50bc   ; pared?
	ret nz			;50be
para_en_pared:		; Se para y se corre un pixel hacia atras
	ld a,(ix+007h)		;50bf   ; sin izquierda ni derecha
	and 003h		;50c2
	ld (ix+007h),a		;50c4
	ld c,0ffh		;50c7   ; un pixel a la izquierda...
	ld a,(0c08dh)		;50c9
	and 004h		;50cc
	jp z,corre_x		;50ce
	ld c,001h		;50d1   ; ...o a la derecha
	jp corre_x		;50d3
salto_cabina_fin:		; Fin del salto en la cabina
	ld a,(hl)			;50d6   ; el tile
	cp 010h		;50d7   ; pared: sigue
	ret z			;50d9
	ld a,(ix+007h)		;50da   ; quieto
	and 003h		;50dd
	ld (ix+007h),a		;50df
	res 5,(ix+00dh)		;50e2   ; sin salto
	jp al_centro_mira		;50e6
pared_cabeza:		; La cabeza contra la pared
	ld a,(hl)			;50e9   ; el tile
	cp 010h		;50ea   ; pared?
	jr nz,sin_pared		;50ec
	set 5,(ix+00dh)		;50ee   ; salto en la cabina
	jr cabina_techo		;50f2
sin_pared:		; Sin pared
	res 5,(ix+00dh)		;50f4
cabina_techo:		; 0x40: dentro de la cabina
	cp 040h		;50f8   ; dentro de la cabina?
	jr nz,fuera_cabina		;50fa
	set 6,(ix+010h)		;50fc   ; dentro
	ret			;5100
fuera_cabina:		; Fuera de la cabina
	res 6,(ix+010h)		;5101   ; fuera
	ret			;5105
en_cabina:		; Ya en la cabina: sale si no hay nada delante
	ld a,c			;5106   ; lo que tiene delante
	cp 040h		;5107   ; la cabina: nada
	ret z			;5109
	and a			;510a   ; aire
	jr nz,cabina_pared		;510b
	call planta_ascensor		;510d   ; la planta del ascensor
	call al_centro_mira		;5110
	res 6,(ix+010h)		;5113   ; fuera
	ret			;5117
cabina_pared:		; Pared delante
	ld hl,0c063h		;5118   ; los tiles de 0xC063
	ld a,(0c08dh)		;511b   ; hacia la derecha?
	and 008h		;511e
	jr z,L_5124		;5120
	inc hl			;5122
	inc hl			;5123
L_5124:
	jp para_en_pared		;5124
cabina_anda:		; En la cabina: se mueve con ella o sale
	set 6,(ix+010h)		;5127   ; dentro
	ld a,(ix+007h)		;512b   ; quieto: nada
	and a			;512e
	ret z			;512f
	ld hl,0c067h		;5130   ; el tile de los pies
	call tile_lado		;5133   ; el tile de los pies
	and a			;5136
	jr nz,cabina_fuera		;5137   ; algo: fuera de la cabina
	ld hl,0c06bh		;5139   ; los dos de delante
	ld b,002h		;513c   ; dos tiles
	call tiles_columna		;513e
	ld a,c			;5141   ; nada delante
	and a			;5142
	ret z			;5143
	res 6,(ix+010h)		;5144   ; sale
cabina_sigue:		; El agente en la cabina: la vista se corre con el ascensor
	ld a,(ix+018h)		;5148
	and 07fh		;514b
	dec a			;514d
	jr nz,enemigo_cabina		;514e
	ld a,(0c055h)		;5150   ; redibujar
	or 001h		;5153
	ld (0c055h),a		;5155
	ld a,(0c08ch)		;5158   ; hacia donde se mueve el ascensor
	xor 003h		;515b
	ld c,a			;515d
	ld (0c098h),a		;515e   ; 0xC098: cuantas plantas baja la vista
	ld a,(0c030h)		;5161   ; la vista
	add a,c			;5164
	cp 0bbh		;5165   ; al fondo
	jr c,al_centro_tile		;5167
	sub 0bbh		;5169
	ld c,a			;516b
	ld a,c			;516c
	jr L_5174		;516d
enemigo_cabina:		; El enemigo se mueve con la cabina
	ld a,(0c08ch)		;516f
	xor 003h		;5172
L_5174:
	add a,a			;5174   ; las plantas por 8 pixeles
	add a,a			;5175
	add a,a			;5176
	ld c,a			;5177
	ld a,(iy+000h)		;5178   ; su Y
	add a,c			;517b   ; mas lo que se mueve
	cp 08ah		;517c   ; fuera de la vista: desaparece
	jr nc,enemigo_fuera		;517e   ; por debajo de la vista
	cp 001h		;5180
	jr c,enemigo_fuera		;5182   ; por encima
	ld (iy+000h),a		;5184   ; la nueva Y
	ld a,(iy+004h)		;5187
	add a,c			;518a   ; el segundo sprite
	ld (iy+004h),a		;518b
	jr al_centro_tile		;518e   ; al centro del tile
cabina_fuera:		; Fuera de la cabina
	and 040h		;5190   ; en el ascensor
	ret nz			;5192
	res 6,(ix+010h)		;5193   ; fuera de la cabina
al_centro_tile:		; La X al centro del tile hacia donde mira
	ld c,008h		;5197   ; 8 a la derecha
	bit 2,(ix+006h)		;5199
	jr z,L_51A1		;519d
	ld c,0f8h		;519f   ; o a la izquierda
L_51A1:
	ld a,(iy+001h)		;51a1   ; la X
	add a,c			;51a4
	inc a			;51a5   ; mas 1...
	and 0fch		;51a6   ; ...al multiplo de 4
	ld (iy+001h),a		;51a8   ; los dos sprites
	ld (iy+005h),a		;51ab
	ld (ix+002h),000h		;51ae   ; sin decimales
	call lee_suelo		;51b2   ; lo que pisa
	ld a,(ix+007h)		;51b5   ; sin izquierda ni derecha
	and 003h		;51b8
	ld (ix+007h),a		;51ba
	res 4,(ix+010h)		;51bd   ; sin espera
	ret			;51c1
enemigo_fuera:		; Desaparece
	call borra_actor		;51c2   ; desaparece
	ret			;51c5
tile_lado:		; A = el tile de HL o el de dos mas alla segun hacia donde va (0xC08D bit 3)
	ld a,(0c08dh)		;51c6
	and 008h		;51c9
	jr z,L_51CF		;51cb
	inc hl			;51cd
	inc hl			;51ce
L_51CF:
	ld a,(hl)			;51cf
	ret			;51d0
tiles_columna:		; C = OR de B tiles de la columna (cada 4 bytes); 0xC08C el primero con bits 0-2
	sub a			;51d1   ; 0xC08C a cero
	ld (0c08ch),a		;51d2
	call tile_lado		;51d5   ; HL segun el lado
	ld c,000h		;51d8   ; C = 0
tiles_sigue:		; Uno mas
	ld a,(hl)			;51da   ; el tile
	push af			;51db
	and 007h		;51dc   ; bits 0-2
	jr z,tiles_suma		;51de
	ld a,(0c08ch)		;51e0   ; ya apuntado?
	and a			;51e3
	jr nz,tiles_suma		;51e4
	ld a,b			;51e6   ; el primero con algo
	ld (0c08ch),a		;51e7
tiles_suma:		; Lo junta
	pop af			;51ea
	or c			;51eb   ; junta los bits
	ld c,a			;51ec
	inc hl			;51ed   ; 4 bytes mas: la fila de abajo
	inc hl			;51ee
	inc hl			;51ef
	inc hl			;51f0
	djnz tiles_sigue		;51f1   ; las B filas
	ret			;51f3
planta_ascensor:		; L = la planta del ascensor y 0xC098 lo que hay que correr la vista
	ld e,0ffh		;51f4
	ld a,(iy+000h)		;51f6   ; la altura del sprite: tres casos
	cp 04dh		;51f9
	jr nc,planta_mira		;51fb
	dec e			;51fd
	cp 045h		;51fe
	jr nc,planta_mira		;5200
	dec e			;5202
planta_mira:		; Mira la cabina
	push de			;5203
	ld hl,0c067h		;5204   ; los tres tiles de la cabeza
	ld b,003h		;5207
	call tiles_columna		;5209
	pop de			;520c
	ld a,(0c08ch)		;520d
	and a			;5210
	jr z,planta_redibuja		;5211
	dec a			;5213   ; la cabina, segun donde esta
	xor 003h		;5214
	add a,e			;5216
	ld (0c098h),a		;5217
	ld a,c			;521a
	and 003h		;521b
	cp 003h		;521d
	jr nz,planta_redibuja		;521f
	ld a,(ix+007h)		;5221
	and 003h		;5224
	ld (ix+007h),a		;5226
planta_redibuja:		; Redibuja
	ld a,(0c055h)		;5229   ; redibujar
	or 001h		;522c
	ld (0c055h),a		;522e
	ld a,(ix+00fh)		;5231
	and 0f8h		;5234
	add a,008h		;5236
	ld l,a			;5238
	ret			;5239
al_centro_mira:		; La X al centro hacia donde mira
	ld c,0f8h		;523a
	ld a,(0c08dh)		;523c
	and 004h		;523f
	jr nz,corre_x		;5241
	ld c,008h		;5243
corre_x:		; La X mas C, al multiplo de 4, y lee el suelo
	ld a,(iy+001h)		;5245
	add a,c			;5248
	inc a			;5249
	and 0fch		;524a
	ld (iy+001h),a		;524c
	ld (iy+005h),a		;524f
	ld (ix+002h),000h		;5252
	call lee_suelo		;5256   ; lo que pisa
	ret			;5259
espera_ascensores:		; La espera (ix+1) de los 11 ascensores = L
	ld c,l			;525a
	ld hl,0c261h		;525b
	ld b,00bh		;525e
	ld de,0000dh		;5260   ; 13 bytes por ascensor
L_5263:
	ld (hl),c			;5263
	add hl,de			;5264
	djnz L_5263		;5265
	ret			;5267

; ----------------------------------------------------------------------
; =====  Dibujo del edificio  =====
; ----------------------------------------------------------------------
redibuja:		; Si hace falta, pinta la vista en la otra tabla de nombres: edificio, sotano, ascensores, puertas y lamparas
	ld hl,0c055h		;5268   ; nada que redibujar
	bit 0,(hl)		;526b
	ret z			;526d
	di			;526e   ; sin interrupciones mientras se escribe en la VRAM
	ld a,(0c001h)		;526f   ; la primera vez, la tabla 0x3800
	and a			;5272
	jr nz,L_527A		;5273
	ld a,038h		;5275
	ld (0c001h),a		;5277
L_527A:
	call pinta_edificio		;527a   ; las filas del edificio
	call pinta_sotano		;527d   ; el sotano
	call pinta_ascensores		;5280   ; los ascensores
	call pinta_puertas_abiertas		;5283   ; las puertas abiertas
	call pinta_rojas		;5286   ; las puertas rojas
	call pinta_lamparas_rotas		;5289   ; las lamparas rotas
	call pinta_tapado		;528c   ; lo que tapan las puertas
	ld a,080h		;528f   ; a cambiar de tabla en la interrupcion
	ld (0c055h),a		;5291
	ei			;5294   ; interrupciones otra vez
	ret			;5295
pinta_puertas_abiertas:		; Las puertas que estan abriendose (bit 7 de (ix+0xD)) de los actores 7-11
	ld ix,0c164h		;5296
	ld de,0001ch		;529a   ; 28 bytes por actor
	ld b,005h		;529d
L_529F:
	ld a,(ix+018h)		;529f
	and a			;52a2
	jr z,pinta_sigue		;52a3
	bit 7,(ix+00dh)		;52a5   ; pide pintarse?
	jr z,pinta_sigue		;52a9
	res 7,(ix+00dh)		;52ab   ; ya se pinta
	push de			;52af
	push bc			;52b0
	ld b,002h		;52b1   ; dos filas
	call pinta_trozo		;52b3
	pop bc			;52b6
	pop de			;52b7
pinta_sigue:		; Siguiente actor
	add ix,de		;52b8   ; IX al siguiente
	djnz L_529F		;52ba
	ret			;52bc
pinta_trozo:		; B filas de dos tiles de (ix+0x16) en (ix+0x14), sin pasar del final de la vista
	ld d,(ix+017h)		;52bd
	ld e,(ix+016h)		;52c0
	ld h,(ix+015h)		;52c3
	ld l,(ix+014h)		;52c6
L_52C9:
	push bc			;52c9   ; la direccion
	ld a,l			;52ca
	out (0bfh),a		;52cb
	ld a,h			;52cd
	or 040h		;52ce
	out (0bfh),a		;52d0
	ex (sp),hl			;52d2   ; tiempo para el VDP
	ex (sp),hl			;52d3   ; tiempo para el VDP
	ld a,(de)			;52d4   ; el de la izquierda...
	out (0beh),a		;52d5   ; al VDP
	inc de			;52d7
	ld a,(de)			;52d8   ; ...y el de la derecha
	nop			;52d9
	out (0beh),a		;52da   ; al VDP
	inc de			;52dc
	ld bc,00020h		;52dd   ; la fila siguiente
	add hl,bc			;52e0
	push hl			;52e1
	push hl			;52e2
	ld a,(0c001h)		;52e3   ; el final de la vista
	ld b,a			;52e6
	ld c,000h		;52e7
	ld hl,002c0h		;52e9
	add hl,bc			;52ec
	ld b,h			;52ed
	ld c,l			;52ee
	pop hl			;52ef
	and a			;52f0
	sbc hl,bc		;52f1
	pop hl			;52f3
	pop bc			;52f4
	ret nc			;52f5
	djnz L_52C9		;52f6
	ret			;52f8
pinta_rojas:		; Las 3 puertas rojas de la lista (0xC073): enteras o cortadas por el borde de la vista
	ld ix,0c073h		;52f9
	ld b,003h		;52fd
L_52FF:
	push bc			;52ff   ; fila 0xFF: fin
	ld a,(ix+000h)		;5300
	inc a			;5303
	jr z,pinta_rojas_fin		;5304
	ld a,(0c030h)		;5306   ; la fila en la vista
	sub 00dh		;5309
	jp c,roja_siguiente		;530b
	ld c,a			;530e
	ld a,(ix+000h)		;530f
	sub c			;5312
	cp 00ch		;5313   ; fuera por arriba
	jr c,roja_siguiente		;5315
	cp 023h		;5317   ; fuera por abajo
	jr nc,roja_siguiente		;5319
	cp 00fh		;531b   ; cortada por arriba
	jr c,roja_arriba		;531d
	cp 020h		;531f   ; cortada por abajo
	jr nc,roja_abajo		;5321
	sub 00dh		;5323   ; entera: 4 filas
	ld c,000h		;5325
	ld b,004h		;5327
	jr roja_pinta		;5329
pinta_rojas_fin:		; Fin
	pop bc			;532b
	ret			;532c
roja_arriba:		; Cortada por arriba: las filas que se ven
	sub 00dh		;532d   ; la fila en la vista
	ld c,a			;532f
	ld a,002h		;5330   ; las filas que faltan arriba...
	sub c			;5332
	ld c,a			;5333
	ld a,004h		;5334
	sub c			;5336   ; ...y las que se ven
	ld b,a			;5337
	ld a,002h		;5338   ; desde la fila 2 de la tabla
	jr roja_pinta		;533a
pinta_rojas_sigue:		; Siguiente puerta
	jr L_52FF		;533c
roja_abajo:		; Cortada por abajo
	sub 00dh		;533e   ; la fila en la vista
	ld c,a			;5340
	ld a,016h		;5341   ; las filas que caben
	sub c			;5343
	ld b,a			;5344
	ld a,c			;5345   ; la fila
	ld c,000h		;5346   ; desde la primera fila de la puerta
roja_pinta:		; La direccion y los tiles (0x5398, segun lado y primera fila)
	ld l,a			;5348
	ld h,000h		;5349
	add hl,hl			;534b
	add hl,hl			;534c
	add hl,hl			;534d
	add hl,hl			;534e
	add hl,hl			;534f
	ld e,(ix+001h)		;5350   ; la columna
	ld a,(0c001h)		;5353   ; la tabla de nombres que se dibuja
	ld d,a			;5356
	add hl,de			;5357
	ld a,b			;5358   ; cuantas filas
	ld (0c08eh),a		;5359
	ex de,hl			;535c
	ld a,c			;535d
	add a,a			;535e
	ld c,a			;535f
	ld a,(ix+002h)		;5360   ; el lado: 8 bytes cada uno
	add a,a			;5363
	add a,a			;5364
	add a,a			;5365
	add a,c			;5366
	ld c,a			;5367
	ld b,000h		;5368
	ld hl,05398h		;536a
	add hl,bc			;536d
	ex de,hl			;536e
roja_fila:		; Dos tiles por fila
	ld a,l			;536f
	out (0bfh),a		;5370
	ld a,h			;5372
	or 040h		;5373
	out (0bfh),a		;5375
	ex (sp),hl			;5377   ; tiempo para el VDP
	ex (sp),hl			;5378   ; tiempo para el VDP
	ld a,(de)			;5379
	out (0beh),a		;537a   ; al VDP
	inc de			;537c
	ld a,(de)			;537d
	nop			;537e
	out (0beh),a		;537f   ; al VDP
	inc de			;5381
	ld bc,00020h		;5382
	add hl,bc			;5385
	ld a,(0c08eh)		;5386
	dec a			;5389
	ld (0c08eh),a		;538a
	jr nz,roja_fila		;538d
roja_siguiente:		; Siguiente
	ld de,00003h		;538f
	add ix,de		;5392   ; IX al siguiente
	pop bc			;5394
	djnz pinta_rojas_sigue		;5395
	ret			;5397

; ----------------------------------------------------------------------
; DATOS tiles_roja: Los tiles de la puerta roja: 4 filas de dos, para cada
;   lado
;   0x5398..0x53a8  (16 bytes)
DATA_tiles_roja:
	defb 0c7h,0c7h,0c8h,0c7h,0c7h,0c7h,0f6h,088h,0c7h,0c7h,0c7h,0d1h,0c7h,0c7h,088h,0fbh	; 5398  ................

; ======================================================================
; CODIGO 0x53a8..0x5415  (109 bytes)
; ======================================================================


pinta_sotano:		; Al fondo, el hueco del ascensor del sotano y su cable (tabla 0x5415)
	ld a,(0c030h)		;53a8   ; solo con la vista por debajo de 0xB4
	sub 0b4h		;53ab
	ret c			;53ad
	ld c,a			;53ae   ; tres bytes por paso
	add a,a			;53af
	add a,c			;53b0
	ld c,a			;53b1
	ld b,000h		;53b2
	ld hl,05415h		;53b4
	add hl,bc			;53b7
	ld e,(hl)			;53b8
	inc hl			;53b9
	ld d,(hl)			;53ba
	inc hl			;53bb
	ld b,(hl)			;53bc
	ld a,(0c001h)		;53bd   ; la tabla de nombres que se dibuja
	ld h,a			;53c0
	ld l,000h		;53c1
	add hl,de			;53c3
	ex de,hl			;53c4
	push de			;53c5
	ld a,(0c048h)		;53c6   ; la columna del ascensor del sotano (0x542D)
	ld e,a			;53c9
	ld d,000h		;53ca
	ld hl,0542dh		;53cc
	add hl,de			;53cf
	ld l,(hl)			;53d0
	ld h,000h		;53d1
	pop de			;53d3
	add hl,de			;53d4
	ld a,l			;53d5
	out (0bfh),a		;53d6
	ld a,h			;53d8
	or 040h		;53d9
	out (0bfh),a		;53db
	ex (sp),hl			;53dd   ; tiempo para el VDP
	ex (sp),hl			;53de   ; tiempo para el VDP
	ld a,0ddh		;53df   ; los dos topes del hueco (0xDD)
	out (0beh),a		;53e1   ; al VDP
	inc hl			;53e3
	inc hl			;53e4
	inc hl			;53e5
	inc hl			;53e6
	ld a,l			;53e7
	out (0bfh),a		;53e8
	ld a,h			;53ea
	or 040h		;53eb
	out (0bfh),a		;53ed
	ex (sp),hl			;53ef   ; tiempo para el VDP
	ex (sp),hl			;53f0   ; tiempo para el VDP
	ld a,0ddh		;53f1
	out (0beh),a		;53f3   ; al VDP
	dec hl			;53f5
	dec hl			;53f6
	dec hl			;53f7
	ld de,00020h		;53f8   ; y el cable (0x8C), tres tiles por fila
sotano_fila:		; Una fila del cable
	ld a,l			;53fb
	out (0bfh),a		;53fc
	ld a,h			;53fe
	or 040h		;53ff
	out (0bfh),a		;5401
	ex (sp),hl			;5403   ; tiempo para el VDP
	ex (sp),hl			;5404   ; tiempo para el VDP
	ld a,08ch		;5405
	out (0beh),a		;5407   ; al VDP
	ex (sp),hl			;5409   ; tiempo para el VDP
	ex (sp),hl			;540a   ; tiempo para el VDP
	out (0beh),a		;540b   ; al VDP
	ex (sp),hl			;540d   ; tiempo para el VDP
	ex (sp),hl			;540e   ; tiempo para el VDP
	out (0beh),a		;540f   ; al VDP
	add hl,de			;5411
	djnz sotano_fila		;5412
	ret			;5414

; ----------------------------------------------------------------------
; DATOS sotano_d: Para cada paso de la vista: direccion y filas del cable
;   0x5415..0x542d  (24 bytes)
DATA_sotano_d:
	defb 0a0h,002h,001h,080h,002h,002h,060h,002h,003h,040h,002h,004h,020h,002h,005h,000h	; 5415  ......`..@.. ...
	defb 002h,006h,0e0h,001h,006h,0c0h,001h,006h	; 5425  ........

; ----------------------------------------------------------------------
; DATOS sotano_columna: La columna del ascensor del sotano de cada uno de los
;   5
;   0x542d..0x5432  (5 bytes)
DATA_sotano_columna:
	defb 015h,011h,00dh,009h,005h	; 542d

; ======================================================================
; CODIGO 0x5432..0x5500  (206 bytes)
; ======================================================================


pinta_ascensores:		; Los ascensores que han cambiado: la cabina y el hueco, y el cable vacio (0x8D) pasa a ser cable (0x8C)
	ld ix,0c260h		;5432
	ld b,00bh		;5436
L_5438:
	push bc			;5438
	bit 4,(ix+003h)		;5439   ; bit 4: ha cambiado
	jr z,ascensor_hecho		;543d
	res 4,(ix+003h)		;543f
	ld a,(ix+008h)		;5443   ; sin filas: solo el cable
	and a			;5446
	jr z,ascensor_sin_cabina		;5447
	ld c,(ix+008h)		;5449   ; filas, direccion y tiles
	ld d,(ix+009h)		;544c
	ld e,(ix+00ah)		;544f
	ld h,(ix+00bh)		;5452
	ld l,(ix+00ch)		;5455
ascensor_fila:		; Tres tiles por fila
	ld a,c			;5458   ; sin filas
	and a			;5459
	jr z,cable_abajo		;545a
	ld a,e			;545c
	out (0bfh),a		;545d   ; la direccion de escritura
	ld a,d			;545f
	or 040h		;5460
	out (0bfh),a		;5462
	push bc			;5464
	ld c,0beh		;5465   ; al puerto 0xBE
	ld b,003h		;5467   ; 3 tiles
ascensor_tile:		; Uno
	outi		;5469   ; uno
	ld a,001h		;546b
	jp nz,ascensor_tile		;546d   ; los 3
	pop bc			;5470
	ld a,e			;5471   ; la fila siguiente
	add a,020h		;5472
	ld e,a			;5474
	ld a,d			;5475
	adc a,000h		;5476
	ld d,a			;5478
	dec c			;5479   ; una menos
	jp nz,ascensor_fila		;547a   ; todas
cable_abajo:		; Debajo de la cabina, el cable
	inc de			;547d   ; debajo
	ex de,hl			;547e
	ld de,00020h		;547f   ; 32 bytes por fila
cable_fila:		; Mientras sea 0x8D, se pone 0x8C
	ld a,l			;5482   ; la direccion de lectura
	out (0bfh),a		;5483
	ld a,h			;5485
	out (0bfh),a		;5486
	ex (sp),hl			;5488   ; tiempo para el VDP
	ex (sp),hl			;5489   ; tiempo para el VDP
	in a,(0beh)		;548a   ; el tile
	cp 08dh		;548c   ; cable vacio (0x8D)?
	jr nz,ascensor_hecho		;548e   ; no: se acabo
	ld a,l			;5490   ; escritura
	out (0bfh),a		;5491
	ld a,h			;5493
	or 040h		;5494
	out (0bfh),a		;5496
	ex (sp),hl			;5498   ; tiempo para el VDP
	ex (sp),hl			;5499   ; tiempo para el VDP
	ld a,08ch		;549a   ; cable con la cabina (0x8C)
	out (0beh),a		;549c   ; al VDP
	add hl,de			;549e   ; la fila de abajo
	jr cable_fila		;549f
pinta_ascensores_sigue:		; Siguiente
	jr L_5438		;54a1
ascensor_sin_cabina:		; Sin cabina a la vista: solo el cable
	ld d,(ix+009h)		;54a3   ; la direccion
	ld e,(ix+00ah)		;54a6
	ld a,d			;54a9
	and a			;54aa   ; sin direccion
	jr nz,cable_abajo		;54ab   ; el cable
ascensor_hecho:		; Ya pintado
	sub a			;54ad
	ld (ix+008h),a		;54ae
	ld (ix+009h),a		;54b1
	pop bc			;54b4
	ld de,0000dh		;54b5   ; 13 bytes por ascensor
	add ix,de		;54b8   ; IX al siguiente
	djnz pinta_ascensores_sigue		;54ba
	ret			;54bc
pinta_edificio:		; Las 20 filas de la vista: cada fila del edificio es un tipo (0x5500) de 32 tiles (0x71DF)
	ld de,03840h		;54bd   ; la fila 2 de la tabla
	ld a,(0c001h)		;54c0   ; la tabla de nombres que se dibuja
	and a			;54c3
	jr nz,L_54CB		;54c4
	ld a,038h		;54c6
	ld (0c001h),a		;54c8
L_54CB:
	ld d,a			;54cb
	ld a,e			;54cc
	out (0bfh),a		;54cd
	ld a,d			;54cf
	or 040h		;54d0
	out (0bfh),a		;54d2
	ld a,(0c030h)		;54d4   ; la fila del edificio: la vista menos 6
	sub 006h		;54d7
	ld c,a			;54d9
	ld a,014h		;54da   ; 20 filas
edificio_fila:		; Su tipo, por 32
	push bc			;54dc   ; guarda la cuenta
	ld b,000h		;54dd   ; BC = la fila del edificio
	ld hl,05500h		;54df   ; en la tabla de filas
	add hl,bc			;54e2
	ld l,(hl)			;54e3   ; su tipo
	ld h,000h		;54e4
	add hl,hl			;54e6   ; por 32
	add hl,hl			;54e7
	add hl,hl			;54e8
	add hl,hl			;54e9
	add hl,hl			;54ea
	ld bc,071dfh		;54eb   ; los tiles de 0x71DF
	add hl,bc			;54ee   ; en la tabla de tipos
	ld b,020h		;54ef   ; 32 tiles
	ld c,0beh		;54f1   ; al puerto 0xBE
edificio_tile:		; 32 tiles seguidos
	outi		;54f3   ; un tile
	nop			;54f5   ; tiempo para el VDP
	nop			;54f6
	jp nz,edificio_tile		;54f7   ; los 32
	pop bc			;54fa
	inc c			;54fb   ; la fila siguiente
	dec a			;54fc   ; una menos
	jr nz,edificio_fila		;54fd   ; las 20
	ret			;54ff

; ----------------------------------------------------------------------
; DATOS filas_edificio: El edificio: el tipo de cada una de sus 201 filas
;   (tiles en 0x71DF + 32 * tipo)
;   0x5500..0x55c9  (201 bytes)
DATA_filas_edificio:
	defb 000h,000h,000h,000h,000h,000h,000h,001h,002h,002h,002h,003h,004h,005h,006h,007h	; 5500  ................
	defb 008h,009h,008h,00ah,00bh,007h,008h,009h,008h,00ah,00ch,007h,008h,009h,008h,00ah	; 5510  ................
	defb 00dh,007h,008h,009h,008h,00ah,00eh,007h,008h,009h,008h,00ah,00fh,007h,008h,009h	; 5520  ................
	defb 008h,00ah,010h,007h,008h,009h,008h,00ah,011h,007h,008h,009h,008h,00ah,012h,007h	; 5530  ................
	defb 008h,009h,008h,00ah,013h,007h,008h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch	; 5540  ................
	defb 01dh,01eh,01fh,020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch	; 5550  ... !"#$%&'()*+,
	defb 02dh,02eh,02fh,030h,031h,032h,033h,034h,035h,036h,036h,036h,036h,037h,038h,039h	; 5560  -./0123456666789
	defb 039h,039h,039h,03ah,03bh,03ch,03ch,03ch,03ch,03dh,03eh,03fh,03fh,03fh,03fh,040h	; 5570  999:;<<<<=>????@
	defb 041h,042h,042h,042h,042h,043h,044h,045h,046h,047h,046h,048h,049h,04ah,04bh,04ch	; 5580  ABBBBCDEFGFHIJKL
	defb 04bh,04dh,04eh,04ah,04bh,04ch,04bh,04dh,04fh,050h,050h,050h,050h,051h,052h,053h	; 5590  KMNJKLKMOPPPPQRS
	defb 054h,055h,054h,056h,057h,058h,059h,05ah,059h,05bh,05ch,058h,059h,05ah,059h,05bh	; 55a0  TUTVWXYZY[\XYZY[
	defb 05dh,058h,059h,05ah,059h,05bh,05eh,058h,059h,05ah,059h,05bh,05fh,058h,059h,05ah	; 55b0  ]XYZY[^XYZY[_XYZ
	defb 059h,060h,061h,062h,062h,063h,064h,065h,066h	; 55c0  Y`abbcdef

; ======================================================================
; CODIGO 0x55c9..0x58b1  (744 bytes)
; ======================================================================


marcador_cifras:		; Los puntos del jugador 1, el record y los del jugador 2 en la fila de arriba
	ld de,0c00dh		;55c9
	ld l,024h		;55cc
	ld a,(0c001h)		;55ce   ; la tabla de nombres que se dibuja
	ld h,a			;55d1
	call cifras		;55d2
	ld de,0c00ah		;55d5
	ld l,02dh		;55d8
	ld a,(0c001h)		;55da   ; la tabla de nombres que se dibuja
	ld h,a			;55dd
	call cifras		;55de
	ld de,0c010h		;55e1
	ld l,036h		;55e4
	ld a,(0c001h)		;55e6   ; la tabla de nombres que se dibuja
	ld h,a			;55e9
	jp cifras		;55ea
cifras:		; Seis cifras BCD de DE hacia atras, con los ceros de la izquierda en blanco
	call vram_escribe		;55ed   ; la direccion de escritura
	ld b,003h		;55f0
	ld c,000h		;55f2
cifra_alta:		; La cifra alta del byte
	ld a,(de)			;55f4   ; el byte
	rrca			;55f5   ; la cifra alta
	rrca			;55f6
	rrca			;55f7
	rrca			;55f8
	and 00fh		;55f9
	jr nz,cifra		;55fb   ; no es cero
	ld a,c			;55fd   ; ya hubo una cifra?
	and a			;55fe
	jr nz,cero		;55ff
	ld a,020h		;5601   ; cero a la izquierda: un espacio
	jr cifra_baja		;5603
cero:		; Un cero
	sub a			;5605   ; un cero
cifra:		; La cifra
	add a,030h		;5606   ; en ASCII
	ld c,001h		;5608   ; C = 1: ya hay cifras
cifra_baja:		; La cifra baja
	out (0beh),a		;560a   ; al VDP
	ld a,(de)			;560c   ; la cifra baja
	and 00fh		;560d
	jr nz,cifra_b		;560f   ; no es cero
	ld a,c			;5611   ; ya hubo?
	and a			;5612
	jr nz,cero_bajo		;5613
	ld a,020h		;5615   ; espacio
	jr cifra_sigue		;5617
cero_bajo:		; Un cero
	sub a			;5619   ; cero
cifra_b:		; La cifra
	add a,030h		;561a   ; en ASCII
	ld c,001h		;561c   ; ya hay cifras
cifra_sigue:		; El byte siguiente
	out (0beh),a		;561e   ; al VDP
	dec de			;5620   ; el byte anterior
	djnz cifra_alta		;5621   ; los 3
	ret			;5623
pinta_lamparas_rotas:		; Las lamparas rotas de la lista (0xC07C) que se ven: un tile 0xDB en su sitio
	ld ix,0c07ch		;5624
	ld b,008h		;5628
	ld a,(0c030h)		;562a   ; la vista
	ld c,a			;562d
L_562E:
	ld a,(ix+000h)		;562e
	inc a			;5631
	ret z			;5632
	ld a,(ix+000h)		;5633
	sub c			;5636
	cp 002h		;5637
	jr c,lampara_siguiente		;5639
	cp 016h		;563b
	jr nc,lampara_siguiente		;563d
	ld l,a			;563f
	ld h,000h		;5640
	add hl,hl			;5642
	add hl,hl			;5643
	add hl,hl			;5644
	add hl,hl			;5645
	add hl,hl			;5646
	ld e,(ix+001h)		;5647
	ld a,(0c001h)		;564a   ; la tabla de nombres que se dibuja
	ld d,a			;564d
	add hl,de			;564e
	ld a,l			;564f
	out (0bfh),a		;5650
	ld a,h			;5652
	or 040h		;5653
	out (0bfh),a		;5655
	ex (sp),hl			;5657   ; tiempo para el VDP
	ex (sp),hl			;5658   ; tiempo para el VDP
	ld a,0dbh		;5659
	out (0beh),a		;565b   ; al VDP
lampara_siguiente:		; Siguiente
	inc ix		;565d
	inc ix		;565f
	djnz L_562E		;5661
	ret			;5663
pinta_tapado:		; Lo que tapan las puertas (bit 6 de (ix+0xD)) de los actores 7-11: 4 filas
	ld ix,0c164h		;5664
	ld de,0001ch		;5668   ; 28 bytes por actor
	ld b,005h		;566b
	ld a,(0c055h)		;566d
	and 001h		;5670
	ret z			;5672
L_5673:
	bit 6,(ix+00dh)		;5673   ; tapado?
	jr z,tapado_sigue		;5677
	res 6,(ix+00dh)		;5679   ; ya se pinta
	push de			;567d
	push bc			;567e
	ld b,004h		;567f   ; 4 filas
	call pinta_trozo		;5681   ; los tiles de la puerta
	pop bc			;5684
	pop de			;5685
tapado_sigue:		; Siguiente
	add ix,de		;5686   ; IX al siguiente
	djnz L_5673		;5688   ; los 5
	ret			;568a

; ----------------------------------------------------------------------
; =====  Titulo y demostraciones  =====
; ----------------------------------------------------------------------
titulo:		; El titulo hasta que se pulsa o acaba su animacion
	ld hl,0c005h		;568b   ; 0xC005: demostracion, bit 0
	set 0,(hl)		;568e   ; bit 0: redibujar
	res 7,(hl)		;5690
	di			;5692   ; sin interrupciones
	call anima_titulo		;5693   ; la animacion del titulo
	call fin_cuadro		;5696   ; espera al cuadro siguiente
	ld a,(0c04fh)		;5699
	and 0c0h		;569c   ; un boton?
	jr nz,titulo_texto		;569e
	ld a,(0c092h)		;56a0   ; o se acabo la animacion
	cp 003h		;56a3
	jr nz,titulo		;56a5
titulo_texto:		; La pantalla de los rotulos: logotipo, PUSH START, ORIGINAL GAME TAITO 1983, REPROGRAMMED SEGA 1985
	ld hl,0c005h		;56a7
	set 0,(hl)		;56aa   ; bit 0: redibujar
	res 7,(hl)		;56ac
	xor a			;56ae   ; el reloj a cero
	ld (0c049h),a		;56af
	ld (0c04ah),a		;56b2
	call pantalla_apagada		;56b5
	call pausa_larga		;56b8   ; una pausa
	ld hl,03800h		;56bb   ; la tabla de nombres a espacios
	ld bc,00800h		;56be
	ld a,020h		;56c1
	call llena_vram		;56c3
	ld hl,058b1h		;56c6   ; el logotipo, 7 filas
	ld de,03848h		;56c9
	ld bc,00010h		;56cc
	call copia_vram		;56cf
	ld hl,058c1h		;56d2
	ld de,03868h		;56d5
	ld bc,00010h		;56d8
	call copia_vram		;56db
	ld hl,058d1h		;56de
	ld de,03888h		;56e1
	ld bc,00010h		;56e4
	call copia_vram		;56e7
	ld hl,058e1h		;56ea
	ld de,038c7h		;56ed
	ld bc,00011h		;56f0
	call copia_vram		;56f3
	ld hl,058f2h		;56f6
	ld de,038e7h		;56f9
	ld bc,00011h		;56fc
	call copia_vram		;56ff
	ld hl,05903h		;5702
	ld de,03907h		;5705
	ld bc,00011h		;5708
	call copia_vram		;570b
	ld hl,05914h		;570e
	ld de,03927h		;5711
	ld bc,00013h		;5714
	call copia_vram		;5717
	ld hl,05927h		;571a   ; "PUSH 1PLAY START BUTTON"
	ld de,039c4h		;571d
	ld bc,00017h		;5720
	call copia_vram		;5723
	ld hl,0593eh		;5726   ; "OR"
	ld de,03a0fh		;5729
	ld bc,00002h		;572c
	call copia_vram		;572f
	ld hl,05927h		;5732   ; "PUSH 2PLAY START BUTTON"...
	ld de,03a44h		;5735
	ld bc,00017h		;5738
	call copia_vram		;573b
	ld hl,05977h		;573e   ; ...con el 2
	ld de,03a49h		;5741
	ld bc,00001h		;5744
	call copia_vram		;5747
	ld hl,05940h		;574a   ; "ORIGINAL GAME : (c) TAITO 1983"
	ld de,03a82h		;574d
	ld bc,0001bh		;5750
	call copia_vram		;5753
	ld hl,0595bh		;5756   ; "REPROGRAMMED GAME:(c) SEGA 1985"
	ld de,03aa2h		;5759
	ld bc,0001ch		;575c
	call copia_vram		;575f
	ei			;5762   ; interrupciones otra vez
	call pantalla_con_int		;5763
	ld a,091h		;5766   ; la musica del titulo (0x91)
	ld (0c2efh),a		;5768   ; pide el sonido
titulo_espera:		; Boton 2: dos jugadores; boton 1: uno; si no, al rato una demostracion
	call fin_cuadro		;576b   ; espera al cuadro siguiente
	ld a,(0c04fh)		;576e
	and 080h		;5771
	jr z,titulo_boton1		;5773
	ld a,003h		;5775   ; dos jugadores: el segundo con 3 vidas
	ld (0c013h),a		;5777
	ld a,002h		;577a
	jp jugadores		;577c
titulo_boton1:		; Un jugador
	ld a,(0c04fh)		;577f
	and 040h		;5782
	jr z,titulo_tiempo		;5784
	sub a			;5786
	jp jugadores		;5787
titulo_tiempo:		; A los 3 bloques y 255 cuadros, una demostracion
	ld a,(0c049h)		;578a   ; el reloj: 3 bloques...
	cp 003h		;578d
	jr c,titulo_espera		;578f
	ld a,(0c04ah)		;5791   ; ...y 255 cuadros
	cp 0ffh		;5794
	jr nz,titulo_espera		;5796
	ld hl,0c005h		;5798   ; la demostracion siguiente: 1, 2, 3, 1...
	ld a,(hl)			;579b   ; la demostracion anterior
	rra			;579c   ; (bits 1-2)
	inc a			;579d
	cp 004h		;579e   ; 1, 2, 3...
	jr c,L_57A4		;57a0
	ld a,001h		;57a2   ; ...y vuelta a 1
L_57A4:
	ld d,a			;57a4
	add a,a			;57a5   ; a los bits 1-2
	set 7,a		;57a6   ; bit 7: demostracion
	ld (hl),a			;57a8
	ld e,013h		;57a9   ; empieza en la vista 0x13...
	ld a,d			;57ab   ; cual?
	cp 001h		;57ac
	jr z,L_57B8		;57ae
	ld e,04fh		;57b0   ; ...0x4F...
	cp 002h		;57b2   ; la segunda
	jr z,L_57B8		;57b4
	ld e,097h		;57b6   ; ...o 0x97
L_57B8:
	ld a,e			;57b8
	ld (0c030h),a		;57b9
	ld a,002h		;57bc   ; en la ronda 3
	ld (0c02eh),a		;57be
	ld a,003h		;57c1   ; con 3 vidas
	ld (0c02fh),a		;57c3
	xor a			;57c6   ; en el edificio 0
	ld (0c031h),a		;57c7
	call calla_todo		;57ca   ; monta la partida como siempre
	di			;57cd   ; sin interrupciones
	call datos_edificio		;57ce
	call lamparas_enteras		;57d1
	call monta_ascensores		;57d4
	call pantalla_apagada		;57d7
	call pausa_larga		;57da   ; una pausa
	call graficos_partida		;57dd
	call marcador		;57e0
	call borra_actores		;57e3
	call mueve_ascensores		;57e6   ; los ascensores
	call dibuja_ascensores		;57e9   ; se pintan
	call puertas_en_vista		;57ec
	call lamparas_en_vista		;57ef
	call redibuja		;57f2   ; pinta lo que haya cambiado
	ld hl,0c055h		;57f5   ; cambiar de tabla
	set 7,(hl)		;57f8
	ld hl,0c053h		;57fa
	ld (hl),0ffh		;57fd
	ei			;57ff   ; interrupciones otra vez
	call pantalla_con_int		;5800
	ld hl,0c004h		;5803   ; en juego
	res 7,(hl)		;5806
	ld hl,0c17ch		;5808
	ld (hl),001h		;580b
	ld a,081h		;580d   ; la musica de la partida
	ld (0c2efh),a		;580f   ; pide el sonido
demo_cuadro:		; Un cuadro de demostracion: el agente con su mando grabado
	call fin_cuadro		;5812   ; espera al cuadro siguiente
	ld a,(0c04fh)		;5815   ; un boton: a jugar
	and 0c0h		;5818
	jp nz,demo_boton		;581a
	ld ix,0c164h		;581d   ; el agente
	call mando_grabado		;5821   ; su mando grabado
	call saca_enemigos		;5824   ; enemigos
	ld b,00dh		;5827
	ld ix,0c0a0h		;5829
	ld iy,0c20ch		;582d   ; los 13 actores como en la partida
demo_actor:		; Un actor
	push bc			;5831   ; guarda la cuenta
	ld a,(ix+018h)		;5832   ; el estado
	and 07fh		;5835
	ld de,0015fh		;5837   ; la tabla de estados
	call lee_puntero		;583a
	ld de,demo_actor_hecho		;583d   ; la vuelta
	push de			;5840
	jp (hl)			;5841   ; al estado
demo_actor_hecho:		; Anima y mueve
	bit 7,(ix+018h)		;5842
	jr z,demo_actor_sigue		;5846
	call anima_actor		;5848   ; se anima
	call mueve_actor		;584b   ; se mueve
demo_actor_sigue:		; Siguiente
	pop bc			;584e
	ld a,b			;584f
	call siguiente_actor		;5850
	djnz demo_actor		;5853
	call baja_vista		;5855   ; la vista
	call mueve_ascensores		;5858   ; los ascensores
	ld a,(0c099h)		;585b   ; el agente ha muerto: fin de la demostracion
	and a			;585e
	jp nz,demo_fin		;585f
	call sigue_vista		;5862
	call dibuja_ascensores		;5865   ; se pintan
	call puertas_en_vista		;5868
	call lamparas_en_vista		;586b
	call redibuja		;586e   ; pinta lo que haya cambiado
	call espera_pausa		;5871
	jp demo_cuadro		;5874
jugadores:		; A = 0 un jugador o 2 dos: puntos a cero, 3 vidas, ronda 1, vista arriba
	ld (0c011h),a		;5877   ; 0xC011: 0 un jugador, 2 dos
	xor a			;587a
	ld (0c049h),a		;587b   ; el reloj a cero
	ld (0c04ah),a		;587e
	ld hl,0c005h		;5881
	ld (hl),000h		;5884   ; fuera de la demostracion
	ld hl,0c00bh		;5886   ; dos instrucciones sobrantes: HL y BC se cargan otra vez enseguida
	ld bc,00006h		;5889   ; (sobra: se vuelve a cargar)
	ld hl,0c00bh		;588c   ; los puntos de los dos jugadores...
	ld de,0c00ch		;588f
	ld (hl),000h		;5892   ; ...a cero
	ld bc,00005h		;5894
	ldir		;5897   ; 6 bytes
	call calla_todo		;5899
	ld a,003h		;589c   ; 3 vidas
	ld (0c02fh),a		;589e
	sub a			;58a1
	ld (0c02eh),a		;58a2   ; la ronda 1
	ld (0c012h),a		;58a5   ; y la del otro jugador
	ld a,00dh		;58a8
	ld (0c030h),a		;58aa   ; la vista arriba
	ld (0c014h),a		;58ad   ; y la del otro
	ret			;58b0

; ----------------------------------------------------------------------
; DATOS logotipo: Los tiles del logotipo ELEVATOR ACTION (7 filas)
;   0x58b1..0x5927  (118 bytes)
DATA_logotipo:
	defb 060h,061h,062h,063h,060h,061h,060h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch	; 58b1  `abc`a`defghijkl
	defb 06dh,06eh,06fh,070h,06dh,06eh,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah	; 58c1  mnopmnqrstuvwxyz
	defb 07bh,07ch,07dh,07eh,07bh,07ch,07fh,080h,081h,082h,083h,084h,085h,086h,087h,088h	; 58d1  {|}~{|..........
	defb 089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h,093h,094h,095h,096h,097h,098h	; 58e1  ................
	defb 099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h,0a8h	; 58f1  ................
	defb 0a9h,0aah,0abh,0ach,0adh,0aeh,0afh,0b0h,0b1h,0a1h,0b2h,0a3h,0a4h,0b3h,0b4h,0b5h	; 5901  ................
	defb 0a8h,0b6h,0aah,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh,0c0h,0c1h,0c2h,0c3h	; 5911  ................
	defb 0c4h,0c5h,0c6h,0aah,054h,04dh	; 5921

; ----------------------------------------------------------------------
; DATOS texto_push: "PUSH 1PLAY START BUTTON"
;   0x5927..0x593e  (23 bytes)
DATA_texto_push:
	defb 050h,055h,053h,048h,020h,031h,050h,04ch,041h,059h,020h,053h,054h,041h,052h,054h	; 5927  PUSH 1PLAY START
	defb 020h,042h,055h,054h,054h,04fh,04eh	; 5937

; ----------------------------------------------------------------------
; DATOS texto_or: "OR"
;   0x593e..0x5940  (2 bytes)
DATA_texto_or:
	defb 04fh,052h	; 593e

; ----------------------------------------------------------------------
; DATOS texto_taito: "ORIGINAL GAME :(c) TAITO 1983" (0x0F es la (c))
;   0x5940..0x595b  (27 bytes)
DATA_texto_taito:
	defb 04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,047h,041h,04dh,045h,020h,03ah,00fh	; 5940  ORIGINAL GAME :.
	defb 020h,054h,041h,049h,054h,04fh,020h,031h,039h,038h,033h	; 5950   TAITO 1983

; ----------------------------------------------------------------------
; DATOS texto_sega: "REPROGRAMMED GAME:(c)SEGA 1985"
;   0x595b..0x5977  (28 bytes)
DATA_texto_sega:
	defb 052h,045h,050h,052h,04fh,047h,052h,041h,04dh,04dh,045h,044h,020h,047h,041h,04dh	; 595b  REPROGRAMMED GAM
	defb 045h,03ah,00fh,053h,045h,047h,041h,020h,031h,039h,038h,035h	; 596b  E:.SEGA 1985

; ----------------------------------------------------------------------
; DATOS texto_2: "2" para la segunda linea de PUSH
;   0x5977..0x5978  (1 bytes)
DATA_texto_2:
	defb 032h	; 5977

; ======================================================================
; CODIGO 0x5978..0x59f5  (125 bytes)
; ======================================================================


demo_fin:		; Fin de la demostracion: al titulo
	call pausa_larga		;5978   ; una pausa
	call pausa_larga		;597b   ; una pausa
	di			;597e   ; sin interrupciones
	ld hl,0c004h		;597f
	set 7,(hl)		;5982
	ld hl,0c012h		;5984
	ld de,0c013h		;5987
	ld (hl),000h		;598a
	ld bc,0024dh		;598c
	ldir		;598f
	call calla_todo		;5991
	call pantalla_titulo		;5994
	call pantalla_con_int		;5997
	jp titulo		;599a
demo_boton:		; Se pulsa durante la demostracion: a la pantalla de los rotulos
	di			;599d   ; sin interrupciones
	ld hl,0c004h		;599e   ; fuera de la partida
	set 7,(hl)		;59a1
	ld hl,0c012h		;59a3   ; 0xC012-0xC25F a cero
	ld de,0c013h		;59a6
	ld (hl),000h		;59a9
	ld bc,0024dh		;59ab
	ldir		;59ae
	call calla_todo		;59b0   ; sin sonido
	call pantalla_titulo		;59b3   ; la pantalla del titulo
	call pantalla_con_int		;59b6   ; encendida
	jp titulo_texto		;59b9   ; a los rotulos
mando_grabado:		; El mando del agente en la demostracion: pares (mando, cuadros) de 0x59F5
	ld a,(ix+01bh)		;59bc
	ld b,a			;59bf
	dec a			;59c0
	ld (ix+01bh),a		;59c1
	ld a,(0c09ah)		;59c4   ; 0xC09A: el paso
	and 07fh		;59c7
	add a,a			;59c9
	ld l,a			;59ca
	ld h,000h		;59cb
	ld de,059f5h		;59cd
	add hl,de			;59d0
	ld a,(0c005h)		;59d1   ; 64 bytes por demostracion
	dec a			;59d4
	rra			;59d5
	and 003h		;59d6
	add a,a			;59d8
	add a,a			;59d9
	add a,a			;59da
	add a,a			;59db
	add a,a			;59dc
	add a,a			;59dd
	ld e,a			;59de
	ld d,000h		;59df
	add hl,de			;59e1
	ld a,(hl)			;59e2
	ld (0c04fh),a		;59e3   ; el mando
	ld a,b			;59e6   ; aun dura?
	and a			;59e7
	ret nz			;59e8
	inc hl			;59e9
	inc hl			;59ea
	inc hl			;59eb
	ld a,(hl)			;59ec   ; los cuadros del paso siguiente
	ld (ix+01bh),a		;59ed
	ld hl,0c09ah		;59f0
	inc (hl)			;59f3
	ret			;59f4

; ----------------------------------------------------------------------
; DATOS demos: Los mandos grabados de las tres demostraciones: pares (mando,
;   cuadros), 64 bytes cada una
;   0x59f5..0x5ab5  (192 bytes)
DATA_demos:
	defb 000h,004h,004h,050h,000h,008h,008h,010h,028h,004h,000h,030h,008h,010h,010h,008h	; 59f5  ...P....(..0....
	defb 002h,018h,011h,010h,005h,004h,002h,020h,001h,018h,002h,018h,024h,010h,008h,030h	; 5a05  ....... ....$..0
	defb 012h,020h,000h,004h,010h,004h,000h,008h,004h,040h,000h,050h,010h,004h,008h,010h	; 5a15  . .......@.P....
	defb 028h,020h,000h,030h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; 5a25  ( .0............
	defb 000h,002h,004h,0b0h,002h,010h,000h,030h,008h,002h,028h,008h,001h,0b0h,002h,008h	; 5a35  .......0..(.....
	defb 005h,060h,000h,050h,008h,010h,002h,008h,010h,008h,000h,008h,010h,008h,001h,008h	; 5a45  .`.P............
	defb 008h,030h,018h,008h,008h,010h,002h,008h,010h,008h,028h,008h,008h,030h,004h,030h	; 5a55  .0........(..0.0
	defb 014h,030h,000h,008h,008h,060h,018h,008h,008h,030h,000h,001h,000h,001h,000h,001h	; 5a65  .0...`...0......
	defb 000h,010h,004h,010h,002h,030h,012h,004h,002h,004h,012h,008h,008h,010h,002h,020h	; 5a75  .....0......... 
	defb 010h,004h,004h,008h,010h,008h,000h,010h,010h,008h,008h,004h,028h,030h,000h,030h	; 5a85  ............(0.0
	defb 004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 5a95  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 5aa5  ................

; ======================================================================
; CODIGO 0x5ab5..0x5b46  (145 bytes)
; ======================================================================


anima_titulo:		; Primera vez: carga el logotipo grande; luego hace correr sus colores 24 pasos
	ld hl,0c092h		;5ab5   ; 0xC092: el estado del titulo
	ld a,(hl)			;5ab8
	rrca			;5ab9   ; bit 0: ya cargado?
	jr nc,L_5AC0		;5aba
	rrca			;5abc   ; bit 1: acabado?
	jr nc,titulo_colores		;5abd
	ret			;5abf
L_5AC0:
	di			;5ac0   ; carga el dibujo del titulo
	set 0,(hl)		;5ac1   ; bit 0: redibujar
	sub a			;5ac3   ; 0xC095: la cuenta
	ld (0c095h),a		;5ac4
	ld hl,05b8eh		;5ac7   ; los patrones del logotipo
	ld bc,000c0h		;5aca   ; 24 tiles
	ld de,00e40h		;5acd   ; al tile 0xC8
	call copia_vram		;5ad0
	ld hl,05b46h		;5ad3   ; y lo pone en la tabla de nombres
	ld de,0392ch		;5ad6   ; la fila 9, columna 12
	ld bc,00308h		;5ad9   ; 3 filas de 8
	call copia_bloque		;5adc
	ei			;5adf   ; interrupciones otra vez
	ret			;5ae0
titulo_colores:		; Un paso: tres filas de colores (0x5B5E) en la tabla de colores
	ld hl,0c095h		;5ae1
	dec (hl)			;5ae4
	jr nz,titulo_paso		;5ae5
	ld hl,0c092h		;5ae7   ; fin de la animacion
	set 1,(hl)		;5aea
titulo_paso:		; 24 pasos
	ld hl,0c093h		;5aec
	ld a,(hl)			;5aef   ; el paso de los colores
	inc (hl)			;5af0   ; el siguiente
	cp 018h		;5af1   ; a los 24...
	jr nz,titulo_tercio		;5af3
	ld (hl),000h		;5af5   ; ...vuelta a 0
titulo_tercio:		; Las tres franjas
	ld h,000h		;5af7   ; el paso
	ld l,a			;5af9
	ld de,05b5eh		;5afa   ; en la tabla de colores del titulo
	add hl,de			;5afd
	ld de,02e40h		;5afe   ; la primera franja
	call colores_fila		;5b01
	ld de,00008h		;5b04   ; 8 bytes mas
	add hl,de			;5b07
	ld de,02e80h		;5b08   ; la segunda
	call colores_fila		;5b0b
	ld de,00008h		;5b0e
	add hl,de			;5b11
	ld de,02ec0h		;5b12   ; la tercera
colores_fila:		; Ocho filas de 8 bytes de colores
	ex de,hl			;5b15   ; DE con HL
	call vram_escribe		;5b16   ; la direccion de escritura
	ld b,008h		;5b19   ; 8 filas
colores_fila_sigue:		; Una
	push bc			;5b1b
	ld bc,00008h		;5b1c   ; de 8 bytes
	call copia_corta		;5b1f
	pop bc			;5b22
	djnz colores_fila_sigue		;5b23   ; las 8
	ex de,hl			;5b25   ; HL otra vez
	ret			;5b26
copia_bloque:		; B filas de C bytes de HL a la VRAM en DE, 32 bytes por fila
	push bc			;5b27
	push de			;5b28
	push hl			;5b29
copia_bloque_fila:		; Una fila
	push bc			;5b2a
	ld b,000h		;5b2b   ; C bytes
	call copia_vram		;5b2d   ; copiados
	push de			;5b30
	ld de,00020h		;5b31   ; 32 bytes mas alla
	add hl,de			;5b34
	pop de			;5b35
	pop bc			;5b36
	ex de,hl			;5b37   ; la siguiente fila
	djnz copia_bloque_fila		;5b38   ; las B filas
	pop hl			;5b3a   ; recupera
	pop de			;5b3b
	pop bc			;5b3c
	ret			;5b3d
copia_corta:		; Copia BC bytes a la VRAM
	push de			;5b3e
	push bc			;5b3f
	call L_1B4F		;5b40   ; los copia
	pop bc			;5b43
	pop de			;5b44
	ret			;5b45

; ----------------------------------------------------------------------
; DATOS titulo_nombres: El logotipo grande del titulo: 3 filas de 8 tiles
;   (0xC8-0xDF)
;   0x5b46..0x5b5e  (24 bytes)

; ----------------------------------------------------------------------
; =====  Graficos  =====
; ----------------------------------------------------------------------
DATA_titulo_nombres:
	defb 0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h	; 5b46  ................
	defb 0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh	; 5b56  ........

; ----------------------------------------------------------------------
; DATOS titulo_ciclo: Los colores que corren por el logotipo del titulo, 24
;   pasos de ida y vuelta
;   0x5b5e..0x5b8e  (48 bytes)
DATA_titulo_ciclo:
	defb 040h,040h,040h,050h,050h,050h,070h,070h,070h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,070h	; 5b5e  @@@PPPppp......p
	defb 070h,070h,050h,050h,050h,040h,040h,040h,040h,040h,040h,050h,050h,050h,070h,070h	; 5b6e  ppPPP@@@@@@PPPpp
	defb 070h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,070h,070h,070h,050h,050h,050h,040h,040h,040h	; 5b7e  p......pppPPP@@@

; ----------------------------------------------------------------------
; DATOS titulo_patrones: Los patrones de los 24 tiles del logotipo (0xC0 bytes
;   a 0x0E40, el tile 0xC8)
;   0x5b8e..0x5c4e  (192 bytes)
DATA_titulo_patrones:
	defb 000h,00fh,03fh,07fh,078h,0f7h,0efh,0efh,000h,0feh,0feh,0feh,000h,0feh,0feh,0feh	; 5b8e  ..?.x...........
	defb 000h,00fh,03fh,07fh,078h,0f7h,0efh,0efh,000h,0f8h,0f8h,0f9h,001h,0fbh,0fbh,0fbh	; 5b9e  ..?.x...........
	defb 000h,03fh,0ffh,0ffh,0e0h,0dfh,0bfh,0bfh,000h,0f8h,0f8h,0f8h,000h,0f8h,0f8h,0f8h	; 5bae  .?..............
	defb 000h,006h,00fh,01fh,01fh,039h,036h,036h,01ch,022h,05dh,0d5h,0d9h,0d5h,0e2h,0fch	; 5bbe  .....966."].....
	defb 0efh,0efh,0efh,0f7h,078h,07fh,03fh,00fh,000h,0e0h,0f8h,0fch,03ch,0deh,0eeh,0eeh	; 5bce  ....x.?.....<...
	defb 0eeh,0efh,0efh,0efh,0e0h,0efh,0efh,0efh,003h,0f3h,0f3h,0f3h,003h,0f3h,0f3h,0f3h	; 5bde  ................
	defb 0b8h,0b7h,0b7h,0b7h,0b0h,0b7h,0b7h,0b7h,000h,0f8h,0f8h,0f8h,018h,0d8h,0d9h,0d9h	; 5bee  ................
	defb 076h,06fh,06fh,0efh,0d9h,0d9h,0d9h,0b0h,0e0h,060h,060h,070h,0b0h,0b0h,0b8h,0d8h	; 5bfe  voo......``p....
	defb 000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0eeh,0eeh,0eeh,0deh,03ch,0fch,0f8h,0e0h	; 5c0e  ............<...
	defb 0eeh,0efh,0efh,0f7h,078h,07fh,03fh,00fh,003h,0fbh,0fbh,0fbh,001h,0f9h,0f8h,0f8h	; 5c1e  ....x.?.........
	defb 0b8h,0bfh,0bfh,0dfh,0e0h,0ffh,0ffh,03fh,0d9h,0dbh,0dbh,0dbh,01fh,0feh,0feh,0feh	; 5c2e  .......?........
	defb 0b0h,0bfh,06fh,06fh,060h,0cfh,0cfh,0cfh,0d8h,0dch,0ech,0ech,00eh,0feh,0feh,0feh	; 5c3e  ..oo`...........

; ----------------------------------------------------------------------
; DATOS relleno_5C4E: Un 0x00 que nadie lee y relleno con 0xFF hasta 0x6000
;   0x5c4e..0x6000  (946 bytes)
DATA_relleno_5C4E:
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c4e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c5e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c6e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c7e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c8e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c9e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cbe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cce  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cde  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cee  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5cfe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d0e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d1e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d2e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d3e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d4e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d5e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d6e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d7e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d8e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d9e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dbe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dce  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dde  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dee  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dfe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e0e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e1e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e2e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e3e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e4e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e5e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e6e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e7e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e8e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5e9e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5eae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ebe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ece  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ede  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5eee  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5efe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f0e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f1e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f2e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f3e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f4e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f5e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f6e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f7e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f8e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f9e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fbe  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fce  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fde  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fee  ................
	defb 0ffh,0ffh	; 5ffe

; ----------------------------------------------------------------------
; DATOS pat_titulo: Patrones del titulo, comprimidos (2.048 bytes, el bit 7 de
;   cada cuenta dice si son literales)
;   0x6000..0x645c  (1116 bytes)
DATA_pat_titulo:
	defb 082h,0fch,0feh,004h,0ceh,084h,0fch,0feh,07ch,0feh,009h,0ceh,003h,0eeh,002h,0feh	; 6000  ........|.......
	defb 008h,0ceh,082h,07ch,0feh,002h,0ceh,002h,0c0h,084h,0fch,07eh,07ch,0feh,006h,0ceh	; 6010  ...|.......~|...
	defb 082h,038h,078h,006h,038h,082h,07ch,0feh,003h,0ceh,085h,00eh,00ch,01ch,07ch,0feh	; 6020  .8x.8.|.......|.
	defb 003h,0ceh,081h,00eh,002h,03ch,002h,00eh,002h,01eh,002h,03eh,002h,06eh,082h,07eh	; 6030  .....<.....>.n.~
	defb 0feh,004h,0c0h,085h,0fch,0feh,07ch,0feh,0c6h,002h,0c0h,083h,0fch,0feh,0ceh,002h	; 6040  ......|.........
	defb 0feh,003h,0ceh,081h,00eh,002h,01ch,082h,07ch,0feh,004h,0ceh,084h,07ch,0feh,07ch	; 6050  ........|....|.|
	defb 0feh,006h,0ceh,088h,038h,044h,0bah,0a2h,0bah,044h,038h,000h,005h,0ceh,083h,0feh	; 6060  ....8D...D8.....
	defb 0fch,000h,005h,0ceh,084h,0feh,07ch,000h,0feh,002h,0deh,002h,0ceh,002h,0c6h,081h	; 6070  ......|.........
	defb 000h,005h,0ceh,083h,0feh,07ch,000h,002h,00eh,003h,0ceh,083h,0feh,07ch,000h,005h	; 6080  .....|.......|..
	defb 0ceh,083h,0feh,07ch,000h,005h,038h,002h,0feh,086h,000h,018h,038h,030h,070h,060h	; 6090  ...|..8.....80p`
	defb 002h,0feh,081h,000h,003h,00eh,002h,0ceh,083h,0feh,07ch,000h,002h,0ceh,002h,0ffh	; 60a0  ..........|.....
	defb 003h,00eh,081h,000h,004h,00eh,084h,0ceh,0feh,07ch,000h,005h,0ceh,083h,0feh,07ch	; 60b0  .........|.....|
	defb 000h,002h,01ch,005h,038h,081h,000h,005h,0ceh,085h,0feh,07ch,000h,0feh,07eh,002h	; 60c0  ....8......|..~.
	defb 00eh,083h,0ceh,0feh,07ch,074h,000h,002h,07eh,007h,000h,002h,030h,00ah,000h,081h	; 60d0  ....|t..~...0...
	defb 07ch,005h,0ceh,083h,07ch,000h,078h,005h,038h,083h,07ch,000h,07ch,002h,0ceh,086h	; 60e0  |...|.x.8.|.|...
	defb 01ch,038h,070h,0feh,000h,07ch,002h,0ceh,081h,01ch,002h,0ceh,08dh,07ch,000h,00ch	; 60f0  .8p..|.......|..
	defb 01ch,03ch,06ch,0cch,0feh,00ch,000h,0fch,0c0h,0fch,002h,00eh,086h,0ceh,07ch,000h	; 6100  .<l...........|.
	defb 07ch,0c0h,0fch,003h,0ceh,086h,07ch,000h,0feh,0c6h,0ceh,01ch,003h,018h,082h,000h	; 6110  |.....|.........
	defb 07ch,002h,0ceh,081h,07ch,002h,0ceh,083h,07ch,000h,07ch,003h,0ceh,083h,07eh,00eh	; 6120  |...|...|.|...~.
	defb 07ch,002h,000h,002h,018h,002h,000h,002h,018h,031h,000h,082h,038h,07ch,002h,0e6h	; 6130  |........1..8|..
	defb 081h,0feh,002h,0e6h,082h,000h,0fch,002h,0e6h,081h,0fch,002h,0e6h,083h,0fch,000h	; 6140  ................
	defb 07ch,002h,0eeh,081h,0e0h,002h,0eeh,083h,07ch,000h,0fch,005h,0e6h,083h,0fch,000h	; 6150  |.......|.......
	defb 0feh,002h,0e0h,081h,0fch,002h,0e0h,083h,0feh,000h,0feh,002h,0e0h,081h,0fch,003h	; 6160  ................
	defb 0e0h,082h,000h,07ch,002h,0e6h,085h,0e0h,0eeh,0e6h,07ch,000h,003h,0e6h,081h,0feh	; 6170  ...|......|.....
	defb 003h,0e6h,081h,000h,007h,038h,081h,000h,004h,00eh,002h,0ceh,085h,07ch,000h,0e0h	; 6180  .....8.......|..
	defb 0e6h,0ech,002h,0f8h,083h,0ech,0e6h,000h,006h,0e0h,084h,0feh,000h,06ch,0feh,005h	; 6190  .............l..
	defb 0d6h,083h,000h,0fch,0feh,005h,0e6h,082h,000h,07ch,005h,0e6h,083h,07ch,000h,0fch	; 61a0  .........|...|..
	defb 003h,0e6h,081h,0fch,002h,0e0h,082h,000h,07ch,003h,0c6h,085h,0f6h,0ceh,07eh,000h	; 61b0  ........|.....~.
	defb 0fch,003h,0e6h,081h,0fch,002h,0e6h,089h,000h,07ch,0e6h,0e0h,07ch,006h,0e6h,07ch	; 61c0  .........|..|..|
	defb 000h,002h,0feh,005h,038h,081h,000h,006h,0e6h,082h,07ch,000h,004h,0c6h,084h,0eeh	; 61d0  ....8.....|.....
	defb 07ch,038h,000h,005h,0d6h,08bh,0feh,06ch,000h,0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h	; 61e0  |8.....l...|8|..
	defb 000h,002h,0c6h,082h,0feh,07ch,003h,038h,081h,000h,002h,0feh,083h,01ch,038h,070h	; 61f0  .....|.8......8p
	defb 002h,0feh,029h,000h,003h,07fh,081h,03eh,004h,01eh,004h,0feh,084h,07eh,03eh,01eh	; 6200  ..)....>.....~>.
	defb 00eh,003h,03fh,081h,01fh,004h,00fh,003h,0c0h,081h,080h,004h,000h,003h,07fh,081h	; 6210  ..?.............
	defb 03eh,004h,03ch,002h,003h,005h,007h,081h,00fh,002h,0c0h,005h,0e0h,081h,0f0h,003h	; 6220  >.<.............
	defb 0ffh,082h,0f7h,0e7h,003h,0c7h,003h,0feh,082h,0deh,0ceh,003h,0c6h,082h,00fh,01fh	; 6230  ................
	defb 003h,03fh,081h,07fh,002h,07eh,083h,0e0h,0f0h,0f8h,003h,03ch,002h,01eh,002h,0ffh	; 6240  .?...~.....<....
	defb 082h,0feh,07eh,004h,03ch,002h,0f0h,002h,078h,004h,03ch,003h,01eh,002h,01fh,003h	; 6250  ..~.<...x.<.....
	defb 01eh,081h,000h,002h,060h,002h,0e0h,002h,060h,081h,000h,008h,00fh,008h,000h,081h	; 6260  ....`...`.......
	defb 01eh,005h,00fh,002h,007h,081h,03ch,005h,078h,082h,0f8h,0f0h,003h,00eh,002h,01eh	; 6270  ......<.x.......
	defb 002h,01ch,081h,03fh,003h,070h,002h,078h,002h,038h,081h,0fch,008h,007h,008h,0c0h	; 6280  ...?.p.x.8......
	defb 008h,07eh,008h,01eh,003h,03ch,002h,03eh,003h,03fh,003h,03ch,085h,078h,070h,0f0h	; 6290  .~...<.>.?.<.xp.
	defb 0c0h,0e2h,004h,01eh,081h,03eh,003h,07fh,084h,00eh,01eh,03eh,07eh,004h,0feh,004h	; 62a0  .....>.....>~...
	defb 00fh,081h,01fh,003h,03fh,085h,007h,00fh,01fh,03fh,07fh,003h,0ffh,003h,007h,005h	; 62b0  ....?....?......
	defb 003h,003h,0f0h,005h,0e0h,002h,03fh,003h,078h,005h,0fch,003h,01eh,003h,03fh,003h	; 62c0  ......?.x.....?.
	defb 007h,002h,00fh,003h,01fh,004h,0c0h,081h,0e0h,003h,0f0h,003h,07eh,003h,03fh,082h	; 62d0  ............~.?.
	defb 01fh,00fh,003h,01eh,002h,03ch,084h,0fch,0f8h,0f0h,03dh,003h,03ch,081h,07eh,003h	; 62e0  .....<....=.<.~.
	defb 0ffh,081h,0f2h,004h,0f6h,002h,07eh,081h,03ch,006h,000h,002h,001h,003h,07eh,005h	; 62f0  ......~.<.....~.
	defb 0ffh,006h,000h,002h,080h,084h,000h,001h,007h,00fh,002h,01fh,002h,03fh,081h,07eh	; 6300  .............?.~
	defb 004h,0ffh,083h,0f1h,0e0h,0c0h,002h,01eh,002h,0deh,003h,0feh,081h,07eh,005h,03fh	; 6310  .............~.?
	defb 081h,03eh,002h,03ch,005h,0ffh,003h,07fh,005h,0feh,081h,03eh,002h,01eh,004h,03fh	; 6320  .>.<.......>...?
	defb 004h,00fh,004h,0f8h,004h,0e0h,084h,000h,001h,007h,00fh,002h,01fh,002h,03fh,081h	; 6330  ..............?.
	defb 07eh,003h,0e7h,003h,0c3h,085h,081h,000h,080h,0e0h,0f0h,002h,0f8h,002h,0fch,004h	; 6340  ~...............
	defb 0ffh,004h,03fh,003h,0c3h,081h,0e3h,002h,0e0h,002h,0f0h,004h,0ffh,004h,0fch,081h	; 6350  ..?.............
	defb 001h,003h,003h,003h,007h,081h,00fh,002h,0ffh,003h,0e7h,003h,0c3h,081h,080h,003h	; 6360  ................
	defb 0c0h,003h,0e0h,081h,0f0h,003h,07fh,005h,0ffh,081h,0c0h,003h,080h,004h,000h,081h	; 6370  ................
	defb 07eh,003h,03eh,004h,000h,004h,038h,004h,000h,008h,07fh,004h,00eh,004h,000h,008h	; 6380  ~.>...8.........
	defb 00fh,008h,0e0h,002h,07fh,086h,040h,060h,070h,078h,07ch,07eh,002h,081h,006h,000h	; 6390  ......@`px|~....
	defb 002h,0feh,086h,002h,006h,00eh,01eh,03eh,07eh,008h,03fh,081h,0f0h,002h,0f8h,081h	; 63a0  .......>~.?.....
	defb 078h,002h,07ch,082h,03ch,03eh,008h,0fch,002h,00fh,003h,01fh,002h,03fh,081h,03eh	; 63b0  x.|.<>.......?.>
	defb 003h,081h,004h,0ffh,081h,000h,002h,0f0h,003h,0f8h,002h,0fch,081h,07ch,004h,0ffh	; 63c0  .............|..
	defb 004h,07fh,004h,000h,003h,080h,081h,0c0h,004h,000h,003h,03eh,081h,07eh,010h,000h	; 63d0  ...........>.~..
	defb 002h,07fh,003h,07eh,003h,07ch,005h,000h,083h,018h,03ch,07eh,002h,0feh,003h,07eh	; 63e0  ...~.|....<~...~
	defb 004h,03eh,081h,01eh,002h,01fh,003h,00fh,082h,007h,07eh,002h,07ch,005h,0feh,008h	; 63f0  .>........~.|...
	defb 000h,081h,07eh,002h,03eh,005h,07fh,002h,03fh,002h,01fh,087h,00fh,007h,001h,000h	; 6400  ..~.>...?.......
	defb 0c0h,0e0h,0f0h,004h,0ffh,083h,07fh,07ch,0fch,002h,0f8h,083h,0f0h,0e0h,0c0h,005h	; 6410  .......|........
	defb 000h,004h,001h,004h,07fh,004h,0ffh,004h,000h,004h,0c0h,004h,00fh,004h,03fh,004h	; 6420  ..............?.
	defb 0e0h,004h,0f8h,088h,038h,039h,013h,017h,00fh,007h,001h,000h,007h,0ffh,089h,07eh	; 6430  ....89.........~
	defb 01ch,09ch,0c8h,0e8h,0f0h,0e0h,080h,000h,004h,03fh,004h,0ffh,002h,007h,002h,003h	; 6440  .........?......
	defb 081h,0c3h,003h,0c1h,07fh,000h,07fh,000h,07fh,000h,04bh,000h	; 6450  ..........K.

; ----------------------------------------------------------------------
; DATOS pat_partida: Patrones de la partida, comprimidos (2.048 bytes)
;   0x645c..0x69c0  (1380 bytes)
DATA_pat_partida:
	defb 082h,0fch,0feh,004h,0ceh,084h,0fch,0feh,07ch,0feh,009h,0ceh,003h,0eeh,002h,0feh	; 645c  ........|.......
	defb 008h,0ceh,082h,07ch,0feh,002h,0ceh,002h,0c0h,084h,0fch,07eh,07ch,0feh,006h,0ceh	; 646c  ...|.......~|...
	defb 082h,038h,078h,006h,038h,082h,07ch,0feh,003h,0ceh,085h,00eh,00ch,01ch,07ch,0feh	; 647c  .8x.8.|.......|.
	defb 003h,0ceh,081h,00eh,002h,03ch,002h,00eh,002h,01eh,002h,03eh,002h,06eh,082h,07eh	; 648c  .....<.....>.n.~
	defb 0feh,004h,0c0h,085h,0fch,0feh,07ch,0feh,0c6h,002h,0c0h,083h,0fch,0feh,0ceh,002h	; 649c  ......|.........
	defb 0feh,003h,0ceh,081h,00eh,002h,01ch,082h,07ch,0feh,004h,0ceh,084h,07ch,0feh,07ch	; 64ac  ........|....|.|
	defb 0feh,006h,0ceh,088h,038h,044h,0bah,0a2h,0bah,044h,038h,000h,005h,0ceh,083h,0feh	; 64bc  ....8D...D8.....
	defb 0fch,000h,005h,0ceh,084h,0feh,07ch,000h,0feh,002h,0deh,002h,0ceh,002h,0c6h,081h	; 64cc  ......|.........
	defb 000h,005h,0ceh,083h,0feh,07ch,000h,002h,00eh,003h,0ceh,083h,0feh,07ch,000h,005h	; 64dc  .....|.......|..
	defb 0ceh,083h,0feh,07ch,000h,005h,038h,002h,0feh,086h,000h,018h,038h,030h,070h,060h	; 64ec  ...|..8.....80p`
	defb 002h,0feh,081h,000h,003h,00eh,002h,0ceh,083h,0feh,07ch,000h,002h,0ceh,002h,0ffh	; 64fc  ..........|.....
	defb 003h,00eh,081h,000h,004h,00eh,084h,0ceh,0feh,07ch,000h,005h,0ceh,083h,0feh,07ch	; 650c  .........|.....|
	defb 000h,002h,01ch,005h,038h,081h,000h,005h,0ceh,085h,0feh,07ch,000h,0feh,07eh,002h	; 651c  ....8......|..~.
	defb 00eh,083h,0ceh,0feh,07ch,016h,000h,083h,001h,0c7h,07fh,003h,000h,085h,03fh,021h	; 652c  ....|.........?!
	defb 041h,081h,001h,003h,000h,085h,080h,0c0h,0e0h,0f0h,0f8h,002h,03fh,082h,078h,0f8h	; 653c  A...........?.x.
	defb 002h,033h,087h,0f0h,007h,0ffh,0f9h,07fh,080h,0c0h,002h,03fh,081h,080h,002h,0ffh	; 654c  .3.........?....
	defb 083h,0feh,001h,003h,002h,0fch,085h,001h,0f8h,0fch,01ch,01fh,002h,0cch,082h,00fh	; 655c  ................
	defb 0e0h,02bh,000h,002h,07eh,007h,000h,002h,030h,00ah,000h,081h,07ch,005h,0ceh,083h	; 656c  .+..~...0...|...
	defb 07ch,000h,078h,005h,038h,083h,07ch,000h,07ch,002h,0ceh,086h,01ch,038h,070h,0feh	; 657c  |.x.8.|.|....8p.
	defb 000h,07ch,002h,0ceh,081h,01ch,002h,0ceh,08dh,07ch,000h,00ch,01ch,03ch,06ch,0cch	; 658c  .|.......|...<l.
	defb 0feh,00ch,000h,0fch,0c0h,0fch,002h,00eh,086h,0ceh,07ch,000h,07ch,0c0h,0fch,003h	; 659c  ..........|.|...
	defb 0ceh,086h,07ch,000h,0feh,0c6h,0ceh,01ch,003h,018h,082h,000h,07ch,002h,0ceh,081h	; 65ac  ..|.........|...
	defb 07ch,002h,0ceh,083h,07ch,000h,07ch,003h,0ceh,083h,07eh,00eh,07ch,002h,000h,002h	; 65bc  |...|.|...~.|...
	defb 018h,002h,000h,002h,018h,031h,000h,082h,038h,07ch,002h,0e6h,081h,0feh,002h,0e6h	; 65cc  .....1..8|......
	defb 082h,000h,0fch,002h,0e6h,081h,0fch,002h,0e6h,083h,0fch,000h,07ch,002h,0eeh,081h	; 65dc  ............|...
	defb 0e0h,002h,0eeh,083h,07ch,000h,0fch,005h,0e6h,083h,0fch,000h,0feh,002h,0e0h,081h	; 65ec  ....|...........
	defb 0fch,002h,0e0h,083h,0feh,000h,0feh,002h,0e0h,081h,0fch,003h,0e0h,082h,000h,07ch	; 65fc  ...............|
	defb 002h,0e6h,085h,0e0h,0eeh,0e6h,07ch,000h,003h,0e6h,081h,0feh,003h,0e6h,081h,000h	; 660c  ......|.........
	defb 007h,038h,081h,000h,004h,00eh,002h,0ceh,085h,07ch,000h,0e0h,0e6h,0ech,002h,0f8h	; 661c  .8.......|......
	defb 083h,0ech,0e6h,000h,006h,0e0h,084h,0feh,000h,06ch,0feh,005h,0d6h,083h,000h,0fch	; 662c  .........l......
	defb 0feh,005h,0e6h,082h,000h,07ch,005h,0e6h,083h,07ch,000h,0fch,003h,0e6h,081h,0fch	; 663c  .....|...|......
	defb 002h,0e0h,082h,000h,07ch,003h,0c6h,085h,0f6h,0ceh,07eh,000h,0fch,003h,0e6h,081h	; 664c  ....|.....~.....
	defb 0fch,002h,0e6h,089h,000h,07ch,0e6h,0e0h,07ch,006h,0e6h,07ch,000h,002h,0feh,005h	; 665c  .....|..|..|....
	defb 038h,081h,000h,006h,0e6h,082h,07ch,000h,004h,0c6h,084h,0eeh,07ch,038h,000h,005h	; 666c  8.....|.....|8..
	defb 0d6h,08bh,0feh,06ch,000h,0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h,002h,0c6h,082h	; 667c  ...l...|8|......
	defb 0feh,07ch,003h,038h,081h,000h,002h,0feh,083h,01ch,038h,070h,002h,0feh,029h,000h	; 668c  .|.8......8p..).
	defb 082h,003h,001h,002h,000h,081h,001h,003h,000h,002h,0feh,002h,0dch,002h,0f8h,084h	; 669c  ................
	defb 0f0h,030h,060h,0e0h,002h,0c0h,002h,080h,002h,000h,002h,07fh,002h,03bh,002h,01fh	; 66ac  .0`..........;..
	defb 084h,00fh,00ch,0c0h,080h,002h,000h,081h,080h,003h,000h,082h,006h,007h,002h,003h	; 66bc  ................
	defb 002h,001h,003h,000h,081h,003h,004h,007h,002h,003h,002h,0feh,084h,0fch,0ech,0e8h	; 66cc  ................
	defb 0f8h,002h,0f0h,081h,001h,006h,003h,081h,001h,002h,0e0h,002h,0c0h,002h,080h,002h	; 66dc  ................
	defb 000h,002h,07fh,084h,03fh,037h,017h,01fh,002h,00fh,082h,000h,0c0h,004h,0e0h,002h	; 66ec  ....?7..........
	defb 0c0h,002h,007h,002h,003h,002h,001h,002h,000h,081h,080h,006h,0c0h,081h,080h,003h	; 66fc  ................
	defb 000h,082h,001h,003h,003h,000h,082h,07eh,0feh,002h,0dch,002h,0f8h,084h,0f0h,030h	; 670c  .......~.......0
	defb 060h,0e0h,002h,0c0h,002h,080h,002h,000h,082h,07eh,07fh,002h,03bh,002h,01fh,082h	; 671c  `........~..;...
	defb 00fh,00ch,003h,000h,082h,080h,0c0h,003h,000h,082h,006h,007h,002h,003h,002h,001h	; 672c  ................
	defb 003h,000h,081h,003h,003h,007h,002h,003h,081h,001h,002h,0feh,084h,0fch,0ech,0e8h	; 673c  ................
	defb 0f8h,002h,0f0h,002h,000h,081h,001h,004h,003h,081h,001h,002h,0e0h,002h,0c0h,002h	; 674c  ................
	defb 080h,002h,000h,002h,07fh,084h,03fh,037h,017h,01fh,002h,00fh,082h,000h,0c0h,003h	; 675c  ......?7........
	defb 0e0h,002h,0c0h,081h,080h,002h,007h,002h,003h,002h,001h,004h,000h,081h,080h,004h	; 676c  ................
	defb 0c0h,085h,080h,00eh,01eh,03eh,07eh,004h,0feh,004h,00fh,081h,01fh,003h,03fh,085h	; 677c  .....>~.......?.
	defb 007h,00fh,01fh,03fh,07fh,003h,0ffh,003h,007h,005h,003h,008h,000h,094h,001h,000h	; 678c  ...?............
	defb 007h,000h,01fh,000h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,001h,000h	; 679c  ................
	defb 007h,000h,004h,00fh,084h,0ffh,000h,0ffh,000h,004h,0ffh,010h,00fh,084h,010h,020h	; 67ac  ............... 
	defb 040h,080h,00ch,0ffh,002h,0efh,081h,000h,002h,07fh,081h,000h,002h,0f7h,084h,00fh	; 67bc  @...............
	defb 01fh,03fh,07fh,014h,0ffh,008h,0e7h,083h,080h,0c0h,0e0h,005h,0f0h,008h,000h,08ch	; 67cc  .?..............
	defb 00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h,004h,0ffh,08ch,080h	; 67dc  ................
	defb 000h,0e0h,000h,0f8h,000h,0feh,000h,080h,000h,0e0h,000h,014h,0f0h,084h,008h,004h	; 67ec  ................
	defb 002h,001h,004h,0ffh,004h,000h,082h,0ffh,07eh,002h,042h,002h,021h,081h,03fh,005h	; 67fc  ........~.B.!.?.
	defb 0ffh,004h,000h,082h,0ffh,07eh,002h,042h,002h,084h,081h,0fch,005h,0ffh,08ch,0f0h	; 680c  .....~.B........
	defb 00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h,00fh,004h,0ffh,002h,00fh,002h	; 681c  ................
	defb 007h,002h,003h,002h,001h,002h,0ffh,002h,07fh,002h,03fh,002h,01fh,002h,080h,002h	; 682c  ..........?.....
	defb 0c0h,002h,0e0h,002h,0f0h,004h,0ffh,084h,001h,002h,004h,008h,004h,000h,088h,0ffh	; 683c  ................
	defb 03eh,042h,084h,011h,022h,043h,080h,004h,0ffh,083h,008h,010h,0e0h,005h,0ffh,002h	; 684c  >B.."C..........
	defb 0f8h,002h,0fch,002h,0feh,002h,0ffh,008h,0c3h,081h,042h,002h,024h,081h,018h,004h	; 685c  ..........B.$...
	defb 0ffh,002h,0f0h,002h,0e0h,002h,0c0h,002h,080h,002h,0ffh,002h,0feh,002h,0fch,002h	; 686c  ................
	defb 0f8h,002h,001h,002h,003h,002h,007h,002h,00fh,004h,000h,084h,0ffh,07ch,042h,021h	; 687c  .............|B!
	defb 004h,00fh,087h,08fh,04fh,02fh,01fh,010h,008h,007h,005h,0ffh,083h,080h,040h,0c0h	; 688c  ....O/........@.
	defb 005h,0ffh,002h,01fh,002h,03fh,002h,07fh,00ah,0ffh,004h,080h,004h,07fh,008h,0ffh	; 689c  .....?..........
	defb 004h,001h,004h,0feh,012h,0ffh,005h,09fh,002h,0ffh,081h,0f8h,00eh,0fah,081h,000h	; 68ac  ................
	defb 002h,07fh,081h,000h,002h,0efh,002h,000h,002h,005h,081h,007h,005h,0ffh,082h,018h	; 68bc  ................
	defb 0c0h,00ah,0ffh,005h,07fh,008h,0ffh,082h,0f8h,0c0h,007h,0ffh,005h,0f9h,083h,0ffh	; 68cc  ................
	defb 018h,003h,00ah,0ffh,005h,0feh,008h,0ffh,082h,01fh,003h,006h,0ffh,081h,01fh,00eh	; 68dc  ................
	defb 05fh,004h,0ffh,004h,077h,002h,0a0h,081h,0e0h,00fh,0ffh,005h,09fh,002h,0ffh,081h	; 68ec  _...w...........
	defb 007h,00eh,005h,004h,0ffh,004h,077h,002h,005h,081h,007h,005h,0ffh,082h,0e7h,03fh	; 68fc  ......w........?
	defb 00ah,0ffh,005h,07fh,008h,0ffh,082h,0f8h,0c0h,007h,0ffh,005h,0f9h,083h,0ffh,0e7h	; 690c  ................
	defb 0fch,00ah,0ffh,005h,0feh,008h,0ffh,082h,01fh,003h,006h,0ffh,081h,0e0h,00eh,0a0h	; 691c  ................
	defb 008h,000h,002h,0a0h,081h,0e0h,005h,0ffh,003h,018h,085h,07eh,0ffh,07eh,081h,0c3h	; 692c  ...........~.~..
	defb 002h,018h,082h,008h,010h,004h,0ffh,084h,010h,020h,040h,080h,02ch,0ffh,085h,07eh	; 693c  ......... @.,..~
	defb 0fch,0f8h,0e8h,0ech,002h,078h,081h,030h,002h,0ffh,082h,001h,003h,002h,007h,002h	; 694c  .....x.0........
	defb 00fh,085h,01eh,01ch,038h,030h,0ffh,002h,0c3h,003h,0ffh,08ah,086h,0cfh,0dfh,09eh	; 695c  ....80..........
	defb 0beh,03ch,078h,070h,0e0h,0c0h,004h,0ffh,004h,080h,004h,07fh,008h,0ffh,004h,001h	; 696c  .<xp............
	defb 004h,0feh,004h,0ffh,004h,080h,004h,0e7h,008h,0ffh,004h,001h,004h,07fh,00ch,0ffh	; 697c  ................
	defb 004h,0feh,008h,0ffh,004h,080h,00ch,0ffh,004h,001h,004h,07fh,00ch,0ffh,004h,0feh	; 698c  ................
	defb 005h,0ffh,083h,07eh,042h,07eh,004h,0ffh,088h,028h,052h,009h,0b4h,009h,0b2h,048h	; 699c  ...~B~...(R....H
	defb 022h,008h,000h,008h,00fh,008h,0f0h,084h,0ffh,07eh,042h,07eh,006h,0ffh,005h,0f9h	; 69ac  "........~B~....
	defb 011h,0ffh,008h,00fh	; 69bc

; ----------------------------------------------------------------------
; DATOS sprites: Los 64 patrones de sprite de 16x16, comprimidos (2.048 bytes
;   a 0x1800)
;   0x69c0..0x6ed2  (1298 bytes)
DATA_sprites:
	defb 008h,000h,081h,007h,005h,00fh,082h,007h,003h,008h,000h,085h,0f8h,0f0h,0e0h,0a0h	; 69c0  ................
	defb 0b0h,002h,0e0h,081h,080h,008h,000h,088h,07fh,0ffh,0feh,0fah,0fbh,0feh,07eh,01ch	; 69d0  ..............~.
	defb 008h,000h,081h,080h,00fh,000h,088h,07fh,0ffh,0feh,0eah,0f7h,0eah,07eh,01ch,008h	; 69e0  .............~..
	defb 000h,081h,080h,007h,000h,081h,007h,002h,00dh,083h,00fh,00eh,005h,00ah,000h,081h	; 69f0  ................
	defb 0e0h,002h,0b0h,083h,0f0h,070h,0a0h,00dh,000h,085h,00fh,01dh,01eh,01dh,00fh,00bh	; 6a00  .....p..........
	defb 000h,085h,0f0h,0b8h,078h,0b8h,0f0h,010h,000h,088h,003h,00fh,01fh,03ah,03dh,01ah	; 6a10  ....x........:=.
	defb 01fh,00fh,008h,000h,002h,080h,081h,000h,004h,0c0h,081h,080h,008h,000h,085h,01fh	; 6a20  ................
	defb 00fh,007h,005h,00dh,002h,007h,081h,001h,008h,000h,081h,0e0h,005h,0f0h,082h,0e0h	; 6a30  ................
	defb 0c0h,008h,000h,081h,001h,00fh,000h,088h,0feh,0ffh,07fh,05fh,0dfh,07fh,07eh,038h	; 6a40  ..........._..~8
	defb 008h,000h,081h,001h,00fh,000h,088h,0feh,0ffh,07fh,057h,0efh,057h,07eh,038h,008h	; 6a50  ..........W.W~8.
	defb 000h,002h,001h,081h,000h,004h,003h,081h,001h,008h,000h,08fh,0c0h,0f0h,0f8h,05ch	; 6a60  ...............\
	defb 0bch,058h,0f8h,0f0h,007h,00fh,01fh,03dh,07bh,077h,067h,002h,003h,081h,005h,002h	; 6a70  .X.....={wg.....
	defb 00eh,08ah,01ch,018h,01ch,01eh,080h,0c0h,0d0h,0d8h,0dch,0cch,003h,0c0h,002h,0e0h	; 6a80  ................
	defb 002h,070h,084h,030h,038h,03ch,003h,007h,007h,082h,000h,007h,006h,003h,082h,080h	; 6a90  .p.08<..........
	defb 0c0h,006h,040h,006h,080h,083h,0c0h,0e0h,007h,002h,00fh,085h,007h,003h,03ch,03fh	; 6aa0  ..@...........<?
	defb 03eh,008h,000h,002h,0c0h,086h,040h,0b8h,0bch,07ch,01eh,01fh,008h,000h,088h,03dh	; 6ab0  >.....@..|.....=
	defb 03bh,03fh,03eh,019h,007h,00fh,003h,008h,000h,088h,081h,083h,003h,01fh,0ffh,0fch	; 6ac0  ;?>.............
	defb 0f0h,0c0h,008h,000h,081h,007h,002h,00fh,082h,007h,000h,005h,007h,006h,003h,085h	; 6ad0  ................
	defb 09eh,0b8h,0f8h,0c0h,000h,003h,0c0h,006h,080h,087h,0c0h,0e0h,007h,00fh,007h,001h	; 6ae0  ................
	defb 006h,002h,03fh,081h,03eh,008h,000h,081h,08fh,002h,0fch,085h,0e0h,03ch,0fch,01eh	; 6af0  ..?.>........<..
	defb 01fh,008h,000h,088h,03ch,03bh,03fh,03eh,019h,007h,00fh,003h,008h,000h,081h,0f1h	; 6b00  ....<;?>........
	defb 002h,0c3h,085h,01fh,0ffh,0fch,0f0h,0c0h,008h,000h,002h,007h,082h,00fh,00eh,002h	; 6b10  ................
	defb 007h,083h,000h,007h,003h,007h,000h,084h,080h,0c0h,040h,0c0h,002h,040h,003h,0f8h	; 6b20  ..........@..@..
	defb 003h,038h,082h,03ch,03eh,002h,000h,081h,003h,002h,007h,086h,00fh,00dh,01dh,019h	; 6b30  .8.<>...........
	defb 01bh,003h,003h,001h,002h,003h,002h,007h,081h,080h,002h,0c0h,004h,0e0h,003h,0c0h	; 6b40  ................
	defb 003h,080h,083h,000h,080h,0c0h,003h,0e0h,084h,060h,070h,078h,03fh,002h,00fh,085h	; 6b50  .........`px?...
	defb 007h,01fh,03fh,03eh,038h,002h,078h,081h,003h,002h,007h,002h,00eh,082h,01eh,0fch	; 6b60  ..?>8.x.........
	defb 002h,0f0h,085h,0e0h,0f8h,0fch,07ch,01ch,002h,01eh,005h,000h,084h,0c0h,0e0h,0f0h	; 6b70  ......|.........
	defb 03fh,002h,00fh,083h,03fh,07fh,07ch,002h,0f0h,005h,000h,084h,003h,007h,00fh,0fch	; 6b80  ?...?.|.........
	defb 002h,0f0h,083h,0fch,0feh,01eh,002h,00fh,086h,001h,003h,00bh,01bh,03bh,033h,003h	; 6b90  .............;3.
	defb 003h,002h,007h,002h,00eh,08ah,00ch,01ch,03ch,0e0h,0f0h,0f8h,0bch,0deh,0eeh,0e6h	; 6ba0  ........<.......
	defb 002h,0c0h,081h,0a0h,002h,070h,086h,038h,018h,038h,078h,001h,003h,006h,002h,006h	; 6bb0  .....p.8.8x.....
	defb 001h,083h,003h,007h,0c0h,007h,0e0h,082h,000h,0e0h,006h,0c0h,002h,003h,086h,002h	; 6bc0  ................
	defb 01dh,03dh,03eh,078h,0f8h,008h,000h,081h,0e0h,002h,0f0h,085h,0e0h,0c0h,03ch,0fch	; 6bd0  .=>x..........<.
	defb 07ch,008h,000h,088h,081h,0c1h,0c0h,0f8h,0ffh,03fh,00fh,003h,008h,000h,088h,0bch	; 6be0  |........?......
	defb 0dch,0fch,07ch,098h,0e0h,0f0h,0c0h,008h,000h,085h,079h,01dh,01fh,003h,000h,003h	; 6bf0  ..|.......y.....
	defb 003h,006h,001h,083h,003h,007h,0e0h,002h,0f0h,082h,0e0h,000h,005h,0e0h,006h,0c0h	; 6c00  ................
	defb 081h,0f1h,002h,03fh,085h,007h,03ch,03fh,078h,0f8h,008h,000h,085h,0e0h,0f0h,0e0h	; 6c10  ...?..<?x.......
	defb 080h,060h,002h,0fch,081h,07ch,008h,000h,081h,08fh,002h,0c3h,085h,0f8h,0ffh,03fh	; 6c20  .`...|.........?
	defb 00fh,003h,008h,000h,088h,03ch,0dch,0fch,07ch,098h,0e0h,0f0h,0c0h,008h,000h,084h	; 6c30  .....<..|.......
	defb 001h,003h,002h,003h,002h,002h,003h,01fh,003h,01ch,082h,03ch,07ch,002h,000h,002h	; 6c40  ...........<|...
	defb 0e0h,082h,0f0h,070h,002h,0e0h,083h,000h,0e0h,0c0h,007h,000h,081h,001h,002h,003h	; 6c50  ...p............
	defb 004h,007h,003h,003h,003h,001h,084h,000h,001h,003h,0c0h,002h,0e0h,086h,0f0h,0b0h	; 6c60  ................
	defb 0b8h,098h,0d8h,0c0h,003h,080h,002h,0c0h,002h,0e0h,008h,000h,081h,007h,005h,00fh	; 6c70  ................
	defb 082h,007h,003h,008h,000h,081h,0c0h,002h,0e0h,082h,0b0h,0b8h,002h,0e0h,081h,080h	; 6c80  ................
	defb 008h,000h,081h,07ch,002h,0feh,002h,0fbh,083h,0feh,07eh,01ch,00ch,000h,081h,080h	; 6c90  ...|......~.....
	defb 00bh,000h,081h,07ch,002h,0feh,085h,0ebh,0f7h,0eah,07eh,01ch,00ch,000h,081h,080h	; 6ca0  ...|......~.....
	defb 003h,000h,081h,007h,002h,00dh,083h,00fh,00eh,005h,00ah,000h,081h,0e0h,002h,0b0h	; 6cb0  ................
	defb 083h,0f0h,070h,0a0h,00dh,000h,085h,00fh,01dh,01eh,01dh,00fh,00bh,000h,085h,0f0h	; 6cc0  ..p.............
	defb 0b8h,078h,0b8h,0f0h,010h,000h,088h,03ch,07eh,0ffh,0fbh,0f6h,0ffh,07ch,018h,018h	; 6cd0  .x.....<~....|..
	defb 000h,088h,006h,01fh,03fh,03ah,03dh,03ah,01fh,00fh,00ah,000h,081h,0e0h,003h,0c0h	; 6ce0  ....?:=:........
	defb 002h,080h,008h,000h,081h,003h,002h,007h,082h,00dh,01dh,002h,007h,081h,001h,008h	; 6cf0  ................
	defb 000h,081h,0e0h,005h,0f0h,082h,0e0h,0c0h,00ch,000h,081h,001h,00bh,000h,081h,03eh	; 6d00  ...............>
	defb 002h,07fh,002h,0dfh,083h,07fh,07eh,038h,00ch,000h,081h,001h,00bh,000h,081h,03eh	; 6d10  ......~8.......>
	defb 002h,07fh,085h,0d7h,0efh,057h,07eh,038h,018h,000h,088h,03ch,07eh,0ffh,0dfh,06fh	; 6d20  .....W~8...<~..o
	defb 0ffh,03eh,018h,00ah,000h,081h,007h,003h,003h,002h,001h,008h,000h,088h,060h,0f8h	; 6d30  .>............`.
	defb 0fch,05ch,0bch,05ch,0f8h,0f0h,00ah,000h,082h,07fh,043h,003h,0ffh,081h,0c0h,009h	; 6d40  .\.\......C.....
	defb 000h,087h,07eh,0e7h,0dfh,0b8h,0bfh,03ch,00ch,009h,000h,087h,07eh,0e7h,0fbh,01dh	; 6d50  ..~....<....~...
	defb 0fdh,03ch,030h,00ah,000h,082h,0feh,0c2h,003h,0ffh,090h,003h,021h,001h,009h,045h	; 6d60  .<0.........!..E
	defb 020h,012h,000h,060h,000h,010h,020h,005h,088h,011h,001h,021h,000h,08fh,084h,080h	; 6d70   ..`.. ....!....
	defb 090h,0a2h,004h,048h,000h,006h,000h,008h,004h,0a0h,011h,088h,080h,002h,000h,084h	; 6d80  ...H............
	defb 041h,001h,011h,008h,002h,000h,081h,0d0h,002h,000h,085h,008h,001h,021h,040h,001h	; 6d90  A............!@.
	defb 002h,000h,087h,004h,008h,010h,000h,040h,000h,01ah,002h,000h,084h,020h,010h,000h	; 6da0  .......@..... ..
	defb 004h,00fh,000h,002h,007h,081h,003h,00dh,000h,002h,0e0h,081h,0c0h,008h,000h,002h	; 6db0  ................
	defb 001h,083h,000h,007h,00fh,002h,008h,00ah,000h,002h,080h,082h,0e0h,0f0h,002h,010h	; 6dc0  ................
	defb 011h,000h,081h,00fh,00fh,0ffh,010h,000h,008h,0ffh,081h,0f8h,007h,000h,081h,0f0h	; 6dd0  ................
	defb 00fh,0ffh,010h,000h,008h,0ffh,081h,01fh,019h,000h,086h,0c0h,060h,0b0h,0d8h,000h	; 6de0  ............`...
	defb 0c0h,005h,000h,002h,001h,009h,000h,088h,004h,002h,000h,003h,0e3h,0b0h,0f0h,0e0h	; 6df0  ................
	defb 002h,000h,084h,001h,003h,006h,00ch,006h,000h,084h,047h,00dh,00fh,007h,002h,000h	; 6e00  ..........G.....
	defb 081h,0bah,003h,03bh,007h,000h,002h,080h,002h,000h,087h,080h,000h,080h,040h,020h	; 6e10  ...;..........@ 
	defb 0ffh,03fh,003h,0ffh,083h,001h,002h,0feh,008h,000h,088h,080h,0f0h,0f8h,0fch,0ffh	; 6e20  .?..............
	defb 010h,008h,00fh,006h,000h,084h,001h,003h,01fh,037h,003h,03fh,081h,028h,002h,030h	; 6e30  .........7.?.(.0
	defb 003h,000h,082h,0ffh,045h,003h,0c4h,005h,0ffh,083h,080h,040h,07fh,005h,000h,005h	; 6e40  ....E......@....
	defb 018h,081h,01fh,00ah,000h,006h,0f0h,00ah,000h,006h,00fh,00ah,000h,005h,018h,081h	; 6e50  ................
	defb 0f8h,00eh,000h,002h,003h,00eh,000h,002h,0c0h,00ch,000h,083h,001h,007h,00eh,003h	; 6e60  ................
	defb 000h,081h,007h,002h,0cch,082h,00fh,007h,004h,000h,088h,0d8h,0b0h,070h,0f8h,000h	; 6e70  .............p..
	defb 006h,000h,080h,003h,0c0h,081h,080h,004h,000h,084h,0c0h,060h,0f0h,0f8h,003h,000h	; 6e80  ...........`....
	defb 081h,001h,003h,003h,081h,001h,00bh,000h,081h,0e0h,002h,033h,082h,0f0h,0e0h,004h	; 6e90  ...........3....
	defb 000h,081h,0fbh,002h,0c2h,081h,0fah,003h,01ah,081h,0fbh,008h,000h,081h,0deh,006h	; 6ea0  ................
	defb 0d6h,081h,0deh,00ah,000h,082h,0c0h,071h,002h,03fh,082h,078h,0f8h,002h,033h,081h	; 6eb0  .......q.?.x..3.
	defb 0f0h,004h,000h,088h,03fh,021h,041h,081h,001h,0ffh,0f9h,07fh,002h,000h,002h,03fh	; 6ec0  ....?!A........?
	defb 081h,000h	; 6ed0

; ----------------------------------------------------------------------
; DATOS col_titulo: Colores del titulo, comprimidos (2.048 bytes)
;   0x6ed2..0x6f12  (64 bytes)
DATA_col_titulo:
	defb 07fh,0f0h,07fh,0f0h,07fh,0f0h,07fh,0f0h,07fh,0f0h,07fh,0f0h,006h,0f0h,01ch,030h	; 6ed2  ...............0
	defb 004h,000h,018h,030h,003h,033h,01dh,030h,002h,033h,016h,030h,081h,000h,006h,030h	; 6ee2  ...0.3.0.3.0...0
	defb 081h,000h,008h,030h,008h,000h,06dh,030h,003h,033h,050h,030h,024h,090h,081h,099h	; 6ef2  ...0..m0.3P0$...
	defb 07fh,090h,07fh,090h,07fh,090h,04eh,090h,07fh,000h,07fh,000h,07fh,000h,04bh,000h	; 6f02  ......N.......K.

; ----------------------------------------------------------------------
; DATOS col_partida: Colores de la partida, comprimidos (2.048 bytes)
;   0x6f12..0x719f  (653 bytes)
DATA_col_partida:
	defb 07fh,0d0h,07fh,0d0h,00ah,0d0h,005h,000h,002h,070h,081h,090h,003h,000h,081h,090h	; 6f12  .........p......
	defb 004h,097h,003h,000h,081h,090h,004h,070h,003h,090h,004h,097h,084h,070h,099h,097h	; 6f22  .......p.....p..
	defb 090h,002h,070h,002h,097h,081h,070h,002h,099h,081h,090h,002h,070h,002h,097h,081h	; 6f32  ..p...p.....p...
	defb 070h,003h,090h,004h,097h,081h,070h,07fh,0d0h,07fh,0d0h,07fh,0d0h,043h,0d0h,002h	; 6f42  p.....p......C..
	defb 0b0h,002h,000h,081h,0b0h,003h,000h,008h,0b2h,006h,092h,002h,022h,008h,0b2h,002h	; 6f52  ............"...
	defb 0b0h,002h,000h,081h,0b0h,003h,000h,006h,092h,002h,022h,081h,000h,007h,0b0h,008h	; 6f62  ..........".....
	defb 0b2h,008h,090h,006h,092h,002h,022h,008h,0b2h,081h,000h,007h,0b0h,006h,092h,002h	; 6f72  ......".........
	defb 022h,008h,090h,003h,000h,002h,0a0h,003h,000h,008h,0a2h,006h,042h,002h,022h,008h	; 6f82  "...........B.".
	defb 0a2h,003h,000h,002h,0a0h,003h,000h,006h,042h,002h,022h,081h,000h,007h,0a0h,008h	; 6f92  ........B.".....
	defb 0a2h,002h,000h,006h,040h,006h,042h,002h,022h,008h,0a2h,081h,000h,007h,0a0h,006h	; 6fa2  ....@.B.".......
	defb 042h,002h,022h,002h,000h,006h,040h,015h,030h,003h,033h,008h,030h,008h,000h,094h	; 6fb2  B."...@.0.3.0...
	defb 0e0h,000h,0e0h,000h,0e0h,000h,0e0h,000h,0eeh,000h,0eeh,000h,0eeh,000h,0eeh,000h	; 6fc2  ................
	defb 0e0h,000h,0e0h,000h,004h,070h,084h,0eeh,000h,0eeh,000h,004h,077h,008h,070h,008h	; 6fd2  .....p......w.p.
	defb 02fh,008h,07fh,004h,0f0h,004h,070h,008h,060h,004h,0e0h,004h,077h,004h,0eeh,004h	; 6fe2  /.....p.`...w...
	defb 077h,008h,0cch,008h,0cfh,004h,0e0h,004h,070h,008h,000h,08ch,0e7h,070h,0e7h,070h	; 6ff2  w.......p....p.p
	defb 0e7h,070h,0e7h,070h,0e7h,070h,0e7h,070h,004h,077h,08ch,0e0h,000h,0e0h,000h,0e0h	; 7002  .p.p.p.p.w......
	defb 000h,0e0h,000h,0e0h,000h,0e0h,000h,004h,070h,008h,02fh,008h,070h,008h,07fh,004h	; 7012  ........p./.p...
	defb 011h,081h,0ffh,006h,09fh,081h,0ffh,004h,077h,004h,011h,081h,0ffh,006h,09fh,081h	; 7022  ........w.......
	defb 0ffh,004h,07fh,08ch,0e7h,070h,0e7h,070h,0e7h,070h,0e7h,070h,0e7h,070h,0e7h,070h	; 7032  .....p.p.p.p.p.p
	defb 004h,077h,018h,020h,004h,0ffh,004h,07fh,004h,011h,081h,0ffh,007h,09fh,004h,07fh	; 7042  .w. ............
	defb 003h,09fh,081h,0ffh,004h,07fh,006h,020h,002h,022h,00ch,02fh,004h,07fh,018h,020h	; 7052  ....... ."./... 
	defb 004h,011h,081h,0ffh,003h,09fh,008h,02fh,003h,09fh,081h,0ffh,004h,07fh,003h,09fh	; 7062  ......./........
	defb 081h,0ffh,004h,07fh,006h,020h,00ah,022h,004h,05fh,004h,07fh,004h,0f0h,004h,070h	; 7072  ..... ."._.....p
	defb 004h,05fh,004h,07fh,008h,0eeh,00ah,055h,004h,05fh,083h,054h,055h,077h,00fh,075h	; 7082  ._.....U._.TUw.u
	defb 008h,060h,003h,05fh,081h,0ffh,004h,077h,002h,075h,00ah,055h,004h,05fh,081h,054h	; 7092  .`._...w.u.U._.T
	defb 008h,055h,002h,05fh,081h,0ffh,004h,077h,002h,055h,004h,05fh,082h,054h,055h,002h	; 70a2  .U._...w.U._.TU.
	defb 075h,00ah,055h,004h,05fh,081h,054h,008h,055h,002h,05fh,081h,0ffh,005h,077h,00fh	; 70b2  u.U._.T.U._...w.
	defb 075h,004h,0f7h,004h,077h,003h,05fh,081h,0ffh,004h,077h,00ah,099h,004h,09fh,083h	; 70c2  u...w._...w.....
	defb 096h,099h,077h,00fh,097h,004h,0f7h,004h,077h,003h,09fh,081h,0ffh,004h,077h,002h	; 70d2  ..w.....w.....w.
	defb 097h,00ah,099h,004h,09fh,081h,096h,008h,099h,002h,09fh,081h,0ffh,004h,077h,002h	; 70e2  ..............w.
	defb 099h,004h,09fh,082h,096h,099h,002h,097h,00ah,099h,004h,09fh,081h,096h,008h,099h	; 70f2  ................
	defb 002h,09fh,081h,0ffh,005h,077h,00fh,097h,008h,000h,003h,09fh,081h,0ffh,004h,077h	; 7102  .....w.........w
	defb 004h,042h,084h,044h,0b4h,04fh,02fh,004h,042h,004h,022h,008h,07fh,004h,0f0h,004h	; 7112  .B.D.O/.B.".....
	defb 070h,004h,0f0h,004h,070h,004h,0f0h,004h,070h,004h,0f0h,004h,070h,004h,0f0h,004h	; 7122  p...p...p...p...
	defb 070h,008h,0b0h,002h,011h,006h,091h,004h,097h,081h,077h,002h,097h,081h,077h,002h	; 7132  p.........w...w.
	defb 011h,006h,091h,004h,097h,004h,077h,004h,05fh,004h,07fh,004h,0f0h,004h,070h,004h	; 7142  ......w._.....p.
	defb 05fh,004h,07fh,004h,0cch,004h,051h,004h,0c1h,004h,011h,004h,0cch,004h,051h,004h	; 7152  _.....Q.......Q.
	defb 074h,004h,0eeh,004h,077h,004h,0eeh,004h,074h,008h,0eeh,004h,051h,004h,0eeh,004h	; 7162  t...w...t...Q...
	defb 011h,004h,0eeh,004h,051h,004h,074h,004h,0cch,004h,077h,004h,0cch,004h,074h,004h	; 7172  ....Q.t...w...t.
	defb 0cch,081h,0ffh,003h,09fh,004h,077h,008h,0b0h,008h,0ffh,010h,01fh,081h,0ffh,003h	; 7182  ......w.........
	defb 09fh,004h,077h,002h,055h,004h,05fh,081h,054h,011h,055h,008h,02fh	; 7192  ..w.U._.T.U./

; ----------------------------------------------------------------------
; DATOS pie_pantalla_d: Las dos filas del pie del marcador (64 tiles)
;   0x719f..0x71df  (64 bytes)
DATA_pie_pantalla_d:
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 719f  ................
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 71af  ................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 71bf                  
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,052h,044h,02eh,020h,020h,020h	; 71cf            RD.   

; ----------------------------------------------------------------------
; DATOS tipos_fila: Los 103 tipos de fila del edificio: 32 tiles cada uno
;   (0x5500 dice que tipo lleva cada fila)
;   0x71df..0x7ebf  (3296 bytes)
DATA_tipos_fila:
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h	; 71df  ................
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h	; 71ef  ................
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,08ah,08bh	; 71ff  ................
	defb 08bh,08eh,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h	; 720f  ................
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,08ch,08dh	; 721f  ................
	defb 08ch,095h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h	; 722f  ................
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,081h,082h,082h,082h,082h,082h,082h,082h,08ch,08dh	; 723f  ................
	defb 08ch,090h,082h,082h,082h,082h,082h,082h,082h,092h,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h	; 724f  ................
	defb 0d8h,0d8h,0d8h,0d8h,0d8h,081h,082h,082h,082h,082h,082h,082h,082h,082h,08ch,08dh	; 725f  ................
	defb 08ch,090h,082h,082h,082h,082h,082h,082h,082h,082h,092h,0d8h,0d8h,0d8h,0d8h,0d8h	; 726f  ................
	defb 0d8h,0d8h,0d8h,0d8h,083h,084h,084h,084h,084h,084h,084h,084h,084h,084h,08ch,08dh	; 727f  ................
	defb 08ch,091h,084h,084h,084h,084h,084h,084h,084h,084h,084h,093h,0d8h,0d8h,0d8h,0d8h	; 728f  ................
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 729f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,033h,030h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 72af  ........30......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 72bf  ................
	defb 08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,094h,095h,0d8h,0d8h,0d8h,0d8h	; 72cf  ................
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 72df  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,094h,095h,0d8h,0d8h,0d8h,0d8h	; 72ef  ................
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 72ff  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,0afh,0afh,094h,095h,0d8h,0d8h,0d8h,0d8h	; 730f  ................
	defb 0d8h,0d8h,0d8h,0d8h,085h,087h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 731f  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,088h,096h,095h,0d8h,0d8h,0d8h,0d8h	; 732f  ................
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 733f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,039h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 734f  ........29......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 735f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,038h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 736f  ........28......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 737f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,037h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 738f  ........27......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 739f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,036h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 73af  ........26......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 73bf  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,035h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 73cf  ........25......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 73df  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,034h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 73ef  ........24......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 73ff  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,033h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 740f  ........23......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 741f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,032h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 742f  ........22......
	defb 0d8h,0d8h,0d8h,0d8h,085h,086h,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 743f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,032h,031h,094h,095h,0d8h,0d8h,0d8h,0d8h	; 744f  ........21......
	defb 0d8h,0d8h,081h,082h,09bh,086h,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 745f  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,0afh,0afh,094h,090h,082h,092h,0d8h,0d8h	; 746f  ................
	defb 0d8h,081h,082h,082h,09bh,086h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 747f  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,094h,090h,082h,082h,092h,0d8h	; 748f  ................
	defb 083h,084h,084h,084h,09ch,087h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 749f  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,088h,096h,091h,084h,084h,084h,093h	; 74af  ................
	defb 085h,0f8h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 74bf  ................
	defb 08ch,0afh,0afh,0afh,0afh,0a5h,0afh,0afh,0afh,0afh,0afh,0afh,032h,030h,094h,095h	; 74cf  ............20..
	defb 085h,0f8h,080h,09dh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 74df  ................
	defb 08ch,0afh,0afh,0afh,0afh,0a5h,0afh,0afh,0afh,0afh,0afh,0a7h,080h,0ffh,094h,095h	; 74ef  ................
	defb 085h,0f8h,080h,080h,09eh,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 74ff  ................
	defb 08ch,0afh,0afh,0b4h,0feh,0a5h,0fdh,0b4h,0afh,0afh,0a8h,080h,080h,0ffh,094h,095h	; 750f  ................
	defb 085h,0f8h,080h,080h,09dh,0afh,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 751f  ................
	defb 08ch,0afh,0afh,0b4h,0fch,0a5h,0fdh,0beh,0afh,0afh,0a7h,080h,080h,0ffh,094h,095h	; 752f  ................
	defb 085h,0a0h,0a1h,09fh,080h,09eh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 753f  ................
	defb 08ch,0afh,0afh,0b4h,0feh,0a5h,0fdh,0b4h,0afh,0a8h,080h,0a9h,0aah,0abh,094h,095h	; 754f  ................
	defb 085h,0a2h,0a3h,088h,088h,088h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 755f  ................
	defb 08ch,0e1h,088h,088h,0dfh,0a6h,0deh,088h,088h,088h,088h,088h,0ach,0adh,096h,095h	; 756f  ................
	defb 085h,0f8h,0afh,0afh,09fh,080h,080h,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 757f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,080h,080h,0a9h,0afh,031h,039h,094h,095h	; 758f  ............19..
	defb 085h,0f8h,080h,09dh,0a4h,080h,080h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 759f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,080h,080h,0aeh,0a7h,080h,0ffh,094h,095h	; 75af  ................
	defb 085h,0f8h,080h,080h,09eh,09fh,080h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 75bf  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,080h,0a9h,0a8h,080h,080h,0ffh,094h,095h	; 75cf  ................
	defb 085h,0f8h,080h,080h,09dh,0a4h,080h,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 75df  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,080h,0aeh,0a7h,080h,080h,0ffh,094h,095h	; 75ef  ................
	defb 085h,0a0h,0a1h,09fh,080h,09eh,097h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 75ff  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,099h,0a8h,080h,0a9h,0aah,0abh,094h,095h	; 760f  ................
	defb 085h,0a2h,0a3h,088h,088h,088h,098h,0c5h,088h,088h,0c5h,088h,088h,0e0h,088h,088h	; 761f  ................
	defb 088h,0e1h,088h,088h,0cbh,088h,088h,0cbh,09ah,088h,088h,088h,0ach,0adh,096h,095h	; 762f  ................
	defb 085h,0f8h,0afh,0afh,09fh,080h,080h,0afh,0afh,0dah,0afh,0afh,0afh,0afh,0afh,0a5h	; 763f  ................
	defb 0afh,0afh,0afh,0afh,0afh,0dah,0afh,0afh,080h,080h,0a9h,0afh,031h,038h,094h,095h	; 764f  ............18..
	defb 085h,0f8h,080h,09dh,0a4h,080h,080h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0a5h	; 765f  ................
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,080h,080h,0aeh,0a7h,080h,0ffh,094h,095h	; 766f  ................
	defb 085h,0f8h,080h,080h,09eh,09fh,080h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0feh,0a5h	; 767f  ................
	defb 0fdh,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,080h,0a9h,0a8h,080h,080h,0ffh,094h,095h	; 768f  ................
	defb 085h,0f8h,080h,080h,09dh,0a4h,080h,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0b5h,0feh,0a5h	; 769f  ................
	defb 0fdh,0beh,0afh,0b4h,0beh,0afh,0b4h,0beh,080h,0aeh,0a7h,080h,080h,0ffh,094h,095h	; 76af  ................
	defb 085h,0a0h,0a1h,09fh,080h,09eh,097h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0feh,0a5h	; 76bf  ................
	defb 0fdh,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,099h,0a8h,080h,0a9h,0aah,0abh,094h,095h	; 76cf  ................
	defb 085h,0a2h,0a3h,088h,088h,088h,098h,0c5h,088h,088h,0c5h,088h,088h,088h,0dfh,0a6h	; 76df  ................
	defb 0deh,088h,088h,088h,0cbh,088h,088h,0cbh,09ah,088h,088h,088h,0ach,0adh,096h,095h	; 76ef  ................
	defb 085h,086h,0afh,0afh,09fh,080h,080h,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 76ff  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,080h,080h,0a9h,0afh,031h,037h,094h,095h	; 770f  ............17..
	defb 085h,086h,0afh,0afh,0a4h,080h,080h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 771f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,080h,080h,0aeh,0a7h,080h,0ffh,094h,095h	; 772f  ................
	defb 085h,086h,0afh,0afh,0afh,09fh,080h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 773f  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,080h,0a9h,0a8h,080h,080h,0ffh,094h,095h	; 774f  ................
	defb 085h,086h,0afh,0afh,0afh,0a4h,080h,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 775f  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,080h,0aeh,0a7h,080h,080h,0ffh,094h,095h	; 776f  ................
	defb 085h,086h,0afh,0afh,0afh,0afh,097h,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 777f  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,099h,0a8h,080h,0a9h,0aah,0abh,094h,095h	; 778f  ................
	defb 085h,087h,088h,088h,088h,088h,098h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 779f  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,09ah,088h,088h,088h,0ach,0adh,096h,095h	; 77af  ................
	defb 085h,086h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 77bf  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,080h,080h,0a9h,0afh,031h,036h,094h,095h	; 77cf  ............16..
	defb 085h,086h,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 77df  ................
	defb 08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,080h,080h,0aeh,0afh,0afh,0afh,094h,095h	; 77ef  ................
	defb 085h,086h,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 77ff  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,080h,0a9h,0afh,0afh,0afh,0afh,094h,095h	; 780f  ................
	defb 085h,086h,0afh,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 781f  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,080h,0aeh,0afh,0afh,0afh,0afh,094h,095h	; 782f  ................
	defb 085h,086h,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 783f  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,099h,0afh,0afh,0afh,0afh,0afh,094h,095h	; 784f  ................
	defb 085h,087h,088h,088h,0c5h,088h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 785f  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,09ah,088h,088h,088h,088h,088h,096h,095h	; 786f  ................
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 787f  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,031h,035h,095h	; 788f  .............15.
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 789f  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0fah,095h	; 78af  ................
	defb 085h,0dch,08ch,08dh,08ch,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,088h,088h	; 78bf  ................
	defb 088h,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,088h,0cbh,088h,088h,088h,096h,095h	; 78cf  ................
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 78df  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,031h,034h,095h	; 78ef  .............14.
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 78ff  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0fah,095h	; 790f  ................
	defb 085h,0dch,08ch,08dh,08ch,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0c5h,088h,088h	; 791f  ................
	defb 088h,0cbh,088h,088h,0cbh,088h,088h,0cbh,088h,088h,0cbh,088h,088h,088h,096h,095h	; 792f  ................
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 793f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,031h,033h,095h	; 794f  .............13.
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 795f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,080h,0fah,095h	; 796f  ................
	defb 085h,0e0h,088h,088h,088h,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0c5h,088h,088h	; 797f  ................
	defb 088h,0cbh,088h,088h,0cbh,088h,088h,088h,088h,0e0h,08ch,08dh,08ch,0e1h,096h,095h	; 798f  ................
	defb 085h,0f9h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 799f  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,031h,032h,095h	; 79af  .............12.
	defb 085h,0f9h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 79bf  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,080h,0fah,095h	; 79cf  ................
	defb 085h,087h,088h,088h,0c5h,088h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 79df  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,0e0h,08ch,08dh,08ch,0e1h,088h,095h	; 79ef  ................
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 79ff  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,031h,031h,095h	; 7a0f  .............11.
	defb 085h,0f9h,08ch,08dh,08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh	; 7a1f  ................
	defb 08ch,080h,080h,080h,080h,080h,080h,080h,080h,080h,08ch,08dh,08ch,080h,0fah,095h	; 7a2f  ................
	defb 085h,0dch,08ch,08dh,08ch,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,08ch,08dh	; 7a3f  ................
	defb 08ch,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,0e0h,08ch,08dh,08ch,0e1h,088h,095h	; 7a4f  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh	; 7a5f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh,08ch,031h,030h,095h	; 7a6f  .............10.
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh	; 7a7f  ................
	defb 08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7a8f  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh	; 7a9f  ................
	defb 08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7aaf  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0afh,08ch,08dh	; 7abf  ................
	defb 08ch,0afh,0afh,0b4h,0beh,0afh,0b4h,0beh,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7acf  ................
	defb 085h,0dch,08ch,08dh,08ch,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0e0h,088h,088h	; 7adf  ................
	defb 088h,0e1h,088h,088h,0cbh,088h,088h,0cbh,088h,0e0h,08ch,08dh,08ch,0e1h,096h,095h	; 7aef  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,0afh,0afh	; 7aff  ................
	defb 0afh,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh,08ch,039h,094h,095h	; 7b0f  .............9..
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; 7b1f  ................
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7b2f  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh	; 7b3f  ................
	defb 0b4h,0b4h,0afh,0b4h,0b4h,0afh,0b4h,0b4h,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7b4f  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh,0b5h,0b4h,0afh	; 7b5f  ................
	defb 0b4h,0beh,0afh,0b4h,0beh,0afh,0b4h,0beh,0afh,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7b6f  ................
	defb 085h,0dch,08ch,08dh,08ch,0e1h,088h,0c5h,088h,088h,0c5h,088h,088h,0c5h,088h,088h	; 7b7f  ................
	defb 088h,0cbh,088h,088h,0cbh,088h,088h,0cbh,088h,0e0h,08ch,08dh,08ch,0e1h,096h,095h	; 7b8f  ................
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,0afh,0afh	; 7b9f  ................
	defb 0afh,0afh,0afh,0afh,0afh,0dah,0afh,0afh,0afh,0afh,08ch,08dh,08ch,038h,094h,095h	; 7baf  .............8..
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7bbf  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,037h,094h,095h	; 7bcf  .............7..
	defb 085h,086h,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7bdf  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,094h,095h	; 7bef  ................
	defb 085h,0dch,088h,088h,088h,0e1h,088h,088h,088h,0e0h,08ch,08dh,08ch,0e1h,088h,088h	; 7bff  ................
	defb 088h,0e0h,08ch,08dh,08ch,0ddh,08ch,08dh,08ch,0ddh,088h,088h,088h,0e1h,096h,095h	; 7c0f  ................
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7c1f  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,036h,094h,095h	; 7c2f  .............6..
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7c3f  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,094h,095h	; 7c4f  ................
	defb 085h,086h,0afh,0b4h,0b4h,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7c5f  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0b4h,0b4h,0afh,0afh,094h,095h	; 7c6f  ................
	defb 085h,086h,0afh,0b5h,0b4h,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh	; 7c7f  ................
	defb 0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0b4h,0beh,0afh,0afh,094h,095h	; 7c8f  ................
	defb 085h,087h,088h,0c5h,088h,0e0h,08ch,08dh,08ch,0ddh,08ch,08dh,08ch,0e1h,088h,088h	; 7c9f  ................
	defb 088h,0e0h,08ch,08dh,08ch,0ddh,08ch,08dh,08ch,0e1h,088h,0cbh,088h,088h,096h,095h	; 7caf  ................
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7cbf  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,035h,094h,095h	; 7ccf  .............5..
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7cdf  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,0afh,094h,095h	; 7cef  ................
	defb 085h,086h,0afh,0b4h,0b4h,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7cff  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0b4h,0b4h,0afh,0afh,094h,095h	; 7d0f  ................
	defb 085h,086h,0afh,0b5h,0b4h,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7d1f  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0b4h,0beh,0afh,0afh,094h,095h	; 7d2f  ................
	defb 085h,087h,088h,0c5h,088h,0e0h,08ch,08dh,08ch,0ddh,08ch,08dh,08ch,0ddh,08ch,08dh	; 7d3f  ................
	defb 08ch,0ddh,08ch,08dh,08ch,0ddh,08ch,08dh,08ch,0e1h,088h,0cbh,088h,088h,096h,095h	; 7d4f  ................
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7d5f  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,034h,094h,095h	; 7d6f  .............4..
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7d7f  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,033h,094h,095h	; 7d8f  .............3..
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7d9f  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,032h,094h,095h	; 7daf  .............2..
	defb 085h,086h,0afh,0afh,0afh,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh	; 7dbf  ................
	defb 08ch,0afh,08ch,08dh,08ch,0afh,08ch,08dh,08ch,0afh,0afh,0afh,0afh,031h,094h,095h	; 7dcf  .............1..
	defb 085h,087h,088h,0c5h,088h,0ddh,088h,088h,088h,0ddh,088h,088h,088h,0ddh,088h,088h	; 7ddf  ................
	defb 088h,0ddh,088h,088h,088h,0ddh,088h,088h,088h,0ddh,088h,0cbh,088h,088h,096h,095h	; 7def  ................
	defb 085h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7dff  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,042h,080h,095h	; 7e0f  .............B..
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e1f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e2f  ................
	defb 080h,021h,022h,023h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e3f  .!"#............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e4f  ................
	defb 080h,024h,025h,026h,027h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e5f  .$%&'...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7e6f  ................
	defb 088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h	; 7e7f  ................
	defb 088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h	; 7e8f  ................
	defb 089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h	; 7e9f  ................
	defb 089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h	; 7eaf  ................

; ----------------------------------------------------------------------
; DATOS relleno_7EBF: Un 0x00 que nadie lee y relleno con 0xFF hasta el final
;   del cartucho
;   0x7ebf..0x8000  (321 bytes)
DATA_relleno_7EBF:
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ebf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ecf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7edf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7eef  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7eff  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f0f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f1f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f2f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f3f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f4f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f5f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f6f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f7f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f8f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f9f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7faf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fbf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fcf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fdf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fef  ................
	defb 0ffh	; 7fff
