import pyttsx3

def speak_locally(text):
    """
    100% Local TTS using pyttsx3.
    Note: Requires some system dependencies (espeak) which might be missing.
    """
    try:
        engine = pyttsx3.init()
        # Set rate and volume
        engine.setProperty('rate', 150)
        engine.setProperty('volume', 0.9)
        
        print(f"Synthesizing speech: {text[:50]}...")
        engine.say(text)
        engine.runAndWait()
        return True
    except Exception as e:
        print(f"TTS Error: {e}")
        return False

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        speak_locally(" ".join(sys.argv[1:]))
    else:
        speak_locally("Hukook AI is ready to help.")
