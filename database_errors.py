"""Translate PostgreSQL integrity errors into stable HTTP responses."""

from fastapi import HTTPException
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session


def commit_or_raise_http(db: Session) -> None:
    """Commit a write and map PostgreSQL 23505/23503 errors to HTTP 409."""
    try:
        db.commit()
    except IntegrityError as exc:
        db.rollback()
        original = getattr(exc, "orig", None)
        sqlstate = getattr(original, "sqlstate", None) or getattr(original, "pgcode", None)
        if sqlstate == "23505":
            raise HTTPException(
                status_code=409,
                detail="Bu kayıt zaten mevcut; benzersiz alan değeri çakışıyor.",
            ) from exc
        if sqlstate == "23503":
            raise HTTPException(
                status_code=409,
                detail="İşlem ilişkili kayıtlar nedeniyle tamamlanamadı. Önce bağlı kayıtları kaldırın.",
            ) from exc
        raise
