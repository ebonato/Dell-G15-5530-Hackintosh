# WhateverXe oficial e o fork testado no Dell G15 i7

Em 28/11/2026, a main remota de b00t0x coincidia com a tag 0.8.6 (`30f6604`). A build DEBUG do teste é `d8c27b7` do fork ebonato. O merge `ff2e760` reuniu a 0.8.6 e `rush/g15-deep-idle` em `9a61ab0`. Há 23 commits exclusivos no histórico do fork, incluindo merges. O inventário abaixo compara as árvores exatas desses dois commits e exclui alterações locais posteriores, inclusive as notas de release. O pacote Graphics 0.4.5 instalado no macOS é um projeto separado. [Diff integral, linha por linha](https://github.com/ebonato/WhateverXe/compare/30f6604585988a80a6cc5e469f17c8b4da1a27d2...d8c27b7d0fd8a8518b3fb7953acd49fa083fd76a)

## Mudanças funcionais e alcance no i7

| Área | Diferença em relação à 0.8.6 | Relevância para a tela preta |
| --- | --- | --- |
| Topologia VBT | Aceita descritores externos divergentes na mesma porta, preserva o primeiro e marca ambiguidade. Continua rejeitando disputa pelo painel interno. | A oficial registrou conflito. A build combinada chegou a iniciar o acelerador. A VBT do i7 permite verificar se a escolha externa corresponde à fiação real. |
| Memória de vídeo | Ajusta a máscara de entradas GGTT em três rotinas do driver para perfis físicos RPL-S/HX no Tahoe, incluindo A78B rev. 04. A habilitação do acelerador também depende do roteamento e da confirmação do patch quando solicitado. | Pode afetar mapeamentos usados para exibir superfícies. O retorno positivo de start já limita a hipótese de rejeição inicial. |
| Painel interno, clock e luz | Corrige CDCLK de firmware incompatível, energia do AUX e DBUF no modeset, sequência de ativação e cálculo do brilho por PWM. Há delegação nativa quando falha a captura do PWM, com verificação de controlador, perfil físico e período. | Pode haver GPU inicializada e painel escuro. Procurar o retorno do framebuffer, o resultado do modeset, `G15ADLSSetModeFail` e `G15ADLSSetModePanel`. |
| Transferência da imagem de boot | Sincronização do plano de exibição e recurso linear são experimentos do modo `-wex-g15-131`. A conversão da imagem de boot para o layout X-tile tem verificação de endereço, formato e stride. | O perfil filmado usava `-v`, que desativa a conversão X-tile do console. O experimento 131 também estava desligado. |
| Filas, renderização e computação | Muda o processamento do buffer de estado dos contextos (CSB), conclusão no mesmo contexto, sincronização ao acordar, recuperação de resets, banimento temporário e ajustes de contexto e registradores dos motores. A opção `-wex-g15-noccs` direciona o trabalho de computação ao motor de renderização. | O quadro de 26,457 s mostra CCS habilitado. Rush relatou travas sob carga de computação no i5. Procurar os registros de falta de progresso antes de atribuir o mesmo mecanismo ao login no i7. |
| Frequência, energia e tela ociosa | Retenção/liberação de forcewake por motor, governador de frequência baseado na residência em RC6, telemetria, PSR1 opcional, saída de PSR antes de esperar vblank, suporte opcional a DC5/DC6 com firmware DMC e licença Intel. | O governador vem habilitado no caminho aplicável. O perfil filmado não solicita `wexg15psr`. Investigar repouso e economia depois de obter login repetível. |
| Sleep e periféricos | Retomada da GPU e do painel após Deep Idle, suporte a despertar por teclado/trackpad com parâmetros de GPIO específicos, exemplos ACPI de Deep Idle e tampa. | Os dois DSL são exemplos na documentação do driver. Estar no repositório não os injeta na EFI. O vídeo foi de uma partida. |
| Observabilidade | Propriedades no IORegistry, contadores, sysctls, estado de energia e filas, sondagem de link e arquivos locais de hang/reset. | O caminho de gravação é `/private/var/log/g15-uhd-hang-*.txt` no macOS. Depende de callbacks e de o volume aceitar a escrita. |
| Integração do fork ebonato | Concilia a admissão, PWM, delegação nativa, estado de filas e testes herdados. Mantém a tabela imutável de patches de clock fora da pilha do kernel. Acrescenta documentação de proveniência. | A CI compilou DEBUG e RELEASE e passou 223 testes. A validação física observou start do acelerador e tela preta no login. |

Os testes mexem em contratos de portas de firmware, PWM, clocks, recursos do acelerador, admissão, publicação de estado, parsing de eventos do CSB e catálogo de argumentos. Os detalhes das alterações do i5 estão no histórico de Rush. [Notas de Rush](https://github.com/ebonato/WhateverXe/blob/d8c27b7/docs/g15-deep-idle/README.md) · [Histórico de todos os commits do intervalo](https://github.com/ebonato/WhateverXe/compare/30f6604...d8c27b7)

## AMFI, IOVersatile e as evidências do boot

A mensagem de AMFI sobre o contexto de um processo é marcada como não fatal. No vídeo também aparece com o nome de um plugin de XProtect. A mensagem isolada não identifica rejeição de um componente gráfico. No diagnóstico da oficial havia uma âncora AMFI ativa. A detecção de uma falha de assinatura relevante requer associar uma rejeição ao binário ou bundle da pilha gráfica nesse mesmo boot.

O kernel informa que não conseguiu resolver as dependências de `com.apple.driver.IOVersatile`, indicando dicionário `OSBundleLibraries` ausente ou de tipo inválido. As mensagens de classes indisponíveis são compatíveis com essa falha. A função exata desse componente privado neste Dell permanece indeterminada. Conferimos diretamente os plists dos componentes Common e Tahoe do pacote Graphics 0.4.5 do TAHOE. Nenhum dos três (`AppleIntelTGLCompat`, `AppleIntelTGLGraphics`, `AppleIntelTGLGraphicsFramebuffer`) menciona IOVersatile. O vídeo mostra o acelerador iniciando depois do erro. O relatório antigo do Finder filtrava mensagens gráficas e não permite estabelecer se IOVersatile falhou no boot bem-sucedido. [Referência Apple para OSBundleLibraries](https://developer.apple.com/documentation/bundleresources/information-property-list/osbundlelibraries)

## Teste preparado após os quadros de 25 a 30 s

O primeiro boot usa o preset `-wex-g15-vbt-only` da revisão `12acd1f`. Ele restaura as decisões funcionais da 0.8.6 nas áreas alteradas e preserva a instrumentação do fork. No parser, aceita duplicatas externas preservando o primeiro descritor. Disputas pelo eDP continuam retornando conflito. O quadro de 25,391 s confirma que o driver da tentativa anterior adotou o scheduler host e habilitou o CCS. O segundo plist acrescenta `-wex-g15-noccs` para comparar a mesma revisão com a computação no motor de renderização. Esse argumento é uma intervenção de Rush no nome da chave `EnableMultiContext`. O controle de GGTT atua em outras três rotinas. [Fonte dos controles e do patch de CCS](https://github.com/ebonato/WhateverXe/blob/12acd1f/WhateverXe/kern_xe.cpp#L17311) · [Perfis do pendrive e coleta pela Recuperação](EFI-INCREMENTAL.md)

O quadro de 26,190 s já mostra a conclusão de `IntelAccelerator::start`. Aos 29,956 s, AMFI relata um aviso não fatal do plugin CertPrune de XProtect e há atividade posterior de Wi-Fi. A perda do LED de Num Lock torna relevante verificar um travamento mais amplo pelo log persistente e, se disponível, pela resposta via rede. No perfil de Rush, `AMFIPass-Mod.kext` está ligado. Na Incremental, `AMFIAnchor.kext` e seu injector estão ligados e o AMFIPass comum 1.4.1 está desligado. A 0.8.6 orienta carregar o AMFIPass comum depois das âncoras quando houver outros root patches do OCLP. O diagnóstico anterior confirmou a âncora e o injector. [Instalação no upstream](https://github.com/b00t0x/WhateverXe/tree/0.8.6#installation)

## Ordem de investigação anterior à nova build

1. Pela EFI com vídeo básico ou pela Recuperação, consultar o volume **G15 - Data** e procurar `private/var/log/g15-uhd-hang-*.txt` e relatórios de WindowServer/GPU em `Library/Logs/DiagnosticReports` no horário das tentativas. No sistema inicializado, as pastas são `/private/var/log` e `/Library/Logs/DiagnosticReports`. O IORegistry após reiniciar descreve somente o novo boot.
2. Para uma comparação A/B, conservar a build DEBUG, Graphics 0.4.5, modo híbrido e somente o painel interno. Acrescentar apenas `-wex-g15-noccs` numa rodada futura. Confirmar que foi aplicado por `Multi-Context (Compute Command Streamer) Disabled` ou `G15NoCCS=true`. Se o login abrir, verificar Metal e framebuffer Intel. Se permanecer preto com CCS desativado, priorizar painel, link eDP e WindowServer.
3. Se houver acesso remoto já habilitado, verificar durante a tela preta se o macOS responde, se WindowServer permanece ativo e se o IORegistry publicou o framebuffer e o acelerador. Se esse acesso não existir, um novo quadro entre a primeira sondagem do painel e a perda da imagem pode capturar `TGL framebuffer start returned`, `Hardware mode set failed` ou erro de link training. Para isolar a variante de compilação, comparar depois DEBUG e RELEASE do mesmo commit nas mesmas condições.
4. Para separar o efeito da integração, uma build experimental da 0.8.6 com apenas a alteração de duplicatas externas da VBT permite comparar com a oficial e com o fork completo. Usar a mesma variante e observar três resultados independentes: admissão do acelerador, imagem no painel e Metal no Finder. O dump da VBT do próprio i7 identifica os descritores reais antes de alterar a seleção de porta.

## Inventário completo de arquivos

28 arquivos, 3.289 linhas adicionadas e 69 removidas.

| Arquivo | Adicionadas | Removidas |
| --- | ---: | ---: |
| `README.md` | 2 | 0 |
| `README_ja.md` | 2 | 0 |
| `WhateverXe/LICENSE.i915` | 39 | 0 |
| `WhateverXe/kern_adls_plane_coherence.hpp` | 164 | 0 |
| `WhateverXe/kern_g15_adls_dmc.hpp` | 355 | 0 |
| `WhateverXe/kern_g15_kbdwake.cpp` | 200 | 0 |
| `WhateverXe/kern_host.cpp` | 2 | 0 |
| `WhateverXe/kern_rpls_memory.hpp` | 54 | 0 |
| `WhateverXe/kern_rpls_memory.inc.hpp` | 35 | 0 |
| `WhateverXe/kern_tgl_csb.hpp` | 7 | 2 |
| `WhateverXe/kern_vbt.hpp` | 5 | 1 |
| `WhateverXe/kern_xe.cpp` | 2105 | 42 |
| `WhateverXe/kern_xe.hpp` | 10 | 0 |
| `docs/g15-deep-idle/README.md` | 130 | 0 |
| `docs/g15-deep-idle/SSDT-DeepIdle.dsl` | 33 | 0 |
| `docs/g15-deep-idle/SSDT-LIDWAKE.dsl` | 18 | 0 |
| `docs/g15-i7.md` | 25 | 0 |
| `tests/README.md` | 2 | 0 |
| `tests/accelerator_resources.py` | 6 | 2 |
| `tests/adls_panel_pwm.py` | 24 | 6 |
| `tests/boot_arguments.py` | 5 | 2 |
| `tests/display13_panel_runtime_fixture.cpp` | 1 | 1 |
| `tests/firmware_ports.cpp` | 16 | 3 |
| `tests/fixtures/boot_argument_names.json` | 27 | 1 |
| `tests/host_publication.py` | 4 | 1 |
| `tests/profile_admission.py` | 2 | 0 |
| `tests/tgl_combo_pll_write.py` | 1 | 1 |
| `tests/tgl_csb.cpp` | 15 | 7 |

## Opções acrescentadas ao catálogo de testes

`-wex-g15-131`, `-wex-g15-auxa-off`, `-wex-g15-ccsreset-off`, `-wex-g15-ccsreset-sw`, `-wex-g15-ctxwa-e18c`, `-wex-g15-ctxwa-off`, `-wex-g15-execwake-off`, `-wex-g15-execwake-rcs`, `-wex-g15-fbres-linear-off`, `-wex-g15-gsync`, `-wex-g15-gtgov-off`, `-wex-g15-gtwa-off`, `-wex-g15-kbdwake-off`, `-wex-g15-noccs`, `-wex-g15-plane-coherence-off`, `-wex-g15-setmode-sleeponly`, `-wex-g15-tpwake-off`, `-wex-g15-wake-active-off`, `-wex-g15-wake-resync-off`, `-wex-g15-wakefix-off`, `-wex-g15-xtile-off`, `-wex-rpls-ggtt-compat-off`, `wexblmax`, `wexblmin`, `wexg15psr`, `wexg15unstick`.
