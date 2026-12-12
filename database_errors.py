"""Translate PostgreSQL integrity errors into stable HTTP responses."""

from fastapi import HTTPException
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session


def commit_or_raise_http(db: Session) -> None:
    """Commit a write and map PostgreSQL integrity errors to HTTP 409/422."""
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
        if sqlstate == "23514":
            raise HTTPException(
                status_code=422,
                detail="Girilen değerler veritabanı kurallarıyla uyuşmuyor.",
            ) from exc
        raise
