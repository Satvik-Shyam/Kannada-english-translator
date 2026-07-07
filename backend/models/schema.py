from pydantic import BaseModel


class SummarySchema(BaseModel):
    id: str
    title: str
    category: str
    english_summary: str
    kannada_summary: str
    audio_url: str
    duration_minutes: int