from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="Health + Stub")

@app.get("/healthz")
def healthz():
    return {"status": "ok"}

@app.get("/")
def home():
    return {"message": "Hello from App Service via Private Link + App Gateway!"}

class ChatReq(BaseModel):
    messages: list

@app.post("/chat")
def chat(req: ChatReq):
    # stubbed response so you can test end-to-end wiring
    last = req.messages[-1] if req.messages else {"content":"(empty)"}
    return {"answer": f"Echo: {last.get('content', '')}", "citations": []}
