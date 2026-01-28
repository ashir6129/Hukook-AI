import os
from dotenv import load_dotenv
from langchain_community.document_loaders import PyPDFLoader, DirectoryLoader
from langchain_text_splitters import RecursiveCharacterTextSplitter
from langchain_community.vectorstores import Chroma
from langchain_huggingface import HuggingFaceEmbeddings

# Load environment variables
load_dotenv()

def ingest_docs():
    """
    Loads PDFs, splits text, and stores embeddings in Chroma using local HuggingFace models.
    """
    # 1. Load PDFs from the data folder
    print("Loading PDFs from data/...")
    loader = DirectoryLoader('data/', glob="./*.pdf", loader_cls=PyPDFLoader)
    documents = loader.load()
    
    if not documents:
        print("No PDF documents found in the data/ folder.")
        return
    
    for doc in documents:
        print(f"Loaded page from {os.path.basename(doc.metadata.get('source', 'unknown'))}")

    # 2. Split text into chunks
    print("\nSplitting documents into chunks...")
    text_splitter = RecursiveCharacterTextSplitter(chunk_size=700, chunk_overlap=100)
    texts = text_splitter.split_documents(documents)
    print(f"Created {len(texts)} chunks.")

    # 3. Create and persist vector store using Local Embeddings
    print("\nEmbedding and storing in Chroma (Running LOCALLY - 100% Free & Unlimited)...")
    # 1. Use Multilingual Embeddings (Better for Urdu search)
    print("Initializing multilingual embedding model (paraphrase-multilingual-MiniLM-L12-v2)...")
    model_name = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
    embeddings = HuggingFaceEmbeddings(model_name=model_name)
    
    persist_directory = 'vectorstore'
    
    # Clear existing vector store
    if os.path.exists(persist_directory):
        print(f"Clearing existing vector store at {persist_directory}...")
        import shutil
        shutil.rmtree(persist_directory)

    try:
        vectorstore = Chroma.from_documents(
            documents=texts,
            embedding=embeddings,
            persist_directory=persist_directory
        )
        
        vectorstore.persist()
        print(f"✅ Success! Vector store saved to {persist_directory}/")
        print(f"Local model used: {model_name}")
    except Exception as e:
        print(f"❌ Error during local embedding: {e}")

if __name__ == "__main__":
    ingest_docs()
