"""
Proper PyTorch to TFLite conversion for Flutter integration
This script converts the trained PyTorch model to TFLite format
"""

import torch
import torch.nn as nn
import numpy as np
import onnx
from onnx_tf.backend import prepare
import tensorflow as tf

# Define the same model architecture as training
class PestCNN(nn.Module):
    """CNN for pest audio classification."""
    
    def __init__(self, num_classes=5):
        super(PestCNN, self).__init__()
        
        self.features = nn.Sequential(
            # Block 1
            nn.Conv2d(1, 32, 3, padding=1),
            nn.BatchNorm2d(32),
            nn.ReLU(),
            nn.Conv2d(32, 32, 3, padding=1),
            nn.BatchNorm2d(32),
            nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Dropout(0.25),
            
            # Block 2
            nn.Conv2d(32, 64, 3, padding=1),
            nn.BatchNorm2d(64),
            nn.ReLU(),
            nn.Conv2d(64, 64, 3, padding=1),
            nn.BatchNorm2d(64),
            nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Dropout(0.25),
            
            # Block 3
            nn.Conv2d(64, 128, 3, padding=1),
            nn.BatchNorm2d(128),
            nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Dropout(0.3),
            
            # Block 4
            nn.Conv2d(128, 256, 3, padding=1),
            nn.BatchNorm2d(256),
            nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Dropout(0.4),
        )
        
        self.classifier = nn.Sequential(
            nn.AdaptiveAvgPool2d(1),
            nn.Flatten(),
            nn.Linear(256, 256),
            nn.BatchNorm1d(256),
            nn.ReLU(),
            nn.Dropout(0.5),
            nn.Linear(256, 128),
            nn.ReLU(),
            nn.Dropout(0.3),
            nn.Linear(128, num_classes)
        )
    
    def forward(self, x):
        x = self.features(x)
        x = self.classifier(x)
        return x

def convert_pytorch_to_tflite():
    """Convert PyTorch model to TFLite with proper quantization"""
    
    print("="*60)
    print("PyTorch to TFLite Conversion (Proper)")
    print("="*60)
    
    # Load PyTorch model
    print("\n1. Loading PyTorch model...")
    device = torch.device('cpu')
    model = PestCNN(num_classes=5)
    
    checkpoint = torch.load('output/models/best_model_final.pth', map_location=device)
    if isinstance(checkpoint, dict) and 'model_state_dict' in checkpoint:
        model.load_state_dict(checkpoint['model_state_dict'])
    else:
        model.load_state_dict(checkpoint)
    
    model.eval()
    print("✓ PyTorch model loaded")
    
    # Export to ONNX
    print("\n2. Converting to ONNX...")
    dummy_input = torch.randn(1, 1, 128, 126)
    onnx_path = "pest_model.onnx"
    
    torch.onnx.export(
        model,
        dummy_input,
        onnx_path,
        export_params=True,
        opset_version=12,
        do_constant_folding=True,
        input_names=['input'],
        output_names=['output'],
        dynamic_axes={
            'input': {0: 'batch_size'},
            'output': {0: 'batch_size'}
        }
    )
    print(f"✓ ONNX model saved to {onnx_path}")
    
    # Convert ONNX to TensorFlow
    print("\n3. Converting ONNX to TensorFlow...")
    onnx_model = onnx.load(onnx_path)
    tf_rep = prepare(onnx_model)
    tf_model_path = "pest_model_tf"
    tf_rep.export_graph(tf_model_path)
    print(f"✓ TensorFlow model saved to {tf_model_path}")
    
    # Convert to TFLite with float32 (no quantization to preserve accuracy)
    print("\n4. Converting to TFLite (float32)...")
    converter = tf.lite.TFLiteConverter.from_saved_model(tf_model_path)
    converter.optimizations = []  # No quantization
    converter.target_spec.supported_types = [tf.float32]
    
    tflite_model = converter.convert()
    tflite_path = "frontend/assets/model/pest_detection.tflite"
    
    with open(tflite_path, 'wb') as f:
        f.write(tflite_model)
    
    print(f"✓ TFLite model (float32) saved to {tflite_path}")
    print(f"  Size: {len(tflite_model) / 1024:.1f} KB")
    
    # Test the TFLite model
    print("\n5. Testing TFLite model...")
    interpreter = tf.lite.Interpreter(model_path=tflite_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    print(f"  Input shape: {input_details[0]['shape']}")
    print(f"  Output shape: {output_details[0]['shape']}")
    
    # Test with random input
    test_input = np.random.randn(1, 1, 128, 126).astype(np.float32)
    interpreter.set_tensor(input_details[0]['index'], test_input)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])
    
    # Apply softmax to get probabilities
    probs = np.exp(output) / np.sum(np.exp(output), axis=1, keepdims=True)
    predicted_class = np.argmax(probs, axis=1)[0]
    confidence = probs[0][predicted_class]
    
    print(f"  Test prediction: Class {predicted_class}, Confidence: {confidence*100:.1f}%")
    print("✓ TFLite model is working!")
    
    print("\n" + "="*60)
    print("✅ Conversion completed successfully!")
    print("="*60)
    print(f"\nTFLite model ready at: {tflite_path}")
    print("Next step: Integrate into Flutter app using tflite_flutter package")

if __name__ == "__main__":
    convert_pytorch_to_tflite()
