#!/bin/bash
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin

directory=$(cd "$(dirname "$0")" && pwd -P) || exit 1
volume=/
offline=0
if [ "$#" -gt 0 ]; then
    if [ "$#" -ne 2 ] || [ "$1" != --data-volume ] || [ -z "$2" ]; then
        printf 'Uso: %s [--data-volume "/Volumes/G15 - Data"]\n' "$0" >&2
        exit 2
    fi
    volume=$(cd "$2" && pwd -P) || exit 1
    offline=1
elif [ "$(uname -s)" != Darwin ]; then
    printf '%s\n' 'Execute a coleta ao vivo no macOS.' >&2
    exit 1
fi
rawlog="${volume%/}/private/var/log"
reports="${volume%/}/Library/Logs/DiagnosticReports"
if [ ! -d "$rawlog" ] || [ ! -r "$rawlog" ] || [ ! -x "$rawlog" ]; then
    printf 'Sem acesso a %s. Confira o volume de Dados montado e as permissões.\n' "$rawlog" >&2
    exit 1
fi
archive=$(mktemp -d "$directory/whateverxe-$(date +%Y%m%d-%H%M%S)-XXXXXX") || exit 1
printf 'Volume de origem: %s\nData da coleta: %s\n' "$volume" "$(date)" > "$archive/origem.txt" || exit 1
copy_failed=0
hangs=0
for file in "$rawlog"/g15-uhd-hang-*.txt; do
    [ -f "$file" ] || continue
    if cp -p "$file" "$archive/"; then hangs=$((hangs+1)); else copy_failed=1; fi
done
for folder in "$reports" "$reports/Retired"; do
    [ -d "$folder" ] || continue
    if [ ! -r "$folder" ] || [ ! -x "$folder" ]; then
        printf 'Sem acesso a %s\n' "$folder" >&2
        copy_failed=1
        continue
    fi
    destination="$archive/DiagnosticReports"
    [ "$folder" = "$reports" ] || destination="$destination/Retired"
    for file in "$folder"/WindowServer* "$folder"/*.gpuRestart "$folder"/*GPU*.ips "$folder"/*.panic "$folder"/panic-full*.ips; do
        [ -f "$file" ] || continue
        mkdir -p "$destination" && cp -p "$file" "$destination/" || copy_failed=1
    done
done
printf 'Logs persistentes de hang copiados: %s\n' "$hangs" | tee -a "$archive/origem.txt"
printf 'Coleta preservada em %s\n' "$archive"
if [ "$offline" = 1 ]; then exit "$copy_failed"; fi

# Preserve early evidence even if a later IORegistry query stalls.
sysctl -n kern.bootargs > "$archive/boot-args.txt" 2>&1
if kernel_messages=$(dmesg 2>&1); then
    printf '%s\n' "$kernel_messages" | grep -Ei 'WhateverXe|IntelAccelerator|AppleIntelTGL|\[IGPU\]|G15-|G15ADLS|G15 controls|link.training|modeset|IOVersatile|unable to accelerate context|gpuRestart' > "$archive/kernel-video.txt"
else
    printf '%s\n' "$kernel_messages" > "$archive/kernel-video.txt"
fi
unset kernel_messages
report="$directory/diagnostico-tahoe-video.txt"
temporary=$(mktemp "$directory/.diagnostico-tahoe-video.XXXXXX") || exit 1
trap 'rm -f "$temporary"' EXIT

printf '%s\n' 'Coletando o diagnóstico de vídeo. Aguarde a confirmação no Terminal.'

{
    printf '\n=== macOS, perfil de boot e pacote Graphics ===\n'
    sw_vers
    sysctl -n kern.bootargs
    pkgutil --pkg-info org.b00t0x.WhateverXe.Tahoe

    printf '\n=== Histórico de atualizações e snapshots do sistema ===\n'
    softwareupdate --history
    diskutil apfs listSnapshots /
    if [ -r /var/log/install.log ]; then
        printf '\n=== Mensagens recentes do instalador do macOS ===\n'
        grep -Ei 'MobileSoftwareUpdate|OSInstaller|rollback|revert(ing)?.*snapshot' /var/log/install.log | tail -n 60
    fi

    printf '\n=== Âncora de assinatura ===\n'
    ioreg -r -c AMFIAnchor -l -w 0

    printf '\n=== Kexts de vídeo carregados ===\n'
    kmutil showloaded | grep -Ei 'WhateverXe|AMFIAnchor|AMFIPass|AppleIntelTGL|IOVersatile|NVDA|NVRM'

    printf '\n=== Gráficos e monitores ===\n'
    system_profiler SPDisplaysDataType

    printf '\n=== GPUs no IORegistry ===\n'
    for name in GFX0 IGPU PEGP; do
        printf '\n--- %s ---\n' "$name"
        ioreg -p IOService -r -n "$name" -d 2 -l -w 0
    done

    printf '\n=== Framebuffers e acelerador Intel ===\n'
    for class in IONDRVFramebuffer AppleIntelFramebufferController AppleIntelFramebuffer IntelAccelerator; do
        printf '\n--- %s ---\n' "$class"
        ioreg -p IOService -r -c "$class" -d 1 -l -w 0
    done

    printf '\n=== Propriedades de inicialização do WhateverXe ===\n'
    ioreg -p IOService -l -w 0 | grep -E '"(WhateverXe|WEX|G15|TGLEDP|TGLAccelerator|TGLFramebuffer|TGLVBT|ADLSDisplay)[^"]*"'

    printf '\n=== Buffer de mensagens gráficas do kernel ===\n'
    cat "$archive/kernel-video.txt"

    printf '\n=== Mensagens gráficas do boot atual ===\n'
    log show --last boot --style compact --info --debug \
        --predicate 'sender == "WhateverXe" OR (process == "kernel" AND (eventMessage CONTAINS[c] "WhateverXe" OR eventMessage CONTAINS[c] "IntelAccelerator" OR eventMessage CONTAINS[c] "AppleIntelTGL" OR eventMessage CONTAINS[c] "link training" OR eventMessage CONTAINS[c] "modeset"))' 2>&1 | tail -n 240
    printf '\n=== Eventos relacionados nas últimas 24 h (podem incluir vários boots) ===\n'
    /usr/bin/log show --last 1d --style compact --info --debug \
        --predicate '(process == "WindowServer" AND (messageType == "error" OR messageType == "fault")) OR (process == "kernel" AND (eventMessage CONTAINS[c] "G15-" OR eventMessage CONTAINS[c] "G15 controls" OR eventMessage CONTAINS[c] "TGL accel" OR eventMessage CONTAINS[c] "TGL framebuffer" OR eventMessage CONTAINS[c] "IOVersatile" OR eventMessage CONTAINS[c] "GPU Restart" OR eventMessage CONTAINS[c] "Multi-Context" OR eventMessage CONTAINS[c] "Host Preemptive" OR eventMessage CONTAINS[c] "unable to accelerate context"))' \
        > "$archive/eventos-24h.txt" || printf '%s\n' 'Consulta histórica incompleta.'
} > "$temporary" 2>&1

cp "$temporary" "$archive/diagnostico-tahoe-video.txt" || exit 1
mv -f "$temporary" "$report" || exit 1
printf 'Diagnóstico salvo em %s\n' "$report"
exit "$copy_failed"
