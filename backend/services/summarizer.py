import os
import requests
from dotenv import load_dotenv
from concurrent.futures import ThreadPoolExecutor, as_completed

load_dotenv()

LENGTH_CONFIG = {
    "short":   {"words": "300–400",   "minutes": "3–5"},
    "medium":  {"words": "500–700",   "minutes": "5–7"},
    "long":    {"words": "1000–1200", "minutes": "10–12"},
    "detailed":{"words": "1500–2000", "minutes": "15–20"},
}


def get_config(text_length: int) -> tuple:
    if text_length > 500000:
        return (150000, 6, True)
    elif text_length > 200000:
        return (50000, 6, True)
    elif text_length > 100000:
        return (30000, 4, False)
    elif text_length > 50000:
        return (15000, 4, False)
    return (2000, 4, False)


def extract_samples(text: str) -> str:
    total_len = len(text)
    if total_len <= 500000:
        return text
    sample_size = 30000
    num_samples = min(10, total_len // sample_size)
    step = total_len // num_samples
    samples = []
    for i in range(num_samples):
        pos = i * step
        samples.append(text[pos:pos + sample_size])
    return "\n\n".join(samples)


def chunk_text(text: str, chunk_size: int) -> list:
    return [text[i:i + chunk_size] for i in range(0, len(text), chunk_size)]


def make_prompt(brief: bool, length: str = "detailed") -> str:
    if brief:
        return "Extract the key points from the following text in 2-3 sentences."
    cfg = LENGTH_CONFIG.get(length, LENGTH_CONFIG["detailed"])
    return f"""Create a detailed but engaging summary of the following content.

The summary should:
- Preserve the main ideas and key lessons
- Explain important concepts clearly
- Be approximately {cfg["words"]} words
- Sound natural and easy to understand
- Be suitable for a {cfg["minutes"]} minute audio narration
- Avoid bullet points
- Use smooth paragraph-based storytelling"""


def summarize_chunk(chunk: str, api_key: str, brief: bool, length: str = "detailed") -> str:
    system_prompt = make_prompt(brief, length)
    response = requests.post(
        "https://api.deepseek.com/v1/chat/completions",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
        json={
            "model": "deepseek-chat",
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": chunk},
            ],
        },
        timeout=120,
    )
    response.raise_for_status()
    data = response.json()
    return data["choices"][0]["message"]["content"].strip()


def summarize_text(text: str, length: str = "detailed") -> dict:
    api_key = os.environ["DEEPSEEK_API_KEY"]
    text_length = len(text)

    text = extract_samples(text)
    text_length = len(text)

    chunk_size, max_workers, brief = get_config(text_length)
    chunks = chunk_text(text, chunk_size)
    num_chunks = len(chunks)

    if num_chunks == 0:
        return {"english_summary": ""}

    if num_chunks == 1:
        result = summarize_chunk(text, api_key, brief=False, length=length)
        return {"english_summary": result}

    print(f"Summarizing {text_length} chars in {num_chunks} chunks with {max_workers} workers (brief={brief})")

    partial_summaries = [None] * num_chunks
    with ThreadPoolExecutor(max_workers=max_workers) as executor:
        future_map = {executor.submit(summarize_chunk, chunks[i], api_key, brief, length): i for i in range(num_chunks)}
        for future in as_completed(future_map):
            idx = future_map[future]
            try:
                partial_summaries[idx] = future.result()
                print(f"Chunk {idx+1}/{num_chunks} done")
            except Exception as e:
                print(f"Chunk {idx} failed: {e}")
                partial_summaries[idx] = ""

    combined_text = " ".join(s for s in partial_summaries if s)

    print("Consolidating into final summary...")
    final_summary = summarize_chunk(combined_text, api_key, brief=False, length=length)

    return {"english_summary": final_summary}
