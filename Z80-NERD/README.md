
# 🧠 Z80-NERD — Instruções NÃO DOCUMENTADAS do Z80

> Para os fanáticos que não se contentam com o manual oficial da Zilog.

![Z80](https://img.shields.io/badge/CPU-Zilog%20Z80-blue)
![Emulator](https://img.shields.io/badge/Emulator-Z80--EMU--PLUS-green)
![Instructions](https://img.shields.io/badge/Undocumented-21%2B%20opcodes-orange)
![Platform](https://img.shields.io/badge/Platform-PIC18F6722%20%7C%20PIC18F67K22-red)
![License](https://img.shields.io/badge/License-Educational-lightgrey)

---

## 📖 Sobre esta pasta

Esta pasta reúne o material dedicado às **instruções não documentadas** do Zilog Z80 — aquelas que **não aparecem no manual oficial da Zilog**, mas que **funcionam no silício real** desde 1976. Elas são conhecidas por emuladores "raiz" e por programadores de demoscene do ZX Spectrum, e agora estão implementadas no **Z80-EMU-PLUS**.

Se você quer entender como o hardware real se comporta **além do datasheet**, este é o lugar.

---

## 🎯 O que está implementado

### 1. SLL (Shift Left Logical) — opcode `DD CB d 36` / `FD CB d 36`

O "primo perdido" do `SLA`. Desloca o byte para a esquerda e **força o bit 0 em 1** após o shift (o `SLA` força 0).

| Instrução | Opcode | Comportamento |
|-----------|--------|---------------|
| `SLA (IX+d)` | `DD CB d 26` | `x = (x << 1) AND 0xFE` |
| `SLL (IX+d)` | `DD CB d 36` | `x = (x << 1) OR  0x01`  **NAO DOCUMENTADA** |
| `SLA (IY+d)` | `FD CB d 26` | idem, em `(IY+d)` |
| `SLL (IY+d)` | `FD CB d 36` | idem, em `(IY+d)` |

**Flags afetadas:** S, Z, P/V, C (H=0, N=0) — idênticas ao SLA.

**Exemplo em ASM:**

```asm
LD (IX+5), 0x20              ; DD 36 05 20
DEFB 0DDh, 0CBh, 05h, 36h    ; SLL (IX+5): 0x20 vira 0x41
LD A, (IX+5)                 ; A = 0x41
OUT (01h), A                 ; porta A = 0x41  (OK)
```

---

### 2. DDCB / FDCB com cópia para registrador (r diferente de 6)

A família completa de instruções que copiam o resultado para um registrador de 8 bits quando o opcode final é diferente de `0x06 / 0x0E / ... / 0x36 / 0x3E`.

**Formato do opcode:**

```
DD CB d op    ->   op = operacao + destino
                   operacao: (op AND 0xF8)
                   destino:  (op AND 0x07)   B=0 C=1 D=2 E=3 H=4 L=5 (mem)=6 A=7
```

**Quando `destino` for diferente de 6:** o resultado é **escrito na memória** `(IX+d)` **E copiado** para o registrador `destino`.

| Opcodes | Comportamento |
|---------|---------------|
| `DD CB d 00+r` | RLC de `(IX+d)`, resultado em `r` |
| `DD CB d 08+r` | RRC de `(IX+d)`, resultado em `r` |
| `DD CB d 10+r` | RL  de `(IX+d)`, resultado em `r` |
| `DD CB d 18+r` | RR  de `(IX+d)`, resultado em `r` |
| `DD CB d 20+r` | SLA de `(IX+d)`, resultado em `r` |
| `DD CB d 28+r` | SRA de `(IX+d)`, resultado em `r` |
| `DD CB d 30+r` | SLL de `(IX+d)`, resultado em `r` |
| `DD CB d 38+r` | SRL de `(IX+d)`, resultado em `r` |
| `DD CB d 80+r` | RES bit de `(IX+d)`, resultado em `r` |
| `DD CB d C0+r` | SET bit de `(IX+d)`, resultado em `r` |

**Mesma família existe com `FD CB`** (opera em `IY+d`).

**Nota importante:** `BIT b,(IX+d)` **NAO** tem a forma "com copia para r". Apesar do opcode existir, o resultado **nunca e copiado para um registrador** — apenas os flags sao afetados. O `execute_ddcb()` do Z80-EMU-PLUS retorna corretamente antes do `write_memory` neste caso.

**Exemplo em ASM:**

```asm
LD (IX+5), 0xA5              ; DD 36 05 A5
DEFB 0DDh, 0CBh, 05h, 00h    ; RLC (IX+5) -> B
LD A, B                      ; A = 0x4B (resultado do RLC)
OUT (01h), A                 ; porta A = 0x4B  (OK)
```

---

## 🔬 O que NAO e possivel fazer (mas que circula por ai)

Alguns "mitos" sobre instrucoes nao documentadas que **nao se aplicam** ao Z80 real:

| Instrucao "mitica" | Realidade |
|--------------------|-----------|
| `IN (C)` — IN sem destino | Existe como opcode, mas nao ha destino para o dado; so afeta flags. **Implementada corretamente** como NOP implicito. |
| `OUT (C),0` — OUT com zero | Existe, mas envia `0x00` para a porta. **Nao documentada**, comportamento real. |
| `SL1` / `SLI` | Sao apenas outros nomes para `SLL`. Mesmo opcode `DD CB d 36`. |

---


---

## ✅ Testes de validacao

Todos os testes foram executados no **PIC real** e no **Proteus**, com leitura dos resultados via **portas de I/O** (LEDs).

| Teste | ASM | Resultado esperado | Status |
|-------|-----|--------------------|--------|
| RLC (IX+5) | `DD CB 05 06` | `0x4B` em A (de `0xA5`) | OK |
| RLC (IX+5) para B | `DD CB 05 00` | `0x4B` em B | OK |
| RLC (IY+5) | `FD CB 05 06` | `0x4B` em A | OK |
| SLL (IX+5) | `DD CB 05 36` | `0x41` em A (de `0x20`) | OK |

**Calculos de conferencia:**

- `RLC 0xA5 = 0x4B` (bit 7 = 1, entra no bit 0)
- `SLL 0x20 = 0x41` (bit 7 = 0, nao entra; mas bit 0 = 1)
- `RLC 0x01 = 0x02`
- `SLL 0x00 = 0x01` (nao documentada: bit 0 sempre = 1 apos SLL)

---

## 🚀 Como rodar os testes

1. Monte o hardware do Z80-EMU-PLUS (Proteus ou hardware real).
2. Grave o firmware `main+rom+nerdZ80.hex(PIC18F6722) ou main+rom+new+pic+nedZ80.hex(PIC18F67K22)`.
3. Use o ASM da secao **Testes de validacao** em qualquer assembler Z80.
4. Conecte LEDs nas portas `01h`, `10h` e `20h`.
5. Verifique os valores.

Ou simplesmente:

```asm
; Teste rapido de SLL (nao documentada)
LD (IX+0), 0x20
DEFB 0DDh, 0CBh, 00h, 36h    ; SLL (IX+0)
LD A, (IX+0)
OUT (01h), A                 ; porta A = 0x41
HALT
```

---

## 📚 Referencias

- **Z80 Undocumented Instructions** — Sean Young, "The Undocumented Z80 Documented" — http://www.z80.info/z80undoc.htm
- **Z80 CPU User Manual** — Zilog (documento oficial)
- **The Undocumented Z80 Documented** — Cristian Dinu — http://www.z80.info/zip/z80-documented.pdf
- **ZX Spectrum Demoscene** — uso pratico de SLL em efeitos visuais
- **Z80-EMU-PLUS** — https://lnkd.in/dc_tWRrw

---

## 🧪 Curiosidades

- **Por que SLL e util?** Em alguns efeitos graficos do ZX Spectrum, o `SLL` permite fazer shifts com um bit extra, criando padroes que o `SLA` nao gera.
- **Quantos opcodes nao documentados o Z80 tem?** Oficialmente, **0** (a Zilog nunca os documentou). Na pratica, **dezenas** — desde SLL ate as variacoes DDCB/FDCB com copia para registrador.
- **O Z80 ainda e fabricado?** Sim, em versoes modernas (Z84C00) para sistemas embarcados e projetos retro. E ainda roda as nao documentadas — o silicio nunca mudou nesse aspecto.

---

## 🤝 Contribuindo

Se voce descobrir mais algum comportamento nao documentado do Z80 que nao esteja implementado aqui, abra uma **issue** ou envie um **pull request** com:

1. Opcode exato (4 bytes para DDCB/FDCB)
2. Comportamento observado no hardware real (nao no emulador!)
3. Flags afetadas
4. Ciclos de clock
5. Exemplo minimo reproduzivel

---

## 👨‍💻 Autor

**Marcos Roberto Braga**

- Projeto: Z80-EMU-PLUS — https://lnkd.in/dc_tWRrw
- Emulador completo de Z80 em PIC18F6722 / PIC18F67K22
- Material didatico para o curso de Arquitetura de Computadores

---

## 📄 Licenca

Material **educacional**. Uso livre para fins didaticos, com atribuicao ao autor. Para uso comercial, entre em contato.

---

> _"O manual e o comeco da historia, nao o fim."_
> — Todo programador de Z80 que ja testou um opcode "invalido" no hardware real.
