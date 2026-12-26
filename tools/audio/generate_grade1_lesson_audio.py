"""Generate Vietnamese Grade 1 lesson audio with the free, open-source KorvaTTS model.

Run locally with:
    python -m pip install korvatts==0.1.0
    python tools/audio/generate_grade1_lesson_audio.py

The script writes WAV files into the static assets directory used by GenZ Edu.
"""
from pathlib import Path

from korvatts import TTS

ROOT = Path(__file__).resolve().parents[2]
OUTPUT_DIR = (
    ROOT
    / "assets"
    / "audio"
    / "grade-1"
    / "tieng-viet"
    / "hk1"
    / "bai-01"
)

SAMPLES = (
    ("am-a.wav", "a"),
    ("tieng-ba.wav", "ba"),
    ("tieng-ca.wav", "cà"),
)


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    tts = TTS()
    for filename, text in SAMPLES:
        print(f"Generating Vietnamese sample: {text!r}")
        wav, duration = tts.synthesize(
            text,
            voice="khanh_vy",
            lang="vi",
            total_steps=32,
            speed=0.85,
        )
        destination = OUTPUT_DIR / filename
        tts.save_audio(wav, str(destination))
        print(f"Saved {destination} ({duration:.2f}s)")


if __name__ == "__main__":
    main()
