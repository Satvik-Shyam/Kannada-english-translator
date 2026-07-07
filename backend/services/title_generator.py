import os
import requests
from dotenv import load_dotenv

load_dotenv()

LENGTH_CONFIG = {
    "short":    {"words": "300–400",   "minutes": "3–5",   "max_tokens": 600},
    "medium":   {"words": "500–700",   "minutes": "5–7",   "max_tokens": 900},
    "long":     {"words": "1000–1200", "minutes": "10–12", "max_tokens": 1500},
    "detailed": {"words": "1500–2000", "minutes": "15–20", "max_tokens": 2500},
}


def generate_from_title(title: str, length: str = "detailed") -> dict:
    api_key = os.environ["DEEPSEEK_API_KEY"]
    cfg = LENGTH_CONFIG.get(length, LENGTH_CONFIG["detailed"])

    prompt = f"""
Generate a {cfg["minutes"]}-minute ({cfg["words"]} words) audio-narration-style summary for the book '{title}'.

Requirements:
- Focus only on key insights
- Use simple conversational English
- Make it ideal for audio narration
- No bullet points
- No introduction or conclusion
- Return ONLY the summary text
"""

    response = requests.post(
        "https://api.deepseek.com/v1/chat/completions",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
        json={
            "model": "deepseek-chat",
            "messages": [
                {
                    "role": "user",
                    "content": prompt,
                }
            ],
            "temperature": 0.7,
            "max_tokens": cfg["max_tokens"],
        },
        timeout=90,
    )

    response.raise_for_status()

    data = response.json()

    english_summary = (
        data["choices"][0]["message"]["content"].strip()
    )

    return {
        "english_summary": english_summary
    }
