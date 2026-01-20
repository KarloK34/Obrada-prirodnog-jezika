"""
Servis za prethodno učitavanje modela pri pokretanju aplikacije.
Učitava spaCy i sve Whisper modele u pozadini.
"""
import asyncio
import logging
from typing import Dict, Optional
from threading import Lock

from app.services.nlp_service import _load_nlp_model
from app.services.transcription_service import _load_model as _load_whisper_model

logger = logging.getLogger(__name__)

# Status učitavanja modela
class ModelLoadingStatus:
    def __init__(self):
        self._lock = Lock()
        self._models = {
            "spacy": {"loaded": False, "loading": False, "error": None},
            "whisper_tiny": {"loaded": False, "loading": False, "error": None},
            "whisper_base": {"loaded": False, "loading": False, "error": None},
            "whisper_small": {"loaded": False, "loading": False, "error": None},
            "whisper_medium": {"loaded": False, "loading": False, "error": None},
            "whisper_large": {"loaded": False, "loading": False, "error": None},
            "whisper_turbo": {"loaded": False, "loading": False, "error": None},
        }
        self._current_loading: Optional[str] = None
        self._total_models = 7

    def get_status(self) -> Dict:
        """Vraća trenutni status učitavanja svih modela"""
        with self._lock:
            loaded_count = sum(1 for m in self._models.values() if m["loaded"])
            loading_count = sum(1 for m in self._models.values() if m["loading"])
            
            return {
                "total_models": self._total_models,
                "loaded_count": loaded_count,
                "loading_count": loading_count,
                "current_loading": self._current_loading,
                "models": {
                    name: {
                        "loaded": info["loaded"],
                        "loading": info["loading"],
                        "error": info["error"]
                    }
                    for name, info in self._models.items()
                }
            }

    def mark_loading(self, model_name: str):
        """Označi model kao učitavanje"""
        with self._lock:
            if model_name in self._models:
                self._models[model_name]["loading"] = True
                self._current_loading = model_name

    def mark_loaded(self, model_name: str):
        """Označi model kao učitan"""
        with self._lock:
            if model_name in self._models:
                self._models[model_name]["loaded"] = True
                self._models[model_name]["loading"] = False
                if self._current_loading == model_name:
                    self._current_loading = None

    def mark_error(self, model_name: str, error: str):
        """Označi model kao greška"""
        with self._lock:
            if model_name in self._models:
                self._models[model_name]["error"] = str(error)
                self._models[model_name]["loading"] = False
                if self._current_loading == model_name:
                    self._current_loading = None

    def is_loaded(self, model_name: str) -> bool:
        """Provjeri je li model učitan"""
        with self._lock:
            if model_name in self._models:
                return self._models[model_name]["loaded"]
            return False


# Globalna instanca statusa
_loading_status = ModelLoadingStatus()


def get_loading_status() -> ModelLoadingStatus:
    """Vraća globalnu instancu statusa učitavanja"""
    return _loading_status


async def load_spacy_model():
    """Učitava spaCy model"""
    model_name = "spacy"
    try:
        _loading_status.mark_loading(model_name)
        logger.info("Starting to load spaCy model...")
        # Učitaj model u thread poolu da ne blokira event loop
        loop = asyncio.get_event_loop()
        await loop.run_in_executor(None, _load_nlp_model)
        _loading_status.mark_loaded(model_name)
        logger.info("spaCy model loaded successfully")
    except Exception as e:
        logger.error(f"Error loading spaCy model: {str(e)}")
        _loading_status.mark_error(model_name, str(e))


async def load_whisper_model(model_name: str):
    """Učitava Whisper model"""
    status_key = f"whisper_{model_name}"
    try:
        _loading_status.mark_loading(status_key)
        logger.info(f"Starting to load Whisper model '{model_name}'...")
        # Učitaj model u thread poolu da ne blokira event loop
        loop = asyncio.get_event_loop()
        await loop.run_in_executor(None, _load_whisper_model, model_name)
        _loading_status.mark_loaded(status_key)
        logger.info(f"Whisper model '{model_name}' loaded successfully")
    except Exception as e:
        logger.error(f"Error loading Whisper model '{model_name}': {str(e)}")
        _loading_status.mark_error(status_key, str(e))


async def load_all_models():
    """Učitava sve modele sekvencijalno (jedan po jedan)"""
    logger.info("Starting to load all models...")
    
    # Učitaj spaCy model prvo
    await load_spacy_model()
    
    # Zatim učitaj sve Whisper modele sekvencijalno
    whisper_models = ["tiny", "base", "small", "medium", "large", "turbo"]
    for model in whisper_models:
        await load_whisper_model(model)
    
    logger.info("All models loading completed")


def start_model_loading():
    """Pokreće učitavanje modela u pozadini (ne blokira)"""
    asyncio.create_task(load_all_models())
