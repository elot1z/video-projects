#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Strip any non-interactive early-return guard from ~/.bashrc and ensure PATH
if [ -f "$HOME/.bashrc" ]; then
  sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
fi

# 1. Install FFmpeg
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "[setup] Installing FFmpeg..."
  sudo apt-get update -qq
  sudo apt-get install -y --no-install-recommends ffmpeg
else
  echo "[setup] FFmpeg already installed: $(ffmpeg -version | head -n 1)"
fi

# 2. Install openai-whisper (use CPU PyTorch wheel when no GPU is present)
if ! command -v whisper >/dev/null 2>&1 || ! python3 -c "import whisper" >/dev/null 2>&1; then
  echo "[setup] Installing openai-whisper..."
  if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi >/dev/null 2>&1; then
    pip3 install --no-input --no-cache-dir openai-whisper
  else
    pip3 install --no-input --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu
    pip3 install --no-input --no-cache-dir openai-whisper
  fi
  if command -v pyenv >/dev/null 2>&1; then
    pyenv rehash
  fi
else
  echo "[setup] openai-whisper already installed: $(python3 -c 'import whisper; print(whisper.__version__)' 2>/dev/null || echo 'ok')"
fi

# 3. Restore/verify official HyperFrames skills from heygen-com/hyperframes
if [ -f "$REPO_ROOT/skills-lock.json" ]; then
  echo "[setup] Restoring HyperFrames skills from skills-lock.json..."
  npx --yes skills install -a antigravity
else
  echo "[setup] Installing official HyperFrames skills..."
  npx --yes skills add heygen-com/hyperframes \
    -a antigravity -p --copy -y \
    --skill hyperframes \
    --skill hyperframes-cli \
    --skill hyperframes-registry \
    --skill media-use \
    --skill reverse-any-video \
    --skill style-sampling \
    --skill figma \
    --skill remotion-to-hyperframes \
    --skill slideshow
fi

echo "[setup] Environment ready."
