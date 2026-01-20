"""
spaCy NLP servis za NER (LV 2) i POS tagging (Lab 1)
Koristi hr_core_news_lg model za hrvatski jezik.
"""
import spacy
import logging
from typing import List, Set
import re

from app.models.schemas import Entity, Keywords

logger = logging.getLogger(__name__)

# Globalni spaCy model - učitava se jednom pri pokretanju
_nlp_model = None

# Minimalna duljina entiteta (u znakovima) - filtrira prekratke entitete
MIN_ENTITY_LENGTH = 2

# Minimalna duljina ključne riječi (u znakovima)
MIN_KEYWORD_LENGTH = 2


def _load_nlp_model():
    """Lazy loading spaCy modela - učitava se samo jednom"""
    global _nlp_model
    if _nlp_model is None:
        try:
            logger.info("Loading spaCy model 'hr_core_news_lg'...")
            _nlp_model = spacy.load("hr_core_news_lg")
            logger.info("spaCy model loaded successfully")
        except OSError:
            logger.error(
                "spaCy model 'hr_core_news_lg' not found. "
                "Please install it with: python -m spacy download hr_core_news_lg"
            )
            raise Exception(
                "spaCy model 'hr_core_news_lg' not found. "
                "Install it with: python -m spacy download hr_core_news_lg"
            )
    return _nlp_model


def _is_valid_entity(ent) -> bool:
    """
    Provjerava je li entitet valjan za ekstrakciju.
    Filtrira prekratke entitete i one koji sadrže samo interpunkciju.
    """
    # Provjeri minimalnu duljinu
    if len(ent.text.strip()) < MIN_ENTITY_LENGTH:
        return False
    
    # Provjeri da nije samo interpunkcija ili brojevi
    if not re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', ent.text):
        return False
    
    # Provjeri da nije samo stopword
    if ent.text.lower().strip() in ["i", "u", "na", "za", "od", "do", "sa", "s"]:
        return False
    
    return True


def extract_entities(text: str) -> List[Entity]:
    """
    Ekstrahira imenovane entitete iz teksta pomoću spaCy NER (LV 2).
    Filtrira entitete po tipovima: PERSON/PER, LOC, GPE (lokacije), ORG.
    Normalizira 'PER' u 'PERSON' za konzistentnost API-ja.
    """
    try:
        nlp = _load_nlp_model()
        doc = nlp(text)
        
        entities = []
        # Filtriraj entitete po tipovima: osobe, lokacije, organizacije
        # Croatian spaCy model uses 'PER' instead of 'PERSON'
        relevant_labels = {"PERSON", "PER", "LOC", "GPE", "ORG", "MISC"}
        
        # Set za praćenje već ekstrahiranih entiteta (izbjegni duplikate)
        seen_entities: Set[tuple] = set()
        
        # Log all detected entities for debugging
        all_entities = [(ent.text, ent.label_) for ent in doc.ents]
        if all_entities:
            logger.info(f"All detected entities (before filtering): {all_entities}")
        else:
            logger.info("No entities detected by spaCy model")
        
        for ent in doc.ents:
            if ent.label_ in relevant_labels and _is_valid_entity(ent):
                # Normalize 'PER' to 'PERSON' for consistency
                normalized_label = "PERSON" if ent.label_ == "PER" else ent.label_
                
                # Normaliziraj tekst entiteta (ukloni višestruke razmake)
                normalized_text = re.sub(r'\s+', ' ', ent.text.strip())
                
                # Provjeri duplikate (tekst + label + pozicija)
                entity_key = (normalized_text.lower(), normalized_label, ent.start_char)
                if entity_key not in seen_entities:
                    seen_entities.add(entity_key)
                    entities.append(Entity(
                        text=normalized_text,
                        label=normalized_label,
                        start=ent.start_char,
                        end=ent.end_char
                    ))
        
        # Sortiraj entitete po poziciji u tekstu
        entities.sort(key=lambda e: e.start)
        
        logger.info(f"Extracted {len(entities)} entities from text (filtered from {len(all_entities)} total)")
        return entities
    
    except Exception as e:
        logger.error(f"Error during entity extraction: {str(e)}")
        raise Exception(f"Entity extraction failed: {str(e)}")


def _is_valid_keyword(token) -> bool:
    """
    Provjerava je li token valjan za ekstrakciju kao ključna riječ.
    """
    # Provjeri minimalnu duljinu
    if len(token.text.strip()) < MIN_KEYWORD_LENGTH:
        return False
    
    # Preskoči stopwords, interpunkciju i praznine
    if token.is_stop or token.is_punct or token.is_space:
        return False
    
    # Preskoči brojeve
    if token.like_num:
        return False
    
    # Preskoči URL-ove i email adrese
    if token.like_url or token.like_email:
        return False
    
    # Provjeri da sadrži slova (ne samo znakove)
    if not re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', token.text):
        return False
    
    return True


def extract_keywords(text: str) -> Keywords:
    """
    Ekstrahira ključne riječi (imenice, glagole i vlastite imenice) iz teksta pomoću POS tagging (Lab 1).
    """
    try:
        nlp = _load_nlp_model()
        doc = nlp(text)
        
        nouns: Set[str] = set()
        verbs: Set[str] = set()
        proper_nouns: Set[str] = set()
        
        # Ekstrahiraj imenice, glagole i vlastite imenice
        for token in doc:
            if not _is_valid_keyword(token):
                continue
            
            # Vlastite imenice - zadrži s velikim slovom (ne pretvaraj u lowercase)
            # spaCy prepoznaje vlastite imenice kao PROPN
            if token.pos_ == "PROPN":
                proper_noun = token.text.strip()
                if len(proper_noun) >= MIN_KEYWORD_LENGTH and re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', proper_noun):
                    proper_nouns.add(proper_noun)
                    continue  # Preskoči daljnju obradu - već je dodano kao vlastita imenica
            
            # Imenice - koristi lemmu (osnovni oblik) za bolju normalizaciju
            # Preskoči ako je već prepoznato kao vlastita imenica
            if token.pos_ == "NOUN":
                lemma = token.lemma_.lower().strip()
                if len(lemma) >= MIN_KEYWORD_LENGTH and re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', lemma):
                    nouns.add(lemma)
            # Provjeri i po tagu (za slučajeve gdje POS tagging nije precizan)
            elif hasattr(token, 'tag_') and token.tag_.startswith("N") and token.pos_ != "PROPN":
                lemma = token.lemma_.lower().strip()
                if len(lemma) >= MIN_KEYWORD_LENGTH and re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', lemma):
                    nouns.add(lemma)
            
            # Glagoli - koristi lemmu (infinitiv) za bolju normalizaciju
            if token.pos_ == "VERB":
                lemma = token.lemma_.lower().strip()
                if len(lemma) >= MIN_KEYWORD_LENGTH and re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', lemma):
                    verbs.add(lemma)
            # Provjeri i po tagu
            elif hasattr(token, 'tag_') and token.tag_.startswith("V"):
                lemma = token.lemma_.lower().strip()
                if len(lemma) >= MIN_KEYWORD_LENGTH and re.search(r'[a-zA-ZčćđšžČĆĐŠŽ]', lemma):
                    verbs.add(lemma)
        
        
        # Konvertiraj u sortirane liste
        nouns_list = sorted(list(nouns))
        verbs_list = sorted(list(verbs))
        proper_nouns_list = sorted(list(proper_nouns))
        
        logger.info(f"Extracted {len(nouns_list)} nouns, {len(verbs_list)} verbs, and {len(proper_nouns_list)} proper nouns")
        
        return Keywords(nouns=nouns_list, verbs=verbs_list, proper_nouns=proper_nouns_list)
    
    except Exception as e:
        logger.error(f"Error during keyword extraction: {str(e)}")
        raise Exception(f"Keyword extraction failed: {str(e)}")
