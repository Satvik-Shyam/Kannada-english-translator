import uuid
from pathlib import Path

from gtts import gTTS


AUDIO_DIR = Path("audio")
AUDIO_DIR.mkdir(exist_ok=True)


def generate_audio(text: str, base_url: str = None) -> dict:
    filename = f"{uuid.uuid4()}.mp3"

    filepath = AUDIO_DIR / filename

    tts = gTTS(
        text=text,
        lang="kn",
    )

    tts.save(str(filepath))

    base = base_url.rstrip("/") if base_url else "http://192.168.68.52:8000"

    return {
        "audio_url": f"{base}/audio/{filename}"
    }