from pydantic_settings import BaseSettings, SettingsConfigDict
from typing import List, Union
from pydantic import field_validator
import os

class Settings(BaseSettings):
    PROJECT_NAME: str = "SIPAR Core API"
    VERSION: str = "1.0.0"
    
    # Seguridad JWT
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    # Base de datos Supabase
    SUPABASE_URL: str
    SUPABASE_KEY: str
    DATABASE_URL: str

    # CORS flexible (acepta strings, listas o comodines)
    CORS_ORIGINS: Union[List[str], str] = ["*"]

    # --- BANCARD VPOS 2.0 (Switch Staging / Production) ---
    BANCARD_ENV: str = "staging"  # "staging" | "production"
    BANCARD_STAGING_PUBLIC_KEY: str = ""
    BANCARD_STAGING_PRIVATE_KEY: str = ""
    BANCARD_PROD_PUBLIC_KEY: str = ""
    BANCARD_PROD_PRIVATE_KEY: str = ""
    BANCARD_RETURN_URL: str = "https://sipar.app/bancard/return"
    BANCARD_CANCEL_URL: str = "https://sipar.app/bancard/cancel"

    @property
    def BANCARD_IS_PROD(self) -> bool:
        return self.BANCARD_ENV.strip().lower() == "production"

    @property
    def BANCARD_API_URL(self) -> str:
        return "https://vpos.infonet.com.py" if self.BANCARD_IS_PROD else "https://vpos.infonet.com.py:8888"

    @property
    def BANCARD_PUBLIC_KEY(self) -> str:
        return self.BANCARD_PROD_PUBLIC_KEY if self.BANCARD_IS_PROD else self.BANCARD_STAGING_PUBLIC_KEY

    @property
    def BANCARD_PRIVATE_KEY(self) -> str:
        return self.BANCARD_PROD_PRIVATE_KEY if self.BANCARD_IS_PROD else self.BANCARD_STAGING_PRIVATE_KEY

    @field_validator("CORS_ORIGINS", mode="before")
    @classmethod
    def assemble_cors_origins(cls, v: Union[str, List[str]]) -> List[str]:
        if isinstance(v, str) and not v.startswith("["):
            return [i.strip() for i in v.split(",")]
        elif isinstance(v, (list, str)):
            return v
        return ["*"]

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

# Instancia Singleton (Se importa en el resto del proyecto)
settings = Settings()