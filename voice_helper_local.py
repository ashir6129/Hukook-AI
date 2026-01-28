import os
from faster_whisper import WhisperModel

def transcribe_locally(audio_path):
    """
    100% Local STT using faster-whisper.
    """
    if not os.path.exists(audio_path):
        return f"Error: Audio not found at {audio_path}"

    print(f"Running Local STT on {os.path.basename(audio_path)} (Model: base)...")
    
    try:
        # Use 'base' model for a good balance of speed and accuracy
        model = WhisperModel("base", device="cpu", compute_type="int8")
        
        segments, info = model.transcribe(audio_path, beam_size=5)
        
        text = ""
        for segment in segments:
            text += segment.text + " "
            
        return text.strip()
    except Exception as e:
        return f"STT Error: {e}"

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        print(transcribe_locally(sys.argv[1]))
    else:
        print("Usage: python voice_helper_local.py <path_to_audio>")
