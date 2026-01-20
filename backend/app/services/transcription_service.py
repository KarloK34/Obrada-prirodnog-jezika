"""
Whisper transkripcija servis (LV 5)
Koristi OpenAI Whisper model za pretvorbu govora u tekst.
Koristi ffmpeg za podršku različitih audio formata.
"""
import whisper
import logging
import os
import re
from typing import Optional

logger = logging.getLogger(__name__)

# Cache za učitanje modela - sprema modele po imenu
# Omogućava korištenje različitih modela bez ponovnog učitavanja
_whisper_models = {}

# Default model - može se promijeniti preko environment varijable
# Opcije: tiny, base, small, medium, large, large-v2, large-v3, turbo
DEFAULT_WHISPER_MODEL = os.getenv("WHISPER_MODEL", "turbo")

# Initial prompt - pomaže modelu da bolje razumije kontekst hrvatskog jezika
# Općeniti prompt koji poboljšava prepoznavanje hrvatskog jezika bez specifičnih riječi
INITIAL_PROMPT = os.getenv(
    "WHISPER_INITIAL_PROMPT",
    "Hrvatski jezik. Transkripcija govora na hrvatskom jeziku."
)


def _load_model(model_name: str):
    """
    Lazy loading Whisper modela - učitava se samo jednom po modelu.
    Cache-ira modele za brže ponovno korištenje.
    """
    global _whisper_models
    if model_name not in _whisper_models:
        logger.info(f"Loading Whisper model '{model_name}'...")
        _whisper_models[model_name] = whisper.load_model(model_name)
        logger.info(f"Whisper model '{model_name}' loaded successfully")
    return _whisper_models[model_name]


def _post_process_transcript(text: str) -> str:
    """
    Post-processing transkripta - primjenjuje općenita pravila hrvatskog jezika.
    """
    if not text:
        return text
    
    # Ukloni višestruke razmake
    text = re.sub(r'\s+', ' ', text)
    
    # Ispravi velika slova na početku rečenica
    sentences = re.split(r'([.!?]\s*)', text)
    corrected_sentences = []
    for i, sentence in enumerate(sentences):
        if sentence.strip():
            # Ako je prethodni dio završio interpunkcijom, veliko slovo
            if i > 0 and sentences[i-1].strip() and sentences[i-1][-1] in '.!?':
                if len(sentence) > 0:
                    sentence = sentence[0].upper() + sentence[1:]
            elif i == 0 and len(sentence) > 0:
                sentence = sentence[0].upper() + sentence[1:]
        corrected_sentences.append(sentence)
    
    text = ''.join(corrected_sentences)
    
    # Ispravi interpunkciju - općenita pravila
    # Ukloni razmake prije interpunkcije
    text = re.sub(r'\s+([,.!?;:])', r'\1', text)
    # Dodaj razmak nakon interpunkcije ako ga nema
    text = re.sub(r'([,.!?;:])([^\s])', r'\1 \2', text)
    
    return text.strip()


def transcribe_audio(
    audio_file_path: str, 
    model: str = None,
    initial_prompt: Optional[str] = None
) -> str:
    """
    Transkribira audio datoteku u tekst pomoću Whisper modela.
    Koristi ffmpeg za podršku različitih audio formata (MP3, M4A, FLAC, WAV, itd.).
    """
    try:
        # Koristi navedeni model ili default
        model_name = model if model else DEFAULT_WHISPER_MODEL
        model = _load_model(model_name)
        logger.info(f"Transcribing audio file: {audio_file_path} with model '{model_name}'")
        
        # Koristi initial_prompt ako je naveden, inače koristi default
        prompt = initial_prompt if initial_prompt else INITIAL_PROMPT
        
        # Optimizirani parametri za maksimalnu preciznost
        result = model.transcribe(
            audio_file_path,
            language="hr",
            temperature=(0.0, 0.2, 0.4, 0.6, 0.8, 1.0),
            beam_size=5,
            best_of=5,
            condition_on_previous_text=True,
            compression_ratio_threshold=2.4,
            logprob_threshold=-1.0,
            no_speech_threshold=0.6,
            initial_prompt=prompt,
            verbose=False
        )
        
        transcript = result["text"].strip()
        logger.info(f"Raw transcription: {transcript}")
        
        # Primijeni post-processing za dodatne ispravke
        transcript = _post_process_transcript(transcript)
        logger.info(f"Post-processed transcription: {transcript}")
        logger.info(f"Transcription completed. Length: {len(transcript)} characters")
        
        return transcript
    
    except Exception as e:
        logger.error(f"Error during transcription: {str(e)}")
        raise Exception(f"Transcription failed: {str(e)}")
