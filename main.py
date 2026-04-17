import os
import contextlib
from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse
from pydantic import BaseModel
from dotenv import load_dotenv
from somfy_client import somfy

load_dotenv()

app = FastAPI(title="Somfy Rollo-Steuerung")

VALID_COMMANDS = {"open", "close", "stop"}


@contextlib.asynccontextmanager
async def lifespan(app: FastAPI):
    success = await somfy.login()
    if not success:
        print("⚠️  Login fehlgeschlagen – Credentials in .env prüfen")
    else:
        print("✓ Erfolgreich mit TaHoma verbunden")
    yield
    await somfy.close()


app = FastAPI(title="Somfy Rollo-Steuerung", lifespan=lifespan)


class CommandRequest(BaseModel):
    deviceURL: str
    command: str


@app.get("/", response_class=HTMLResponse)
async def index():
    return HTML


@app.get("/api/health")
async def health():
    return {"status": "ok"}


@app.get("/api/devices")
async def get_devices():
    try:
        devices = await somfy.get_devices()
        return [
            {"label": d.get("label", "Unbekannt"), "deviceURL": d.get("deviceURL")}
            for d in devices
        ]
    except Exception as e:
        raise HTTPException(status_code=502, detail=str(e))


@app.post("/api/command")
async def send_command(req: CommandRequest):
    if req.command not in VALID_COMMANDS:
        raise HTTPException(status_code=400, detail=f"Ungültiger Befehl: {req.command}")
    try:
        result = await somfy.send_command(req.deviceURL, req.command)
        return {"status": "ok", "execId": result.get("execId")}
    except Exception as e:
        raise HTTPException(status_code=502, detail=str(e))


HTML = """<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Somfy Rollos</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    :root {
      --bg: #0f0f1a;
      --surface: #1a1a2e;
      --card: #16213e;
      --card-hover: #1e2a4a;
      --border: #2a2a4a;
      --text: #e8e8f0;
      --text-muted: #8888aa;
      --green: #27ae60;
      --green-hover: #2ecc71;
      --orange: #e67e22;
      --orange-hover: #f39c12;
      --blue: #2980b9;
      --blue-hover: #3498db;
      --radius: 12px;
      --shadow: 0 4px 24px rgba(0,0,0,0.4);
    }

    body {
      background: var(--bg);
      color: var(--text);
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      min-height: 100vh;
      padding: 24px 16px 48px;
    }

    header {
      text-align: center;
      margin-bottom: 36px;
    }

    header h1 {
      font-size: 1.8rem;
      font-weight: 700;
      letter-spacing: -0.5px;
      color: var(--text);
    }

    header p {
      color: var(--text-muted);
      font-size: 0.9rem;
      margin-top: 6px;
    }

    .shutter-icon {
      font-size: 2.2rem;
      margin-bottom: 8px;
      display: block;
    }

    #grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
      gap: 16px;
      max-width: 900px;
      margin: 0 auto;
    }

    .card {
      background: var(--card);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      padding: 24px 20px 20px;
      box-shadow: var(--shadow);
      transition: background 0.2s, transform 0.15s;
    }

    .card:hover {
      background: var(--card-hover);
      transform: translateY(-2px);
    }

    .card h2 {
      font-size: 1rem;
      font-weight: 600;
      color: var(--text);
      margin-bottom: 16px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .buttons {
      display: flex;
      gap: 8px;
    }

    .btn {
      flex: 1;
      border: none;
      border-radius: 8px;
      padding: 10px 6px;
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
      transition: background 0.15s, transform 0.1s, opacity 0.15s;
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 4px;
      color: #fff;
      line-height: 1;
    }

    .btn span.label {
      font-size: 0.65rem;
      font-weight: 500;
      letter-spacing: 0.5px;
      text-transform: uppercase;
      opacity: 0.85;
    }

    .btn:hover { transform: scale(1.04); }
    .btn:active { transform: scale(0.97); }
    .btn:disabled { opacity: 0.4; cursor: not-allowed; transform: none; }

    .btn-up   { background: var(--green); }
    .btn-up:hover:not(:disabled)   { background: var(--green-hover); }

    .btn-stop { background: var(--orange); }
    .btn-stop:hover:not(:disabled) { background: var(--orange-hover); }

    .btn-down { background: var(--blue); }
    .btn-down:hover:not(:disabled) { background: var(--blue-hover); }

    #status {
      max-width: 900px;
      margin: 0 auto 20px;
      text-align: center;
      color: var(--text-muted);
      font-size: 0.85rem;
    }

    #toast-container {
      position: fixed;
      bottom: 24px;
      right: 24px;
      display: flex;
      flex-direction: column;
      gap: 10px;
      z-index: 999;
    }

    .toast {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 8px;
      padding: 12px 18px;
      font-size: 0.85rem;
      color: var(--text);
      box-shadow: var(--shadow);
      animation: slideIn 0.25s ease;
      max-width: 280px;
    }

    .toast.error { border-color: #c0392b; color: #e74c3c; }
    .toast.success { border-color: var(--green); }

    @keyframes slideIn {
      from { opacity: 0; transform: translateX(30px); }
      to   { opacity: 1; transform: translateX(0); }
    }

    .loader {
      display: inline-block;
      width: 18px;
      height: 18px;
      border: 2px solid rgba(255,255,255,0.3);
      border-top-color: #fff;
      border-radius: 50%;
      animation: spin 0.6s linear infinite;
    }

    @keyframes spin { to { transform: rotate(360deg); } }

    .empty {
      grid-column: 1 / -1;
      text-align: center;
      color: var(--text-muted);
      padding: 48px;
    }
  </style>
</head>
<body>
  <header>
    <span class="shutter-icon">🪟</span>
    <h1>Somfy Rollos</h1>
    <p id="subtitle">Verbinde mit TaHoma…</p>
  </header>

  <div id="status"></div>
  <div id="grid"></div>
  <div id="toast-container"></div>

  <script>
    async function loadDevices() {
      const grid = document.getElementById('grid');
      const subtitle = document.getElementById('subtitle');
      try {
        const res = await fetch('/api/devices');
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        const devices = await res.json();
        subtitle.textContent = `${devices.length} Rollo${devices.length !== 1 ? 's' : ''} gefunden`;
        grid.innerHTML = '';
        if (devices.length === 0) {
          grid.innerHTML = '<div class="empty">Keine Rollos gefunden.<br>Geräte-Typen prüfen.</div>';
          return;
        }
        devices.forEach(d => grid.appendChild(buildCard(d)));
      } catch (e) {
        subtitle.textContent = 'Verbindungsfehler';
        grid.innerHTML = `<div class="empty">Fehler: ${e.message}<br>Credentials in .env prüfen.</div>`;
        showToast('Verbindung fehlgeschlagen', 'error');
      }
    }

    function buildCard(device) {
      const card = document.createElement('div');
      card.className = 'card';
      card.innerHTML = `
        <h2 title="${device.label}">${device.label}</h2>
        <div class="buttons">
          <button class="btn btn-up"   onclick="sendCmd(this, '${esc(device.deviceURL)}', 'open')">
            ↑<span class="label">Auf</span>
          </button>
          <button class="btn btn-stop" onclick="sendCmd(this, '${esc(device.deviceURL)}', 'stop')">
            ■<span class="label">Stop</span>
          </button>
          <button class="btn btn-down" onclick="sendCmd(this, '${esc(device.deviceURL)}', 'close')">
            ↓<span class="label">Zu</span>
          </button>
        </div>`;
      return card;
    }

    function esc(s) {
      return s.replace(/'/g, "\\'");
    }

    async function sendCmd(btn, deviceURL, command) {
      const card = btn.closest('.card');
      const btns = card.querySelectorAll('.btn');
      btns.forEach(b => b.disabled = true);
      const original = btn.innerHTML;
      btn.innerHTML = '<span class="loader"></span>';

      try {
        const res = await fetch('/api/command', {
          method: 'POST',
          headers: {'Content-Type': 'application/json'},
          body: JSON.stringify({deviceURL, command}),
        });
        if (!res.ok) {
          const err = await res.json();
          throw new Error(err.detail || `HTTP ${res.status}`);
        }
        const labels = {open: 'Öffnet…', close: 'Schließt…', stop: 'Gestoppt'};
        showToast(`${card.querySelector('h2').textContent}: ${labels[command]}`, 'success');
      } catch (e) {
        showToast(`Fehler: ${e.message}`, 'error');
      } finally {
        btn.innerHTML = original;
        btns.forEach(b => b.disabled = false);
      }
    }

    function showToast(msg, type = '') {
      const container = document.getElementById('toast-container');
      const toast = document.createElement('div');
      toast.className = 'toast ' + type;
      toast.textContent = msg;
      container.appendChild(toast);
      setTimeout(() => toast.remove(), 3500);
    }

    loadDevices();
  </script>
</body>
</html>"""


if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8080))
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=False)
