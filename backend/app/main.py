from fastapi import FastAPI, File, UploadFile, HTTPException, Form
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
import tempfile
import os
import logging
import asyncio
from pathlib import Path

from app.models.schemas import VoiceProcessResponse
from app.services.transcription_service import transcribe_audio
from app.services.nlp_service import extract_entities, extract_keywords
from app.services.model_loader import get_loading_status, load_all_models

# Konfiguriraj logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Lifespan event handler za startup i shutdown"""
    # Startup
    logger.info("Starting model loading in background...")
    # Pokreni učitavanje modela u pozadini (ne blokira)
    asyncio.create_task(load_all_models())
    yield


app = FastAPI(title="VoiceBrief API", version="1.0.0", lifespan=lifespan)

# CORS konfiguracija za komunikaciju s Flutter aplikacijom
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "service": "VoiceBrief API"}


@app.get("/model-loading-status")
async def get_model_loading_status():
    """Vraća status učitavanja modela"""
    status = get_loading_status()
    return status.get_status()


@app.post("/process-voice", response_model=VoiceProcessResponse)
async def process_voice(
    audio_file: UploadFile = File(...),
    model: str = Form("turbo")
):
    """
    Endpoint za obradu audio datoteke:
    1. Prima audio file (multipart/form-data)
    2. Prima Whisper model (tiny, base, small, medium, large, turbo)
    3. Vrši transkripciju pomoću Whisper
    4. Ekstrahira entitete pomoću spaCy NER
    5. Ekstrahira ključne riječi (imenice i glagole) pomoću POS tagging
    6. Vraća strukturirane podatke
    """
    # Validacija modela
    valid_models = ['tiny', 'base', 'small', 'medium', 'large', 'turbo']
    if model not in valid_models:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid model '{model}'. Valid models are: {', '.join(valid_models)}"
        )
    
    logger.info(f"Received audio file: {audio_file.filename}, content_type: {audio_file.content_type}, model: {model}")
    
    # Provjera tipa datoteke
    if not audio_file.content_type or not audio_file.content_type.startswith("audio/"):
        raise HTTPException(status_code=400, detail="File must be an audio file")
    
    # Kreiranje privremene datoteke
    temp_file_path = None
    try:
        # Spremi privremeni audio file
        suffix = Path(audio_file.filename).suffix if audio_file.filename else ".wav"
        with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as temp_file:
            content = await audio_file.read()
            temp_file.write(content)
            temp_file_path = temp_file.name
        
        # 1. Whisper transkripcija
        logger.info(f"Starting Whisper transcription with model '{model}'...")
        transcript = transcribe_audio(temp_file_path, model=model)
        
        if not transcript or not transcript.strip():
            raise HTTPException(
                status_code=422, 
                detail="Transcription failed or resulted in empty text"
            )
        
        logger.info(f"Transcription completed. Length: {len(transcript)} characters")
        logger.info(f"Transcribed text: {transcript}")
        
        # 2. NER ekstrakcija
        logger.info("Extracting entities...")
        entities = extract_entities(transcript)
        
        # 3. POS tagging za ključne riječi
        logger.info("Extracting keywords...")
        keywords = extract_keywords(transcript)
        
        logger.info(f"Processing completed. Entities: {len(entities)}, Keywords: {len(keywords.nouns)} nouns, {len(keywords.verbs)} verbs, {len(keywords.proper_nouns)} proper nouns")
        
        # 4. Vrati strukturirani odgovor
        return VoiceProcessResponse(
            transcript=transcript,
            entities=entities,
            keywords=keywords
        )
    
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error processing audio: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=500,
            detail=f"Error processing audio: {str(e)}"
        )
    
    finally:
        # Očisti privremenu datoteku
        if temp_file_path and os.path.exists(temp_file_path):
            try:
                os.unlink(temp_file_path)
            except Exception:
                pass


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
