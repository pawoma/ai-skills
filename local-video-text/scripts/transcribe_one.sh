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

INPUT=""
MODEL=""
OUTPUT_DIR=""
EXTRA_ARGS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --input)
      INPUT="${2:-}"
      shift 2
      ;;
    --model)
      MODEL="${2:-}"
      shift 2
      ;;
    --output-dir)
      OUTPUT_DIR="${2:-}"
      shift 2
      ;;
    *)
      EXTRA_ARGS+=("$1")
      shift
      ;;
  esac
done

if [[ -z "$INPUT" || -z "$MODEL" ]]; then
  need_model=true
  for arg in "${EXTRA_ARGS[@]}"; do
    if [[ "$arg" == "--mock-asr" || "$arg" == "--probe-only" ]]; then
      need_model=false
      break
    fi
  done
  if [[ -z "$INPUT" || ( "$need_model" == true && -z "$MODEL" ) ]]; then
    echo "Usage: $0 --input <media-path> [--model <whisper-model-path>] [--output-dir <dir>] [extra flags]" >&2
    echo "Note: --mock-asr or --probe-only can run without --model." >&2
    exit 1
  fi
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

if [[ ! -f "$INPUT" ]]; then
  echo "Input file not found: $INPUT" >&2
  exit 1
fi

has_custom_whisper_cli=false
for arg in "${EXTRA_ARGS[@]}"; do
  if [[ "$arg" == "--whisper-cli" ]]; then
    has_custom_whisper_cli=true
    break
  fi
done

cmd=(swift run LocalTranscriberCLI "$INPUT")
if [[ -n "$MODEL" ]]; then
  cmd+=(--whisper-model "$MODEL")
fi
if [[ "$has_custom_whisper_cli" == false && -x "$DEFAULT_WHISPER_CLI" ]]; then
  cmd+=(--whisper-cli "$DEFAULT_WHISPER_CLI")
fi
if [[ -n "$OUTPUT_DIR" ]]; then
  mkdir -p "$OUTPUT_DIR"
  cmd+=(--output-dir "$OUTPUT_DIR")
fi
if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
  cmd+=("${EXTRA_ARGS[@]}")
fi

(
  cd "$ROOT"
  "${cmd[@]}"
)
