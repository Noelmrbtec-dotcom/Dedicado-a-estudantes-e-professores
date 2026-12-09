; =================================================================================
; TESTE VALIDAÇÃO DDCB / FDCB  —  validação visual nas portas de saída
; Autor: Marcos Roberto Braga
;
; MAPA DE I/O:
;   Porta A (01h) = Saída → resultado do RLC
;   Porta C (10h) = Saída → resultado após SET 0
;   Porta E (20h) = Saída → resultado do BIT 0 (FFh = passou / 00h = falhou)
;   Porta F (40h) = Entrada (não usada)
;
; SEQUÊNCIA ESPERADA (LEDs):
;   1ª INT  →  CICLO DDCB  (opera em IX)
;              A = 02h  C = 03h  E = FFh
;   2ª INT  →  CICLO FDCB  (opera em IY)
;              A = 20h  C = 21h  E = FFh
;   3ª INT  →  volta ao DDCB (loop)
;
;   A/C baixos  (02/03)  →  DDCB (IX)
;   A/C altos   (20/21)  →  FDCB (IY)
;   E = FFh em ambos     →  BIT 0 leu bit = 1 corretamente
; =================================================================================

porta   = 01h        ; Porta A - Saída (resultado RLC)
portc   = 10h        ; Porta C - Saída (resultado após SET)
porte   = 20h        ; Porta E - Saída (resultado do BIT)
portf   = 40h        ; Porta F - Entrada (não usada)

; ==================================================================================
; --- Vetores de Interrupção ---
; ==================================================================================
        org 0000h
        jp init

        org 0038h           ; INT maskable (IM 1) → "acorda" do HALT
        ei                  ; rearma interrupção
        reti                ; retorna e continua no próximo ciclo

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

        IM 1                ; interrupção IM1 (vetor 0038h)
        ei                  ; habilita interrupções

; ==================================================================================
; CICLO 1 — DDCB (opera em (IX+d)):  DD CB d op
; ==================================================================================
ciclo_ddcb:
        ld (ix+5), 01h      ; DD 36 05 01  → (IX+5) = 01h

        ; ---------- RLC (IX+5) ----------    DD CB 05 06
        ; (IX+5) = 01h → 02h (bit7 de 01h = 0, não entra no bit0)
        rlc (ix+5)
        ld a, (ix+5)        ; DD 7E 05     → A = 02h
        out (porta), a      ; Porta A = 02h  ← LED: 0000 0010

        ; ---------- SET 0, (IX+5) ---------  DD CB 05 C6
        ; (IX+5) = 02h → 03h
        set 0, (ix+5)
        ld a, (ix+5)        ; DD 7E 05     → A = 03h
        out (portc), a      ; Porta C = 03h  ← LED: 0000 0011

        ; ---------- BIT 0, (IX+5) ---------  DD CB 05 46
        ; bit0 de 03h = 1 → Z = 0 → passou
        bit 0, (ix+5)
        jr z, ddcb_falhou
        ld a, 0FFh          ; passou
        jr ddcb_mostra
ddcb_falhou:
        ld a, 00h           ; falhou
ddcb_mostra:
        out (porte), a      ; Porta E = FFh  ← LED aceso = sucesso

        ; Pausa didática: CPU para. Uma INT (IM1) retoma no próximo ciclo.
        halt

; ==================================================================================
; CICLO 2 — FDCB (opera em (IY+d)):  FD CB d op
; ==================================================================================
ciclo_fdcb:
        ld (iy+5), 10h      ; FD 36 05 10  → (IY+5) = 10h

        ; ---------- RLC (IY+5) ----------    FD CB 05 06
        ; (IY+5) = 10h → 20h (bit7 de 10h = 0)
        rlc (iy+5)
        ld a, (iy+5)        ; FD 7E 05     → A = 20h
        out (porta), a      ; Porta A = 20h  ← LED: 0010 0000

        ; ---------- SET 0, (IY+5) ---------  FD CB 05 C6
        ; (IY+5) = 20h → 21h
        set 0, (iy+5)
        ld a, (iy+5)        ; FD 7E 05     → A = 21h
        out (portc), a      ; Porta C = 21h  ← LED: 0010 0001

        ; ---------- BIT 0, (IY+5) ---------  FD CB 05 46
        ; bit0 de 21h = 1 → Z = 0 → passou
        bit 0, (iy+5)
        jr z, fdcb_falhou
        ld a, 0FFh
        jr fdcb_mostra
fdcb_falhou:
        ld a, 00h
fdcb_mostra:
        out (porte), a      ; Porta E = FFh

        ; Pausa didática
        halt

; ==================================================================================
; Loop: volta ao ciclo DDCB na próxima interrupção
; ==================================================================================
        jp ciclo_ddcb

        end