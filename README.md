# local-video-text

`local-video-text` is a Codex skill for pure local audio/video transcription.

It only handles local media files and delegates the actual transcription work to a local `local-transcriber` project.

## Repo Layout

```text
local-video-text-publish/
├── README.md
└── local-video-text/
    ├── SKILL.md
    ├── agents/openai.yaml
    └── scripts/
        ├── transcribe_one.sh
        └── transcribe_batch.sh
```

## What Users Need

Every user needs both:

1. This skill
2. A local checkout of the `local-transcriber` project

The skill is only the Codex-facing wrapper. The actual transcription pipeline lives in `local-transcriber`.

## Install The Skill In Codex

After this repo is pushed to GitHub, install the skill with:

```bash
python ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo <owner>/<repo> \
  --path local-video-text
```

After installation, restart Codex to load the new skill.

## Prepare The Runtime Project

Clone or copy the `local-transcriber` project to the local machine, then set:

```bash
export LOCAL_TRANSCRIBER_ROOT="/absolute/path/to/local-transcriber"
```

Recommended shell setup:

```bash
echo 'export LOCAL_TRANSCRIBER_ROOT="/absolute/path/to/local-transcriber"' >> ~/.zshrc
source ~/.zshrc
```

If `LOCAL_TRANSCRIBER_ROOT` is not set, the skill also tries a few common locations such as:

- current working directory
- `~/local-transcriber`
- `~/Desktop/local-transcriber`

## Runtime Dependencies

Inside `local-transcriber`, users still need:

- `ffmpeg`
- `whisper.cpp`
- a Whisper model file such as `ggml-large-v3.bin`

## How To Use In Codex

Example prompt:

```text
Use $local-video-text to transcribe this local video:
/absolute/path/to/demo.mp4
Use model /absolute/path/to/ggml-large-v3.bin
Turn on auto punctuation and output simplified Chinese.
```

## How To Use Via Script

Single file:

```bash
bash ~/.codex/skills/local-video-text/scripts/transcribe_one.sh \
  --input "/absolute/path/to/demo.mp4" \
  --model "/absolute/path/to/ggml-large-v3.bin"
```

Batch files:

```bash
bash ~/.codex/skills/local-video-text/scripts/transcribe_batch.sh \
  --model "/absolute/path/to/ggml-large-v3.bin" \
  "/absolute/path/to/a.mp4" \
  "/absolute/path/to/b.wav"
```

If `--output-dir` is omitted, exported `.txt` files are written next to the source media file.
