import sounddevice as sd
import numpy as np
from scipy.io.wavfile import write
import tempfile
import os

def record_audio(duration=5, fs=16000):
    """
    Records audio from the microphone and saves it to a temporary WAV file.
    """
    print(f"🎤 Recording for {duration} seconds...")
    try:
        recording = sd.rec(int(duration * fs), samplerate=fs, channels=1)
        sd.wait()  # Wait until recording is finished
        
        temp_dir = tempfile.gettempdir()
        temp_path = os.path.join(temp_dir, "hukook_query.wav")
        
        write(temp_path, fs, recording)
        print(f"✅ Recording saved to {temp_path}")
        return temp_path
    except Exception as e:
        print(f"❌ Recording Error: {e}")
        return None

if __name__ == "__main__":
    path = record_audio()
    if path:
        print(f"File created: {path}")
