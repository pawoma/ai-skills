---
name: local-video-text
description: Transcribe local audio or video files into text using the LocalTranscriber CLI only. Use when the user wants pure local transcription (single or batch), with options like mode, timestamps, auto punctuation, readable style, language, script conversion, protected terms, and correction dictionary. Do not use for web links, browser cookies, downloading, or GUI workflows.
---

# Local Video Text

Use this skill for pure local transcription only.

## Scope

- Input: local `.mp4/.mov/.m4a/.wav` and other local media files
- Output: local `.txt` transcription files
- Execution: local CLI only
- Excluded: link extraction, browser login, cookies, downloader, GUI

## Workflow

1. Confirm local input paths.
2. Run single-file or batch transcription script.
3. Report exported file paths and key run settings.

## Single File

```bash
bash /Users/jiangliuer/.codex/skills/local-video-text/scripts/transcribe_one.sh \
  --input "/absolute/path/to/media.mp4" \
  --model "/absolute/path/to/ggml-large-v3.bin"
```

## Batch Files

```bash
bash /Users/jiangliuer/.codex/skills/local-video-text/scripts/transcribe_batch.sh \
  --model "/absolute/path/to/ggml-large-v3.bin" \
  "/absolute/path/to/a.mp4" \
  "/absolute/path/to/b.wav"
```

## Optional Flags

Pass-through flags are forwarded to `LocalTranscriberCLI`, for example:

- `--mode high`
- `--timestamps on`
- `--auto-punctuation on`
- `--text-style readable`
- `--language zh`
- `--script simplified`
- `--protected-terms /absolute/path/to/protected_terms.txt`
- `--corrections /absolute/path/to/corrections.txt`
- `--max-sentence-len 28`

## Notes

- Preferred runtime config: set `LOCAL_TRANSCRIBER_ROOT` to the local `local-transcriber` project path.
- If `LOCAL_TRANSCRIBER_ROOT` is unset, the scripts try common defaults such as the current working directory, `~/local-transcriber`, and `~/Desktop/local-transcriber`.
- If you do not pass `--output-dir`, exported `.txt` files are written next to the source media file.
- If `<LOCAL_TRANSCRIBER_ROOT>/vendor/whisper.cpp/build/bin/whisper-cli` exists, the skill scripts use it automatically.
- You only need to pass `--whisper-cli` when you want to override that default executable.
