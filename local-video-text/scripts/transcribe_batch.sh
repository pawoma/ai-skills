#!/usr/bin/env bash
set -euo pipefail

resolve_root() {
  local candidates=()
  if [[ -n "${LOCAL_TRANSCRIBER_ROOT:-}" ]]; then
    candidates+=("$LOCAL_TRANSCRIBER_ROOT")
  fi
  candidates+=("$(pwd)")
  candidates+=("$HOME/local-transcriber")
  candidates+=("$HOME/Desktop/local-transcriber")
  candidates+=("/Users/jiangliuer/Desktop/ai-project/local-transcriber")

  local candidate
  for candidate in "${candidates[@]}"; do
    if [[ -d "$candidate" && -f "$candidate/Package.swift" && -f "$candidate/Sources/LocalTranscriberCLI/main.swift" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

ROOT="${LOCAL_TRANSCRIBER_ROOT:-}"

MODEL=""
OUTPUT_DIR=""
EXTRA_ARGS=()
INPUT_FILES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model)
      MODEL="${2:-}"
      shift 2
      ;;
    --output-dir)
      OUTPUT_DIR="${2:-}"
      shift 2
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do
        INPUT_FILES+=("$1")
        shift
      done
      ;;
    -*)
      EXTRA_ARGS+=("$1")
      if [[ $# -gt 1 && "${2:-}" != -* ]]; then
        EXTRA_ARGS+=("$2")
        shift 2
      else
        shift
      fi
      ;;
    *)
      INPUT_FILES+=("$1")
      shift
      ;;
  esac
done

if [[ ${#INPUT_FILES[@]} -eq 0 ]]; then
  echo "Usage: $0 [--model <path>] [--output-dir <path>] [extra flags] <file1> <file2> ..." >&2
  echo "Note: --mock-asr or --probe-only can run without --model." >&2
  exit 1
fi

need_model=true
for arg in "${EXTRA_ARGS[@]}"; do
  if [[ "$arg" == "--mock-asr" || "$arg" == "--probe-only" ]]; then
    need_model=false
    break
  fi
done
if [[ "$need_model" == true && -z "$MODEL" ]]; then
  echo "Missing required arg: --model <whisper-model-path>" >&2
  exit 1
fi

if [[ -z "$ROOT" ]]; then
  if ! ROOT="$(resolve_root)"; then
    echo "LocalTranscriber project not found." >&2
    echo "Set LOCAL_TRANSCRIBER_ROOT to your local-transcriber project path." >&2
    exit 1
  fi
fi

DEFAULT_WHISPER_CLI="$ROOT/vendor/whisper.cpp/build/bin/whisper-cli"

if [[ ! -d "$ROOT" ]]; then
  echo "LocalTranscriber project not found: $ROOT" >&2
  exit 1
fi

if [[ -n "$OUTPUT_DIR" ]]; then
  mkdir -p "$OUTPUT_DIR"
fi

has_custom_whisper_cli=false
for arg in "${EXTRA_ARGS[@]}"; do
  if [[ "$arg" == "--whisper-cli" ]]; then
    has_custom_whisper_cli=true
    break
  fi
done

for media in "${INPUT_FILES[@]}"; do
  if [[ ! -f "$media" ]]; then
    echo "[skip] file not found: $media" >&2
    continue
  fi
  cmd=(swift run LocalTranscriberCLI "$media")
  if [[ -n "$MODEL" ]]; then
    cmd+=(--whisper-model "$MODEL")
  fi
  if [[ "$has_custom_whisper_cli" == false && -x "$DEFAULT_WHISPER_CLI" ]]; then
    cmd+=(--whisper-cli "$DEFAULT_WHISPER_CLI")
  fi
  if [[ -n "$OUTPUT_DIR" ]]; then
    cmd+=(--output-dir "$OUTPUT_DIR")
  fi
  if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
    cmd+=("${EXTRA_ARGS[@]}")
  fi

  echo "==> transcribing: $media"
  (
    cd "$ROOT"
    "${cmd[@]}"
  )
done
