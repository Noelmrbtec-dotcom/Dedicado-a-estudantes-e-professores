# 🧪 Exemplos sem PPI — Z80-PIC

Exemplos de instruções do Z80 testadas em hardware **sem PPI 8255**,
usando latches discretos para as portas de entrada e saída.

## 🎯 Objetivo

Demonstrar o funcionamento das instruções do Z80 que dependem de
portas de I/O, sem a limitação do modelo da PPI 8255 em simuladores.

---

## 🆕 Duas Versões de Hardware (Compatibilidade Total)

Assim como os demais exemplos do projeto, todos os códigos desta pasta são **100% compatíveis com as duas versões do hardware**. A diferença entre elas é apenas a performance de execução:

- **Versão Original (PIC18F6722 - 40 MHz):** Utiliza o binário `main-rom.hex` e o esquema `...NMI-INT-HARDWARE.DSN`. Executa os exemplos com a velocidade original do projeto.
- **Versão Nova (PIC18F67K22 - 64 MHz):** Utiliza o binário `main+rom+new+pic.hex` e o esquema `...M2-VETORES-NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN`. Executa os mesmos exemplos com maior agilidade e fluidez, graças ao clock de 64 MHz.

*(Você pode escolher qualquer uma das versões para testar os exemplos, ambas funcionarão perfeitamente)*.

### Arquivos desta pasta:
- **Binário (40 MHz):** `main-rom.hex`
- **Binário (64 MHz):** `main+rom+new+pic.hex`
- **Esquema Original (40 MHz):** `...NMI-INT-HARDWARE.DSN`
- **Esquema Novo (64 MHz):** `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-M2-VETORES-NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN`

---

## 💾 Mapa de Memória Principal

| Componente | Endereço | Tamanho | Descrição |
|------------|----------|---------|-----------|
| **ROM** | `0000h` - `7FFFh` | 32 KB | Programa e vetores (firmware) |
| **RAM** | `8000h` - `FFFFh` | 32 KB | Dados, pilha e variáveis |


## 🔌 Mapeamento de I/O

| Porta | Endereço | Direção |
|-------|----------|---------|
| Porta A | `01h` | SAÍDA |
| Porta B | `02h` | ENTRADA |
| Porta C | `10h` | SAÍDA |

**Hardware**: portas discretas com latches (74LS273, 74LS373, 74LS374) ou
buffers tri-state (74LS244, 74LS245).
