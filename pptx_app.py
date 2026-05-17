import os
from dotenv import load_dotenv

load_dotenv()

from pptx_generator.app import app  # noqa: F401

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PPTX_PORT", 8081))
    uvicorn.run("pptx_app:app", host="0.0.0.0", port=port, reload=False)
