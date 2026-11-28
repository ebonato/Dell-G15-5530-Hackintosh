# EFI-Incremental — aceleração gráfica no Dell G15 i7

**Perfil preparado em 28/11/2026.** OpenCore 1.0.8, macOS Tahoe 26.7.3 no volume `G15`, SMBIOS `MacBookPro16,2`, Hybrid/Advanced Optimus ativo. A meta é Metal na UHD A78B para o painel e o USB-C, seguido de aceleração pela RTX 3050 no Samsung G5 via HDMI. [Hardware e quatro perfis](../README.md)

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

Na Incremental, o kext RELEASE oficial substitui a build Debug do Rush. Foram retirados `-wex-g15-setmode-sleeponly` e `-wex-g15-noccs` (funções do fork) e `-wexdbg` (diagnóstico da build Debug). Para o teste, `-allow3d -disablegfxfirmware` habilitam o caminho gráfico indicado pelo projeto. O perfil usa o ajuste DVMT já testado, AMFIAnchor com seu injector e SIP `03080000`. `msgbuf=4194304 IGLogLevel=3` auxiliam a coleta. O pacote Graphics instala os componentes no macOS e reconstrói a coleção auxiliar de kexts. [Instruções do WhateverXe](https://github.com/b00t0x/WhateverXe/tree/0.8.6#installation) · [Graphics 0.4.5](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.5)

## Como reproduzir o teste no Tahoe instalado

1. Com o modo híbrido ativo, comece pelo painel interno e dê boot por **F12 → TAHOE → G15**. No desktop, abra `G15-Intel/WhateverXe-Graphics-0.4.5.pkg` no pendrive. Após o instalador concluir, reinicie pela mesma EFI. O boot anterior à instalação do pacote ainda usa a pilha antiga no SSD.
2. Se o primeiro boot apagar o painel antes de instalar o pacote, use a EFI oficial 0.8.3 guardada em `G15-Intel/EFI-WEX-Oficial`, que já chegou ao Finder com AMFIAnchor. Instale o pacote no volume G15 e retome a Incremental 0.8.6 para medir o resultado.
3. No Finder, confira a resolução, os 120 Hz e Metal em **Informações do Sistema → Gráficos/Monitores**. Execute o coletor abaixo. Confira no relatório o recibo Graphics 0.4.5, o kext 0.8.6, a VBT e uma instância de `IntelAccelerator`.
4. Com o monitor FHD no adaptador USB-C desde a partida, valide o desktop estendido junto com o painel. Se apenas o USB-C der imagem, rode o coletor por ele e registre qual tela ficou escura.
5. Com a Intel validada, avalie a RTX 3050 e o HDMI direto, com o Samsung G5 conectado desde a partida. O resultado de Rush com NullMoth 3.1 foi na RTX 4050. O teste final do i7 exige painel, USB-C e Samsung G5 estendidos ao mesmo tempo, com Metal nas duas GPUs.

```sh
/bin/bash "/Volumes/TAHOE/G15-Intel/diagnostico-tahoe.sh"
```

O relatório fica em `G15-Intel/diagnostico-tahoe-video.txt`. Os patches VA antigos da pasta `g15/` do pendrive pertencem a experiências com Graphics 0.4.4. Rush retirou duas dessas alterações após observar perda da decodificação H.264 por hardware no Tahoe 26.7.3. O teste da 0.4.5 usa o pacote oficial. [Histórico do Rush](../CHANGELOG.md)
