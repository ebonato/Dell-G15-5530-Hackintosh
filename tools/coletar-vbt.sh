#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -s) != Linux || $EUID != 0 ]]; then
    echo 'Execute em um Linux live neste Dell, com sudo bash coletar-vbt.sh.' >&2
    exit 1
fi

directory=$(cd -- "$(dirname -- "$0")" && pwd -P)
device=/sys/bus/pci/devices/0000:00:02.0
if [[ ! -r $device/vendor || $(<"$device/vendor") != 0x8086 || $(<"$device/device") != 0xa78b ]]; then
    echo 'A Intel 8086:A78B não foi encontrada em 00:02.0. Confira o modo híbrido.' >&2
    exit 1
fi

debugfs=/sys/kernel/debug
if ! mountpoint -q "$debugfs"; then
    mount -t debugfs debugfs "$debugfs"
fi

source_file=
for card in "$device"/drm/card[0-9]*; do
    [[ -r $card/dev ]] || continue
    minor=$(cut -d: -f2 "$card/dev")
    for node in "$debugfs/dri/$minor" "$debugfs/dri/0000:00:02.0"; do
        if [[ -r $node/i915_vbt ]]; then
            source_file=$node/i915_vbt
            break 2
        fi
    done
done
if [[ -z $source_file ]]; then
    echo 'O driver Intel não exportou i915_vbt. Confira lspci -nnk -s 00:02.0 no Linux live.' >&2
    exit 1
fi

temporary=$(mktemp "$directory/.vbt-XXXXXX")
trap 'rm -f -- "$temporary"' EXIT
cat -- "$source_file" > "$temporary"
python3 - "$temporary" <<'PY'
import struct
import sys
from pathlib import Path

data = Path(sys.argv[1]).read_bytes()
if len(data) < 32 or not data.startswith(b"$VBT"):
    sys.exit("Arquivo sem cabeçalho VBT válido.")
header_size, size = struct.unpack_from("<HH", data, 22)
offset = struct.unpack_from("<I", data, 28)[0]
if not (32 <= header_size <= offset and offset + 22 <= size <= len(data)):
    sys.exit("Cabeçalho ou tamanho VBT inconsistente.")
if data[offset:offset + 16] != b"BIOS_DATA_BLOCK ":
    sys.exit("Assinatura BDB ausente.")
version, bdb_header, bdb_size = struct.unpack_from("<HHH", data, offset + 16)
if not (22 <= bdb_header <= bdb_size <= size - offset):
    sys.exit("Bloco BDB truncado.")
print(f"VBT: {size} bytes declarados, {len(data)} exportados. BDB: versão {version}.")
PY
hash=$(sha256sum -- "$temporary" | cut -d' ' -f1)
output="$directory/vbt-A78B-$hash.bin"
if [[ -e $output ]]; then
    cmp -s -- "$temporary" "$output" || { echo 'Arquivo existente divergente.' >&2; exit 1; }
else
    mv -- "$temporary" "$output"
fi
sync -f "$output"
printf 'VBT salva em %s\nSHA-256: %s\n' "$output" "$hash"
