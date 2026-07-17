#!/usr/bin/env bash
set -euo pipefail

ldconfig

# Configurable via environment (set in docker-compose.yml or at runtime).
MODEL_ID="${LITERT_LM_MODEL_ID:-gemma-4-e4b}"
HF_REPO="${LITERT_LM_HF_REPO:-litert-community/gemma-4-E4B-it-litert-lm}"
HF_FILE="${LITERT_LM_HF_FILE:-gemma-4-E4B-it-web.litertlm}"
PORT="${LITERT_LM_PORT:-8001}"

# Registry layout: $LITERT_LM_DIR/models/<model_id>/model.litertlm
MODEL_PATH="${LITERT_LM_DIR}/models/${MODEL_ID}/model.litertlm"

if [ ! -f "${MODEL_PATH}" ]; then
  echo "Importing '${HF_FILE}' from ${HF_REPO} as model id '${MODEL_ID}'..."
  litert-lm import \
    --from-huggingface-repo="${HF_REPO}" \
    "${HF_FILE}" \
    "${MODEL_ID}"
else
  echo "Model '${MODEL_ID}' already present at ${MODEL_PATH}; skipping import."
fi

echo "Starting LiteRT-LM OpenAI-compatible server on 0.0.0.0:${PORT}..."
exec litert-lm serve --host 0.0.0.0 --port "${PORT}" "$@"
