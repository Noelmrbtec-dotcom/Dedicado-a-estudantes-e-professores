# Hardware — Z80-PIC (com PPI e USART 8250A)

Esta pasta contém os arquivos de hardware do emulador **Z80-PIC** com interface **PPI 8255** e **USART 8250A**: os esquemas do Proteus e os binários do PIC18F6722 (versão original) e do PIC18F67K22 (nova versão de 64 MHz).

---

## 🆕 Duas Versões de Hardware (40 MHz e 64 MHz)

O projeto evoluiu e agora conta com duas plataformas de hardware. Ambas executam os mesmos exemplos, mas a nova versão oferece uma performance muito superior.

- **Versão Original (40 MHz):** Baseada no PIC18F6722.
- **Versão Nova (64 MHz):** Baseada no PIC18F67K22. Oferece maior agilidade na simulação e no hardware real, mantendo total compatibilidade com o código.

---

## 📂 Conteúdo

| Arquivo | Descrição | Binário Compatível |
|---------|-----------|-------------------|
| `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-PPI-USART-8250A-NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN` | **Esquema NOVO (64 MHz)** — PIC18F67K22 com INT/NMI por hardware real (porta AND + Timer0) | `main+rom+new+pic.hex` |
| `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-PPI-USART-8250A-NMI-INT-HARDWARE.DSN` | **Esquema Original (40 MHz)** — PIC18F6722 com INT/NMI por hardware real | `main-rom.hex` |
| `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-PPI-USART-8250A.DSN` | Esquema ANTIGO — NMI por polling (pino RE4) | `old-main-rom.hex` |
| `main+rom+new+pic.hex` | **Binário NOVO (64 MHz)** — Otimizado para o PIC18F67K22 | `...NEW-PIC18F67K22.DSN` |
| `main-rom.hex` | **Binário Original (40 MHz)** — INT e NMI por hardware real (porta AND + Timer0). Interrompe instruções de bloco (LDIR, CPIR, OTIR, etc.) | `...NMI-INT-HARDWARE.DSN` |
| `old-main-rom.hex` | Binário ANTIGO (legado) — NMI por polling de software no pino **RE4** | `...8250A.DSN` |

---

## ⚠️ Correspondência Obrigatória Esquema ↔ Binário

Para o emulador funcionar corretamente, **use o binário com o esquema correspondente**:

| Se você quer usar... | Carregue o binário... | No esquema... |
|----------------------|----------------------|---------------|
| **Versão 64 MHz (Nova)** | `main+rom+new+pic.hex` | `...NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN` |
| **Versão 40 MHz (Original)** | `main-rom.hex` | `...NMI-INT-HARDWARE.DSN` |
| **NMI por Polling** (antigo/legado) | `old-main-rom.hex` | `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-PPI-USART-8250A.DSN` |

**Misturar esquema novo com binário antigo (ou vice-versa) NÃO funciona**, porque a pinagem das interrupções e o microcontrolador alvo são fisicamente diferentes.

---

## 🚀 O que mudou na Nova Versão (64 MHz)

- **Upgrade de MCU:** Migração do PIC18F6722 para o **PIC18F67K22**.
- **Clock de 64 MHz:** Ganho significativo de performance, deixando a emulação do barramento Z80 mais fluida e precisa.
- **Compatibilidade Total:** Todos os exemplos e rotinas de Assembly continuam funcionando perfeitamente.

## 🛠️ O que mudou nos binários de Hardware Real (INT/NMI)

- **INT e NMI por Hardware Real:** Os sinais de INT (RE3) e NMI (RE4) são combinados por uma porta AND (74LS08), e a saída vai para o pino **RA4** (Timer0). Quando qualquer uma das interrupções é acionada, o Timer0 gera uma interrupção real no PIC.
- **Identificação da Fonte:** A ISR do Timer0 lê os pinos originais (RE3 e RE4) para identificar qual interrupção disparou.
- **Interrupção em Blocos:** As 8 instruções de bloco (`LDIR`, `LDDR`, `CPIR`, `CPDR`, `INIR`, `INDR`, `OTIR`, `OTDR`) foram validadas com INT e NMI reais durante a execução.
- **Retomada de Contexto:** Após o `RETI`/`RETN`, o Z80 retoma a instrução de bloco exatamente de onde parou, sem perder o contador `BC` ou os ponteiros `HL`/`DE`.

## 📜 Sobre o binário antigo (`old-main-rom.hex`)

Este binário é mantido **apenas para referência histórica**. Nele, a NMI é detectada por **polling de software** no loop principal, então:
- A interrupção **não** é atendida durante instruções de bloco.
- O botão precisa ser pressionado por mais tempo (mais de 1 segundo) para ser detectado.

**Para novos testes e desenvolvimento, use sempre a versão nova (64 MHz) ou a original com hardware real (40 MHz).**

---

## 🔌 Mapeamento de I/O (PPI 8255 e USART 8250A)

| Dispositivo | Endereço Base | Descrição |
|-------------|--------------|-----------|
| **PPI 8255** | `00h – 03h` | Portas A, B, C e Controle |
| **USART 8250A** | `A definir` | Comunicação Serial (RS-232) |

*(Os endereços específicos estão documentados no esquema do Proteus.)*

## 🔧 Pinagem das Interrupções

| Esquema | Pino do PIC | Tipo de Interrupção |
|---------|-------------|---------------------|
| `...NEW-PIC18F67K22.DSN` (Novo) | **RA4** (Timer0) | Hardware real (porta AND + Timer0 como contador externo) |
| `...NMI-INT-HARDWARE.DSN` (Original) | **RA4** (Timer0) | Hardware real (porta AND + Timer0 como contador externo) |
| `...8250A.DSN` (Antigo) | **RE4** | Polling de software no `main()` |

### Lógica da Porta AND (Esquemas com Hardware Real)

```text
INT (Z80, RE3) ──┐
                 ├── 74LS08 (AND) ──→ RA4 (Timer0)
NMI (Z80, RE4) ──┘
