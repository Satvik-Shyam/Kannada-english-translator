import os
import requests
from dotenv import load_dotenv

load_dotenv()


def translate_to_kannada(text: str) -> dict:
    api_key = os.environ["DEEPSEEK_API_KEY"]

    prompt = f"""
Translate the following English text into natural conversational Kannada.

Requirements:
- Make it sound human and smooth
- Keep meaning accurate
- Avoid overly formal Kannada
- Return ONLY Kannada text

Text:
{text}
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
            "temperature": 0.5,
            "max_tokens": 1000,
        },
        timeout=120,
    )

    response.raise_for_status()

    data = response.json()

    kannada_summary = (
        data["choices"][0]["message"]["content"].strip()
    )

    return {
        "kannada_summary": kannada_summary
    }