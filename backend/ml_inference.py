"""
ML Inference Module for Bug Beat - TFLite Version
Handles pest detection using the new TFLite model
"""

import numpy as np
import librosa
import io
from pathlib import Path
import tensorflow as tf
from typing import List, Dict
import warnings
import logging

warnings.filterwarnings('ignore')
logging.getLogger('tensorflow').setLevel(logging.ERROR)

# Model configuration - NEW TFLITE MODEL
MODEL_PATH = Path(__file__).parent / "pest_detection.tflite"
TARGET_SR = 22050  # Sample rate matching training
N_MELS = 128       # Number of mel bands
HOP_LENGTH = 512
N_FFT = 2048
MAX_DURATION = 5.0  # 5 seconds audio
FMAX = 8000         # Maximum frequency for mel spectrogram

# Class names from new model (5 classes)
class_names = [
    "Brown Marmorated Stink Bug (Halyomorpha halys)",
    "Green Peach Aphid (Myzus persicae)",
    "Southern Green Stink Bug (Nezara viridula)",
    "Greenhouse Whitefly (Trialeurodes vaporariorum)",
    "Tomato Leaf Miner (Tuta absoluta)"
]

# Load TFLite model
interpreter = None
input_details = None
output_details = None

try:
    interpreter = tf.lite.Interpreter(model_path=str(MODEL_PATH))
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    print(f"✅ TFLite model loaded successfully from {MODEL_PATH}")
    print(f"   Input shape: {input_details[0]['shape']}")
    print(f"   Output shape: {output_details[0]['shape']}")
    print(f"   Number of classes: {len(class_names)}")
except Exception as e:
    print(f"❌ Error loading TFLite model: {e}")
    print(f"   Make sure {MODEL_PATH} exists!")


def audio_to_spectrogram(audio_data: bytes) -> np.ndarray:
    """Convert audio bytes to mel spectrogram suitable for TFLite model input"""
    try:
        # Load audio from bytes
        audio, sr = librosa.load(io.BytesIO(audio_data), sr=TARGET_SR, duration=MAX_DURATION)
        
        # Pad or trim to fixed length (5 seconds)
        target_length = int(TARGET_SR * MAX_DURATION)
        if len(audio) < target_length:
            audio = np.pad(audio, (0, target_length - len(audio)), mode='constant')
        else:
            audio = audio[:target_length]
        
        # Generate mel spectrogram with fmax limit
        mel_spec = librosa.feature.melspectrogram(
            y=audio,
            sr=sr,
            n_mels=N_MELS,
            n_fft=N_FFT,
            hop_length=HOP_LENGTH,
            fmax=FMAX
        )
        
        # Convert to log scale (dB)
        mel_spec_db = librosa.power_to_db(mel_spec, ref=np.max)
        
        # Normalize to [0, 1]
        mel_spec_norm = (mel_spec_db - mel_spec_db.min()) / (mel_spec_db.max() - mel_spec_db.min() + 1e-8)
        
        # Model expects shape: (batch, channels, height, width) = (1, 1, 128, 126)
        # We need to ensure we have exactly 126 time steps
        if mel_spec_norm.shape[1] < 126:
            # Pad with zeros
            pad_width = 126 - mel_spec_norm.shape[1]
            mel_spec_norm = np.pad(mel_spec_norm, ((0, 0), (0, pad_width)), mode='constant')
        else:
            # Trim to 126
            mel_spec_norm = mel_spec_norm[:, :126]
        
        # Reshape for TFLite model: (batch, channels, height, width) = (1, 1, 128, 126)
        mel_spec_input = mel_spec_norm.reshape(1, 1, N_MELS, 126)
        
        return mel_spec_input.astype(np.float32)
        
    except Exception as e:
        raise ValueError(f"Error converting audio to spectrogram: {e}")


def predict_from_audio(audio_data: bytes, skip_quality_check: bool = False) -> List[Dict]:
    """Main prediction function using TFLite interpreter"""
    
    if interpreter is None:
        raise ValueError("TFLite model not loaded")
    
    try:
        # Convert audio to spectrogram
        spectrogram = audio_to_spectrogram(audio_data)
        
        # Set input tensor
        interpreter.set_tensor(input_details[0]['index'], spectrogram)
        
        # Run inference
        interpreter.invoke()
        
        # Get output tensor
        predictions = interpreter.get_tensor(output_details[0]['index'])[0]
        
        # Apply softmax if needed (TFLite might output logits)
        predictions_exp = np.exp(predictions - np.max(predictions))
        predictions_softmax = predictions_exp / np.sum(predictions_exp)
        
        # Get top 3 predictions
        top_indices = np.argsort(predictions_softmax)[::-1][:3]
        
        results = []
        for idx in top_indices:
            confidence = float(predictions_softmax[idx])
            results.append({
                "pestType": class_names[idx],
                "confidence": confidence
            })
        
        return results
        
    except Exception as e:
        raise ValueError(f"Prediction error: {e}")


# For backward compatibility
def get_class_names() -> List[str]:
    """Return list of class names"""
    return class_names.copy()


if __name__ == "__main__":
    print("\n" + "="*60)
    print("TFLite Model Test")
    print("="*60)
    print(f"Model path: {MODEL_PATH}")
    print(f"Model exists: {MODEL_PATH.exists()}")
    print(f"Classes ({len(class_names)}):")
    for i, name in enumerate(class_names):
        print(f"  {i}: {name}")
    print("="*60)
