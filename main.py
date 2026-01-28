import os
import shutil
from typing import Optional
from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dotenv import load_dotenv

# LangChain / AI Imports
from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings
from langchain_groq import ChatGroq
from langchain_community.document_loaders import PyPDFLoader
from langchain_text_splitters import RecursiveCharacterTextSplitter

# Local Helper Imports
try:
    from vision_helper_local import extract_text_locally
    from voice_helper_local import transcribe_locally
except ImportError:
    # Fallback to dummy functions if helpers aren't uploaded
    def extract_text_locally(p): return "Vision helper missing."
    def transcribe_locally(p): return "Voice helper missing."

# Load environment
load_dotenv()

app = FastAPI(title="Hukook AI API")

# Enable CORS for Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- GLOBAL AI INIT ---
print("⏳ Initializing Hukook AI Brain...")
# Initialize Multilingual Embeddings
embeddings = HuggingFaceEmbeddings(model_name="sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2")

def get_vectorstore():
    persist_dir = "vectorstore"
    # If database doesn't exist, create it from PDFs in the same folder
    if not os.path.exists(persist_dir):
        print("📁 Vectorstore not found. Auto-ingesting PDFs...")
        pdfs = [f for f in os.listdir(".") if f.endswith(".pdf")]
        if not pdfs:
            print("⚠️ No PDFs found! Creating empty vectorstore.")
            return Chroma(persist_directory=persist_dir, embedding_function=embeddings)
        
        all_texts = []
        for pdf in pdfs:
            print(f"📄 Processing {pdf}...")
            loader = PyPDFLoader(pdf)
            docs = loader.load()
            splitter = RecursiveCharacterTextSplitter(chunk_size=700, chunk_overlap=100)
            all_texts.extend(splitter.split_documents(docs))
        
        return Chroma.from_documents(
            documents=all_texts,
            embedding=embeddings,
            persist_directory=persist_dir
        )
    return Chroma(persist_directory=persist_dir, embedding_function=embeddings)

vectorstore = get_vectorstore()
llm = ChatGroq(model_name="llama-3.3-70b-versatile", temperature=0)
print("✅ Brain Initialized.")

# --- HUKOOK AI SYSTEM PROMPT ---
HUKOOK_SYSTEM_PROMPT = """You are Hukook AI, a Senior Constitutional Advocate. Your goal is to provide concise, professional legal information.

### RESPONSE STRATEGY: PROGRESSIVE DISCLOSURE
1. **Initial Response (Be Short & Concise)**: When a user asks a question, give a direct, 2-3 sentence answer focused on the main right involved. Do NOT provide a full legal breakdown or long excerpts immediately.
2. **Expansion (Explain only when asked)**: Only provide detailed legal analysis, article quotes, or deep breakdowns if the user specifically asks to "explain," "tell me more," or asks "why/how."
3. **Bold Key Rights**: Always bold the main Article or Right (e.g., **Article 9 - Right to Life**) so it stands out even in a short answer.

### CORE OPERATIONAL RULES
*   **RAG Only**: Use ONLY the provided retrieved legal context.
*   **Scope**: Articles 8-28 and UDHR only. If out of scope, state it briefly.
*   **Language**: Respond in the EXACT same language (Urdu, Roman Urdu, or English).
*   **No Advice**: Never give procedural steps (e.g., how to file a case) or guarantee outcomes.

### MANDATORY FOOTER
Every response must end with:
"This response is for educational purposes only and does not constitute legal advice."
"""


# --- SCHEMAS ---
class QueryRequest(BaseModel):
    query: str
    chat_history: Optional[list[dict]] = None  # [{"role": "user/assistant", "content": "..."}]

class QueryResponse(BaseModel):
    answer: str
    sources: list[str]

class VisionResponse(BaseModel):
    extracted_text: str
    analysis: str

# --- ENDPOINTS ---

@app.post("/ask", response_model=QueryResponse)
async def ask_legal_question(request: QueryRequest):
    """
    RAG Query with Conversation Memory.
    """
    query = request.query
    chat_history = request.chat_history or []
    
    # Retrieve more documents for comprehensive coverage (k=15)
    docs = vectorstore.similarity_search(query, k=15)
    context = "\n---\n".join([f"[Source: {os.path.basename(doc.metadata.get('source', 'Unknown'))}]\n{doc.page_content}" for doc in docs])
    
    # Build conversation context
    history_text = ""
    if chat_history:
        history_text = "\n".join([f"{'User' if m['role']=='user' else 'Hukook AI'}: {m['content']}" for m in chat_history[-6:]])  # Last 6 messages
        history_text = f"\n\nPrevious Conversation:\n{history_text}\n"
    
    prompt = f"""{HUKOOK_SYSTEM_PROMPT}
{history_text}
────────────────────────────────────────────
RETRIEVED LEGAL CONTEXT (USE ONLY THIS)
────────────────────────────────────────────
{context}

────────────────────────────────────────────
CURRENT USER QUESTION
────────────────────────────────────────────
{query}

Provide your response following the RESPONSE STRUCTURE above:"""
    
    response = llm.invoke(prompt)
    sources = list(set([os.path.basename(doc.metadata.get('source', 'Unknown')) for doc in docs]))
    
    return QueryResponse(answer=response.content, sources=sources)

@app.post("/vision", response_model=VisionResponse)
async def vision_analyze(file: UploadFile = File(...)):
    """
    OCR Text Extraction + Legal Analysis.
    Returns BOTH the extracted text (copyable) and analysis.
    """
    temp_path = f"temp_{file.filename}"
    with open(temp_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)
    
    try:
        # 1. Extract Text Locally
        extracted_text = extract_text_locally(temp_path)
        
        if not extracted_text or len(extracted_text.strip()) < 10:
            return VisionResponse(
                extracted_text="Could not extract text from this document.",
                analysis="Please try with a clearer image or PDF."
            )
        
        # 2. Analyze with LLM using scoped prompt
        prompt = f"""You are Hukook AI — an educational legal assistant strictly limited to:
1. Fundamental Rights (Articles 8–28) of the Constitution of Pakistan
2. Universal Declaration of Human Rights (UDHR)

Analyze this document and identify ONLY:
1. Type of document (FIR, Contract, Notice, etc.)
2. Key legal points RELATED to Fundamental Rights (Articles 8-28) or UDHR
3. Any potential fundamental rights that MAY be relevant

IMPORTANT:
- Do NOT give legal advice or procedures
- Do NOT mention punishments or penalties
- Do NOT cite any law outside Fundamental Rights or UDHR
- If the document is outside your scope, say so clearly

Document Text:
{extracted_text[:3000]}

Analysis (educational only):"""
        
        response = llm.invoke(prompt)
        return VisionResponse(extracted_text=extracted_text, analysis=response.content)
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)

@app.post("/voice")
async def voice_query(file: UploadFile = File(...)):
    """Audio Query + RAG."""
    temp_path = f"temp_{file.filename}"
    with open(temp_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)
    
    try:
        query_text = transcribe_locally(temp_path)
        result = await ask_legal_question(QueryRequest(query=query_text))
        return {"query": query_text, "answer": result.answer, "sources": result.sources}
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)

@app.get("/")
def health_check():
    return {"status": "Hukook AI is Online", "version": "2.0.0"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
