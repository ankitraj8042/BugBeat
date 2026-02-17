# BugBeat

AI-Powered Agricultural Pest Detection System

## Overview

BugBeat is a mobile application designed for farmers to identify agricultural pests through audio analysis and machine learning. The system analyzes insect sounds using a trained neural network and provides pest identification with confidence scores.

## Features

- **Audio-Based Pest Detection** - Record insect sounds for ML-powered identification
- **12 Pest Species Support** - Detection of common agricultural pests
- **Multilingual Interface** - English, Hindi (हिंदी), and Kannada (ಕನ್ನಡ)
- **AI Chatbot** - Farming assistant with text-to-speech support
- **Pest Deterrence** - Audio-based pest deterrent playback
- **Scan History** - Track and manage detection records
- **Location Tracking** - GPS-tagged scan results

## Tech Stack

| Component | Technology |
|-----------|------------|
| Mobile App | Flutter (Dart) |
| Backend API | FastAPI (Python) |
| ML Model | TensorFlow Lite |
| Database | JSON-based local storage |
| State Management | Provider |

## Project Structure

```
BugBeat/
├── backend/
│   ├── main.py              # FastAPI server
│   ├── ml_inference.py      # ML prediction logic
│   ├── pest_detection.tflite
│   ├── requirements.txt
│   └── data/
│       ├── users.json
│       └── scans.json
│
├── bug_beat/
│   └── lib/
│       ├── main.dart
│       ├── config/          # API configuration
│       ├── models/          # Data models
│       ├── screens/         # UI screens
│       ├── services/        # Business logic
│       ├── painters/        # Custom UI painters
│       └── utils/           # Utilities & localization
│
├── START_APP.bat            # Windows launcher
└── START_APP.ps1            # PowerShell launcher
```

## Installation

### Prerequisites

- Flutter SDK 3.9+
- Python 3.9+
- Android Studio / Xcode
- Physical Android/iOS device (recommended)

### Backend Setup

```bash
cd backend
pip install -r requirements.txt
python main.py
```

Server runs at `http://localhost:5000`

### Mobile App Setup

```bash
cd bug_beat
flutter pub get
flutter run
```

### Configuration

Update the backend IP address in `bug_beat/lib/config/api_config.dart`:

```dart
static const String pcIpAddress = 'YOUR_PC_IP';
```

## Supported Pest Species

| # | Species | Common Name |
|---|---------|-------------|
| 1 | Nezara viridula | Southern Green Stink Bug |
| 2 | Halyomorpha halys | Brown Marmorated Stink Bug |
| 3 | Bombus terrestris | Buff-tailed Bumblebee |
| 4 | Coccinella septempunctata | Seven-spotted Ladybird |
| 5 | Myzus persicae | Green Peach Aphid |
| 6 | Trialeurodes vaporariorum | Greenhouse Whitefly |
| 7 | Tuta absoluta | Tomato Leafminer |
| 8 | Palomena prasina | Green Shield Bug |
| 9 | Episyrphus balteatus | Marmalade Hoverfly |
| 10 | Aphidoletes aphidimyza | Aphid Midge |
| 11 | Nezara nebulos | Nebulous Stink Bug |
| 12 | Camponotus difformis | Carpenter Ant |

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | User registration |
| POST | `/auth/login` | User authentication |
| POST | `/predict` | Audio file pest prediction |
| POST | `/chat` | AI chatbot interaction |
| GET | `/scans` | Retrieve scan history |
| DELETE | `/scans/{id}` | Delete scan record |

API documentation available at `http://localhost:5000/docs`

## Usage

1. **Login/Register** - Create account or login
2. **Select Language** - Choose preferred language from login screen
3. **Pest Detection** - Record audio or upload file for analysis
4. **View Results** - See detected pest with confidence score
5. **Deterrence** - Play deterrent sounds for detected pests
6. **Chat Assistant** - Ask farming-related questions

## Machine Learning Model

- **Architecture**: Convolutional Neural Network
- **Input**: Mel-spectrogram (128x126x1)
- **Output**: 12-class probability distribution
- **Format**: TensorFlow Lite (.tflite)
- **Size**: ~121 KB

## Requirements

### Backend
```
fastapi>=0.100.0
uvicorn>=0.22.0
python-multipart>=0.0.6
librosa>=0.10.0
numpy>=1.24.0
tensorflow>=2.13.0
google-generativeai>=0.3.0
```

### Mobile App
- Flutter 3.9.2+
- Dart 3.0+
- Android SDK 21+ / iOS 12+

## License

MIT License

## Authors

Developed as an agricultural technology solution for pest management.
