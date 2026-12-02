
# 🚀 Exemplo Básico — Arquitetura de Computadores

Bem-vindo ao seu primeiro contato com a arquitetura de um computador! 

Este exemplo foi criado para iniciantes. Aqui, você vai entender na prática como um processador (o **Z80**) se comunica com a **memória RAM** e com os **periféricos de Entrada e Saída (I/O)**.

---

## 🎯 O que este programa faz?

O programa roda um loop infinito que:
1. Grava um valor crescente (0, 1, 2, 3...) na memória RAM.
2. Acende os LEDs das Portas A, C e E com esse valor (usando duas técnicas diferentes de I/O).
3. **Pausa a CPU** (usando a instrução `HALT`).
4. Aguarda você apertar o botão de **INT** ou **NMI** no Proteus.
5. Quando você aperta o botão, ele lê as chaves (switches) da Porta F e joga o valor lido nos LEDs da Porta A.
6. Incrementa o contador e volta para o início!

---

## 🗺️ Mapa de I/O Utilizado

| Porta | Endereço | Direção | Função no Exemplo |
|-------|----------|---------|-------------------|
| **Porta A** | `01h` | SAÍDA | LEDs (Mostra o contador ou as chaves) |
| **Porta C** | `10h` | SAÍDA | LEDs (Mostra o contador via I/O Indireto) |
| **Porta E** | `20h` | SAÍDA | LEDs (Mostra o contador via I/O Direto) |
| **Porta F** | `40h` | ENTRADA | Chaves (Switches) |

---

## 🧠 Conceitos que você vai aprender

### 1. Escrita na Memória RAM (`ld (hl), a`)
O registrador `HL` funciona como o "dedo" que aponta para um endereço na memória. Quando fazemos `ld (hl), a`, estamos dizendo: *"Z80, pegue o valor de A e guarde no endereço que o HL está apontando"*.

### 2. I/O Direto vs. I/O Indireto
*   **Direto (`out (porta), a`):** O endereço da porta está escrito direto no código (ex: `01h`). É como discar um número de telefone fixo.
*   **Indireto (`ld c, portc` e `out (c), a`):** O endereço da porta está guardado em um registrador (o `C`). É como salvar um número na agenda e depois ligar para ele. É uma técnica mais avançada e flexível!

### 3. A Instrução `HALT` e as Interrupções
O `HALT` "congela" a CPU para economizar energia. A única forma de acordá-la é gerando uma interrupção:
*   **INT (IM 1):** Interrupção mascarada (pode ser ignorada). O Z80 pula para o endereço `0038h`.
*   **NMI:** Interrupção não mascarada (não pode ser ignorada). O Z80 pula para o endereço `0066h`.

No nosso código, os vetores de interrupção só possuem `EI`/`RETI` e `RETN`. Eles servem apenas para "acordar" o Z80 e fazer ele voltar de onde parou!

### 4. Protegendo o Acumulador (`push af` / `pop af`)
Quando o Z80 acorda, ele precisa ler as chaves da Porta F. Mas para ler a Porta F, precisamos usar o acumulador `A`. Se usarmos o `A` para a leitura, perdemos o valor do nosso contador!
Por isso, usamos `push af` (salva o contador na pilha) antes de ler, e `pop af` (recupera o contador) depois. Isso é a base da **preservação de contexto**.

---

## 🕹️ Como testar no Proteus

1.  Monte o hardware (ou abra o esquema do projeto).
2.  Carregue o binário `.hex` no PIC.
3.  Rode a simulação.
4.  **Observe os LEDs:**
    *   Eles vão acender em binário (01h, 02h, 03h...).
    *   O programa vai parar (você verá o LED de `HALT` piscando).
5.  **Interaja com o Hardware:**
    *   Mude os switches da **Porta F** para qualquer valor (ex: `10101010b`).
    *   Aperte o botão de **INT** (ou NMI).
    *   **Mágica!** Os LEDs da Porta A vão mudar para o valor que você colocou nos switches, e depois o contador volta a rodar de onde parou.
6.  **No Monitor de Memória:** Se você abrir o monitor de RAM, verá os valores sendo gravados sequencialmente a partir do endereço `8000h`.

---

## 🏆 Desafio para o Aluno

Tente alterar o código Assembly para:
1.  Fazer o contador andar de 2 em 2 (ao invés de 1 em 1).
2.  Fazer o efeito de corrida de LEDs na Porta E ao invés de um contador binário.
3.  Ler a Porta F e inverter os bits antes de enviar para a Porta A.

---

## 🔌 Compatibilidade de Hardware

Este exemplo funciona perfeitamente nas duas versões do **Z80-EMU-PLUS**:
*   **Versão Original:** 40 MHz (PIC18F6722) — Binário: `main-rom.hex`
*   **Versão Nova:** 64 MHz (PIC18F67K22) — Binário: `main+rom+new+pic.hex` *(Recomendado para maior fluidez)*
