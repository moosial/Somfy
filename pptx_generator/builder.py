import io
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN

from .models import Storyboard, Slide, SlideType

SLIDE_W = Inches(13.333)
SLIDE_H = Inches(7.5)

THEMES: dict[str, dict] = {
    "professional": {
        "primary": RGBColor(0x1B, 0x3A, 0x6B),
        "accent": RGBColor(0xE8, 0x5D, 0x04),
        "light": RGBColor(0xF5, 0xF7, 0xFA),
        "white": RGBColor(0xFF, 0xFF, 0xFF),
        "text": RGBColor(0x1A, 0x1A, 0x2E),
        "muted": RGBColor(0x6B, 0x72, 0x80),
        "title_sub": RGBColor(0xBB, 0xCC, 0xEE),
    },
    "minimal": {
        "primary": RGBColor(0x18, 0x18, 0x18),
        "accent": RGBColor(0x00, 0x7A, 0xFF),
        "light": RGBColor(0xFA, 0xFA, 0xFA),
        "white": RGBColor(0xFF, 0xFF, 0xFF),
        "text": RGBColor(0x18, 0x18, 0x18),
        "muted": RGBColor(0x71, 0x71, 0x71),
        "title_sub": RGBColor(0xCC, 0xCC, 0xCC),
    },
    "bold": {
        "primary": RGBColor(0x6D, 0x28, 0xD9),
        "accent": RGBColor(0xF5, 0x9E, 0x0B),
        "light": RGBColor(0xF5, 0xF3, 0xFF),
        "white": RGBColor(0xFF, 0xFF, 0xFF),
        "text": RGBColor(0x1F, 0x17, 0x47),
        "muted": RGBColor(0x6B, 0x72, 0x80),
        "title_sub": RGBColor(0xDD, 0xCC, 0xFF),
    },
}


def _rect(slide, left, top, w, h, color):
    shape = slide.shapes.add_shape(1, int(left), int(top), int(w), int(h))
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def _textbox(slide, text, left, top, w, h, size, color,
             bold=False, italic=False, align=PP_ALIGN.LEFT):
    tb = slide.shapes.add_textbox(int(left), int(top), int(w), int(h))
    tf = tb.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.size = Pt(size)
    run.font.color.rgb = color
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = "Calibri"
    return tb


def _bullets_box(slide, items, left, top, w, h, size, text_color):
    tb = slide.shapes.add_textbox(int(left), int(top), int(w), int(h))
    tf = tb.text_frame
    tf.word_wrap = True
    for i, item in enumerate(items):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = PP_ALIGN.LEFT
        if i > 0:
            p.space_before = Pt(6)
        run = p.add_run()
        run.text = f"•  {item}"
        run.font.size = Pt(size)
        run.font.color.rgb = text_color
        run.font.name = "Calibri"
    return tb


def _bg(slide, color):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def _header(slide, title, t):
    _rect(slide, 0, 0, SLIDE_W, Inches(1.4), t["primary"])
    _rect(slide, 0, Inches(1.4), SLIDE_W, Inches(0.06), t["accent"])
    _textbox(slide, title, Inches(0.55), Inches(0.22), Inches(12.2), Inches(1.0),
             size=28, color=t["white"], bold=True)


def _build_title(slide, s: Slide, t: dict):
    _bg(slide, t["primary"])
    _rect(slide, 0, Inches(3.15), SLIDE_W, Inches(0.08), t["accent"])
    _textbox(slide, s.title,
             Inches(1.2), Inches(1.4), Inches(10.933), Inches(1.9),
             size=52, color=t["white"], bold=True, align=PP_ALIGN.CENTER)
    if s.subtitle:
        _textbox(slide, s.subtitle,
                 Inches(2.0), Inches(3.5), Inches(9.333), Inches(1.5),
                 size=26, color=t["title_sub"], align=PP_ALIGN.CENTER)


def _build_section(slide, s: Slide, t: dict):
    _bg(slide, t["accent"])
    _textbox(slide, s.title,
             Inches(1.5), Inches(2.2), Inches(10.333), Inches(2.1),
             size=44, color=t["white"], bold=True, align=PP_ALIGN.CENTER)
    if s.subtitle:
        _textbox(slide, s.subtitle,
                 Inches(2.5), Inches(4.5), Inches(8.333), Inches(1.0),
                 size=22, color=t["white"], align=PP_ALIGN.CENTER)


def _build_bullets(slide, s: Slide, t: dict):
    _bg(slide, t["light"])
    _header(slide, s.title, t)
    if s.bullets:
        _bullets_box(slide, s.bullets,
                     Inches(0.7), Inches(1.7), Inches(11.933), Inches(5.4),
                     size=22, text_color=t["text"])


def _build_two_column(slide, s: Slide, t: dict):
    _bg(slide, t["light"])
    _header(slide, s.title, t)
    _rect(slide, Inches(6.65), Inches(1.65), Inches(0.04), Inches(5.5), t["muted"])
    if s.left_bullets:
        _bullets_box(slide, s.left_bullets,
                     Inches(0.5), Inches(1.7), Inches(5.9), Inches(5.4),
                     size=20, text_color=t["text"])
    if s.right_bullets:
        _bullets_box(slide, s.right_bullets,
                     Inches(6.9), Inches(1.7), Inches(5.9), Inches(5.4),
                     size=20, text_color=t["text"])


def _build_quote(slide, s: Slide, t: dict):
    _bg(slide, t["light"])
    _textbox(slide, "“",
             Inches(0.6), Inches(0.2), Inches(2.5), Inches(2.5),
             size=100, color=t["accent"], bold=True)
    _textbox(slide, s.title,
             Inches(0.5), Inches(0.3), Inches(12.333), Inches(0.7),
             size=16, color=t["muted"], align=PP_ALIGN.RIGHT)
    _textbox(slide, f'"{s.quote or ""}"',
             Inches(1.5), Inches(1.9), Inches(10.333), Inches(3.4),
             size=30, color=t["text"], italic=True, align=PP_ALIGN.CENTER)
    if s.quote_author:
        _textbox(slide, f"— {s.quote_author}",
                 Inches(1.5), Inches(5.5), Inches(10.333), Inches(0.8),
                 size=18, color=t["muted"], align=PP_ALIGN.CENTER)
    _rect(slide, 0, Inches(7.2), SLIDE_W, Inches(0.3), t["primary"])


_BUILDERS = {
    SlideType.TITLE: _build_title,
    SlideType.SECTION: _build_section,
    SlideType.BULLETS: _build_bullets,
    SlideType.TWO_COLUMN: _build_two_column,
    SlideType.QUOTE: _build_quote,
}


def build_pptx(storyboard: Storyboard) -> bytes:
    prs = Presentation()
    prs.slide_width = SLIDE_W
    prs.slide_height = SLIDE_H

    theme = THEMES.get(storyboard.theme, THEMES["professional"])
    blank_layout = next(
        (l for l in prs.slide_layouts if l.name.lower() == "blank"),
        prs.slide_layouts[-1],
    )

    for s in storyboard.slides:
        slide = prs.slides.add_slide(blank_layout)
        _BUILDERS.get(s.type, _build_bullets)(slide, s, theme)
        if s.notes:
            slide.notes_slide.notes_text_frame.text = s.notes

    buf = io.BytesIO()
    prs.save(buf)
    return buf.getvalue()
