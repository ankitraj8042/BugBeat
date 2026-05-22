# BugBeat

AI-powered agricultural pest detection app for farmers, built with a Flutter mobile client, a FastAPI backend, and a TensorFlow Lite audio classification model.

## Project Status

BugBeat is best described as a resume-ready MVP / academic demo, not a production-complete application.

What is implemented:

- Flutter mobile app with authentication screens, dashboard, pest detection flow, scan history, profile management, multilingual UI support, chatbot UI, and pest deterrence audio playback.
- FastAPI backend with authentication, profile update, scan storage, pest prediction, model info, and API documentation through Swagger.
- TensorFlow Lite pest audio model assets and Python inference pipeline using mel-spectrogram preprocessing.
- Local scan/user data examples, bundled model files, Android/iOS/desktop Flutter scaffolding, and Windows startup scripts.

Known gaps before calling it production-complete:

- The Flutter chatbot screen calls `POST /chat`, but the backend currently does not implement that route.
- `backend/main.py` imports `groq` and `certifi`, but `backend/requirements.txt` does not list them explicitly.
- `bug_beat/pubspec.yaml` declares `assets/images/`, but that folder is not present in the repository.
- `START_APP.bat` and `START_APP.ps1` contain machine-specific absolute paths and should be updated before use on another PC.
- `bug_beat/lib/config/api_config.dart` contains a hard-coded local IP address; update it for your backend host before running on a device.
- The backend contains a hard-coded cloud database connection string. Move it to environment variables and rotate the credential before sharing or deploying publicly.
- Full runtime validation was not completed in this environment because `python`, `py`, `flutter`, and `dart` were not available on PATH. Syntax validation passed for `backend/main.py` and `backend/ml_inference.py` using a bundled Python runtime.

## Core Features

- Audio-based pest detection through backend ML inference.
- Five pest classes supported by the active TFLite model:
  - Brown Marmorated Stink Bug (`Halyomorpha halys`)
  - Green Peach Aphid (`Myzus persicae`)
  - Southern Green Stink Bug (`Nezara viridula`)
  - Greenhouse Whitefly (`Trialeurodes vaporariorum`)
  - Tomato Leaf Miner (`Tuta absoluta`)
- User registration, login, JWT-based authentication, and profile updates.
- Scan history with detected pest, confidence score, location, duration, and prevention tips.
- Multilingual app UI support for English, Hindi, and Kannada.
- Audio deterrence screen with bundled WAV deterrent examples.
- Farming assistant chatbot UI, pending backend `/chat` endpoint implementation.

## Tech Stack

| Layer | Technology |
| --- | --- |
| Mobile app | Flutter, Dart |
| State management | Provider |
| Backend API | FastAPI, Python |
| Database | MongoDB through `pymongo` |
| Authentication | JWT, bcrypt |
| ML inference | TensorFlow Lite, librosa, NumPy |
| Audio features | flutter_sound, audioplayers |
| Location | geolocator |
| Text-to-speech | flutter_tts |

## Repository Structure

```text
BugBeat/
|-- backend/
|   |-- main.py                 # FastAPI API server
|   |-- ml_inference.py         # TFLite inference and audio preprocessing
|   |-- pest_detection.tflite   # Backend model file
|   |-- requirements.txt        # Python dependencies
|   `-- data/                   # Example JSON data
|
|-- bug_beat/
|   |-- lib/
|   |   |-- config/             # API configuration
|   |   |-- models/             # App data models
|   |   |-- screens/            # Flutter screens
|   |   |-- services/           # Auth, scan, location, and ML services
|   |   |-- utils/              # Theme, localization, pest metadata
|   |   `-- painters/           # Custom UI painters
|   |-- assets/ml/              # TFLite model and labels for app assets
|   |-- assets/sounds/          # Pest deterrence sounds
|   `-- pubspec.yaml
|
|-- ankit_tflite_model/         # Model conversion notebook and artifacts
|-- START_APP.bat               # Windows helper script, needs path updates
|-- START_APP.ps1               # PowerShell helper script, needs path updates
`-- README.md
```

## Backend Setup

Prerequisites:

- Python 3.9+
- A configured MongoDB connection
- Optional: Groq API key for AI-generated prevention/chat responses after the backend supports chat fully

Install and run:

```powershell
cd C:\Projects\Bug_Beat\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python main.py
```

The backend is expected to run at:

```text
http://localhost:5000
```

Swagger API documentation:

```text
http://localhost:5000/docs
```

## Flutter App Setup

Prerequisites:

- Flutter SDK 3.9.2+
- Android Studio or a connected Android/iOS device
- Backend running on the same network

Install dependencies and run:

```powershell
cd C:\Projects\Bug_Beat\bug_beat
flutter pub get
flutter run
```

Before running on a physical phone, update:

```text
bug_beat/lib/config/api_config.dart
```

Set `pcIpAddress` to the IP address of the computer running the backend.

## Implemented API Endpoints

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/` | Health check |
| `POST` | `/auth/register` | Register user |
| `POST` | `/auth/login` | Login user |
| `PUT` | `/auth/profile` | Update user profile |
| `POST` | `/scans` | Save scan result |
| `GET` | `/scans` | Get scan history |
| `GET` | `/scans/{scan_id}` | Get one scan |
| `DELETE` | `/scans/{scan_id}` | Delete scan |
| `POST` | `/predict` | Predict pest from uploaded audio |
| `GET` | `/model/info` | Return model metadata |

Expected but not currently implemented:

| Method | Endpoint | Used by |
| --- | --- | --- |
| `POST` | `/chat` | Flutter chatbot screen |

## Machine Learning Model

- Input: audio file converted to mel-spectrogram features.
- Model format: TensorFlow Lite (`.tflite`).
- Active backend classes: 5 pest species.
- Inference pipeline: audio bytes -> librosa preprocessing -> normalized mel-spectrogram -> TFLite interpreter -> top predictions with confidence scores.

## Resume / Portfolio Summary

BugBeat is an AI-powered pest detection mobile application for farmers that classifies insect audio recordings using a TensorFlow Lite model and provides scan history, location-aware records, prevention guidance, and multilingual mobile workflows.

Resume bullets:

- Built a cross-platform Flutter app for agricultural pest detection with authentication, pest scan workflow, scan history, profile management, multilingual UI support, text-to-speech, and audio deterrence features.
- Developed a FastAPI backend integrating JWT authentication, MongoDB-backed user/scan APIs, TensorFlow Lite inference, and audio preprocessing with librosa and NumPy.
- Packaged ML assets and a mobile-backend workflow for detecting five agricultural pest classes from recorded audio and returning confidence-ranked predictions to the app.

Short resume entry:

```text
BugBeat - AI Pest Detection Mobile App
Developed a Flutter and FastAPI mobile system that detects agricultural pests from insect audio using TensorFlow Lite, supports authenticated scan history, location-aware records, multilingual UI flows, and prevention guidance for farmers.
```

## Suggested Next Improvements

- Implement the missing `/chat` backend endpoint or remove the chatbot screen from the advertised feature list.
- Move database and API credentials into `.env` variables and rotate the exposed database credential.
- Add `groq` and `certifi` to `backend/requirements.txt` if the Groq-powered assistant remains part of the backend.
- Remove or create the missing `assets/images/` folder referenced by `pubspec.yaml`.
- Replace machine-specific startup script paths with paths relative to the repository root.
- Add backend tests for auth, scan CRUD, `/predict`, and model metadata.
- Add Flutter widget/integration tests for login, detection, history, and profile flows.

## License

MIT License
