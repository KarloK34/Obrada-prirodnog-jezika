# VoiceBrief

Mobilna aplikacija za snimanje govora na hrvatskom jeziku, transkripciju i NLP analizu.

## Pregled

VoiceBrief je end-to-end sustav koji omogućuje:
- **Snimanje govora** preko Flutter mobilne aplikacije
- **Transkripciju** pomoću OpenAI Whisper modela (LV 5)
- **NLP analizu** pomoću spaCy modela za hrvatski jezik:
  - **NER** (Named Entity Recognition) - prepoznavanje osoba i lokacija (LV 2)
  - **POS tagging** - ekstrakcija ključnih riječi - imenica, glagola i vlastitih imenica (Lab 1)
- **Odabir Whisper modela** - podrška za različite modele (tiny, base, small, medium, large, turbo)
- **Status učitavanja modela** - praćenje učitavanja modela u pozadini

## Arhitektura

```
┌─────────────────┐
│  Flutter App    │
│  (Mobilni uređaj)│
└────────┬────────┘
         │ HTTP POST (audio file)
         ▼
┌─────────────────┐
│  FastAPI Backend │
│  (Laptop/Server) │
│                 │
│  1. Whisper     │
│  2. spaCy NER   │
│  3. POS Tagging │
└────────┬────────┘
         │ JSON Response
         ▼
┌─────────────────┐
│  Rezultati      │
│  - Transkript   │
│  - Entiteti     │
│  - Ključne riječi│
└─────────────────┘
```

## Projektna Struktura

```
VoiceBrief/
├── backend/              # Python FastAPI backend
│   ├── app/
│   │   ├── main.py       # FastAPI aplikacija
│   │   ├── models/       # Pydantic modeli (schemas.py)
│   │   ├── services/     # Whisper i spaCy servisi
│   │   │   ├── transcription_service.py
│   │   │   ├── nlp_service.py
│   │   │   └── model_loader.py
│   │   └── utils/
│   ├── requirements.txt
│   └── README.md
├── frontend/             # Flutter mobilna aplikacija
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/       # Data modeli
│   │   │   └── voice_response.dart
│   │   ├── services/     # Business logika
│   │   │   ├── api_service.dart
│   │   │   └── recording_service.dart
│   │   ├── screens/      # UI ekrani
│   │   │   └── home_screen.dart
│   │   ├── cubit/        # State management (BLoC)
│   │   │   ├── home_cubit.dart
│   │   │   └── home_state.dart
│   │   └── widgets/      # Reusable widgeti
│   │       ├── recording_button_widget.dart
│   │       ├── transcript_card.dart
│   │       ├── entities_card.dart
│   │       ├── keywords_card.dart
│   │       ├── model_selection_dialog.dart
│   │       ├── status_text_widget.dart
│   │       ├── connection_check_button.dart
│   │       └── error_display_widget.dart
│   ├── pubspec.yaml
│   └── README.md
└── LV/                   # Laboratorijske vježbe (referenca)
```

## Brzi Start

### 1. Backend Setup

```bash
cd backend
pip install -r requirements.txt
python -m spacy download hr_core_news_lg
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### 2. Frontend Setup

```bash
cd frontend
flutter pub get
# Uredi lib/services/api_service.dart i postavi IP adresu laptopa
flutter run
```

**Napomena:** Aplikacija koristi BLoC pattern za state management. Modeli se učitavaju u pozadini pri pokretanju backend-a, a status se može provjeriti preko `/model-loading-status` endpointa.

### 3. Pronađi IP Adresu Laptopa

**Windows:**
```bash
ipconfig
# Traži "IPv4 Address" (npr. 192.168.1.100)
```

**Linux/Mac:**
```bash
ifconfig
# ili
ip addr
```

### 4. Konfiguriraj Frontend

U `frontend/lib/services/api_service.dart` promijeni:
```dart
static const String baseUrl = 'http://TVOJA_IP_ADRESA:8000';
```

## Integrirane Laboratorijske Vježbe

- **LV 5**: OpenAI Whisper za transkripciju govora
- **LV 2**: spaCy NER za prepoznavanje imenovanih entiteta
- **Lab 1**: spaCy POS tagging za ekstrakciju ključnih riječi

## Tehnologije

### Backend
- Python
- FastAPI
- OpenAI Whisper
- spaCy (hr_core_news_lg)

### Frontend
- Flutter
- Material Design 3
- flutter_bloc (state management)
- record paket (audio snimanje)
- http paket (API komunikacija)
- permission_handler (dozvole za mikrofon)
- path_provider (upravljanje datotekama)

## API Dokumentacija

Backend API je dostupan na `http://localhost:8000/docs` kada je server pokrenut (Swagger UI).

### Endpoints

- `GET /health` - Health check endpoint
- `GET /model-loading-status` - Status učitavanja modela (spaCy i Whisper)
- `POST /process-voice` - Obrada audio datoteke

#### POST /process-voice

**Request:**
- `audio_file` (multipart/form-data): Audio datoteka (WAV, MP3, M4A, FLAC)
- `model` (form field, opcionalno): Whisper model (`tiny`, `base`, `small`, `medium`, `large`, `turbo`). Default: `turbo`

**Response:**
```json
{
  "transcript": "Transkribirani tekst...",
  "entities": [
    {
      "text": "Ivan Horvat",
      "label": "PERSON",
      "start": 0,
      "end": 11
    },
    {
      "text": "Zagreb",
      "label": "LOC",
      "start": 20,
      "end": 26
    }
  ],
  "keywords": {
    "nouns": ["grad", "osoba", "vrijeme"],
    "verbs": ["biti", "raditi", "ići"],
    "proper_nouns": ["Hrvatska", "Zagreb"]
  }
}
```

## Razvoj

### Backend Development

```bash
cd backend
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### Frontend Development

```bash
cd frontend
flutter run
```

## Licenca

Edukacijski projekt za kolegij "Obrada prirodnog jezika".
