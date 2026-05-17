import io
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.responses import HTMLResponse, StreamingResponse

from .parsers import parse_file, SUPPORTED_EXTENSIONS
from .storyboard import generate_storyboard
from .builder import build_pptx
from .models import Storyboard

app = FastAPI(title="PowerPoint Generator")


@app.get("/", response_class=HTMLResponse)
async def index():
    return HTML


@app.post("/api/storyboard")
async def create_storyboard(file: UploadFile = File(...)):
    filename = file.filename or "upload"
    try:
        content = await file.read()
        text = parse_file(filename, content)
        if not text.strip():
            raise HTTPException(400, "No readable text found in the uploaded file.")
        storyboard = generate_storyboard(text)
        return storyboard.model_dump()
    except ValueError as e:
        raise HTTPException(400, str(e))
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(500, f"Generation failed: {e}")


@app.post("/api/build")
async def build(storyboard_json: str = Form(...)):
    try:
        storyboard = Storyboard.model_validate_json(storyboard_json)
        pptx_bytes = build_pptx(storyboard)
        safe = "".join(c if c.isalnum() or c in " _-" else "_" for c in storyboard.title)
        filename = f"{safe.strip() or 'presentation'}.pptx"
        return StreamingResponse(
            io.BytesIO(pptx_bytes),
            media_type=(
                "application/vnd.openxmlformats-officedocument"
                ".presentationml.presentation"
            ),
            headers={"Content-Disposition": f'attachment; filename="{filename}"'},
        )
    except Exception as e:
        raise HTTPException(500, f"Build failed: {e}")


_SUPPORTED_DISPLAY = "  •  ".join(sorted(SUPPORTED_EXTENSIONS))

HTML = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>PowerPoint Generator</title>
  <style>
    *, *::before, *::after {{ box-sizing: border-box; margin: 0; padding: 0; }}

    :root {{
      --bg: #f0f2f5;
      --surface: #ffffff;
      --border: #e0e4ea;
      --primary: #1b3a6b;
      --accent: #e85d04;
      --text: #1a1a2e;
      --muted: #6b7280;
      --radius: 12px;
      --shadow: 0 2px 12px rgba(0,0,0,0.08);
    }}

    body {{
      background: var(--bg);
      color: var(--text);
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      min-height: 100vh;
    }}

    /* ── NAV ── */
    nav {{
      background: var(--primary);
      padding: 0 28px;
      height: 58px;
      display: flex;
      align-items: center;
      gap: 12px;
    }}
    nav .logo {{
      font-size: 1.2rem;
      font-weight: 700;
      color: #fff;
      letter-spacing: -0.3px;
    }}
    nav .logo span {{ color: var(--accent); }}

    /* ── MAIN ── */
    main {{
      max-width: 1100px;
      margin: 40px auto;
      padding: 0 20px 60px;
    }}

    /* ── STEPS ── */
    .steps {{
      display: flex;
      align-items: center;
      gap: 0;
      margin-bottom: 36px;
    }}
    .step {{
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 0.88rem;
      font-weight: 600;
      color: var(--muted);
    }}
    .step.active {{ color: var(--primary); }}
    .step.done {{ color: var(--accent); }}
    .step-num {{
      width: 26px;
      height: 26px;
      border-radius: 50%;
      border: 2px solid currentColor;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 0.78rem;
      flex-shrink: 0;
    }}
    .step.done .step-num {{
      background: var(--accent);
      border-color: var(--accent);
      color: #fff;
    }}
    .step.active .step-num {{
      background: var(--primary);
      border-color: var(--primary);
      color: #fff;
    }}
    .step-line {{
      flex: 1;
      height: 2px;
      background: var(--border);
      margin: 0 10px;
    }}

    /* ── UPLOAD ZONE ── */
    #upload-zone {{
      background: var(--surface);
      border: 2.5px dashed var(--border);
      border-radius: var(--radius);
      padding: 60px 40px;
      text-align: center;
      cursor: pointer;
      transition: border-color 0.2s, background 0.2s;
    }}
    #upload-zone:hover, #upload-zone.drag-over {{
      border-color: var(--primary);
      background: #f0f4fa;
    }}
    #upload-zone .icon {{
      font-size: 3rem;
      margin-bottom: 16px;
      display: block;
    }}
    #upload-zone h2 {{
      font-size: 1.15rem;
      font-weight: 600;
      margin-bottom: 8px;
    }}
    #upload-zone p {{
      color: var(--muted);
      font-size: 0.9rem;
    }}
    #upload-zone .filetypes {{
      margin-top: 12px;
      font-size: 0.78rem;
      color: var(--muted);
      font-family: monospace;
      letter-spacing: 0.3px;
    }}
    #file-input {{ display: none; }}

    /* ── LOADING ── */
    #loading {{ display: none; text-align: center; padding: 80px 20px; }}
    .spinner {{
      width: 44px; height: 44px;
      border: 3px solid var(--border);
      border-top-color: var(--primary);
      border-radius: 50%;
      animation: spin 0.8s linear infinite;
      margin: 0 auto 20px;
    }}
    @keyframes spin {{ to {{ transform: rotate(360deg); }} }}
    #loading p {{ color: var(--muted); font-size: 0.95rem; }}

    /* ── STORYBOARD ── */
    #storyboard-view {{ display: none; }}

    .sb-header {{
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 14px;
      margin-bottom: 24px;
    }}
    .sb-title {{
      font-size: 1.35rem;
      font-weight: 700;
      flex: 1;
    }}
    .theme-select {{
      padding: 7px 12px;
      border: 1.5px solid var(--border);
      border-radius: 8px;
      font-size: 0.88rem;
      background: var(--surface);
      color: var(--text);
      cursor: pointer;
    }}
    .btn {{
      padding: 9px 20px;
      border-radius: 8px;
      font-size: 0.9rem;
      font-weight: 600;
      cursor: pointer;
      border: none;
      transition: opacity 0.15s, transform 0.1s;
    }}
    .btn:hover {{ opacity: 0.88; transform: translateY(-1px); }}
    .btn:active {{ transform: translateY(0); }}
    .btn-primary {{ background: var(--primary); color: #fff; }}
    .btn-accent  {{ background: var(--accent);  color: #fff; }}
    .btn-outline {{
      background: transparent;
      color: var(--primary);
      border: 1.5px solid var(--primary);
    }}

    /* ── CARDS ── */
    .cards {{
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
      gap: 16px;
      margin-bottom: 24px;
    }}
    .card {{
      background: var(--surface);
      border: 1.5px solid var(--border);
      border-radius: var(--radius);
      overflow: hidden;
      box-shadow: var(--shadow);
    }}

    /* mini thumbnail */
    .thumb {{
      height: 90px;
      display: flex;
      align-items: center;
      justify-content: center;
      position: relative;
      overflow: hidden;
    }}
    .thumb.t-title   {{ background: #1b3a6b; }}
    .thumb.t-section {{ background: #e85d04; }}
    .thumb.t-bullets {{ background: #f5f7fa; border-bottom: 1.5px solid var(--border); }}
    .thumb.t-two_column {{ background: #f5f7fa; border-bottom: 1.5px solid var(--border); }}
    .thumb.t-quote   {{ background: #f5f7fa; border-bottom: 1.5px solid var(--border); }}

    .thumb-title-text {{
      color: #fff;
      font-weight: 700;
      font-size: 0.85rem;
      text-align: center;
      padding: 8px 12px;
      line-height: 1.3;
    }}
    .thumb-header {{
      position: absolute;
      top: 0; left: 0; right: 0;
      height: 22px;
      background: #1b3a6b;
    }}
    .thumb-lines {{
      margin-top: 28px;
      display: flex;
      flex-direction: column;
      gap: 5px;
      padding: 0 10px;
      width: 100%;
    }}
    .thumb-line {{
      height: 5px;
      background: #d1d5db;
      border-radius: 3px;
    }}
    .thumb-line.short {{ width: 65%; }}
    .thumb-cols {{
      margin-top: 28px;
      display: flex;
      gap: 6px;
      padding: 0 10px;
      width: 100%;
    }}
    .thumb-col {{
      flex: 1;
      display: flex;
      flex-direction: column;
      gap: 5px;
    }}
    .thumb-quote-mark {{
      font-size: 2.5rem;
      color: #e85d04;
      font-weight: 700;
      line-height: 1;
      padding: 6px 10px 0;
      align-self: flex-start;
      position: absolute;
      top: 2px;
      left: 4px;
    }}
    .thumb-quote-lines {{
      display: flex;
      flex-direction: column;
      gap: 5px;
      padding: 0 14px;
      width: 100%;
      margin-top: 8px;
    }}

    .card-body {{
      padding: 14px 16px 16px;
    }}
    .card-meta {{
      display: flex;
      align-items: center;
      gap: 8px;
      margin-bottom: 8px;
    }}
    .slide-num {{
      background: var(--primary);
      color: #fff;
      font-size: 0.72rem;
      font-weight: 700;
      width: 22px;
      height: 22px;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
    }}
    .type-chip {{
      font-size: 0.7rem;
      font-weight: 600;
      padding: 2px 8px;
      border-radius: 20px;
      text-transform: uppercase;
      letter-spacing: 0.4px;
    }}
    .chip-title    {{ background: #dbeafe; color: #1e40af; }}
    .chip-section  {{ background: #fde8d8; color: #9a3412; }}
    .chip-bullets  {{ background: #d1fae5; color: #065f46; }}
    .chip-two_column {{ background: #ede9fe; color: #5b21b6; }}
    .chip-quote    {{ background: #fef3c7; color: #92400e; }}

    .card-title {{
      font-size: 0.95rem;
      font-weight: 600;
      margin-bottom: 6px;
      line-height: 1.35;
    }}
    .card-preview {{
      font-size: 0.8rem;
      color: var(--muted);
      line-height: 1.5;
    }}
    .card-preview li {{
      list-style: disc;
      margin-left: 14px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }}

    /* ── JSON EDITOR ── */
    #json-section {{ margin-bottom: 24px; }}
    #json-editor {{
      display: none;
      width: 100%;
      min-height: 320px;
      border: 1.5px solid var(--border);
      border-radius: var(--radius);
      padding: 14px;
      font-family: monospace;
      font-size: 0.82rem;
      background: var(--surface);
      color: var(--text);
      resize: vertical;
      margin-top: 12px;
    }}
    #json-error {{
      color: #dc2626;
      font-size: 0.83rem;
      margin-top: 6px;
      display: none;
    }}

    /* ── ACTIONS BAR ── */
    .actions {{
      display: flex;
      gap: 12px;
      flex-wrap: wrap;
      align-items: center;
    }}

    /* ── TOAST ── */
    #toasts {{
      position: fixed;
      bottom: 24px; right: 24px;
      display: flex; flex-direction: column; gap: 10px;
      z-index: 999;
    }}
    .toast {{
      background: var(--surface);
      border: 1.5px solid var(--border);
      border-radius: 8px;
      padding: 11px 18px;
      font-size: 0.85rem;
      box-shadow: var(--shadow);
      animation: fadein 0.2s ease;
      max-width: 300px;
    }}
    .toast.error {{ border-color: #dc2626; color: #dc2626; }}
    .toast.success {{ border-color: #16a34a; color: #15803d; }}
    @keyframes fadein {{
      from {{ opacity: 0; transform: translateY(8px); }}
      to   {{ opacity: 1; transform: translateY(0); }}
    }}
  </style>
</head>
<body>
  <nav>
    <div class="logo">Slide<span>Forge</span></div>
  </nav>

  <main>
    <!-- Steps -->
    <div class="steps" id="steps">
      <div class="step active" id="step1">
        <div class="step-num">1</div> Upload
      </div>
      <div class="step-line"></div>
      <div class="step" id="step2">
        <div class="step-num">2</div> Generate
      </div>
      <div class="step-line"></div>
      <div class="step" id="step3">
        <div class="step-num">3</div> Download
      </div>
    </div>

    <!-- Upload -->
    <div id="upload-zone">
      <span class="icon">📄</span>
      <h2>Drop your document here</h2>
      <p>or click to browse files</p>
      <p class="filetypes">{_SUPPORTED_DISPLAY}</p>
      <input type="file" id="file-input" accept=".md,.txt,.pdf,.pptx,.ppt,.docx,.doc">
    </div>

    <!-- Loading -->
    <div id="loading">
      <div class="spinner"></div>
      <p id="loading-msg">Analysing content and generating storyboard…</p>
    </div>

    <!-- Storyboard -->
    <div id="storyboard-view">
      <div class="sb-header">
        <div class="sb-title" id="sb-title"></div>
        <select class="theme-select" id="theme-select">
          <option value="professional">Professional</option>
          <option value="minimal">Minimal</option>
          <option value="bold">Bold</option>
        </select>
        <button class="btn btn-outline" onclick="toggleJson()">Edit JSON</button>
        <button class="btn btn-accent" onclick="resetUpload()">New Upload</button>
      </div>

      <div class="cards" id="cards"></div>

      <div id="json-section">
        <textarea id="json-editor" spellcheck="false"
          oninput="onJsonEdit()"></textarea>
        <div id="json-error"></div>
      </div>

      <div class="actions">
        <button class="btn btn-primary" onclick="buildPptx()">
          ⬇ Download PPTX
        </button>
        <span id="slide-count" style="color:var(--muted);font-size:0.88rem;"></span>
      </div>
    </div>
  </main>

  <div id="toasts"></div>

  <script>
    let storyboard = null;
    let jsonVisible = false;

    // ── drag & drop ──
    const zone = document.getElementById('upload-zone');
    zone.addEventListener('click', () => document.getElementById('file-input').click());
    zone.addEventListener('dragover', e => {{ e.preventDefault(); zone.classList.add('drag-over'); }});
    zone.addEventListener('dragleave', () => zone.classList.remove('drag-over'));
    zone.addEventListener('drop', e => {{
      e.preventDefault();
      zone.classList.remove('drag-over');
      const f = e.dataTransfer.files[0];
      if (f) uploadFile(f);
    }});
    document.getElementById('file-input').addEventListener('change', e => {{
      const f = e.target.files[0];
      if (f) uploadFile(f);
    }});

    async function uploadFile(file) {{
      setStep(2);
      document.getElementById('upload-zone').style.display = 'none';
      document.getElementById('loading').style.display = 'block';
      document.getElementById('storyboard-view').style.display = 'none';

      const fd = new FormData();
      fd.append('file', file);
      try {{
        const res = await fetch('/api/storyboard', {{ method: 'POST', body: fd }});
        const data = await res.json();
        if (!res.ok) throw new Error(data.detail || 'Generation failed');
        storyboard = data;
        renderStoryboard();
        setStep(3);
      }} catch(e) {{
        toast('Error: ' + e.message, 'error');
        resetUpload();
      }}
    }}

    function renderStoryboard() {{
      document.getElementById('loading').style.display = 'none';
      document.getElementById('storyboard-view').style.display = 'block';
      document.getElementById('sb-title').textContent = storyboard.title;
      document.getElementById('theme-select').value = storyboard.theme;
      document.getElementById('slide-count').textContent =
        storyboard.slides.length + ' slides';
      renderCards();
      syncJson();
    }}

    function renderCards() {{
      const grid = document.getElementById('cards');
      grid.innerHTML = '';
      storyboard.slides.forEach(s => {{
        grid.appendChild(buildCard(s));
      }});
    }}

    function buildCard(s) {{
      const card = document.createElement('div');
      card.className = 'card';

      let thumbInner = '';
      if (s.type === 'title') {{
        thumbInner = `<div class="thumb-title-text">` +
          escHtml(s.title).substring(0, 40) + `</div>`;
      }} else if (s.type === 'section') {{
        thumbInner = `<div class="thumb-title-text">` +
          escHtml(s.title).substring(0, 40) + `</div>`;
      }} else if (s.type === 'two_column') {{
        thumbInner = `<div class="thumb-header"></div>
          <div class="thumb-cols">
            <div class="thumb-col">
              <div class="thumb-line"></div>
              <div class="thumb-line short"></div>
              <div class="thumb-line"></div>
            </div>
            <div class="thumb-col">
              <div class="thumb-line short"></div>
              <div class="thumb-line"></div>
              <div class="thumb-line short"></div>
            </div>
          </div>`;
      }} else if (s.type === 'quote') {{
        thumbInner = `<div class="thumb-quote-mark">"</div>
          <div class="thumb-quote-lines">
            <div class="thumb-line"></div>
            <div class="thumb-line"></div>
            <div class="thumb-line short"></div>
          </div>`;
      }} else {{
        thumbInner = `<div class="thumb-header"></div>
          <div class="thumb-lines">
            <div class="thumb-line"></div>
            <div class="thumb-line short"></div>
            <div class="thumb-line"></div>
            <div class="thumb-line short"></div>
          </div>`;
      }}

      let preview = '';
      if (s.type === 'title' && s.subtitle) {{
        preview = `<div class="card-preview">${{escHtml(s.subtitle)}}</div>`;
      }} else if (s.type === 'section' && s.subtitle) {{
        preview = `<div class="card-preview">${{escHtml(s.subtitle)}}</div>`;
      }} else if (s.type === 'bullets' && s.bullets?.length) {{
        const items = s.bullets.slice(0, 3).map(b =>
          `<li>${{escHtml(b)}}</li>`).join('');
        preview = `<ul class="card-preview">${{items}}</ul>`;
      }} else if (s.type === 'two_column') {{
        const left = (s.left_bullets || []).slice(0, 2).map(b =>
          `<li>${{escHtml(b)}}</li>`).join('');
        preview = `<ul class="card-preview">${{left}}</ul>`;
      }} else if (s.type === 'quote' && s.quote) {{
        preview = `<div class="card-preview">"${{escHtml(s.quote.substring(0, 80))}}…"</div>`;
      }}

      card.innerHTML = `
        <div class="thumb t-${{s.type}}">${{thumbInner}}</div>
        <div class="card-body">
          <div class="card-meta">
            <span class="slide-num">${{s.slide_number}}</span>
            <span class="type-chip chip-${{s.type}}">${{s.type.replace('_', ' ')}}</span>
          </div>
          <div class="card-title">${{escHtml(s.title)}}</div>
          ${{preview}}
        </div>`;
      return card;
    }}

    function syncJson() {{
      document.getElementById('json-editor').value =
        JSON.stringify(storyboard, null, 2);
    }}

    function onJsonEdit() {{
      const val = document.getElementById('json-editor').value;
      const errEl = document.getElementById('json-error');
      try {{
        storyboard = JSON.parse(val);
        errEl.style.display = 'none';
        document.getElementById('sb-title').textContent = storyboard.title;
        document.getElementById('slide-count').textContent =
          storyboard.slides.length + ' slides';
        renderCards();
      }} catch(e) {{
        errEl.textContent = 'JSON error: ' + e.message;
        errEl.style.display = 'block';
      }}
    }}

    function toggleJson() {{
      jsonVisible = !jsonVisible;
      document.getElementById('json-editor').style.display =
        jsonVisible ? 'block' : 'none';
    }}

    document.getElementById('theme-select').addEventListener('change', e => {{
      if (storyboard) {{
        storyboard.theme = e.target.value;
        syncJson();
      }}
    }});

    async function buildPptx() {{
      if (!storyboard) return;
      const btn = document.querySelector('[onclick="buildPptx()"]');
      btn.disabled = true;
      btn.textContent = 'Building…';
      try {{
        const fd = new FormData();
        fd.append('storyboard_json', JSON.stringify(storyboard));
        const res = await fetch('/api/build', {{ method: 'POST', body: fd }});
        if (!res.ok) {{
          const data = await res.json();
          throw new Error(data.detail || 'Build failed');
        }}
        const blob = await res.blob();
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = storyboard.title.replace(/[^a-zA-Z0-9 _-]/g, '_') + '.pptx';
        a.click();
        URL.revokeObjectURL(url);
        toast('PPTX downloaded!', 'success');
      }} catch(e) {{
        toast('Error: ' + e.message, 'error');
      }} finally {{
        btn.disabled = false;
        btn.textContent = '⬇ Download PPTX';
      }}
    }}

    function resetUpload() {{
      storyboard = null;
      jsonVisible = false;
      document.getElementById('json-editor').style.display = 'none';
      document.getElementById('storyboard-view').style.display = 'none';
      document.getElementById('loading').style.display = 'none';
      document.getElementById('upload-zone').style.display = 'block';
      document.getElementById('file-input').value = '';
      setStep(1);
    }}

    function setStep(n) {{
      [1, 2, 3].forEach(i => {{
        const el = document.getElementById('step' + i);
        el.classList.remove('active', 'done');
        if (i < n) el.classList.add('done');
        else if (i === n) el.classList.add('active');
      }});
    }}

    function escHtml(s) {{
      return String(s)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
    }}

    function toast(msg, type = '') {{
      const c = document.getElementById('toasts');
      const t = document.createElement('div');
      t.className = 'toast ' + type;
      t.textContent = msg;
      c.appendChild(t);
      setTimeout(() => t.remove(), 4000);
    }}
  </script>
</body>
</html>"""
