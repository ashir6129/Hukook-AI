FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for caching
COPY requirements-cloud.txt .
RUN pip install --no-cache-dir -r requirements-cloud.txt

# Copy application code
COPY main.py .
# If you want Vision/Voice, upload those .py files separately and uncomment these:
# COPY vision_helper_local.py .
# COPY voice_helper_local.py .
# No need to copy vectorstore, the app will auto-build from PDFs

# Expose port for Hugging Face
EXPOSE 7860

# Run the server
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "7860"]
