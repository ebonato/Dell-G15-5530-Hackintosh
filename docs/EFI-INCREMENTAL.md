# EFI-Incremental — aceleração gráfica no Dell G15 i7

**Perfil preparado em 28/11/2026.** OpenCore 1.0.8, macOS Tahoe 26.7.3 no volume `G15`, SMBIOS `MacBookPro16,2`, Hybrid/Advanced Optimus ativo. A meta é Metal na UHD A78B para o painel e o USB-C, seguido de aceleração pela RTX 3050 no Samsung G5 via HDMI. [Hardware e quatro perfis](../README.md)

## O que já aconteceu no i7

| Perfil | Evidência local |
| --- | --- |
| Live Release | Instalação concluída e Finder com vídeo básico. Em modo híbrido, a Intel apareceu com 7 MB e `IONDRVFramebuffer`. |
| WhateverXe oficial 0.8.3 + Graphics 0.4.4 | Os kexts TGL carregaram e o AMFIAnchor registrou o injector. O IORegistry mostrou A78B selecionada, VBT no estado 7 (`Conflict`), painel inválido e zero instâncias de `IntelAccelerator`. |
| Fork de Rush sobre 0.8.3 (`bf35ea5`) + Graphics 0.4.4 | Houve tentativas com ajustes de modeset e com diagnóstico ampliado. No último teste o login ficou sem vídeo. A causa exata e o estado de Metal nesse boot continuam em aberto. |
| Oficial 0.8.6 + Graphics 0.4.5 | Próximo teste. O último recibo coletado no Tahoe era 0.4.4. A instalação do pacote novo e o resultado do boot precisam de confirmação no Dell. |

O [diário até a série 0.8.3](HISTORICO-VIDEO.md) preserva a sequência de tentativas, os plists usados e a interpretação dos logs.

## Por que testar a versão oficial

A 0.8.4 tratou casos de Metal ausente, portas USB-C ociosas que bloqueavam o vídeo inicial e problemas de transição do eDP. A 0.8.5 corrigiu outros casos de tela preta ou aceleração indisponível quando o macOS assumia o vídeo. A 0.8.6 traz ajustes de treinamento DisplayPort e sinalização de profundidade de cor. O parâmetro novo `-wex-tgl-edp-keep` é específico para Tiger Lake. O i7-13650HX usa o caminho Raptor Lake-S/HX. O parser oficial ainda rejeita registros divergentes para uma mesma porta. Se o estado 7 reaparecer, o primeiro ponto a comparar com o fork do Rush é a leitura da VBT da BIOS 1.37.0. [0.8.4](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.4) · [0.8.5](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.5) · [0.8.6](https://github.com/b00t0x/WhateverXe/releases/tag/0.8.6) · [Parser da 0.8.6](https://github.com/b00t0x/WhateverXe/blob/0.8.6/WhateverXe/kern_vbt.hpp)

Na Incremental, o kext RELEASE oficial substitui a build Debug do Rush. Foram retirados `-wex-g15-setmode-sleeponly` e `-wex-g15-noccs` (funções do fork) e `-wexdbg` (diagnóstico da build Debug). Para o teste, `-allow3d -disablegfxfirmware` habilitam o caminho gráfico indicado pelo projeto. O perfil usa o ajuste DVMT já testado, AMFIAnchor com seu injector e SIP `03080000`. `msgbuf=4194304 IGLogLevel=3` auxiliam a coleta. O pacote Graphics instala os componentes no macOS e reconstrói a coleção auxiliar de kexts. [Instruções do WhateverXe](https://github.com/b00t0x/WhateverXe/tree/0.8.6#installation) · [Graphics 0.4.5](https://github.com/b00t0x/WhateverXe-Graphics/releases/tag/v0.4.5)

## Teste no Tahoe instalado

1. Com o modo híbrido ativo, comece pelo painel interno e dê boot por **F12 → TAHOE → G15**. No desktop, abra `G15-Intel/WhateverXe-Graphics-0.4.5.pkg` no pendrive. Após o instalador concluir, reinicie pela mesma EFI. O boot anterior à instalação do pacote ainda usa a pilha antiga no SSD.
2. Se o primeiro boot apagar o painel antes de instalar o pacote, use a EFI oficial 0.8.3 guardada em `G15-Intel/EFI-WEX-Oficial`, que já chegou ao Finder com AMFIAnchor. Instale o pacote no volume G15 e retome a Incremental 0.8.6 para medir o resultado.
3. No Finder, confira a resolução, os 120 Hz e Metal em **Informações do Sistema → Gráficos/Monitores**. Execute o coletor abaixo. Confira no relatório o recibo Graphics 0.4.5, o kext 0.8.6, a VBT e uma instância de `IntelAccelerator`.
4. Com o monitor FHD no adaptador USB-C desde a partida, valide o desktop estendido junto com o painel. Se apenas o USB-C der imagem, rode o coletor por ele e registre qual tela ficou escura.
5. Com a Intel validada, avalie a RTX 3050 e o HDMI direto, com o Samsung G5 conectado desde a partida. O resultado de Rush com NullMoth 3.1 foi na RTX 4050. O teste final do i7 exige painel, USB-C e Samsung G5 estendidos ao mesmo tempo, com Metal nas duas GPUs.

```sh
/bin/bash "/Volumes/TAHOE/G15-Intel/diagnostico-tahoe.sh"
```

O relatório fica em `G15-Intel/diagnostico-tahoe-video.txt`. Os patches VA antigos da pasta `g15/` do pendrive pertencem a experiências com Graphics 0.4.4. Rush retirou duas dessas alterações após observar perda da decodificação H.264 por hardware no Tahoe 26.7.3. O teste da 0.4.5 usa o pacote oficial. [Histórico do Rush](../CHANGELOG.md)
