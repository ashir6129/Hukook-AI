import os
from PIL import Image
from langchain_google_genai import ChatGoogleGenerativeAI
from langchain_core.messages import HumanMessage

def extract_text_from_image(image_path):
    """
    Uses Gemini 1.5 Flash to extract text (including Urdu handwriting) from an image.
    """
    if not os.path.exists(image_path):
        return f"Error: Image not found at {image_path}"

    if "GOOGLE_API_KEY" not in os.environ:
        return "Error: GOOGLE_API_KEY not found in environment."

    try:
        # Initialize Gemini Vision (Flash is faster and cheaper)
        llm = ChatGoogleGenerativeAI(model="gemini-1.5-flash")
        
        # Prepare the image
        img = Image.open(image_path)
        
        # Detailed prompt for legal OCR
        prompt = """Extract all text from this legal document. 
        It may contain Urdu handwriting, printed Urdu, or English. 
        Please provide the full text as it appears. 
        If it's an FIR or Fard, try to keep the structure clear."""

        message = HumanMessage(
            content=[
                {"type": "text", "text": prompt},
                {"type": "image_url", "image_url": image_path},
            ]
        )
        
        response = llm.invoke([message])
        return response.content
    except Exception as e:
        return f"OCR Error: {e}"

if __name__ == "__main__":
    # Test if run directly
    import sys
    if len(sys.argv) > 1:
        print(extract_text_from_image(sys.argv[1]))
    else:
        print("Usage: python vision_helper.py <path_to_image>")
