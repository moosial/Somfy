import os
import anthropic
from .models import Storyboard

_TOOL = {
    "name": "create_storyboard",
    "description": "Create a structured PowerPoint presentation storyboard from the given content.",
    "input_schema": {
        "type": "object",
        "required": ["title", "theme", "slides"],
        "properties": {
            "title": {"type": "string", "description": "Presentation title"},
            "theme": {
                "type": "string",
                "enum": ["professional", "minimal", "bold"],
                "description": (
                    "Visual theme: professional (navy/orange), "
                    "minimal (black/blue), bold (purple/amber)"
                ),
            },
            "slides": {
                "type": "array",
                "description": "Ordered list of slides",
                "items": {
                    "type": "object",
                    "required": ["slide_number", "type", "title"],
                    "properties": {
                        "slide_number": {"type": "integer"},
                        "type": {
                            "type": "string",
                            "enum": ["title", "section", "bullets", "two_column", "quote"],
                        },
                        "title": {"type": "string"},
                        "subtitle": {"type": "string"},
                        "bullets": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "For 'bullets' type. Max 6 items, max 12 words each.",
                        },
                        "left_bullets": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "For 'two_column' type, left column.",
                        },
                        "right_bullets": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "For 'two_column' type, right column.",
                        },
                        "quote": {"type": "string", "description": "For 'quote' type."},
                        "quote_author": {"type": "string"},
                        "notes": {"type": "string", "description": "Speaker notes."},
                    },
                },
            },
        },
    },
}

_SYSTEM = """\
You are a presentation design expert. Create clear, compelling PowerPoint storyboards.

Rules:
- Slide 1 must be type "title" with a title and subtitle
- Use "section" slides as chapter dividers (2-3 max)
- Most slides should be "bullets" type
- Use "two_column" to compare two things side by side
- Use "quote" sparingly (0-1 per presentation)
- Total slides: 8-15
- Bullets: concise, max 6 per slide, max 12 words each
- Every slide must have speaker notes
- Theme choice: technical/business → professional; creative → bold; academic → minimal
"""


def generate_storyboard(content: str) -> Storyboard:
    if len(content) > 12000:
        content = content[:12000] + "\n\n[Content truncated]"

    client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])
    message = client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=4096,
        system=_SYSTEM,
        tools=[_TOOL],
        tool_choice={"type": "tool", "name": "create_storyboard"},
        messages=[
            {
                "role": "user",
                "content": f"Create a presentation storyboard from this content:\n\n{content}",
            }
        ],
    )

    tool_use = next(b for b in message.content if b.type == "tool_use")
    return Storyboard.model_validate(tool_use.input)
