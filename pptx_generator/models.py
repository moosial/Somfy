from enum import Enum
from typing import List, Optional
from pydantic import BaseModel


class SlideType(str, Enum):
    TITLE = "title"
    SECTION = "section"
    BULLETS = "bullets"
    TWO_COLUMN = "two_column"
    QUOTE = "quote"


class Slide(BaseModel):
    slide_number: int
    type: SlideType
    title: str
    subtitle: Optional[str] = None
    bullets: Optional[List[str]] = None
    left_bullets: Optional[List[str]] = None
    right_bullets: Optional[List[str]] = None
    quote: Optional[str] = None
    quote_author: Optional[str] = None
    notes: Optional[str] = None


class Storyboard(BaseModel):
    title: str
    theme: str = "professional"
    slides: List[Slide]
