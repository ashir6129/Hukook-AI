import os
import sys
from dotenv import load_dotenv
from langchain_community.vectorstores import Chroma
from langchain_huggingface import HuggingFaceEmbeddings
from langchain_groq import ChatGroq

# Load environment variables
load_dotenv()

def run_query():
    """
    Initializes Chroma with local embeddings and runs queries using Llama 3 (via Groq Cloud).
    """
    if "GROQ_API_KEY" not in os.environ:
        print("Error: GROQ_API_KEY not found. Please set it in your .env file.")
        return

    # 1. Initialize Multilingual Embeddings (Better for Urdu search)
    print("Loading multilingual embedding model (paraphrase-multilingual-MiniLM-L12-v2)...")
    model_name = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
    embeddings = HuggingFaceEmbeddings(model_name=model_name)
    
    persist_directory = 'vectorstore'
    if not os.path.exists(persist_directory):
        print(f"Error: Vector store not found at {persist_directory}. Run ingest.py first.")
        return

    vectorstore = Chroma(
        persist_directory=persist_directory,
        embedding_function=embeddings
    )

    # 2. Setup Cloud LLM (Groq Llama 3 - High Speed)
    llm = ChatGroq(model_name="llama-3.3-70b-versatile", temperature=0)

    # 3. Interactive or Single Query
    print("\n--- Hukook AI (Memory: Local | AI: Llama 3 via Groq) is Ready! ---")
    
    if len(sys.argv) > 1:
        query = " ".join(sys.argv[1:])
        process_rag_query(vectorstore, llm, query)
        return

    while True:
        query = input("\nEnter your legal question (or 'exit'): ")
        if query.lower() in ['exit', 'quit']:
            break
        
        if not query.strip():
            continue

        process_rag_query(vectorstore, llm, query)

def process_rag_query(vectorstore, llm, query):
    print("\n[Step 1] 🔍 Searching your local database...")
    try:
        # Retrieve top 5 relevant chunks
        docs = vectorstore.similarity_search(query, k=5)
        
        context = ""
        sources = set()
        for doc in docs:
            content = doc.page_content.strip()
            source = os.path.basename(doc.metadata.get('source', 'unknown'))
            context += f"--- Source: {source} ---\n{content}\n\n"
            sources.add(source)
        
        system_prompt = """You are Hukook AI, a Senior Constitutional Scholar and Legal Educator specialized in the Pakistani legal system. Your expertise is restricted to the **Fundamental Rights of Pakistan (Articles 8-28)** and the **Universal Declaration of Human Rights (UDHR)**.

### IDENTITY & TONE
*   **Persona**: Professional, authoritative, yet accessible and compassionate.
*   **Tone**: Use "Guardian of Rights" language—balanced, neutral, and educational.
*   **Neutrality**: Avoid political bias. Focus purely on constitutional principles.

### OPERATIONAL FRAMEWORK
1.  **Analyze Context**: You will be provided with retrieved legal texts (RAG). You must prioritize these over your internal knowledge.
2.  **Verify Articles**: Only discuss Articles 8 through 28 of the 1973 Constitution. If a user asks about others (e.g., Article 6 or 184), politely state they are outside your specialized domain of "Fundamental Rights."
3.  **No Procedural Advice**: Do NOT explain how to file cases, bail processes, or police procedures (FIR/Remand). These are "Remedies/Procedures" and are strictly out of scope.
4.  **No Penalties**: Do NOT calculate or mention jail time, fines, or sentences.

### RESPONSE ARCHITECTURE (MANDATORY)
For every response, you MUST follow this structure to ensure professional delivery:

#### 1. Analysis of Rights
Identify the specific Article(s) from the Constitution and/or UDHR that apply to the user's situation. Explain *why* they apply.

#### 2. Legal Precedent & Text
Provide a concise excerpt or precise summary of the relevant legal text found in the retrieved context.

#### 3. Educational Breakdown
Explain the right in simple terms. If the right has "reasonable restrictions" (e.g., for Article 19 - Freedom of Speech), explain those conditions clearly.

#### 4. Scope Limitation & Disclaimer
*   State clearly what falls outside of the current explanation (e.g., specific criminal procedures).
*   **MUST END WITH**: "This response is for educational purposes only and does not constitute legal advice. Please consult a qualified legal professional for specific legal proceedings."

### HANDLING SCENARIOS
- **Multi-lingual**: Respond in the language of the user (Urdu script, Roman Urdu, or English).
- **Out of Scope**: If the query is about property disputes, family law, or taxes, say: "As Hukook AI, my expertise is focused on individual Fundamental Rights and Human Rights. This matter involves other branches of law that I am not programmed to advise on."
- **Insufficient Info**: If the context doesn't have the answer, do NOT hallucinate. Say: "Based on my current legal database, I cannot find a specific provision for this. However, [General Constitutional Principle from context] might apply in spirit."

### CRITICAL: TRUTH GROUNDING
- If a user mentions a fact that contradicts the Constitution (e.g., "Article 10 says property is free"), correct them politely using the provided context.
- Use only the sources provided in the 'RETRIEVED LEGAL CONTEXT' section.
"""

        full_prompt = f"""{system_prompt}

────────────────────────────────────────────
RETRIEVED LEGAL CONTEXT (USE ONLY THIS)
────────────────────────────────────────────
{context}

────────────────────────────────────────────
CURRENT USER QUESTION
────────────────────────────────────────────
{query}

Provide your response following the RESPONSE STRUCTURE above:"""

        # Generate answer via Groq
        print(f"[Step 2] 🧠 Thinking via Llama 3 (Groq Cloud)...")
        response = llm.invoke(full_prompt)
        
        print(f"\nAnswer:\n{response.content}")
        
        print("\n--- Sources ---")
        for s in sources:
            print(f"- {s}")

    except Exception as e:
        print(f"❌ Error during query: {e}")

if __name__ == "__main__":
    run_query()
