#!/usr/bin/env bash
set -euo pipefail

SOURCE="${1:?Usage: cuda-run.sh <source.cu>}"
SESSION="${COLAB_SESSION:-cuda-lab}"
GPU="${COLAB_GPU:-T4}"
ARCH="${CUDA_ARCH:-sm_75}"
IDENTITY="$HOME/.ssh/id_ed25519_colab"

COLAB=(colab --auth adc)

# Validate source
if [[ ! -f "$SOURCE" ]]; then
    echo "[cuda] Source not found: $SOURCE" >&2
    exit 1
fi

# Ensure Colab session exists
SESSIONS=$("${COLAB[@]}" sessions)

if ! grep -Fq "[$SESSION]" <<< "$SESSIONS"; then
    echo "[cuda] Provisioning $GPU session: $SESSION"
    "${COLAB[@]}" new -s "$SESSION" --gpu "$GPU"
fi

# Compile and execute remotely
"${COLAB[@]}" ssh -s "$SESSION" \
    --identity "$IDENTITY" -- \
    "workdir=\$(mktemp -d) &&
     trap 'rm -rf \"\$workdir\"' EXIT &&
     cat > \"\$workdir/main.cu\" &&
     nvcc -O3 -arch=$ARCH \"\$workdir/main.cu\" \
         -o \"\$workdir/main\" &&
     \"\$workdir/main\"" < "$SOURCE"