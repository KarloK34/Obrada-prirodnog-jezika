from pydantic import BaseModel
from typing import List


class Entity(BaseModel):
    text: str
    label: str
    start: int
    end: int


class Keywords(BaseModel):
    nouns: List[str]
    verbs: List[str]
    proper_nouns: List[str]


class VoiceProcessResponse(BaseModel):
    transcript: str
    entities: List[Entity]
    keywords: Keywords
