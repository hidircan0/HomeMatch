import os
from pathlib import Path


def _required_env(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"Required environment variable {name} is not set")
    return value


class Settings:
    database_url: str = _required_env("DATABASE_URL")
    jwt_secret: str = _required_env("JWT_SECRET")
    jwt_expire_minutes: int = int(os.getenv("JWT_EXPIRE_MINUTES", "60"))
    upload_dir: Path = Path(os.getenv("UPLOAD_DIR", "uploads"))
    upload_public_url: str = os.getenv("UPLOAD_PUBLIC_URL", "http://localhost:8000/uploads")


settings = Settings()
