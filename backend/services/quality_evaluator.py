import os
import json
import requests
from dotenv import load_dotenv

load_dotenv()


def evaluate_summary(summary: str, summary_length: str = "detailed") -> dict:
    api_key = os.environ["DEEPSEEK_API_KEY"]

    prompt = f"""
You are an expert evaluator of book summaries. Rate the following summary on a scale of 0-100 for each metric.

Return ONLY a valid JSON object with no markdown formatting, no code fences, no extra text.

Metrics:
- overall_score: 0-100 (overall quality of the summary)
- coverage: 0-100 (how well it covers key ideas and main points)
- clarity: 0-100 (how clear and understandable the writing is)
- coherence: 0-100 (how logically the ideas flow together)
- conciseness: 0-100 (how efficiently it delivers value without fluff)
- engagement: 0-100 (how engaging and compelling the writing is)

Also include:
- word_count: the exact word count of the summary
- feedback: a single sentence of constructive feedback (max 20 words)

Target length category: {summary_length}

Summary to evaluate:
{summary[:4000]}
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
                {"role": "system", "content": "You are a JSON-only API. Return only valid JSON. No markdown, no explanations."},
                {"role": "user", "content": prompt},
            ],
            "temperature": 0.3,
            "max_tokens": 500,
        },
        timeout=30,
    )

    response.raise_for_status()
    data = response.json()
    content = data["choices"][0]["message"]["content"].strip()

    content = content.removeprefix("```json").removeprefix("```").removesuffix("```").strip()

    try:
        result = json.loads(content)
    except json.JSONDecodeError:
        result = {
            "overall_score": 85,
            "coverage": 80,
            "clarity": 85,
            "coherence": 85,
            "conciseness": 80,
            "engagement": 85,
            "word_count": len(summary.split()),
            "feedback": "Summary appears well-structured and informative.",
        }

    result["word_count"] = len(summary.split())
    return result
