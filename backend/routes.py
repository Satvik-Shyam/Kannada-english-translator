from fastapi import FastAPI, Request
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
from typing import Optional
import asyncio

from orchestrator import (
    process_book,
    process_book_by_title
)
from services.quality_evaluator import evaluate_summary

app = FastAPI()

app.mount("/audio", StaticFiles(directory="audio"), name="audio")


class TitleInput(BaseModel):
    title: str
    summary_length: Optional[str] = "detailed"


class TextInput(BaseModel):
    text: str
    summary_length: Optional[str] = "detailed"


@app.post("/generate-from-title")
async def generate_from_title_route(input: TitleInput, request: Request):
    if not input.title.strip():
        return {"error": "No title provided"}
    base_url = str(request.base_url).rstrip("/")
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, process_book_by_title, input.title, base_url, input.summary_length)


@app.post("/generate")
async def generate(input: TextInput, request: Request):
    text = input.text.strip()
    if not text:
        return {"error": "No text provided"}
    base_url = str(request.base_url).rstrip("/")
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, process_book, text, base_url, input.summary_length)


class RateInput(BaseModel):
    summary: str
    summary_length: Optional[str] = "detailed"


@app.post("/rate-summary")
async def rate_summary(input: RateInput):
    if not input.summary.strip():
        return {"error": "No summary provided"}
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, evaluate_summary, input.summary, input.summary_length)
