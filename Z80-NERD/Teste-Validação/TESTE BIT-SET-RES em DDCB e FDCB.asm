; =================================================================================
; TESTE BIT/SET/RES em DDCB e FDCB  —  validação visual nas portas de saída
; Autor: Marcos Roberto Braga
;
; MAPA DE I/O:
;   Porta A (01h) = Saída → valor atual de (IX+d) ou (IY+d)
;   Porta C (10h) = Saída → marcador de fase (01=SET, 00=RES)
;   Porta E (20h) = Saída → FFh=passou, 00h=falhou no BIT
;
; SEQUÊNCIA ESPERADA (LEDs):
;   Após RESET        → ciclo 1: A=01h  C=01h  E=FFh   (DDCB: SET 0 + BIT 0)
;   1ª INT            → ciclo 2: A=00h  C=00h  E=FFh   (DDCB: RES 0 + BIT 0)
;   2ª INT            → ciclo 3: A=80h  C=01h  E=FFh   (FDCB: SET 7 + BIT 7)
;   3ª INT            → ciclo 4: A=00h  C=00h  E=FFh   (FDCB: RES 7 + BIT 7)
;   4ª INT            → volta ao ciclo 1 (loop)
;
; INTERPRETAÇÃO:
;   C=01h → fase de SET (bit deveria ficar 1 → BIT deve dar Z=0)
;   C=00h → fase de RES (bit deveria ficar 0 → BIT deve dar Z=1)
;   E=FFh em todos os ciclos → BIT respondeu corretamente às 4 combinações
;   A mostra o byte real em (IX+d)/(IY+d) para inspeção visual
; =================================================================================

porta   = 01h        ; Porta A - valor da memória
portc   = 10h        ; Porta C - marcador de fase (SET/RES)
porte   = 20h        ; Porta E - passou/falhou no BIT

; ==================================================================================
; --- Vetores de Interrupção ---
; ==================================================================================
        org 0000h
        jp init

        org 0038h           ; INT maskable (IM 1) → "acorda" do HALT
        ei
        reti

        org 0066h           ; NMI
        retn

; ==================================================================================
; --- Programa Principal ---
; ==================================================================================
        org 0100h
init:
        ld sp, 0FFFFh       ; pilha no topo da RAM
        ld ix, 8000h        ; IX → base do teste DDCB
        ld iy, 8100h        ; IY → base do teste FDCB

        ; Apaga LEDs
        xor a
        out (porta), a
        out (portc), a
        out (porte), a

        IM 1
        ei

; ==================================================================================
; CICLO 1 — DDCB (IX): SET 0 + BIT 0   (bit baixo, testa Z)
; ==================================================================================
ciclo1:
        ld (ix+5), 00h          ; estado inicial: (IX+5) = 00h
        set 0, (ix+5)           ; DD CB 05 C6 → (IX+5) = 01h
        ld a, (ix+5)
        out (porta), a          ; Porta A = 01h
        ld a, 01h
        out (portc), a          ; Porta C = 01h (fase SET)

        bit 0, (ix+5)           ; DD CB 05 46 → bit 0 = 1 → Z = 0
        jr z, falhou1           ; se Z=1, BIT não viu o bit → falhou
        ld a, 0FFh              ; passou
        jr mostra1
falhou1:
        ld a, 00h
mostra1:
        out (porte), a          ; Porta E = FFh (sucesso)
        halt

; ==================================================================================
; CICLO 2 — DDCB (IX): RES 0 + BIT 0   (bit baixo, testa Z invertido)
; ==================================================================================
ciclo2:
        res 0, (ix+5)           ; DD CB 05 86 → (IX+5) = 00h
        ld a, (ix+5)
        out (porta), a          ; Porta A = 00h
        xor a
        out (portc), a          ; Porta C = 00h (fase RES)

        bit 0, (ix+5)           ; DD CB 05 46 → bit 0 = 0 → Z = 1
        jr nz, falhou2          ; se Z=0, RES não limpou o bit → falhou
        ld a, 0FFh
        jr mostra2
falhou2:
        ld a, 00h
mostra2:
        out (porte), a          ; Porta E = FFh (sucesso)
        halt

; ==================================================================================
; CICLO 3 — FDCB (IY): SET 7 + BIT 7   (bit alto, testa S e Z)
; ==================================================================================
ciclo3:
        ld (iy+5), 00h          ; estado inicial: (IY+5) = 00h
        set 7, (iy+5)           ; FD CB 05 FE → (IY+5) = 80h
        ld a, (iy+5)
        out (porta), a          ; Porta A = 80h
        ld a, 01h
        out (portc), a          ; Porta C = 01h (fase SET)

        bit 7, (iy+5)           ; FD CB 05 7E → bit 7 = 1 → Z=0, S=1
        jr z, falhou3           ; se Z=1, BIT não viu o bit → falhou
        ld a, 0FFh
        jr mostra3
falhou3:
        ld a, 00h
mostra3:
        out (porte), a          ; Porta E = FFh (sucesso)
        halt

; ==================================================================================
; CICLO 4 — FDCB (IY): RES 7 + BIT 7   (bit alto, testa S=0)
; ==================================================================================
ciclo4:
        res 7, (iy+5)           ; FD CB 05 BE → (IY+5) = 00h
        ld a, (iy+5)
        out (porta), a          ; Porta A = 00h
        xor a
        out (portc), a          ; Porta C = 00h (fase RES)

        bit 7, (iy+5)           ; FD CB 05 7E → bit 7 = 0 → Z=1, S=0
        jr nz, falhou4          ; se Z=0, RES não limpou o bit → falhou
        ld a, 0FFh
        jr mostra4
falhou4:
        ld a, 00h
mostra4:
        out (porte), a          ; Porta E = FFh (sucesso)
        halt

; ==================================================================================
; Loop: volta ao ciclo 1 no próximo INT
; ==================================================================================
        jp ciclo1
        end