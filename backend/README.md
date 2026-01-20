# VoiceBrief Backend

FastAPI backend aplikacija za transkripciju govora i NLP analizu.

## Instalacija

### 1. Instaliraj Python dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 2. Preuzmi spaCy model za hrvatski jezik

```bash
python -m spacy download hr_core_news_lg
```

**Napomena:** Whisper model se automatski preuzima pri prvom pokretanju (default: "turbo").

## Konfiguracija Whisper Modela

Transkripcija koristi optimizirane parametre za maksimalnu preciznost:

### Model Selection

Model se može promijeniti preko environment varijable `WHISPER_MODEL`:

```bash
# Za najbolju preciznost (sporije, više memorije)
export WHISPER_MODEL=large

# Za dobar kompromis (preporučeno za hrvatski)
export WHISPER_MODEL=medium

# Za brzinu (default)
export WHISPER_MODEL=turbo
```

**Preporuke za hrvatski jezik:**
- `medium` ili `large` - najbolja preciznost
- `small` - dobar kompromis između brzine i preciznosti
- `turbo` - najbrži, ali možda manje precizan za hrvatski

### Initial Prompt

Možeš prilagoditi initial prompt za bolje razumijevanje konteksta hrvatskog jezika:

```bash
export WHISPER_INITIAL_PROMPT="Hrvatski jezik. Transkripcija govora na hrvatskom jeziku."
```

Initial prompt pomaže modelu da bolje razumije općenite karakteristike hrvatskog jezika.

### Optimizirani Parametri

Transkripcija koristi:
- **Temperature tuple** - proba različite temperature za najbolji rezultat
- **Beam search** (beam_size=5) - traži najbolji put kroz mogućnosti
- **Best of 5** - uzima najbolji od 5 kandidata
- **Context awareness** - koristi kontekst prethodnog teksta
- **Post-processing** - automatske ispravke čestih grešaka u hrvatskom jeziku

## Pokretanje

### Development server

```bash
cd backend
python -m app.main
```

Ili koristeći uvicorn direktno:

```bash
cd backend
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Server će biti dostupan na `http://0.0.0.0:8000` (dostupan preko lokalne mreže).

## API Endpoints

### Health Check

```
GET /health
```

Vraća status aplikacije.

### Process Voice

```
POST /process-voice
Content-Type: multipart/form-data
```

**Request:**
- `audio_file`: Audio datoteka (WAV, MP3, M4A, FLAC)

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
    }
  ],
  "keywords": {
    "nouns": ["grad", "osoba", "vrijeme"],
    "verbs": ["biti", "raditi", "ići"]
  }
}
```

## Testiranje

Možete testirati API pomoću curl:

```bash
curl -X POST "http://localhost:8000/process-voice" \
  -H "accept: application/json" \
  -H "Content-Type: multipart/form-data" \
  -F "audio_file=@test_audio.wav"
```

## Integrirane Laboratorijske Vježbe

- **LV 5**: OpenAI Whisper za transkripciju govora
- **LV 2**: spaCy NER za prepoznavanje imenovanih entiteta
- **Lab 1**: spaCy POS tagging za ekstrakciju ključnih riječi
