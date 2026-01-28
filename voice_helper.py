import os
from groq import Groq

def transcribe_audio(audio_path):
    """
    Uses Groq's Whisper-large-v3 API for high-speed transcription.
    """
    if not os.path.exists(audio_path):
        return f"Error: Audio file not found at {audio_path}"

    if "GROQ_API_KEY" not in os.environ:
        return "Error: GROQ_API_KEY not set."

    try:
        client = Groq()
        with open(audio_path, "rb") as file:
            transcription = client.audio.transcriptions.create(
                file=(audio_path, file.read()),
                model="whisper-large-v3",
                prompt="The audio is legal query in Urdu, Roman Urdu, or English.",
                response_format="text",
                language=None, # Auto-detect
                temperature=0.0
            )
        return transcription
    except Exception as e:
        return f"Transcription Error: {e}"

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        print(transcribe_audio(sys.argv[1]))
    else:
        print("Usage: python voice_helper.py <path_to_audio>")
