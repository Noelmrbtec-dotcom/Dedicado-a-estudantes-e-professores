; =================================================================================
; EXEMPLO BÁSICO DE ARQUITETURA DE COMPUTADORES (Z80-EMU-PLUS)
; Autor: Marcos Roberto Braga
; Aluno: Pedro Henrique Cerqueira Braga
;
; OBJETIVO:
;   Iniciar o aluno em tecnologia! Envolvendo arquitetura de computadores.
;   Este exemplo demonstra, de forma simples, como o Z80 se comunica com a
;   memória RAM e com diferentes portas de I/O (entrada/saída).
;
; MAPA DE I/O (Conforme definido no esquema):
;   Porta A (01h) = Saída (LEDs)
;   Porta C (10h) = Saída (LEDs)
;   Porta E (20h) = Saída (LEDs)
;   Porta F (40h) = Entrada (CHAVES)
; =================================================================================

; ---------------------------------------------------------------------------------
; Definição dos endereços de I/O (constantes para facilitar a leitura)
; ---------------------------------------------------------------------------------
porta   = 01h      ; Porta A - Saída
portc   = 10h      ; Porta C - Saída
porte   = 20h      ; Porta E - Saída
portf   = 40h      ; Porta F - Entrada

; ==================================================================================
; --- Vetores de Interrupção ---
; ==================================================================================
    org 0000h      ; Endereço de RESET (onde o Z80 começa ao ligar)
    jp init        ; Pula para o início do programa principal

    org 0038h      ; Endereço fixo da INT IM 1(Maskable Interrupt)
    ei             ; Rearma interrupção
    reti           ; Se ocorrer uma INT, apenas retorna (ignora)

    org 0066h      ; Endereço fixo da NMI (Non-Maskable Interrupt)
    retn           ; Se ocorrer uma NMI, apenas retorna (ignora)


; ==================================================================================
; --- Programa Principal ---
; ==================================================================================
    org 0100h      ; Endereço convencional para início de programas (CP/M)
init:
    ld sp, 0FFFFh  ; Inicializa o Stack Pointer (SP) no topo da RAM.
                   ; A pilha cresce para baixo. É essencial para chamadas de sub-rotina.

    ld a, 01h      ; Carrega o acumulador A com o valor inicial 01h.
                   ; Este será o nosso "contador" que vai incrementar.

    ld hl, 8000h   ; Carrega o par HL com o endereço 8000h (início da RAM).
                   ; HL será o ponteiro que percorrerá a memória.
    IM 1           ; Configura interrupção modo IM 1(Vetor 0038h).
    ei             ; Abilita interrupções configuradas.

; ---------------------------------------------------------------------------------
; --- Loop Principal (A Ação) ---
; ---------------------------------------------------------------------------------
init2:
    ; 1. ESCREVENDO NA MEMÓRIA RAM
    ld (hl), a     ; Armazena o valor de A na memória apontada por HL.
                   ; Ex: Se A=01h e HL=8000h, então (8000h) = 01h.

    ; 2. ESCREVENDO NA PORTA A (I/O DIRETO)
    out (porta), a ; Envia o valor de A para a porta de I/O 01h.
                   ; Os LEDs conectados à Porta A acenderão conforme o binário.

    ; 3. ESCREVENDO NA PORTA E (I/O DIRETO)
    out (porte), a ; Envia o valor de A para a porta de I/O 20h.
                   ; Isso prova que o Z80 pode escrever em múltiplas portas.

    ; 4. ESCREVENDO NA PORTA C (I/O INDIRETO)
    ld c, portc    ; Carrega o registrador C com o endereço da porta (10h).
    out (c), a     ; Envia o valor de A para a porta apontada por C (10h).
                   ; Esta é uma técnica avançada: o endereço da porta está em um registrador.

    ; 5. PARADA E RETOMADA (DIDÁTICA)
    halt           ; Para a CPU. O Z80 fica congelado aguardando uma interrupção.
                   ; No emulador, o LED HALT pisca. Os LEDs das portas
                   ; permanecem acesos com o valor atual.

    ; 6. PRESERVA ACUMULADOR, LÊ PORTF(40h) e ESCREVE NO PORTA(02h)
    push af        ; Preserva acumulador para não corromper contador.
    in a,(portf)   ; Carrega acumulador com valor do portf(40h).
    out (porta),a  ; Sobre esvreve valor do contador por valor persente no portf(40h).
    pop af         ; Recupera acumulador com o contador correto.

    ; 7. INCREMENTANDO OS PONTEIROS E O CONTADOR
    inc hl         ; Incrementa HL para apontar para o próximo endereço da RAM.
                   ; Ex: de 8000h para 8001h.
    inc a          ; Incrementa o valor de A (01h -> 02h -> 03h...).


    jp init2       ; Se a CPU for "acordada" (por uma interrupção(NMI/INT)), ela
                   ; executa este salto e volta ao início do loop.

.end               ; Fim do programa