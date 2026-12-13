"""python -m api  ->  chạy máy chủ (mặc định 127.0.0.1:8000; đổi bằng API_HOST, API_PORT)."""
import os

import uvicorn

uvicorn.run("api.main:app", host=os.environ.get("API_HOST", "127.0.0.1"), port=int(os.environ.get("API_PORT", "8000")))
