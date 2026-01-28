import os
import easyocr
import fitz  # PyMuPDF
from PIL import Image
import numpy as np

def extract_text_locally(file_path):
    """
    100% Local Text Extraction.
    - Uses PyMuPDF for digital PDFs.
    - Uses EasyOCR for Images and Scanned PDFs (Supports Urdu & English).
    """
    if not os.path.exists(file_path):
        return f"Error: File not found at {file_path}"

    ext = os.path.splitext(file_path)[1].lower()
    
    if ext == ".pdf":
        return _extract_from_pdf(file_path)
    elif ext in [".jpg", ".jpeg", ".png", ".bmp"]:
        return _extract_from_image(file_path)
    else:
        return "Error: Unsupported file type."

def _extract_from_pdf(pdf_path):
    doc = fitz.open(pdf_path)
    text = ""
    
    # Try digital extraction first
    for page in doc:
        text += page.get_text()
    
    # If no text found (scanned PDF), use OCR
    if len(text.strip()) < 10:
        print("Scanned PDF detected. Running Local OCR...")
        reader = easyocr.Reader(['ur', 'en'])
        for page_num in range(len(doc)):
            page = doc.load_page(page_num)
            pix = page.get_pixmap()
            img = Image.frombytes("RGB", [pix.width, pix.height], pix.samples)
            results = reader.readtext(np.array(img), detail=0)
            text += "\n".join(results) + "\n"
            
    return text

def _extract_from_image(image_path):
    print(f"Running Local EasyOCR on {os.path.basename(image_path)}...")
    # Initialize reader for Urdu and English
    reader = easyocr.Reader(['ur', 'en'])
    results = reader.readtext(image_path, detail=0)
    return "\n".join(results)

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        print(extract_text_locally(sys.argv[1]))
    else:
        print("Usage: python vision_helper_local.py <path_to_file>")
