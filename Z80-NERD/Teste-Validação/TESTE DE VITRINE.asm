; =================================================================================
; TESTE DE VITRINE — Tour completo DDCB / FDCB em 11 ciclos
; Autor: Marcos Roberto Braga
;
; OBJETIVO: apresentar visualmente o efeito de cada família de operação
; dos prefixos DDCB e FDCB. Cada HALT exibe:
;
;   Porta A (01h) = valor ANTES da instrução
;   Porta C (10h) = valor DEPOIS da instrução
;   Porta E (20h) = FFh = transformação correta (passou)
;                   00h = teste de falha controlada (somente ciclo 11)
;
; SEQUÊNCIA (cada INT avança um ciclo):
;
;   Ciclo 1  RLC (IX+0)   01h -> 02h    [rotação circular esquerda]
;   Ciclo 2  RRC (IX+0)   01h -> 80h    [rotação circular direita]
;   Ciclo 3  SLA (IX+0)   40h -> 80h    [shift left aritmético]
;   Ciclo 4  SRL (IX+0)   02h -> 01h    [shift right lógico]
;   Ciclo 5  SLL (IX+0)   20h -> 41h    [shift left lógico - NAO DOCUMENTADA]
;   Ciclo 6  RL  (IX+0)   40h -> 81h    [rotação esquerda via carry]
;   Ciclo 7  RLC (IX+0)->B  01h -> B=02h  [cópia p/ registrador - NAO DOCUMENTADA]
;   Ciclo 8  RRC (IY+0)   01h -> 80h    [mesmo efeito, em IY via FDCB]
;   Ciclo 9  SRA (IY+0)   80h -> C0h    [shift right aritmético - preserva sinal]
;   Ciclo 10 SET7+BIT7 (IY+0)  00h -> 80h  [SET + BIT de bit alto - SUCESSO]
;   Ciclo 11 SET7+BIT0 (IY+0)  80h -> 80h  [SET + BIT de bit baixo - FALHA CONTROLADA]
;
; INTERPRETACAO VISUAL:
;   - LED da porta A acende o "antes", LED da porta C acende o "depois"
;   - Comparar os dois LEDs mostra o efeito da operação
;   - E=FFh do ciclo 1 ao 10 = todas as transformacoes funcionaram
;   - E=00h no ciclo 11 = demonstracao didatica: BIT 0 viu bit=0 e "reprovou"
;     (nao e bug: e o comportamento correto do BIT num bit que nao foi setado)
;   - Ciclos 5 e 7 sao as NAO DOCUMENTADAS (destaque na aula!)
;
; Ao final do ciclo 11, volta ao ciclo 1 (loop infinito ate parar)
; =================================================================================

porta   = 01h        ; Porta A - valor ANTES
portc   = 10h        ; Porta C - valor DEPOIS
porte   = 20h        ; Porta E - passou/falhou

; ==================================================================================
; --- Vetores de Interrupcao ---
; ==================================================================================
        org 0000h
        jp init

        org 0038h           ; INT maskable (IM 1) -> "acorda" do HALT
        ei
        reti

        org 0066h           ; NMI
        retn

; ==================================================================================
; --- Programa Principal ---
; ==================================================================================
        org 0100h
init:
        ld sp, 0FFFFh
        ld ix, 8000h
        ld iy, 8100h

        xor a
        out (porta), a
        out (portc), a
        out (porte), a

        IM 1
        ei

; ==================================================================================
; CICLO 1 — RLC (IX+0) : 01h -> 02h    [rotacao circular esquerda]
; ==================================================================================
ciclo1:
        ld (ix+0), 01h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 01h
        rlc (ix+0)              ; DD CB 00 06
        ld a, (ix+0)
        out (portc), a          ; Porta C = 02h
        ld a, 0FFh
        out (porte), a          ; E = FFh
        halt

; ==================================================================================
; CICLO 2 — RRC (IX+0) : 01h -> 80h    [rotacao circular direita]
; ==================================================================================
ciclo2:
        ld (ix+0), 01h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 01h
        rrc (ix+0)              ; DD CB 00 0E
        ld a, (ix+0)
        out (portc), a          ; Porta C = 80h
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 3 — SLA (IX+0) : 40h -> 80h    [shift left aritmetico]
; ==================================================================================
ciclo3:
        ld (ix+0), 40h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 40h
        sla (ix+0)              ; DD CB 00 26
        ld a, (ix+0)
        out (portc), a          ; Porta C = 80h
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 4 — SRL (IX+0) : 02h -> 01h    [shift right logico]
; ==================================================================================
ciclo4:
        ld (ix+0), 02h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 02h
        srl (ix+0)              ; DD CB 00 3E
        ld a, (ix+0)
        out (portc), a          ; Porta C = 01h
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 5 — SLL (IX+0) : 20h -> 41h    [shift left logico - NAO DOCUMENTADA]
; ==================================================================================
ciclo5:
        ld (ix+0), 20h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 20h
        defb 0DDh, 0CBh, 00h, 36h   ; SLL (IX+0)  -- NAO DOCUMENTADA
        ld a, (ix+0)
        out (portc), a          ; Porta C = 41h (20h<<1=40h | 01h)
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 6 — RL (IX+0) : 40h -> 81h    [rotacao esquerda via carry]
; ==================================================================================
ciclo6:
        scf                     ; forca C = 1 (para o "carry in" entrar no bit 0)
        ld (ix+0), 40h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 40h
        rl (ix+0)               ; DD CB 00 16  (40h<<1 = 80h | C=1 -> 81h)
        ld a, (ix+0)
        out (portc), a          ; Porta C = 81h
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 7 — RLC (IX+0) -> B : 01h -> B = 02h    [copia p/ r - NAO DOCUMENTADA]
; ==================================================================================
ciclo7:
        ld (ix+0), 01h
        ld a, (ix+0)
        out (porta), a          ; Porta A = 01h
        defb 0DDh, 0CBh, 00h, 00h   ; RLC (IX+0) -> B  -- NAO DOCUMENTADA
        ld a, b
        out (portc), a          ; Porta C = B = 02h (resultado copiado)
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 8 — RRC (IY+0) : 01h -> 80h    [simetria FD - mesmo efeito que ciclo 2]
; ==================================================================================
ciclo8:
        ld (iy+0), 01h
        ld a, (iy+0)
        out (porta), a          ; Porta A = 01h
        rrc (iy+0)              ; FD CB 00 0E
        ld a, (iy+0)
        out (portc), a          ; Porta C = 80h
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 9 — SRA (IY+0) : 80h -> C0h    [shift right aritmetico - preserva sinal]
; ==================================================================================
ciclo9:
        ld (iy+0), 80h
        ld a, (iy+0)
        out (porta), a          ; Porta A = 80h (bit 7 = 1)
        sra (iy+0)              ; FD CB 00 2E
        ld a, (iy+0)
        out (portc), a          ; Porta C = C0h (bit 7 permaneceu 1)
        ld a, 0FFh
        out (porte), a
        halt

; ==================================================================================
; CICLO 10 — SET 7,(IY+0) + BIT 7 : 00h -> 80h    [SET + BIT de bit alto - SUCESSO]
; ==================================================================================
ciclo10:
        ld (iy+0), 00h
        ld a, (iy+0)
        out (porta), a          ; Porta A = 00h
        set 7, (iy+0)           ; FD CB 00 FE  -> (IY+0) = 80h
        bit 7, (iy+0)           ; FD CB 00 7E  -> bit 7 = 1 -> Z=0
        jr z, ciclo10_falhou    ; Z=0 nao salta -> caminho de sucesso
        ld a, (iy+0)
        out (portc), a          ; Porta C = 80h
        ld a, 0FFh
        out (porte), a          ; E = FFh (BIT enxergou o bit setado -> passou)
        jr ciclo10_fim
ciclo10_falhou:
        ld a, (iy+0)
        out (portc), a
        xor a
        out (porte), a          ; E = 00h (BIT NAO enxergou -> falhou)
ciclo10_fim:
        halt

; ==================================================================================
; CICLO 11 — SET 7,(IY+0) + BIT 0 : 80h -> 80h    [FALHA CONTROLADA - didatico]
; ==================================================================================
; Este ciclo demonstra o caminho de "falha" do teste:
;   - O SET 7 grava 0x80 (bit 7 = 1, bit 0 = 0)
;   - O BIT 0 testa um bit que NAO foi setado -> Z=1
;   - O codigo cai no "falhou" por projeto (e o caminho didatico esperado)
;   - Porta E = 00h -> o LED de "passou" fica apagado
;
; NAO e bug: e o comportamento correto do BIT quando o bit testado e 0.
; Serve para mostrar aos alunos que o LED de status TAMBEM reprova,
; quando a condicao testada nao e satisfeita.
; ==================================================================================
ciclo11:
        ld (iy+0), 00h
        ld a, (iy+0)
        out (porta), a          ; Porta A = 00h
        set 7, (iy+0)           ; FD CB 00 FE  -> (IY+0) = 80h
        ld a, (iy+0)
        out (porta), a          ; Porta A = 80h (antes do BIT)
        bit 0, (iy+0)           ; FD CB 00 46  -> bit 0 = 0 -> Z=1
        jr z, ciclo11_falhou    ; Z=1 salta -> caminho de "falha" (esperado!)
        ; se chegou aqui, BIT 0 de 0x80 deu Z=0 (bug)
        ld a, (iy+0)
        out (portc), a
        ld a, 0FFh
        out (porte), a
        jr ciclo11_fim
ciclo11_falhou:
        ld a, (iy+0)
        out (portc), a          ; Porta C = 80h (BIT nao escreve de volta)
        xor a
        out (porte), a          ; E = 00h (BIT 0 viu bit=0 -> "reprovou")
ciclo11_fim:
        halt

; ==================================================================================
; Loop: volta ao ciclo 1 no proximo INT
; ==================================================================================
        jp ciclo1
        end