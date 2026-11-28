# Dell G15 5530 com i7-13650HX e RTX 3050 no macOS Tahoe

**Em 28/11/2026, o Tahoe 26.7.3 (25G342) está instalado no segundo NVMe e já chegou ao Finder com vídeo básico.** A instalação foi concluída com a EFI-Live-Release no pendrive. A Recuperação reconheceu o Wi-Fi e o SSD. No teste de 28/11, a EFI-Incremental com WhateverXe oficial 0.8.6 e Graphics 0.4.5 abriu a interface gráfica. A Intel continuou com vídeo básico (7 MB), sem aceleração Metal. O boot independente pelo NVMe segue em validação.

## Qual EFI usar

| Pasta | Origem e finalidade | Resultado registrado |
| --- | --- | --- |
| [EFI-Live-Release](EFI-Live-Release/) | Perfil Release construído seguindo a live de 18/11, adaptado ao ACPI e às portas USB deste Dell | Abriu a Recuperação, prosseguiu pelos reinícios do instalador e iniciou o volume `G15` no NVMe. É a referência de instalação. |
| [EFI-Incremental](EFI-Incremental/) | Derivada da Live Release para otimizar o Tahoe instalado no i7 | Abriu a interface gráfica com WhateverXe 0.8.6 e Graphics 0.4.5. O driver registrou conflito na tabela de portas da BIOS e o Tahoe continuou usando o framebuffer básico. |
| [EFI-Live-Debug](EFI-Live-Debug/) | Perfil Debug da mesma reconstrução da live, com log do OpenCore | Chegou à interface da Recuperação. A [comparação dos binários](docs/COMPARACAO-EFI-LIVE-DEBUG.md) identifica quais componentes são Debug ou Release. |
| [EFI](EFI/) | Linha derivada da EFI otimizada de Rodrigo Rangel, o **Rush** da comunidade Universo Hackintosh (`rodgod-rr` no GitHub, `rush05765` no Discord) | Rush documentou Metal no i5-13450HX com RTX 4050. Aqui a pasta também contém adaptações anteriores nos plists, ACPI e USB. [Árvore original desta revisão](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/tree/177f370/EFI) |

O equipamento deste fork tem BIOS 1.37.0, Intel UHD `8086:A78B` rev. 04 e RTX 3050 Laptop 6 GB `10DE:25EC`. O Windows fica no seu próprio SSD. Quem usar a EFI em outro G15 deve conferir a BIOS e a topologia ACPI/USB da própria máquina e gerar sua própria identidade SMBIOS. O dump e o mapa deste repositório correspondem ao notebook testado. [Hardware, BIOS e instalação](docs/HARDWARE-LOCAL.md) · [Fontes e dumps ACPI](acpi-native/README.md)

## Primeira otimização — três telas com aceleração

| Tela | Ligação física em modo híbrido | Validação no Tahoe |
| --- | --- | --- |
| Painel interno FHD, 1920 × 1080 a 120 Hz | eDP da Intel UHD | Já exibiu o Finder com vídeo básico. Verificar Metal e 120 Hz. |
| Monitor externo FHD, 1920 × 1080 | USB-C traseira da Intel, via adaptador HDMI | Verificar imagem estendida junto com o painel e Metal na Intel. |
| Samsung Odyssey G5, 2560 × 1440 | HDMI direto da RTX 3050 | Validar o driver da RTX e depois as três telas simultâneas em modo estendido. |

A sequência de teste começa pela Intel e termina na coexistência das duas GPUs. Consideramos a etapa concluída quando o Tahoe identificar os três monitores nas resoluções acima, o painel funcionar a 120 Hz e ambas as GPUs apresentarem aceleração Metal. [Perfil, procedimento e resultados gráficos](docs/EFI-INCREMENTAL.md)

## Relatos e referências

Ao relatar um teste no fórum, indique CPU, IDs das GPUs, BIOS, modo híbrido, EFI/commit, versões do kext e do pacote Graphics, telas conectadas e em qual delas apareceu o login. O relatório do coletor registra GPU, Metal e framebuffer. Revise os identificadores pessoais antes de publicar o relatório. [Coletor do fork](tools/macos-g15-diagnostico.sh)

Para reproduzir a instalação no i7, consulte o [roteiro local](docs/HARDWARE-LOCAL.md). Para comparar com o i5, consulte o [guia de Rush com instalação, pós-instalação e créditos](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/README.md) e o [histórico da EFI de Rush](CHANGELOG.md). A base desktop de Raptor Lake e as ferramentas em `tools/` têm documentação própria.
