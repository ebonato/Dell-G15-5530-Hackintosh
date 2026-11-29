# EFI de Rush e EFI-Incremental no Dell G15 5530

**28 de novembro de 2026 · Tahoe 26.7.3 · teste da Intel A78B.** Comparei a pasta `EFI` publicada por Rodrigo Rangel (Rush), revisão `177f370` confirmada como ponta de `main`, com a pasta de trabalho `EFI-Incremental` do i7, incluindo as alterações locais e o WhateverXe DEBUG `12acd1f`. A comparação principal é entre os dois **perfis de sistema**. A coluna do instalador identifica o que Rush carrega só durante a instalação. As versões são dos próprios bundles. [Sistema de Rush](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/EFI/OC/config.plist) · [Instalador de Rush](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/EFI/OC/config-install.plist) · [Perfil local](../EFI-Incremental/OC/config.plist)

## AMFI, assinaturas e a dependência que importa

AMFI é o mecanismo de integridade de código que o macOS já fornece, por meio de componentes do sistema como `com.apple.driver.AppleMobileFileIntegrity`. “Keep AMFI enabled” significa manter essa validação em funcionamento. O OpenCore não precisa de uma entrada chamada `AMFI.kext` para ligá-la. O estado do SIP, a política de AMFI e a aceitação da assinatura de cada bundle são verificações diferentes. [Instalação da versão 0.8.6](https://github.com/b00t0x/WhateverXe/tree/0.8.6#installation) · [Assinatura de código no macOS](https://support.apple.com/guide/security/sec3ad8e6e53/web)

| Ambiente | Cadeia de confiança utilizada | O que a evidência estabelece |
| --- | --- | --- |
| **EFI pública de Rush** | AMFIPass-Mod 1.4.1 habilitado, `amfi_get_out_of_my_way=1`, SIP configurado como `0x0A43`. | Rush distribui ajustes pós-instalação que modificam e reassinam bundles gráficos ad hoc. Essa combinação atende àqueles arquivos. |
| **Notebook de uso pessoal de Rush** | O changelog relata AMFI ativo desde 22/11, AMFIAnchor e bundles assinados com a autoridade certificadora dele. | O próprio autor usou outra cadeia de confiança. A configuração e as chaves privadas desse ambiente não fazem parte da distribuição pública. |
| **EFI-Incremental** | AMFIAnchor 0.1.2 e AMFIAnchorInjector 1.0.0 habilitados após Lilu. AMFIPass comum 1.4.1 presente e desligado. SIP configurado como `0x0803`. Graphics oficial 0.4.5. | Uma coleta anterior da 0.8.6 confirmou o injector aceito e o carregamento dos kexts TGL. Num boot posterior filmado, a build combinada registrou `TGL accelerator start returned 1`. O resultado de Metal no novo perfil somente VBT ainda requer boot físico. |

Os `OSBundleLibraries` dos dois WhateverXe coincidem. Eles declaram Lilu, IOPCIFamily e interfaces do kernel da Apple. A instalação da 0.8.6 pede **Lilu 1.7.2 ou posterior**, versão atendida pelo nosso perfil. No código integrado, a leitura da VBT e os controles de painel, memória e fila operam no driver Intel. Não encontrei um teste de presença de AMFIPass-Mod que os habilite. A assinatura importa também na etapa posterior, quando processos como WindowServer carregam bibliotecas gráficas em espaço de usuário. Sucesso em `IntelAccelerator::start` prova o retorno dessa chamada. Uma falha de assinatura posterior exigiria identificar o processo, o arquivo e a rejeição correspondente. O aviso AMFI sobre `XProtectFramework.plugins.CertPrune` aos 29,956 s se declara não fatal e é seguido de atividade de rede. [Fonte da VBT](https://github.com/ebonato/WhateverXe/blob/12acd1f/WhateverXe/kern_vbt.hpp) · [Controles e código](https://github.com/ebonato/WhateverXe/blob/12acd1f/WhateverXe/kern_xe.cpp) · [Registro dos boots](EFI-INCREMENTAL.md) · [Changelog de Rush](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/CHANGELOG.md)

A instrução do b00t0x dirige a remoção da entrada **Mod** a quem está migrando. Para quem também usa outros *root patches* do OCLP, o projeto orienta carregar o **AMFIPass comum do OCLP** depois da âncora e do injector. Não há outros root patches do OCLP confirmados nesta instalação. Para reassinar localmente um componente modificado, a cadeia de confiança precisa reconhecer a assinatura desse componente. A aceitação do injector oficial por si só não atesta um binário alterado depois da instalação. [Instalação do WhateverXe](https://github.com/b00t0x/WhateverXe/blob/0.8.6/README.md#installation) · [AMFIAnchor](https://github.com/b00t0x/AMFIAnchor#install-with-opencore)

Na Incremental, a âncora e o injector permitem Darwin 25.0.0 a 25.99.99, faixa que inclui este Tahoe. O AMFIPass comum fica reservado à eventual instalação de outros root patches do OCLP. Para essa situação específica com 1.4.1 em Tahoe, o guia manda permitir Darwin 25, carregar o AMFIPass após o injector e usar `-amfipassbeta`. Não há outro root patch do OCLP comprovado no perfil em teste. [Guia do AMFIAnchor 0.1.2](https://github.com/b00t0x/AMFIAnchor/blob/0.1.2/README.md#install-with-opencore)

**WhateverGreen 1.7.2** está na pasta de Rush. No `config-install.plist`, ele usa WhateverGreen com `-wegnoegpu`, sem entrada para WhateverXe. No `config.plist` de sistema, ele carrega WhateverXe 0.8.3 e omite WhateverGreen. A Incremental carrega somente WhateverXe 0.8.6 para a iGPU. A presença das duas pastas no pendrive de Rush é compatível com a instrução do b00t0x.

## O que depende de outras peças

| Recurso que queremos reproduzir | O que o perfil de Rush acrescenta | Consequência no i7 |
| --- | --- | --- |
| Ler a VBT e iniciar a UHD | O fork tolera descritores externos divergentes. Ainda há dependência da OpRegion/VBT real da BIOS, do Lilu e de drivers Graphics compatíveis. | O preset conserva a correção de VBT. A VBT física, o eDP, a entrega do framebuffer ao WindowServer e os bins gráficos são relevantes. O governador, a RTX e o áudio têm funções separadas. |
| Brilho e painel eDP | PNLF sob GFX0, BrightnessKeys e código do fork para CDCLK, AUX e PWM. | A topologia de PNLF afeta a associação do backlight. BrightnessKeys trata eventos das teclas. Uma tela preta também pode resultar de perda de link ou falha no primeiro modeset. Distinguir falta de luz de falta de imagem antes de portar o conjunto. CDCLK, GT e PWM pertencem à Intel/painel; o modelo da RTX por si só não determina esses valores. |
| Repouso e despertar S0 | `SSDT-DeepIdle`, `SSDT-LIDWAKE`, alterações na DSDT e no WhateverXe, caminhos PS/2/GPIO do teclado e do touchpad e política para a RTX. | Há dependências reais entre ACPI, fiação e drivers para reproduzir o wake completo. Rush usa o pad GPP_E3 para o touchpad. O primeiro boot com VBT não exercita uma retomada de S0. |
| Energia da UHD e da CPU | `G15AGPMIgpu` contém uma única máquina, `MacBookPro16,1`. O autor retira os blocos RCxControl/CPGControl para preservar RC6. G15PM trata também HWP/EPP da CPU. | Nosso SMBIOS é `MacBookPro16,2`. Copiar o injetor intacto não oferece um perfil de máquina 16,2. Consumo e RC6 exigem validação própria. |
| RTX, HDMI e corte de energia | NullMoth instalado no macOS, G15Fan, G15PM e métodos GOFF/GONN de SSDT-RTXKEXT. O perfil exclui `IONDRVSupport`. A integração do G15.app usa serviços dos dois kexts. | A RTX de Rush é 4050, a nossa é 3050 6 GB. O HDMI direto está na RTX. O teste atual usa o painel da Intel e preserva o framebuffer básico observado no Finder anterior. |
| Vídeo em apps, composição Metal e DRM | Graphics 0.4.4, patches no driver VA, shim Metal `stencilfix`. O bundle VAME citado por Rush para Apple Music é externo à distribuição. | Nossa instalação documenta Graphics 0.4.5 oficial. Alterar um bundle também altera o que deve ser assinado. Os problemas de decode em apps, erros ao carregar o driver Metal e falta de login são sintomas distintos. |

Fontes dos recursos e das condições de hardware. [Guia de Rush](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/README.md) · [Código e medições de wake](https://github.com/rodgod-rr/WhateverXe/blob/9a61ab0/docs/g15-deep-idle/README.md) · [Injetor AGPM](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/EFI/OC/Kexts/G15AGPMIgpu.kext/Contents/Info.plist) · [Hardware do i7](HARDWARE-LOCAL.md)

## Kexts e versões

A coluna **Rush instalador** identifica as entradas do perfil alternativo. Nas colunas de sistema, um número indica bundle presente e entrada habilitada, sujeito a arquitetura, versão de Darwin e correspondência de hardware. “Só arquivo” indica bundle presente sem entrada no plist. Os números vêm de `CFBundleVersion`, inclusive nos plug-ins. O anexo do config registra filtros e ordem de injeção. Há 33 bundles na pasta de Rush (31 entradas ativas no sistema, 25 no instalador) e 22 na Incremental (20 ativas, duas desligadas).

| Bundle ou plug-in | Rush sistema | Rush instalador | Incremental | Função e escolha de perfil |
| --- | --- | --- | --- | --- |
| `AMFIAnchor` | — | — | 0.1.2 | Reconhece a cadeia de assinatura configurada para os bundles gráficos oficiais. |
| `AMFIAnchorInjector` | — | — | 1.0.0 | Fornece à âncora a configuração de confiança de b00t0x. |
| `AMFIPass-Mod` | 1.4.1 | — | — | Variante usada com o ambiente ad hoc público de Rush. |
| `AMFIPass` | — | — | 1.4.1 (off) | Versão comum reservada para a combinação documentada com outros patches do OCLP. |
| `AirportItlwm` | 2.4.0 | sim | 2.4.0 | Wi-Fi Intel nos dois conjuntos. |
| `AirportRTW` | — | — | 2.3.3 (off) | Alternativa Wi-Fi Realtek da base local, desligada para este perfil. |
| `AppleALC` | — | — | 1.9.8 | Áudio da base local. Rush usa AudShim e HAL externo. |
| `AudShim` | 0.9.10 | — | — | Áudio específico de Rush, complementado por XeSpeakers em espaço de usuário. |
| `BlueToolFixup` | 2.7.3 | sim | — | Integração Bluetooth do macOS com a pilha Intel de Rush. |
| `BrightnessKeys` | 1.0.4 | sim | — | Eventos das teclas de brilho. O PNLF e o PWM têm funções próprias. |
| `CpuTopologyRebuild` | — | — | 2.0.2 | Estratégia de topologia híbrida da Live que iniciou o i7. |
| `CpuTscSync` | — | — | 1.1.2 | Sincronização de contadores de tempo da CPU na base local. |
| `FeatureUnlock` | — | — | 1.1.8 | Desbloqueios de recursos herdados da Live. |
| `G15AGPMIgpu` | 1.0 | — | — | Injetor sem executável, política AGPM e RC6 vinculada ao 16,1. |
| `G15Fan` | 1.0.0 | — | — | Controle Dell de ventoinhas, perfis térmicos e alimentação da RTX. |
| `G15PM` | 1.0.0 | — | — | Energia da CPU, serviços utilizados pelo G15.app, idle USB e integração RTX. |
| `IntelBTPatcher` | 2.5.3 | sim | — | Correções da pilha Bluetooth Intel. Etapa de periféricos no i7. |
| `IntelBluetoothFirmware` | 2.5.3 | sim | — | Firmware para o controlador Bluetooth Intel. |
| `IntelHybridCores` | 0.1.0 | — | — | Escalonamento P/E do i5. O i7 usa outra solução de topologia. |
| `Lilu` | 1.7.3 | sim | 1.7.2 | Infraestrutura para o WhateverXe e outros plug-ins. A versão local satisfaz a exigência 1.7.2+. |
| `NVMeFix` | 1.1.4 | sim | 1.1.3 | Gerenciamento do armazenamento NVMe. Rush também liga ASPM por argumento. |
| `RealtekRTL8111` | 3.0.4 | sim | 3.0.4 | Ethernet. CFBundleShortVersionString é 3.0.0 nos dois. |
| `RestrictEvents` | 1.1.7 | sim | 1.1.6 | Controles sbvmm e cpuname. Mesmos itens nos dois perfis. |
| `SMCBatteryManager` | 1.3.9 | sim | 1.3.8 | Telemetria de bateria, da distribuição VirtualSMC. |
| `SMCDellSensors` | — | — | 1.3.8 | Sensores Dell na base local. |
| `SMCLightSensor` | — | — | 1.3.8 | Sensor de luz na base local. |
| `SMCProcessor` | 1.3.9 | sim | 1.3.8 | Sensores de CPU, da distribuição VirtualSMC. |
| `SMCSuperIO` | — | — | 1.3.8 | Sensores Super I/O na base local. |
| `USBToolBox` | 1.2.0 | sim | 1.2.0 | Base dos injetores USB nos dois perfis. |
| `UTBDefault` | 1.0 | sim | — | Injetor USB genérico de Rush. No i7 foi preparado um mapa próprio. |
| `UTBMap` | — | — | 1.1 | Mapa USB do nosso Dell, com portas e tipos identificados. |
| `VirtualSMC` | 1.3.9 | sim | 1.3.8 | Emulação do SMC e base dos plug-ins SMC. |
| `VoodooI2C` | 2.9.1 | sim | — | Controlador I²C do perfil de touchpad de Rush. |
| `VoodooI2C → VoodooGPIO` | 1.1 | sim | — | Tratamento de GPIO do touchpad. |
| `VoodooI2C → VoodooI2CServices` | 1 | sim | — | Serviços da pilha I²C. |
| `VoodooI2C → VoodooInput` | 1.1.7 | sim | — | Eventos de entrada. Rush registra a cópia do I²C e distribui também a cópia PS/2. |
| `VoodooI2CHID` | 1 | sim | — | Dispositivo HID sobre I²C, usado para o touchpad. |
| `VoodooPS2Controller` | 2.3.8 | sim | — | Controlador PS/2 interno. O suporte a teclado USB segue outro caminho. |
| `VoodooPS2Controller → VoodooInput` | 1.1.7 (só arquivo) | — | — | Eventos de entrada. Rush registra a cópia do I²C e distribui também a cópia PS/2. |
| `VoodooPS2Controller → VoodooPS2Keyboard` | 2.3.8 | sim | — | Teclado interno PS/2. |
| `VoodooPS2Controller → VoodooPS2Mouse` | 2.3.8 | sim | — | Dispositivo apontador PS/2. |
| `VoodooPS2Controller → VoodooPS2Trackpad` | 2.3.8 | sim | — | Touchpad PS/2, condicionado ao dispositivo real. |
| `WhateverGreen` | 1.7.2 (só arquivo) | sim | — | Vídeo básico no perfil alternativo de instalação de Rush. |
| `WhateverXe` | 0.8.3 | — | 0.8.6 | Rush usa DEBUG sobre 0.8.3. A Incremental usa DEBUG 12acd1f sobre 0.8.6. |
| `XHCI-unsupported` | 0.9.2 | sim | — | Personalidade para associação do controlador XHCI. A base local usa seu próprio mapa USB. |

São seis bundles compartilhados em versão numérica maior no Rush. Lilu é o candidato diretamente ligado ao ambiente de patches gráficos. Os outros cinco são NVMeFix, RestrictEvents, VirtualSMC e os dois plug-ins SMCBatteryManager e SMCProcessor. O projeto local partiu da Live Release que chegou ao Finder. O histórico descreve essa escolha de base e a priorização de uma variável por boot, sem registrar um motivo individual para congelar cada uma dessas versões. Os dados tampouco demonstram que a diferença de versão cause a tela preta. [Histórico da Incremental](HISTORICO-VIDEO.md) · [Requisitos do WhateverXe](https://github.com/b00t0x/WhateverXe/blob/0.8.6/README.md#installation)

## ACPI e drivers UEFI

Os dois plists de sistema habilitam onze tabelas e têm `ACPI/Patch` vazio. Ambos descartam o SSDT OEM `xh_Dell_`. A Incremental também descarta a DMAR original e injeta a tabela local substituta.

| Tabela de Rush | Situação na Incremental | Finalidade e motivo da diferença |
| --- | --- | --- |
| DSDT.aml, 520.568 bytes | DSDT-G15-1.37.0.aml, 653.360 bytes | Rush parte da BIOS 1.0, redireciona _OSI para XOSI e remove _S3. A nossa parte da BIOS 1.37.0, incorpora RP25, HPET/IRQ e renomes de OSI/OSID/PNLF, e conserva a declaração condicional de _S3. A base AML deve corresponder ao firmware de cada notebook. |
| SSDT-AWAC e SSDT-PLUG-ALT | Ambas presentes | Os corpos AML coincidem após o cabeçalho de 36 bytes. Cobrem RTC e plugin de gerenciamento da CPU. |
| SSDT-EC-USBX | SSDT-EC + SSDT-USBX | A implementação local já publica EC e alimentação USB. As propriedades de corrente/potência diferem. A cópia combinada duplicaria funções. |
| SSDT-XOSI | Presente, AML diferente | Listas diferentes de respostas às consultas de versão do Windows feitas pelo firmware. |
| SSDT-PNLF | Presente, AML diferente | Rush publica em `\_SB.PC00.GFX0.PNLF`; a nossa em `\PNLF`. As duas usam UID 19. Diferença a investigar no backlight. |
| SSDT-DeepIdle e SSDT-LIDWAKE | Ausentes | LPS0/LXEN e despertar da tampa pelo GPE do EC. A equivalência do wake precisa de teste na nossa BIOS. |
| SSDT-RTXKEXT | Ausente | GOFF/GONN para G15Fan controlar a alimentação da NVIDIA. O i7 está na etapa de vídeo Intel. |
| SSDT-PS2K-RMCF | Ausente | Mapeamento PS/2 de Print Screen/F13 para o G15.app. A Incremental também omite a pilha VoodooPS2. Isso limita o valor do Num Lock interno como teste de vida do sistema. |
| SSDT-BTRK | Ausente | Integra reset e energia do Bluetooth com o EC. Requer validação do caminho ACPI e da pilha Bluetooth. |
| Exclusivas da Incremental além de EC/USBX | SSDT-HPET, SSDT-DMAR, SSDT-SBUS, SSDT-ALS0 | Correções locais de IRQ/HPET, remapeamento DMA, SMBus e sensor de luz. Vieram da preparação para este firmware. |

[Fontes das tabelas de Rush](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/tree/177f370/acpi-src) · [Fontes das tabelas locais](../acpi-src-live/) · [Verificação dos caminhos na BIOS 1.37.0](HISTORICO-VIDEO.md)

Rush usa **dois drivers UEFI**, ambos presentes e habilitados na Incremental. OpenRuntime tem executáveis diferentes e ResetNvramEntry coincide byte a byte. A Incremental usa quatro drivers adicionais e uma ferramenta. Os dois carregadores são OpenCore 1.0.8. A árvore de Rush corresponde à distribuição Debug do OpenCore e a Incremental deriva da Live Release. O arquivo de hashes distingue os executáveis de cada distribuição. [Comparação dos executáveis de Rush](COMPARACAO-EFI-LIVE-DEBUG.md) · [Histórico da base local](HISTORICO-VIDEO.md)

| Executável | Rush · SHA-256 abreviado | Incremental · SHA-256 abreviado | Função |
| --- | --- | --- | --- |
| `BOOT/BOOTx64.efi` | `7b26e33bfd84` | `19fa90b921fe` | Entrada x64 do firmware. |
| `OC/OpenCore.efi` | `11ba0b763d76` | `61ab786c4a9a` | Carregador e seletor de boot. |
| `OC/Drivers/OpenRuntime.efi` | `cf2df818f751` | `5a070a227edc` | Serviços de runtime UEFI. |
| `OC/Drivers/ResetNvramEntry.efi` | `21d85c60f9fb` | `21d85c60f9fb` | Entrada de reset da NVRAM. |
| `OC/Drivers/AudioDxe.efi` | — | `5728b100ba3b` | Áudio na etapa UEFI. |
| `OC/Drivers/FirmwareSettingsEntry.efi` | — | `43a33103e822` | Entrada para acessar ajustes do firmware. |
| `OC/Drivers/HfsPlus.efi` | — | `a55b5fff3657` | Leitura de HFS+. |
| `OC/Drivers/OpenCanopy.efi` | — | `dfd9828e9031` | Interface gráfica do seletor externo. |
| `OC/Tools/ControlMsrE2.efi` | — | `826e8edbe518` | Ferramenta do seletor para MSR E2/CFG Lock. |

## Chaves e patches que mudam o comportamento

| Área | Rush → Incremental | Por que importa |
| --- | --- | --- |
| BARs da GPU | `Booter/Quirks/ResizeAppleGpuBars` de **−1 para 0**. `UEFI/Quirks/ResizeGpuBars=-1` nos dois. | O primeiro valor desliga a intervenção para macOS; 0 pede o menor BAR suportado. É uma diferença de mapeamento PCI relevante se houver falha de recursos. O tamanho real exige observação em hardware. |
| Mapa de memória UEFI | `SetupVirtualMap` de desligado para ligado. `FixupAppleEfiImages` de ligado para desligado. Rush preserva da desvirtualização as regiões MMIO em `0xC0000000`, `0xF9000000`, `0xFF000000`. A lista local está vazia. | São políticas de firmware e serviços de runtime. A motivação específica de cada endereço na BIOS do i7 não está demonstrada. A Incremental herdou um conjunto que já iniciou o Tahoe. |
| Propriedades PCI da iGPU | Só Rush adiciona `model=Intel UHD Graphics`, `AAPL,slot-name=built-in` e `built-in` como um byte `00`. | Identificação/propriedades expostas aos drivers. O ajuste DVMT central já coincide nos dois, na mesma rota PCI, com `framebuffer-patch-enable=01000000` e `framebuffer-stolenmem=0000C003` (60 MiB). Nenhum dos dois injeta um device-id alternativo nessa rota. |
| Framebuffer básico e RTX | Rush exclui `com.apple.iokit.IONDRVSupport` em `Kernel/Block` para NullMoth. A entrada local está desligada. O bloqueio de IOSkywalkFamily da Incremental também está desligado. | Nos testes sem aceleração o i7 já apresentou `IONDRVFramebuffer` com 7 MB. Copiar a exclusão muda justamente o cenário de fallback que queremos observar. A exclusão por si só não produz Metal. |
| CPU, patches e SMBIOS | Rush habilita `AppleXcpmCfgLock` e `CustomSMBIOSGuid`, usa `UpdateSMBIOSMode=Custom`, `KernelArch=Auto` e `MacBookPro16,1`. O i7 usa ambos os quirks desligados, `Create`, `x86_64` e `MacBookPro16,2`. | Estratégias diferentes para MSR/SMBIOS. Em CPUID os dois usam o mesmo EAX emulado, mas Rush também mascara o byte alto de EBX e injeta `80` nele. As três regras “force HT” de Rush estão **todas desligadas**. A Incremental tem uma regra APFS de FileVault habilitada. |
| Segurança, Bluetooth e NVRAM | SIP `430A0000` → `03080000`. `SecureBootModel=Disabled` nos dois. Só Rush inicializa as duas variáveis Bluetooth no GUID Apple. | O primeiro item pertence às cadeias de software descritas acima. Os dados Bluetooth acompanham a pilha Intel BT dele. As listas Delete mostram quais valores o OpenCore substitui no boot. |
| Menu, log e serviços UEFI | Picker interno → externo, 5 → 15 s, entradas auxiliares ocultas → visíveis. Log `Target=65` → `67`. `ReleaseUsbOwnership` ligado → desligado, `EnableVectorAcceleration` desligado → ligado. APFS MinDate/MinVersion de −1 → 0. Áudio UEFI desligado → ligado. | Menu, entrada USB de firmware, política de drivers APFS e diagnóstico. EnableVectorAcceleration refere-se às rotinas vetoriais do OpenCore. Sua presença no plist não representa aceleração Metal do macOS. |
| Identidade e preferências | Nome de CPU i5 → i7, `revpatch` contém os mesmos dois itens em ordem diferente. Variam idioma, cor, parâmetros de senha e campos de identidade da máquina. | A base do i7 usa sua própria identidade. Identificadores e material de senha foram omitidos do anexo. Para várias preferências visuais o autor não registrou uma justificativa individual. |

O patch cosmético de Booter que substitui “macOS” por “hacOS” está desligado em Rush. A chave de comentário `#JoinInsertglyt` e os metadados iniciados por `#` aparecem somente na Incremental. O anexo traz as demais diferenças de valores, de arquitetura, de versão mínima/máxima de Darwin e de ordem, inclusive entradas desativadas. [Manual do OpenCore 1.0.8](https://github.com/acidanthera/OpenCorePkg/blob/1.0.8/Docs/Configuration.tex) · [Base e decisões sobre o i7](HARDWARE-LOCAL.md)

## Argumentos de boot

| Perfis | Argumentos segundo os plists |
| --- | --- |
| Nos dois | `keepsyms=1` `debug=0x100` `msgbuf=4194304` `IGLogLevel=3` `-allow3d` `-disablegfxfirmware` `-igfxdvmt` `-wexdbg` `nvfb=1` `nvaccel=1` `nvfbheads=4` |
| Só no sistema de Rush | `-g15diag` `amfi_get_out_of_my_way=1` `gfxrst=1` `-g15pm` `wexblmin=4900` `-wex-blmin=4900` `acpi=0xC` `-g15fan-rtxpm-corte` `-nvmefaspm` `wexg15psr=3` `wexg15unstick=31` `hcmode=4` `-wex-g15-gsync` `-wex-g15-ccsreset-off` `-wex-g15-noccs` `-g15egpu` |
| Só na Incremental | `-nvkmsnosmooth` `-v` `-wex-g15-vbt-only` |

| Argumentos exclusivos do sistema de Rush | Para que servem e por que estão fora do teste VBT |
| --- | --- |
| `amfi_get_out_of_my_way=1` | Faz parte do regime público de assinaturas ad hoc. A Incremental usa o Graphics oficial com a âncora. |
| `gfxrst=1` | Força reset do framebuffer na transição da imagem. Duas tentativas anteriores com esse argumento terminaram em tela preta em outra configuração. |
| `wexblmin=4900`, `-wex-blmin=4900` | No código inspecionado o parser lê a primeira grafia e já usa 4900 como padrão nesse caminho. A segunda aparece no plist, sem leitor identificado no fork inspecionado. O modo VBT desativa os ajustes G15 de PWM. |
| `wexg15psr=3` | Panel Self Refresh e política de energia do display no painel de Rush. |
| `wexg15unstick=31`, `-wex-g15-gsync`, `-wex-g15-ccsreset-off` | Recuperação após hang, ajuste de sincronização do motor gráfico Intel e opção de reset do CCS. O preset local desativa as intervenções do grupo de filas. |
| `-wex-g15-noccs` | Faz o driver executar compute no RCS. O perfil ativo do i7 mantém a escolha original de CCS do driver Apple. A alternativa já preparada acrescenta só esse argumento. A máscara GGTT tem um controle diferente. |
| `-g15pm`, `hcmode=4` | Ativam a política de energia da CPU de G15PM e o modo do IntelHybridCores, respectivamente. Esses kexts estão fora da Incremental. |
| `-g15fan-rtxpm-corte`, `-g15egpu` | G15Fan corta a alimentação da RTX; G15PM trata sua apresentação como GPU externa. São recursos da etapa NVIDIA. |
| `-nvmefaspm` | Política ASPM L1 do NVMeFix. A Incremental carrega o kext com sua política padrão. |
| `-g15diag`, `acpi=0xC` | Diagnóstico da configuração G15 e das decisões ACPI/wake, conforme Rush. O perfil local já registra mensagens da Intel e do WhateverXe. |

O instalador alternativo de Rush usa exatamente `keepsyms=1 -vi2c-force-polling -v -wegnoegpu debug=0x100`. Ele prepara o touchpad em polling e a instalação com vídeo básico. A Incremental é um perfil de sistema para investigar aceleração. [Perfil alternativo](https://github.com/rodgod-rr/Dell-G15-5530-Hackintosh/blob/177f370/EFI/OC/config-install.plist)

## Como interpretar o próximo boot

Preservar o teste já preparado com `-wex-g15-vbt-only` e a seleção original de CCS permite responder primeiro se o login abre com a leitura da VBT corrigida. Se houver tela preta, os sinais mais informativos são a conclusão do modeset, a presença do framebuffer e do acelerador, a execução ou falha do WindowServer e eventuais rejeições que citem os **bundles gráficos**. Um teclado USB externo conhecido ou uma sessão de rede já funcional antes do teste dão evidência adicional de que o sistema segue vivo. O LED do teclado interno sozinho é inconclusivo. Se aparecer hang do motor CCS, a alternativa com `-wex-g15-noccs` testa essa hipótese com a mesma build. Se aparecer rejeição de assinatura, identificar o bundle rejeitado e a procedência dele orienta a correção da cadeia de confiança. [Coletor e perfis do pendrive](EFI-INCREMENTAL.md)

A comparação cobre arquivos da EFI, configuração declarada e componentes pós-instalação documentados por Rush. A inicialização efetiva, o estado da NVRAM e os arquivos que o macOS carregou no boot que travou exigem dados daquele boot. O material pós-instalação de Rush inclui ainda o HAL XeSpeakers, G15.app e ajustes de `pmset`. Os experimentos pessoais com builds especiais do NVRM e o bundle VAME não integram sua EFI pública.

## Anexo de verificação

Comparei 150 arquivos da árvore Git do Rush com 176 arquivos da pasta de trabalho Incremental. Dos 79 caminhos em comum, 56 coincidem byte a byte. Há 71 caminhos exclusivos do Rush e 97 exclusivos da Incremental. Recursos do seletor, fontes, assinaturas, cabeçalhos e marcadores de diretório entram nessa contagem. O manifesto traz tamanho e SHA-256 de cada arquivo e identifica diferenças apenas de finais de linha. [Inventário de arquivos](COMPARACAO-EFI-RUSH-INCREMENTAL-arquivos.csv)

As tabelas abaixo cobrem o diff estrutural dos plists de sistema. Entradas de listas foram alinhadas por identificador, caminho ou comentário. “∅” representa valor vazio e “—” representa campo ausente. Uma linha de ordem registra a sequência inteira. Campos de identificação individual e material de autenticação têm os valores reservados.

<details>
<summary>ACPI · 21 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Add / [ordem]` | `["DSDT.aml", "SSDT-AWAC.aml", "SSDT-EC-USBX.aml", "SSDT-PLUG-ALT.aml", "SSDT-XOSI.aml", "SSDT-DeepIdle.aml", "SSDT-RTXKEXT.aml", "SSDT-PNLF.aml", "SSDT-PS2K-RMCF.aml", "SSDT-LIDWAKE.aml", "SSDT-BTRK.aml"]` | `["DSDT-G15-1.37.0.aml", "SSDT-HPET.aml", "SSDT-EC.aml", "SSDT-USBX.aml", "SSDT-PLUG-ALT.aml", "SSDT-AWAC.aml", "SSDT-PNLF.aml", "SSDT-XOSI.aml", "SSDT-DMAR.aml", "SSDT-SBUS.aml", "SSDT-ALS0.aml"]` |
| `Add / DSDT-G15-1.37.0.aml` | `—` | `{"Comment": "Dell G15 5530 BIOS 1.37.0 - patched native DSDT", "Enabled": true, "Path": "DSDT-G15-1.37.0.aml"}` |
| `Add / DSDT.aml` | `{"Comment": "DSDT.aml", "Enabled": true, "Path": "DSDT.aml"}` | `—` |
| `Add / SSDT-ALS0.aml` | `—` | `{"Comment": "Faked Ambient Light Sensor", "Enabled": true, "Path": "SSDT-ALS0.aml"}` |
| `Add / SSDT-AWAC.aml / Comment` | `SSDT-AWAC.aml` | `Incompatible AWAC Fix` |
| `Add / SSDT-BTRK.aml` | `{"Comment": "SSDT-BTRK.aml (BT em reset, #87)", "Enabled": true, "Path": "SSDT-BTRK.aml"}` | `—` |
| `Add / SSDT-DMAR.aml` | `—` | `{"Comment": "Replacement DMAR table with Reserved Memory Regions stripped - requires DMAR table be dropped", "Enabled": true, "Path": "SSDT-DMAR.aml"}` |
| `Add / SSDT-DeepIdle.aml` | `{"Comment": "SSDT-DeepIdle.aml", "Enabled": true, "Path": "SSDT-DeepIdle.aml"}` | `—` |
| `Add / SSDT-EC-USBX.aml` | `{"Comment": "SSDT-EC-USBX.aml", "Enabled": true, "Path": "SSDT-EC-USBX.aml"}` | `—` |
| `Add / SSDT-EC.aml` | `—` | `{"Comment": "Faked Embedded Controller (Laptop)", "Enabled": true, "Path": "SSDT-EC.aml"}` |
| `Add / SSDT-HPET.aml` | `—` | `{"Comment": "HPET _CRS (Needs _CRS to XCRS Rename)", "Enabled": true, "Path": "SSDT-HPET.aml"}` |
| `Add / SSDT-LIDWAKE.aml` | `{"Comment": "SSDT-LIDWAKE", "Enabled": true, "Path": "SSDT-LIDWAKE.aml"}` | `—` |
| `Add / SSDT-PLUG-ALT.aml / Comment` | `SSDT-PLUG-ALT.aml` | `Redefines modern CPU Devices as legacy Processor objects and sets plugin-type to 1 on the first` |
| `Add / SSDT-PNLF.aml / Comment` | `SSDT-PNLF.aml (UHD: brilho)` | `Defines PNLF device with a _UID of 19 for backlight control - requires PNLF to XNLF rename` |
| `Add / SSDT-PS2K-RMCF.aml` | `{"Comment": "SSDT-PS2K-RMCF.aml (PrtSc -> F13)", "Enabled": true, "Path": "SSDT-PS2K-RMCF.aml"}` | `—` |
| `Add / SSDT-RTXKEXT.aml` | `{"Comment": "SSDT-RTXKEXT.aml", "Enabled": true, "Path": "SSDT-RTXKEXT.aml"}` | `—` |
| `Add / SSDT-SBUS.aml` | `—` | `{"Comment": "Defines an MCHC and BUS0 device for SMBus compatibility", "Enabled": true, "Path": "SSDT-SBUS.aml"}` |
| `Add / SSDT-USBX.aml` | `—` | `{"Comment": "Generic USBX device for USB power properties", "Enabled": true, "Path": "SSDT-USBX.aml"}` |
| `Add / SSDT-XOSI.aml / Comment` | `SSDT-XOSI.aml` | `_OSI override to return true through Windows 10, version 2004 - requires _OSI to XOSI rename` |
| `Delete / [ordem]` | `["Delete SSDT xh_Dell_"]` | `["Drop DMAR Table", "Delete SSDT xh_Dell_"]` |
| `Delete / Drop DMAR Table` | `—` | `{"All": false, "Comment": "Drop DMAR Table", "Enabled": true, "OemTableId": "0000000000000000", "TableLength": 0, "TableSignature": "444D4152"}` |

</details>

<details>
<summary>Booter · 9 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `MmioWhitelist / [ordem]` | `["3221225472", "4177526784", "4278190080"]` | `[]` |
| `MmioWhitelist / 3221225472` | `{"Address": 3221225472, "Comment": "PCIe ECAM/MCFG 0xC0000000 (256MB) - NAO devirtualizar", "Enabled": true}` | `—` |
| `MmioWhitelist / 4177526784` | `{"Address": 4177526784, "Comment": "0xF9000000", "Enabled": true}` | `—` |
| `MmioWhitelist / 4278190080` | `{"Address": 4278190080, "Comment": "0xFF000000", "Enabled": true}` | `—` |
| `Patch / [ordem]` | `["Apple"]` | `[]` |
| `Patch / Apple` | `{"Arch": "Any", "Comment": "macOS to hacOS", "Count": 1, "Enabled": false, "Find": "6D61634F53", "Identifier": "Apple", "Limit": 0, "Mask": "∅", "Replace": "6861634F53", "ReplaceMask": "∅", "Skip": 0}` | `—` |
| `Quirks / FixupAppleEfiImages` | `true` | `false` |
| `Quirks / ResizeAppleGpuBars` | `-1` | `0` |
| `Quirks / SetupVirtualMap` | `false` | `true` |

</details>

<details>
<summary>DeviceProperties · 3 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Add / PciRoot(0x0)/Pci(0x2,0x0) / AAPL,slot-name` | `built-in` | `—` |
| `Add / PciRoot(0x0)/Pci(0x2,0x0) / built-in` | `00` | `—` |
| `Add / PciRoot(0x0)/Pci(0x2,0x0) / model` | `Intel UHD Graphics` | `—` |

</details>

<details>
<summary>Kernel · 65 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Add / [ordem]` | `["Lilu.kext", "IntelHybridCores.kext", "WhateverXe.kext", "G15PM.kext", "IntelBluetoothFirmware.kext", "IntelBTPatcher.kext", "BlueToolFixup.kext", "BrightnessKeys.kext", "NVMeFix.kext", "RestrictEvents.kext", "VirtualSMC.kext", "SMCBatteryManager.kext", "SMCProcessor.kext", "USBToolBox.kext", "UTBDefault.kext", "VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext", "VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext", "VoodooI2C.kext", "VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext", "VoodooI2CHID.kext", "VoodooPS2Controller.kext", "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext", "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Mouse.kext", "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Trackpad.kext", "XHCI-unsupported.kext", "RealtekRTL8111.kext", "AirportItlwm.kext", "G15Fan.kext", "AudShim.kext", "AMFIPass-Mod.kext", "G15AGPMIgpu.kext"]` | `["AirportItlwm.kext", "AirportRTW.kext", "Lilu.kext", "AMFIAnchor.kext", "AMFIAnchorInjector.kext", "WhateverXe.kext", "NVMeFix.kext", "RealtekRTL8111.kext", "RestrictEvents.kext", "USBToolBox.kext", "UTBMap.kext", "VirtualSMC.kext", "AMFIPass.kext", "AppleALC.kext", "CpuTopologyRebuild.kext", "CpuTscSync.kext", "FeatureUnlock.kext", "SMCBatteryManager.kext", "SMCDellSensors.kext", "SMCLightSensor.kext", "SMCProcessor.kext", "SMCSuperIO.kext"]` |
| `Add / AMFIAnchor.kext` | `—` | `{"Arch": "x86_64", "BundlePath": "AMFIAnchor.kext", "Comment": "AMFIAnchor 0.1.2", "Enabled": true, "ExecutablePath": "Contents/MacOS/AMFIAnchor", "MaxKernel": "25.99.99", "MinKernel": "25.0.0", "PlistPath": "Contents/Info.plist"}` |
| `Add / AMFIAnchorInjector.kext` | `—` | `{"Arch": "x86_64", "BundlePath": "AMFIAnchorInjector.kext", "Comment": "AMFIAnchorInjector 1.0.0", "Enabled": true, "ExecutablePath": "", "MaxKernel": "25.99.99", "MinKernel": "25.0.0", "PlistPath": "Contents/Info.plist"}` |
| `Add / AMFIPass-Mod.kext` | `{"Arch": "Any", "BundlePath": "AMFIPass-Mod.kext", "Comment": "AMFIPass 1.4.1 Mod (WhateverXe-Graphics)", "Enabled": true, "ExecutablePath": "Contents/MacOS/AMFIPass", "MaxKernel": "", "MinKernel": "20.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / AMFIPass.kext` | `—` | `{"Arch": "Any", "BundlePath": "AMFIPass.kext", "Comment": "AMFIPass.kext", "Enabled": false, "ExecutablePath": "Contents/MacOS/AMFIPass", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / AirportItlwm.kext / Arch` | `x86_64` | `Any` |
| `Add / AirportItlwm.kext / Comment` | `laobamac AirportItlwm-Tahoe v2.4.0-alpha 738d4c6 (native IO80211Family/Skywalk)` | `AirportItlwm.kext` |
| `Add / AirportItlwm.kext / MaxKernel` | `25.99.99` | `∅` |
| `Add / AirportItlwm.kext / MinKernel` | `25.0.0` | `∅` |
| `Add / AirportRTW.kext` | `—` | `{"Arch": "Any", "BundlePath": "AirportRTW.kext", "Comment": "AirportRTW.kext", "Enabled": false, "ExecutablePath": "Contents/MacOS/AirportRTW", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / AppleALC.kext` | `—` | `{"Arch": "Any", "BundlePath": "AppleALC.kext", "Comment": "AppleALC.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/AppleALC", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / AudShim.kext` | `{"Arch": "Any", "BundlePath": "AudShim.kext", "Comment": "AudShim (G15, microfone)", "Enabled": true, "ExecutablePath": "Contents/MacOS/AudShim", "MaxKernel": "", "MinKernel": "20.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / BlueToolFixup.kext` | `{"Arch": "Any", "BundlePath": "BlueToolFixup.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/BlueToolFixup", "MaxKernel": "", "MinKernel": "21.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / BrightnessKeys.kext` | `{"Arch": "Any", "BundlePath": "BrightnessKeys.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/BrightnessKeys", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / CpuTopologyRebuild.kext` | `—` | `{"Arch": "Any", "BundlePath": "CpuTopologyRebuild.kext", "Comment": "CpuTopologyRebuild.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/CpuTopologyRebuild", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / CpuTscSync.kext` | `—` | `{"Arch": "Any", "BundlePath": "CpuTscSync.kext", "Comment": "CpuTscSync.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/CpuTscSync", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / FeatureUnlock.kext` | `—` | `{"Arch": "Any", "BundlePath": "FeatureUnlock.kext", "Comment": "FeatureUnlock.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/FeatureUnlock", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / G15AGPMIgpu.kext` | `{"Arch": "x86_64", "BundlePath": "G15AGPMIgpu.kext", "Comment": "G15 AGPM IGPU without RCx/CPG (UHD RC6, WhateverXe #87)", "Enabled": true, "ExecutablePath": "", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / G15Fan.kext` | `{"Arch": "Any", "BundlePath": "G15Fan.kext", "Comment": "G15Fan (WMAX: ventoinhas)", "Enabled": true, "ExecutablePath": "Contents/MacOS/G15Fan", "MaxKernel": "", "MinKernel": "20.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / G15PM.kext` | `{"Arch": "x86_64", "BundlePath": "G15PM.kext", "Comment": "G15PM (XE-PM: C8/C10, HWP, D3)", "Enabled": true, "ExecutablePath": "Contents/MacOS/G15PM", "MaxKernel": "", "MinKernel": "22.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / IntelBTPatcher.kext` | `{"Arch": "Any", "BundlePath": "IntelBTPatcher.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/IntelBTPatcher", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / IntelBluetoothFirmware.kext` | `{"Arch": "Any", "BundlePath": "IntelBluetoothFirmware.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/IntelBluetoothFirmware", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / IntelHybridCores.kext` | `{"Arch": "x86_64", "BundlePath": "IntelHybridCores.kext", "Comment": "P-cores/E-cores: QoS scheduling, hw.perflevel, Activity Monitor labels (github.com/rodgod-rr/IntelHybridCores)", "Enabled": true, "ExecutablePath": "Contents/MacOS/IntelHybridCores", "MaxKernel": "", "MinKernel": "22.0.0", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / Lilu.kext / Comment` | `∅` | `Lilu.kext` |
| `Add / NVMeFix.kext / Comment` | `∅` | `NVMeFix.kext` |
| `Add / NVMeFix.kext / MinKernel` | `18.0.0` | `∅` |
| `Add / RestrictEvents.kext / Comment` | `∅` | `RestrictEvents.kext` |
| `Add / SMCBatteryManager.kext / Comment` | `∅` | `SMCBatteryManager.kext` |
| `Add / SMCDellSensors.kext` | `—` | `{"Arch": "Any", "BundlePath": "SMCDellSensors.kext", "Comment": "SMCDellSensors.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/SMCDellSensors", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / SMCLightSensor.kext` | `—` | `{"Arch": "Any", "BundlePath": "SMCLightSensor.kext", "Comment": "SMCLightSensor.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/SMCLightSensor", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / SMCProcessor.kext / Comment` | `∅` | `SMCProcessor.kext` |
| `Add / SMCSuperIO.kext` | `—` | `{"Arch": "Any", "BundlePath": "SMCSuperIO.kext", "Comment": "SMCSuperIO.kext", "Enabled": true, "ExecutablePath": "Contents/MacOS/SMCSuperIO", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / USBToolBox.kext / Comment` | `∅` | `USBToolBox.kext` |
| `Add / UTBDefault.kext` | `{"Arch": "Any", "BundlePath": "UTBDefault.kext", "Comment": "", "Enabled": true, "ExecutablePath": "", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / UTBMap.kext` | `—` | `{"Arch": "Any", "BundlePath": "UTBMap.kext", "Comment": "UTBMap.kext", "Enabled": true, "ExecutablePath": "", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` |
| `Add / VirtualSMC.kext / Comment` | `∅` | `VirtualSMC.kext` |
| `Add / VoodooI2C.kext` | `{"Arch": "Any", "BundlePath": "VoodooI2C.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooI2C", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext` | `{"Arch": "Any", "BundlePath": "VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooGPIO", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext` | `{"Arch": "Any", "BundlePath": "VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooI2CServices", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext` | `{"Arch": "Any", "BundlePath": "VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooInput", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooI2CHID.kext` | `{"Arch": "Any", "BundlePath": "VoodooI2CHID.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooI2CHID", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooPS2Controller.kext` | `{"Arch": "Any", "BundlePath": "VoodooPS2Controller.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooPS2Controller", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext` | `{"Arch": "Any", "BundlePath": "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooPS2Keyboard", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Mouse.kext` | `{"Arch": "Any", "BundlePath": "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Mouse.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooPS2Mouse", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Trackpad.kext` | `{"Arch": "Any", "BundlePath": "VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Trackpad.kext", "Comment": "", "Enabled": true, "ExecutablePath": "Contents/MacOS/VoodooPS2Trackpad", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Add / WhateverXe.kext / Comment` | `WhateverXe 0.7.0 (b00t0x)` | `WhateverXe 0.8.6 DEBUG (ebonato d8c27b7)` |
| `Add / WhateverXe.kext / MaxKernel` | `∅` | `25.99.99` |
| `Add / WhateverXe.kext / MinKernel` | `20.0.0` | `25.0.0` |
| `Add / XHCI-unsupported.kext` | `{"Arch": "Any", "BundlePath": "XHCI-unsupported.kext", "Comment": "", "Enabled": true, "ExecutablePath": "", "MaxKernel": "", "MinKernel": "", "PlistPath": "Contents/Info.plist"}` | `—` |
| `Block / [ordem]` | `["com.apple.iokit.IONDRVSupport"]` | `["com.apple.iokit.IOSkywalkFamily", "com.apple.iokit.IONDRVSupport"]` |
| `Block / com.apple.iokit.IONDRVSupport / Comment` | `NullMoth: IONDRVSupport` | `Allow NullMoth Nvidia Driver` |
| `Block / com.apple.iokit.IONDRVSupport / Enabled` | `true` | `false` |
| `Block / com.apple.iokit.IONDRVSupport / MaxKernel` | `∅` | `25.99.99` |
| `Block / com.apple.iokit.IONDRVSupport / MinKernel` | `∅` | `23.0.0` |
| `Block / com.apple.iokit.IOSkywalkFamily` | `—` | `{"Arch": "Any", "Comment": "Allow IOSkywalk Downgrade - Patch for activate BCM Wireless", "Enabled": false, "Identifier": "com.apple.iokit.IOSkywalkFamily", "MaxKernel": "25.99.99", "MinKernel": "23.0.0", "Strategy": "Exclude"}` |
| `Emulate / Cpuid1Data` | `55060A00000080000000000000000000` | `55060A00000000000000000000000000` |
| `Emulate / Cpuid1Mask` | `FFFFFFFF0000FF000000000000000000` | `FFFFFFFF000000000000000000000000` |
| `Patch / [ordem]` | `["force HT enabled for Sequoia or later", "force HT enabled for Mojave to Sonoma", "force HT enabled for High Sierra or earlier (untested)"]` | `["Force FileVault off (block) - Monterey or higher (to Tahoe)"]` |
| `Patch / Force FileVault off (block) - Monterey or higher (to Tahoe)` | `—` | `{"Arch": "x86_64", "Base": "_apfs_filevault_allowed", "Comment": "Force FileVault off (block) - Monterey or higher (to Tahoe)", "Count": 0, "Enabled": true, "Find": "∅", "Identifier": "com.apple.filesystems.apfs", "Limit": 0, "Mask": "∅", "MaxKernel": "25.99.99", "MinKernel": "21.0.0", "Replace": "B800000000C3", "ReplaceMask": "∅", "Skip": 0}` |
| `Patch / force HT enabled for High Sierra or earlier (untested)` | `{"Arch": "Any", "Base": "_cpu_thread_alloc", "Comment": "force HT enabled for High Sierra or earlier (untested)", "Count": 1, "Enabled": false, "Find": "8B8890010000", "Identifier": "kernel", "Limit": 0, "Mask": "∅", "MaxKernel": "17.99.99", "MinKernel": "15.0.0", "Replace": "B90000000090", "ReplaceMask": "∅", "Skip": 0}` | `—` |
| `Patch / force HT enabled for Mojave to Sonoma` | `{"Arch": "Any", "Base": "_cpu_thread_alloc", "Comment": "force HT enabled for Mojave to Sonoma", "Count": 1, "Enabled": false, "Find": "8B8894010000", "Identifier": "kernel", "Limit": 0, "Mask": "∅", "MaxKernel": "23.99.99", "MinKernel": "18.0.0", "Replace": "B9FF00000090", "ReplaceMask": "∅", "Skip": 0}` | `—` |
| `Patch / force HT enabled for Sequoia or later` | `{"Arch": "Any", "Base": "_cpu_thread_alloc", "Comment": "force HT enabled for Sequoia or later", "Count": 1, "Enabled": false, "Find": "418B8694010000", "Identifier": "kernel", "Limit": 0, "Mask": "∅", "MaxKernel": "", "MinKernel": "24.0.0", "Replace": "B8FF0000009090", "ReplaceMask": "∅", "Skip": 1}` | `—` |
| `Quirks / AppleXcpmCfgLock` | `true` | `false` |
| `Quirks / CustomSMBIOSGuid` | `true` | `false` |
| `Scheme / KernelArch` | `Auto` | `x86_64` |

</details>

<details>
<summary>Misc · 10 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Boot / HideAuxiliary` | `true` | `false` |
| `Boot / PickerMode` | `Builtin` | `External` |
| `Boot / Timeout` | `5` | `15` |
| `Debug / DisplayLevel` | `2147483714` | `2147483650` |
| `Debug / Target` | `65` | `67` |
| `Security / ExposeSensitiveData` | `6` | `15` |
| `Security / PasswordHash` | `∅` | `[reservado]` |
| `Security / PasswordSalt` | `∅` | `[reservado]` |
| `Tools / [ordem]` | `[]` | `["ControlMsrE2.efi"]` |
| `Tools / ControlMsrE2.efi` | `—` | `{"Arguments": "", "Auxiliary": true, "Comment": "ControlMsrE2.efi", "Enabled": true, "Flavour": "Auto", "FullNvramAccess": false, "Name": "ControlMsrE2.efi", "Path": "ControlMsrE2.efi", "RealPath": false, "TextMode": false}` |

</details>

<details>
<summary>NVRAM · 12 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Add / 4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14 / DefaultBackgroundColor` | `00000000` | `BFBFBF00` |
| `Add / 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102 / owner` | `—` | `acidanthera` |
| `Add / 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102 / revcpuname` | `13th Gen Intel(R) Core(TM) i5-13450HX` | `13th Gen Intel(R) Core(TM) i7-13650HX` |
| `Add / 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102 / revpatch` | `sbvmm,cpuname` | `cpuname,sbvmm` |
| `Add / 7C436110-AB2A-4BBB-A880-FE41995C9F82 / bluetoothExternalDongleFailed` | `00` | `—` |
| `Add / 7C436110-AB2A-4BBB-A880-FE41995C9F82 / bluetoothInternalControllerInfo` | `0000000000000000000000000000` | `—` |
| `Add / 7C436110-AB2A-4BBB-A880-FE41995C9F82 / boot-args` | `keepsyms=1 debug=0x100 msgbuf=4194304 -g15diag IGLogLevel=3 -allow3d -disablegfxfirmware amfi_get_out_of_my_way=1 gfxrst=1 -g15pm -igfxdvmt -wexdbg wexblmin=4900 -wex-blmin=4900 nvfb=1 nvaccel=1 acpi=0xC -g15fan-rtxpm-corte -nvmefaspm wexg15psr=3 wexg15unstick=31 hcmode=4 -wex-g15-gsync -wex-g15-ccsreset-off -wex-g15-noccs -g15egpu nvfbheads=4` | `keepsyms=1 debug=0x100 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth -v -allow3d -disablegfxfirmware -igfxdvmt msgbuf=4194304 IGLogLevel=3 -wexdbg -wex-g15-vbt-only` |
| `Add / 7C436110-AB2A-4BBB-A880-FE41995C9F82 / csr-active-config` | `430A0000` | `03080000` |
| `Add / 7C436110-AB2A-4BBB-A880-FE41995C9F82 / prev-lang:kbd` | `∅` | `en-US:0` |
| `Delete / 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102` | `["rtc-blacklist", "revcpu", "revcpuname", "revpatch"]` | `["rtc-blacklist", "opencore-version", "owner", "revcpu", "revcpuname", "revpatch"]` |
| `Delete / 7C436110-AB2A-4BBB-A880-FE41995C9F82` | `["boot-args", "ForceDisplayRotationInEFI", "csr-active-config", "bluetoothExternalDongleFailed", "bluetoothInternalControllerInfo"]` | `["boot-args", "ForceDisplayRotationInEFI", "prev-lang:kbd", "csr-active-config"]` |
| `LegacySchema / 7C436110-AB2A-4BBB-A880-FE41995C9F82` | `["EFILoginHiDPI", "EFIBluetoothDelay", "LocationServicesEnabled", "SystemAudioVolume", "SystemAudioVolumeDB", "SystemAudioVolumeSaved", "bluetoothActiveControllerInfo", "bluetoothInternalControllerInfo", "flagstate", "fmm-computer-name", "fmm-mobileme-token-FMM", "fmm-mobileme-token-FMM-BridgeHasAccount", "nvda_drv", "prev-lang:kbd", "backlight-level", "BootCampHD"]` | `["EFILoginHiDPI", "EFIBluetoothDelay", "LocationServicesEnabled", "SystemAudioVolume", "SystemAudioVolumeDB", "SystemAudioVolumeSaved", "bluetoothActiveControllerInfo", "bluetoothInternalControllerInfo", "flagstate", "fmm-computer-name", "fmm-mobileme-token-FMM", "fmm-mobileme-token-FMM-BridgeHasAccount", "nvda_drv", "prev-lang:kbd"]` |

</details>

<details>
<summary>PlatformInfo · 6 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `Generic / MLB` | `∅` | `[reservado]` |
| `Generic / ROM` | `[reservado]` | `[reservado]` |
| `Generic / SystemProductName` | `MacBookPro16,1` | `MacBookPro16,2` |
| `Generic / SystemSerialNumber` | `∅` | `[reservado]` |
| `Generic / SystemUUID` | `∅` | `[reservado]` |
| `UpdateSMBIOSMode` | `Custom` | `Create` |

</details>

<details>
<summary>UEFI · 14 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `APFS / MinDate` | `-1` | `0` |
| `APFS / MinVersion` | `-1` | `0` |
| `Audio / AudioOutMask` | `1` | `-1` |
| `Audio / AudioSupport` | `false` | `true` |
| `Drivers / [ordem]` | `["OpenRuntime.efi", "ResetNvramEntry.efi"]` | `["AudioDxe.efi", "FirmwareSettingsEntry.efi", "HfsPlus.efi", "OpenCanopy.efi", "OpenRuntime.efi", "ResetNvramEntry.efi"]` |
| `Drivers / AudioDxe.efi` | `—` | `{"Arguments": "", "Comment": "AudioDxe.efi", "Enabled": true, "HideVerbose": false, "LoadEarly": false, "Path": "AudioDxe.efi"}` |
| `Drivers / FirmwareSettingsEntry.efi` | `—` | `{"Arguments": "", "Comment": "FirmwareSettingsEntry.efi", "Enabled": true, "HideVerbose": false, "LoadEarly": false, "Path": "FirmwareSettingsEntry.efi"}` |
| `Drivers / HfsPlus.efi` | `—` | `{"Arguments": "", "Comment": "HfsPlus.efi", "Enabled": true, "HideVerbose": false, "LoadEarly": false, "Path": "HfsPlus.efi"}` |
| `Drivers / OpenCanopy.efi` | `—` | `{"Arguments": "", "Comment": "OpenCanopy.efi", "Enabled": true, "HideVerbose": false, "LoadEarly": false, "Path": "OpenCanopy.efi"}` |
| `Drivers / OpenRuntime.efi / Comment` | `∅` | `OpenRuntime.efi` |
| `Drivers / ResetNvramEntry.efi / Comment` | `∅` | `ResetNvramEntry.efi` |
| `ProtocolOverrides / #JoinInsertglyt` | `—` | `false` |
| `Quirks / EnableVectorAcceleration` | `false` | `true` |
| `Quirks / ReleaseUsbOwnership` | `true` | `false` |

</details>

<details>
<summary>Metadados · 4 diferenças</summary>

| Chave ou entrada | Rush sistema | Incremental |
| --- | --- | --- |
| `# Dell G15 5530 - Intel UHD Graphics test` | `—` | `∅` |
| `# Discord: https://discord.universohackintosh.com` | `—` | `∅` |
| `# Instalacao: https://hackintoshprofissional.com.br` | `—` | `∅` |
| `# Portal: https://universohackintosh.com` | `—` | `∅` |

</details>


