# Z80-PIC — Emulador de Z80 para Ensino de Arquitetura de Computadores

![Platform](https://img.shields.io/badge/platform-PIC18F6722%20%7C%20PIC18F67K22-blue)
![CPU](https://img.shields.io/badge/CPU-Zilog%20Z80-red)
![Instructions](https://img.shields.io/badge/Instructions-244%20%2B%20Extensions-brightgreen)
![Completeness](https://img.shields.io/badge/Completeness-100%25-success)
![License](https://img.shields.io/badge/license-MIT-blue)

---

## 📖 Sobre este repositório

Este repositório é dedicado ao **ensino de arquitetura de computadores** usando o processador **Zilog Z80** como ferramenta didática.

Aqui você encontra:

- **Arquivos `.hex`** do emulador Z80-PIC:
  - Versão original para o PIC18F6722 (`main-rom.hex`).
  - **NOVA Versão** otimizada para o PIC18F67K22 (`main+rom+new+pic.hex`).
- **Esquemas do Proteus** para simulação (versões antigas e novas).
- **Programas de exemplo em assembly Z80** para testar o emulador.

**O código-fonte do emulador não está disponível publicamente.** Este repositório disponibiliza apenas os binários e os exemplos, para que alunos e professores possam **usar** o emulador, mas não modificá-lo.

---

## 🎯 Objetivo pedagógico

O Z80 é um dos processadores mais importantes da história da computação. Seu conjunto de instruções é **didático**, seu **barramento é explícito**, e seu comportamento é **determinístico**.

Este emulador permite que alunos e professores:

1. **Visualizem o funcionamento da arquitetura von Neumann** (memória unificada para dados e instruções)
2. **Executem programas em assembly Z80** e vejam o resultado em tempo real
3. **Observem o estado do barramento** (MREQ, IOREQ, RD, WR, M1, etc.)
4. **Compreendam o ciclo de instrução** (fetch-decode-execute) na prática
5. **Testem conceitos de interrupção, I/O e temporização**

---

## 🆕 Atualização de Hardware: 64 MHz com PIC18F67K22

O projeto foi atualizado para suportar o microcontrolador **PIC18F67K22**, rodando a impressionantes **64 MHz**! Isso representa um salto significativo de performance tanto na simulação no Proteus quanto no hardware real, permitindo uma emulação ainda mais fluida e precisa do Z80.

### Novos Esquemas e Binário:
- **Novo Binário:** `main+rom+new+pic.hex`
- **Esquema com Emulação de Vetores:** `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-M2-VETORES-NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN`
- **Esquema com Periféricos (PPI + UART):** `Z80-PIC18F-EMU-MAPEADO-POR-MREQ+ROM-PPI-USART-8250A-NMI-INT-HARDWARE-NEW-PIC18F67K22.DSN`

---

## 🆕 Interrupções por Hardware Real (INT e NMI)

O Z80-EMU implementa **interrupções reais de hardware** usando o Timer0 do PIC como contador externo no pino RA4. Os sinais de **INT** (RE3) e **NMI** (RE4) são combinados por uma porta AND (74LS08) e conectados ao RA4.

### Como funciona

    INT (Z80, RE3) ──┐
                     ├── 74LS08 (AND) ──→ RA4 (Timer0)
    NMI (Z80, RE4) ──┘

- Quando **qualquer** interrupção é acionada, a saída da AND vai para 0.
- O Timer0 detecta a borda de descida e gera uma **interrupção real** no PIC.
- A ISR lê RE3 e RE4 para identificar a fonte (INT ou NMI).
- O emulador pausa a execução, empilha o PC do Z80 e salta para o vetor correto (`0x0038` para INT, `0x0066` para NMI).
- Após `RETI`/`RETN`, o Z80 **retoma a execução exatamente de onde parou**.

### O que foi validado

- **8 instruções de bloco** (`LDIR`, `LDDR`, `CPIR`, `CPDR`, `INIR`, `INDR`, `OTIR`, `OTDR`) interrompidas por **INT e NMI reais** durante a execução.
- **Contexto preservado:** `BC`, `HL`, `DE` e flags não são corrompidos.
- **Fidelidade ao Z80 real:** o comportamento é idêntico ao silício da Zilog, que testa os pinos INT/NMI a cada ciclo de máquina.

---

## ⚠️ Limitações e Versões Conhecidas

### 1. Versões de Binário e Esquemas (Novos vs. Antigos)

Para garantir a compatibilidade e a evolução do projeto, os arquivos antigos foram mantidos:

**Versão NOVA (PIC18F67K22 - 64 MHz):**
- Usa o binário: `main+rom+new+pic.hex`
- Esquemas: `...NEW-PIC18F67K22.DSN`
- **Recomendação:** Melhor performance e timing.

**Versão ANTIGA (PIC18F6722 - 40 MHz):**
- Usa o binário: `main-rom.hex` (versão de hardware real) e `old-main-rom.hex` (polling de software).
- Esquemas: `...NMI-INT-HARDWARE.DSN`
- **Recomendação:** Use `main-rom.hex` com o esquema do Proteus que inclui a porta AND.

### 2. Outras Observações

- O emulador roda a **~100 kHz com debug ativado** (para fins didáticos) e **~4 MHz sem debug** (versão interna, não distribuída). Com o novo PIC18F67K22 a 64 MHz, a performance sem debug é ainda maior.
- O foco do projeto é o **ensino** e a **visualização do barramento**, não a execução em alta velocidade.

---

## 💚 Contribuição voluntária

O desenvolvimento do emulador Z80-PIC levou meses de trabalho, e a documentação continua sendo refinada. Se este material foi útil para você (ou para seus alunos), e você deseja contribuir voluntariamente para que o projeto continue evoluindo, considere uma doação.

**Não é obrigatório.** O projeto permanece livre e acessível para todos, independentemente de qualquer contribuição.

### Como contribuir

- **PIX:** 15481313855
- **PayPal:** noelmrb_tec@yahoo.com
 
### Outras formas de contribuir (sem dinheiro)

• Compartilhar o projeto nas redes sociais  
• Enviar feedback ou sugestões  
• Reportar bugs ou problemas  
• Citar o projeto em trabalhos acadêmicos  
• Usar em sala de aula e contar como foi

Toda contribuição — financeira ou não — é muito bem-vinda! 🙏
