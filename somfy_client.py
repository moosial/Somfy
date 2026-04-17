import httpx
import os
from typing import Optional

ROLLER_SHUTTER_CLASSES = {
    "RollerShutter", "Blind", "Awning", "Screen", "ExteriorScreen",
    "ExteriorVenetianBlind", "Pergola", "Gate", "Garage",
}

ROLLER_SHUTTER_KEYWORDS = ["roller", "blind", "shutter", "screen", "awning"]


class TaHomaClient:
    def __init__(self):
        self.server = os.getenv("SOMFY_SERVER", "ha101-1.overkiz.com")
        self.username = os.getenv("SOMFY_USERNAME", "")
        self.password = os.getenv("SOMFY_PASSWORD", "")
        self.base_url = f"https://{self.server}/enduser-mobile-web/1/enduserAPI"
        self._client: Optional[httpx.AsyncClient] = None

    async def _get_client(self) -> httpx.AsyncClient:
        if self._client is None:
            self._client = httpx.AsyncClient(timeout=10.0)
        return self._client

    async def login(self) -> bool:
        client = await self._get_client()
        resp = await client.post(
            f"{self.base_url}/login",
            data={"userId": self.username, "userPassword": self.password},
        )
        return resp.status_code == 200

    async def _ensure_session(self):
        client = await self._get_client()
        # Quick check: try a lightweight request
        resp = await client.get(f"{self.base_url}/setup/devices")
        if resp.status_code in (401, 403):
            await self.login()

    async def get_devices(self) -> list[dict]:
        client = await self._get_client()
        resp = await client.get(f"{self.base_url}/setup/devices")
        if resp.status_code in (401, 403):
            await self.login()
            resp = await client.get(f"{self.base_url}/setup/devices")
        resp.raise_for_status()

        devices = resp.json()
        return [d for d in devices if _is_roller_shutter(d)]

    async def send_command(self, device_url: str, command: str) -> dict:
        payload = {
            "label": f"Rollo {command}",
            "actions": [
                {
                    "deviceURL": device_url,
                    "commands": [{"name": command, "parameters": []}],
                }
            ],
        }
        client = await self._get_client()
        resp = await client.post(f"{self.base_url}/exec/apply", json=payload)
        if resp.status_code in (401, 403):
            await self.login()
            resp = await client.post(f"{self.base_url}/exec/apply", json=payload)
        resp.raise_for_status()
        return resp.json()

    async def close(self):
        if self._client:
            await self._client.aclose()
            self._client = None


def _is_roller_shutter(device: dict) -> bool:
    ui_class = device.get("uiClass", "")
    if ui_class in ROLLER_SHUTTER_CLASSES:
        return True
    name = device.get("controllableName", "").lower()
    return any(kw in name for kw in ROLLER_SHUTTER_KEYWORDS)


somfy = TaHomaClient()
