import hashlib
import json
import os

from services.summarizer import summarize_text
from services.translator import translate_to_kannada
from services.tts import generate_audio
from services.title_generator import generate_from_title


def get_cache_key(text: str, length: str = "detailed") -> str:
    raw = f"{text}:::{length}"
    return hashlib.md5(raw.encode()).hexdigest()


def process_book_by_title(title: str, base_url: str = None, length: str = "detailed") -> dict:
    summary = generate_from_title(title, length)

    if "UNKNOWN_BOOK" in summary.get("english_summary", ""):
        return {"error": "UNKNOWN_BOOK"}

    kannada = translate_to_kannada(summary["english_summary"])
    audio = generate_audio(kannada["kannada_summary"], base_url)

    return {
        "english_summary": summary["english_summary"],
        "kannada_summary": kannada["kannada_summary"],
        "audio_url": audio["audio_url"],
    }


def process_book(text: str, base_url: str = None, length: str = "detailed") -> dict:
    cache_key = get_cache_key(text, length)
    cache_file = f"cache/{cache_key}.json"

    if os.path.exists(cache_file):
        with open(cache_file, "r") as f:
            print("Returning from cache")
            return json.load(f)

    print(f"Generating new summary (length={length})")

    summary = summarize_text(text, length)
    kannada = translate_to_kannada(summary["english_summary"])
    audio = generate_audio(kannada["kannada_summary"], base_url)

    result = {
        "english_summary": summary["english_summary"],
        "kannada_summary": kannada["kannada_summary"],
        "audio_url": audio["audio_url"],
    }

    with open(cache_file, "w") as f:
        json.dump(result, f)

    return result
