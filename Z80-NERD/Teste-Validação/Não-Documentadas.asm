; =================================================================================
; TESTE SIMPLES — Instruções NÃO DOCUMENTADAS com cópia para registrador
; Autor: Marcos Roberto Braga
;
; OBJETIVO: Demonstrar que RES/SET sobre (IX+d) também copiam o resultado
;           para um registrador de 8 bits — comportamento NÃO DOCUMENTADO
;           pela Zilog, mas real no hardware.
;
; Porta A (01h) = Saída dos valores observados
;
; SEQUÊNCIA (cada INT/NMI avança um ciclo para análise):
;
;   1. (IX+4) = 81h        → LED = 81h  (1000 0001)
;   2. limpa LED           → LED = 00h
;   3. B = 00h             → LED = 00h  (B ainda não recebeu nada)
;   4. limpa LED           → LED = 00h
;   5. RES 0,(IX+4),B      → (IX+4) = 80h  E  B = 80h   [NÃO DOCUMENTADA]
;      mostra (IX+4)       → LED = 80h  (bit 0 apagado)
;   6. limpa LED           → LED = 00h
;   7. mostra B            → LED = 80h  (B recebeu o MESMO valor!)
;   8. limpa LED           → LED = 00h
;   9. SET 0,(IX+4),B      → (IX+4) = 81h  E  B = 81h   [NÃO DOCUMENTADA]
;      mostra (IX+4)       → LED = 81h  (bit 0 aceso de novo)
;  10. limpa LED           → LED = 00h
;  11. mostra B            → LED = 81h  (B de novo com o MESMO valor!)
;  12. limpa LED           → LED = 00h
;  13. loop
;
; A GRANDE LIÇÃO PARA O ALUNO:
;   - No passo 7, o LED mostra 80h — e B não foi carregado por LD nenhum!
;     Ele recebeu o valor porque a própria RES 0,(IX+4),B copiou pra ele.
;   - No passo 11, o mesmo acontece com SET: B vira 81h sozinho.
;   - Comparar com o exemplo anterior (RES 0,(IX+4) SEM o ",B"):
;     lá, B ficava intocado; aqui, B recebe o valor automaticamente.
;
; OPCODES USADOS:
;   RES 0,(IX+4),B = DD CB 04 80  (não documentada)
;   SET 0,(IX+4),B = DD CB 04 C0  (não documentada)
; =================================================================================

porta   = 01h        ; Porta A - (Endereço no hardware)

; ==================================================================================
; --- Vetores de Interrupcao ---
; ==================================================================================
        org 0000h
        jp init

        org 0038h           ; INT maskable (IM 1) -> "acorda" do HALT
        ei
        reti

        org 0066h           ; NMI -> "acorda" do HALT
        retn

; ==================================================================================
; --- Programa Principal ---
; ==================================================================================
        org 0100h
init:
        ld sp, 0FFFFh       ; Pilha no último endereço da RAM
        ld ix, 8000h        ; IX = 8000h (ponteiro para RAM)

        xor a               ; Limpa acumulador
        out (porta), a      ; Formata porta
        ld b, a             ; Limpa B também (garantia didática)

        IM 1                ; Configura INT modo 1 (vetor fixo 38h)
        ei                  ; Abilita interrupção

; ==================================================================================
; MAIN — Loop principal
; ==================================================================================
main:
        ; --- Etapa 1: coloca valor inicial em (IX+4) ---
        ld a, 81h           ; A = 81h (1000 0001)
        ld (ix+4), a        ; (8004h) = 81h
        out (porta), a      ; LED = 81h
        halt                ; Pausa: aluno vê 81h

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt                ; Pausa: aluno vê 00h (limpo)

        ; --- Etapa 2: mostra B ANTES das não documentadas ---
        ; B deve estar 00h (nada foi copiado ainda)
        ld a, b             ; A = B = 00h
        out (porta), a      ; LED = 00h
        halt                ; Pausa: aluno confirma B = 00h

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt                ; Pausa

        ; --- Etapa 3: RES 0,(IX+4),B  [NÃO DOCUMENTADA] ---
        ;RES 0,(IX+4),B
        defb 0DDh, 0CBh, 04h, 80h  ; DD CB 04 80
                                   ; (IX+4) = 80h  E  B = 80h
        ld a, (ix+4)        ; A = (8004h) = 80h
        out (porta), a      ; LED = 80h  (bit 0 apagado)
        halt                ; Pausa: aluno vê 80h na memória

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt

        ld a, b             ; A = B  →  DEVE SER 80h!
        out (porta), a      ; LED = 80h  (B recebeu via RES, não via LD)
        halt                ; Pausa: aluno vê 80h em B — a mágica!

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt

        ; --- Etapa 4: SET 0,(IX+4),B  [NÃO DOCUMENTADA] ---
        ;SET 0,(IX+4),B
        defb 0DDh, 0CBh, 04h, 0C0h  ; DD CB 04 C0
                                    ; (IX+4) = 81h  E  B = 81h
        ld a, (ix+4)        ; A = (8004h) = 81h
        out (porta), a      ; LED = 81h  (bit 0 aceso de novo)
        halt                ; Pausa: aluno vê 81h na memória

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt

        ld a, b             ; A = B  →  DEVE SER 81h!
        out (porta), a      ; LED = 81h  (B recebeu via SET, não via LD)
        halt                ; Pausa: aluno vê 81h em B de novo

        xor a               ; A = 0
        out (porta), a      ; LED = 00h
        halt

        jp main             ; Volta ao main
        end