# EFI-Incremental — aceleração gráfica no Dell G15 i7

**Perfil preparado em 28/11/2026.** OpenCore 1.0.8, macOS Tahoe 26.7.3 no volume `G15`, SMBIOS `MacBookPro16,2`, Hybrid/Advanced Optimus ativo. A meta é Metal na UHD A78B para o painel e o USB-C, seguido de aceleração pela RTX 3050 no Samsung G5 via HDMI. [Hardware e quatro perfis](../README.md)

## TAHOE em 29/11 — Recuperação com vídeo básico

O teste somente VBT com CCS original terminou novamente sem imagem. Após um desligamento forçado, o OpenCore acusou erro de parse na tentativa de entrar na Recuperação. No Windows, o plist tinha 19 bytes diferentes, inclusive o primeiro caractere do XML. Os outros 175 arquivos da EFI coincidiam com a referência. A causa da corrupção e sua relação com a tela preta continuam indeterminadas. Os quatro logs mais recentes do OpenCore continham apenas zeros.

O pendrive agora inicia com um perfil temporário que altera somente a entrada de WhateverXe em Kernel/Add para desabilitada. A EFI-Incremental local conserva o perfil de teste VBT. O config temporário passou no ocvalidate 1.0.8, e os 92 blocos de BaseSystem.dmg corresponderam à chunklist. O CHKDSK em leitura indicou 16 KiB em duas cadeias perdidas. Há cópia de 612 arquivos no PC. O boot físico de Recuperação ainda precisa ser verificado.

Para recuperar os registros, escolha TAHOE pelo F12 e a entrada de Recuperação do macOS no OpenCore. Se necessário, pressione espaço no seletor para mostrar entradas auxiliares. Monte o volume de Dados de G15 e execute o coletor com --data-volume como no exemplo abaixo. Como o WhateverXe está desativado nesse boot, o coletor ao vivo da VBT não terá TGLVBT para exportar.

## Perfil de teste guardado — VBT com CCS original

O perfil VBT guardado no pendrive e a EFI-Incremental local usam **WhateverXe 0.8.6 DEBUG `12acd1f`**, UUID `2A9BA090-E0CC-357B-9D1B-64F4D79ADED3`. O pacote instalado no macOS é Graphics 0.4.5. O perfil usa `-wexdbg -wex-g15-vbt-only` e o driver Apple mantém sua escolha de CCS. No fork, o preset conserva a correção de duplicatas externas na VBT e a instrumentação que pode gravar o estado da GPU após uma falha. As demais intervenções do G15 ficam desligadas. [CI DEBUG e RELEASE](https://github.com/ebonato/WhateverXe/actions/runs/46201265846) · [Tabela dos controles individuais](https://github.com/ebonato/WhateverXe/blob/12acd1f/docs/g15-i7.md)

1. Ligue em modo híbrido, apenas com o painel interno. No menu F12, escolha **TAHOE → G15**. Registre se o painel chega ao login e se o Num Lock responde. Durante o verbose, procure `G15 controls vbtOnly=1` e a decisão de `Multi-Context (Compute Command Streamer)`. A build anterior anunciou `Enabled` com esse mesmo pacote Graphics.
2. Se abrir o Finder, rode o coletor abaixo e confira `G15VBTOnly`, `WhateverXeFirmwarePorts`, `IntelAccelerator` e Metal. O arquivo de hang só aparece se o driver passar pela detecção de falta de progresso ou pelo reset e conseguir gravar no volume.

```sh
sudo /bin/bash "/Volumes/TAHOE/G15-Intel/diagnostico-tahoe.sh"
```

3. Se a tela apagar, entre na Recuperação e monte o volume de Dados do G15 no Utilitário de Disco. No Terminal, use o nome que aparecer em `/Volumes`. O exemplo abaixo copia os arquivos persistentes da instalação para uma pasta `whateverxe-…` nova no pendrive. Cada coleta preserva os arquivos das anteriores.

```sh
/bin/bash "/Volumes/TAHOE/G15-Intel/diagnostico-tahoe.sh" --data-volume "/Volumes/G15 - Data"
```

4. Para o segundo teste, `G15-Intel/config-vbt-noccs-12acd1f.plist` contém a mesma configuração com um argumento a mais, `-wex-g15-noccs`. Ele direciona a computação para o RCS e deixa o GGTT na mesma condição do primeiro teste. Para ativá-lo, copie esse plist sobre `EFI/OC/config.plist` do TAHOE. `G15-Intel/config-vbt-12acd1f.plist` restaura o primeiro teste. A build anterior filmada e seu plist ficaram em `G15-Intel/backup-d8c27b7` com a estrutura relativa a `EFI/OC`.

## Resultado do teste físico de 28/11 com a build combinada

O login ficou sem imagem nas duas tentativas relatadas, uma com o adaptador USB-C → HDMI ligado ao monitor e outra com ele desconectado. Os quadros são de uma gravação. A ordem abaixo usa os sufixos dos arquivos como posições aproximadas em milissegundos. A ligação do monitor na tentativa filmada ficou indeterminada.

| Posição no vídeo | Evidência |
| --- | --- |
| 13,378 s | O APFS conclui a montagem de `G15 - Data` e o launchd executa tarefas do sistema. |
| 18,410 s | Aparecem mensagens de AppleKeyStore e AMFI. A inicialização continua nos quadros seguintes. |
| 21,825 s | O WhateverXe reconhece a A78B, indica `FB-only=0` e seleciona o driver TGL. O log informa 64 MB de DVMT pré-alocada. |
| 22,508 s | O probe de IntelAccelerator encontra a A78B rev. 04. Aparecem `TGL framebuffer start entered`, `ddi=0 mode=1` e a entrada na alocação de recursos. O retorno do framebuffer fica fora dos quadros. |
| 25,391 s | O driver Intel informa que o firmware gráfico foi desabilitado pela NVRAM, seleciona o scheduler host preemptivo e habilita o Compute Command Streamer. |
| 26,190 s | O WhateverXe registra a conclusão das etapas 5 e 6 e retorno 1 da inicialização do acelerador. Outros serviços continuam emitindo mensagens. |
| 26,457 s | O driver informa multi-contexto CCS habilitado e scheduler host preemptivo. `TGL accelerator start returned 1` registra sucesso da chamada nativa de inicialização do acelerador. |
| 29,956 s | AMFI registra o aviso não fatal para o plugin CertPrune do XProtect. A sequência mostra varredura de Wi-Fi e atividade de serviços depois do aviso. |
| 31,422 s | MobileSoftwareUpdate conclui uma reversão para o snapshot 359. Há atividade de Wi-Fi e de outros serviços depois da inicialização do acelerador. |

O boot oficial 0.8.6 com imagem havia registrado conflito de portas na VBT, 7 MB e `IONDRVFramebuffer`. O parser do fork tolera duplicatas externas sob condições específicas. Isso pode explicar por que este boot avançou até iniciar o acelerador. Ainda faltam o estado da VBT deste boot, o resultado do modeset do painel e a atividade do WindowServer na transição para o login. Os quadros também não permitem verificar Metal ou determinar se o sistema inteiro parou quando a imagem sumiu. Os seis logs de OpenCore mais recentes examinados no TAHOE tinham 262.144 bytes cada, todos zero. O relatório do Finder anterior continua sendo a referência da versão oficial. [Tratamento da VBT](https://github.com/ebonato/WhateverXe/blob/d8c27b7/WhateverXe/kern_vbt.hpp) · [Retorno do acelerador](https://github.com/ebonato/WhateverXe/blob/d8c27b7/WhateverXe/kern_xe.cpp#L16333)

[Comparação integral dos forks e próximos testes](COMPARACAO-WHATEVERXE-0.8.6.md)

## O que já aconteceu no i7

| Perfil | Evidência local |
| --- | --- |
| Live Release | Instalação concluída e Finder com vídeo básico. Em modo híbrido, a Intel apareceu com 7 MB e `IONDRVFramebuffer`. |
| WhateverXe oficial 0.8.3 + Graphics 0.4.4 | Os kexts TGL carregaram e o AMFIAnchor registrou o injector. O IORegistry mostrou A78B selecionada, VBT no estado 7 (`Conflict`), painel inválido e zero instâncias de `IntelAccelerator`. |
| Fork de Rush sobre 0.8.3 (`bf35ea5`) + Graphics 0.4.4 | Houve tentativas com ajustes de modeset e com diagnóstico ampliado. No último teste o login ficou sem vídeo. A causa exata e o estado de Metal nesse boot continuam em aberto. |
| Oficial 0.8.6 + Graphics 0.4.5 | Após instalar o pacote e reiniciar, a interface gráfica abriu. O recibo confirmou 0.4.5, o kernel carregou o WhateverXe 0.8.6 e os drivers TGL. A A78B continuou com 7 MB, framebuffer básico e zero instâncias de IntelAccelerator. |

O [diário até a série 0.8.3](HISTORICO-VIDEO.md) preserva a sequência de tentativas, os plists usados e a interpretação dos logs.

## Diagnóstico após o reinício de 28/11/2026

O relatório do Tahoe 26.7.3 (25G342) mostra que o AMFIAnchor aceitou o injector de b00t0x e que a seleção automática encontrou a Intel `8086:A78B` rev. 04. O kernel carregou `AppleIntelTGLCompat`, `AppleIntelTGLGraphicsFramebuffer` e `AppleIntelTGLGraphics`. No IORegistry, o painel continuou em `IGPU@2/.Display_boot` com `IONDRVFramebuffer`. As consultas por `AppleIntelFramebufferController`, `AppleIntelFramebuffer` e `IntelAccelerator` retornaram vazias.

| Configuração | Evidência deste teste |
| --- | --- |
| Lilu 1.7.2, seguido do WhateverXe RELEASE 0.8.6 | Ordem conferida no perfil. O relatório do kernel identifica o WhateverXe 0.8.6 carregado. |
| `-allow3d -disablegfxfirmware` | Ambos aparecem nos argumentos efetivos do Tahoe. |
| DVMT | `-igfxdvmt` chegou ao kernel. A iGPU recebeu `framebuffer-patch-enable=01000000` e `framebuffer-stolenmem=0000C003`. O relatório confirma a aplicação do ajuste de 60 MiB. A reserva física da BIOS precisa de verificação independente. |
| AMFI e SIP | A âncora de b00t0x foi aceita, com zero rejeições. O perfil configura `csr-active-config=03080000` e mantém o AMFIPass comum desativado. O coletor desta rodada não mediu o SIP efetivo. |

A 0.8.6 reproduziu o estado 7 de `WhateverXeFirmwarePorts` registrado no histórico da 0.8.3. O estado 7 é `Conflict`: o parser encontrou descrições diferentes para a mesma porta lógica e encerrou a leitura. O perfil de painel publicado também ficou inválido. A captura identifica o conflito, mas não individualiza os dois registros divergentes. O próximo ponto de investigação é comparar esses registros na VBT desta máquina com a decisão do parser oficial e o tratamento do fork de Rush. Os dois logs do OpenCore desta rodada contêm apenas zeros e o Tahoe negou acesso ao buffer de `dmesg`. [Parser da versão testada](https://github.com/b00t0x/WhateverXe/blob/0.8.6/WhateverXe/kern_vbt.hpp)

## Coleta da VBT da BIOS 1.37.0

A Video BIOS Table (VBT) descreve a ligação das saídas da Intel, inclusive o painel eDP. O diagnóstico do i7 contém uma OpRegion Intel 2.1 com 8.192 bytes. O campo RVDA aponta para o deslocamento relativo 0x2000 e RVDS indica 8.704 bytes. Assim, a VBT começa logo depois do último byte capturado. Na 0.8.6, o WhateverXe só publica a propriedade TGLVBT após aceitar a tabela. [Leitura no WhateverXe](https://github.com/b00t0x/WhateverXe/blob/0.8.6/WhateverXe/kern_firmware.cpp) · [Formato da OpRegion no driver Intel](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/i915/display/intel_opregion.c)

1. Com a BIOS no mesmo modo híbrido do teste, inicie uma sessão Linux live **no Dell** a partir de outra mídia. Por exemplo, escolha **Experimentar Ubuntu** pelo F12.
2. Abra o volume TAHOE no gerenciador de arquivos. Na pasta G15-Intel, abra um Terminal e execute o comando abaixo. O coletor requer Bash, Python 3 e o driver Intel ativo. Ele identifica a GPU pelo endereço PCI e pelo ID 8086:A78B, lê o arquivo i915_vbt exportado pelo kernel e verifica o cabeçalho e o tamanho do bloco BDB.
3. Aguarde a mensagem com o caminho e o SHA-256. O arquivo `vbt-A78B-<hash>.bin` fica ao lado do coletor no TAHOE. Ejete o volume antes de reiniciar. Compare os descritores de porta desse arquivo com o tratamento do parser oficial e do fork de Rush. [Coletor](../tools/coletar-vbt.sh) · [Exportação da VBT pelo Linux](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/i915/display/intel_bios.c)

```sh
sudo bash ./coletar-vbt.sh
```

## Por que testar a versão oficial

A 0.8.4 tratou casos de Metal ausente, portas USB-C ociosas que bloqueavam o vídeo inicial e problemas de transição do eDP. A 0.8.5 corrigiu outros casos de tela preta ou aceleração indisponível quando o macOS assumia o vídeo. A 0.8.6 traz ajustes de treinamento DisplayPort e sinalização de profundidade de cor. O parâmetro novo `-wex-tgl-edp-keep` é específico para Tiger Lake. O i7-13650HX usa o caminho Raptor Lake-S/HX. O parser oficial ainda rejeita registros divergentes para uma mesma porta. [0.8.4](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.4) · [0.8.5](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.5) · [0.8.6](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.6) · [Parser da 0.8.6](https://github.com/b00t0x/WhateverXe/blob/0.8.6/WhateverXe/kern_vbt.hpp)

No teste oficial anterior, o kext RELEASE oficial substituiu a build Debug do Rush. Foram retirados `-wex-g15-setmode-sleeponly` e `-wex-g15-noccs` (funções do fork) e `-wexdbg` (diagnóstico da build Debug). Para o teste, `-allow3d -disablegfxfirmware` habilitam o caminho gráfico indicado pelo projeto. O perfil usa o ajuste DVMT já testado, AMFIAnchor com seu injector e SIP `03080000`. `msgbuf=4194304 IGLogLevel=3` auxiliam a coleta. O pacote Graphics instala os componentes no macOS e reconstrói a coleção auxiliar de kexts. [Instruções do WhateverXe](https://github.com/b00t0x/WhateverXe/tree/0.8.6#installation) · [Graphics 0.4.5](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.5)

## Como reproduzir o perfil oficial anterior

1. Com o modo híbrido ativo, comece pelo painel interno e dê boot por **F12 → TAHOE → G15**. No desktop, abra `G15-Intel/WhateverXe-Graphics-0.4.5.pkg` no pendrive. Após o instalador concluir, reinicie pela mesma EFI. O boot anterior à instalação do pacote ainda usa a pilha antiga no SSD.
2. Se o primeiro boot apagar o painel antes de instalar o pacote, use a EFI oficial 0.8.3 guardada em `G15-Intel/EFI-WEX-Oficial`, que já chegou ao Finder com AMFIAnchor. Instale o pacote no volume G15 e retome a Incremental 0.8.6 para medir o resultado.
3. No Finder, confira a resolução, os 120 Hz e Metal em **Informações do Sistema → Gráficos/Monitores**. Execute o coletor abaixo. Confira no relatório o recibo Graphics 0.4.5, o kext 0.8.6, a VBT e uma instância de `IntelAccelerator`.
4. Com o monitor FHD no adaptador USB-C desde a partida, valide o desktop estendido junto com o painel. Se apenas o USB-C der imagem, rode o coletor por ele e registre qual tela ficou escura.
5. Com a Intel validada, avalie a RTX 3050 e o HDMI direto, com o Samsung G5 conectado desde a partida. O resultado de Rush com NullMoth 3.1 foi na RTX 4050. O teste final do i7 exige painel, USB-C e Samsung G5 estendidos ao mesmo tempo, com Metal nas duas GPUs.

```sh
/bin/bash "/Volumes/TAHOE/G15-Intel/diagnostico-tahoe.sh"
```

O relatório fica em `G15-Intel/diagnostico-tahoe-video.txt`. Os patches VA antigos da pasta `g15/` do pendrive pertencem a experiências com Graphics 0.4.4. Rush retirou duas dessas alterações após observar perda da decodificação H.264 por hardware no Tahoe 26.7.3. O teste da 0.4.5 usa o pacote oficial. [Histórico do Rush](../CHANGELOG.md)
