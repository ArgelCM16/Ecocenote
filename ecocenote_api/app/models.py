"""
Modelos Pydantic que reflejan EXACTAMENTE el modelo de datos esperado
por la app (ver capa de servicios en Flutter: lib/models/cenote.dart).
"""
from typing import Optional, Literal
from pydantic import BaseModel, Field, ConfigDict


class Cenote(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    id: str = Field(alias="_id")
    name: str
    distance_km: int
    type: Literal["Abierto", "Caverna"]
    history_visit: int
    kidsFriendly: bool = False
    restaurant: bool = False
    activity: Literal["Nado", "Snorkel", "Buceo", "Rappel", "Cualquiera"] = "Cualquiera"
    recommended: bool = False
    img: str = ""


class CenoteWithCapacity(Cenote):
    predicted_capacity: int


class FavoriteCreate(BaseModel):
    cenoteId: str


class FavoriteOut(BaseModel):
    cenoteId: str


class UserProfile(BaseModel):
    email: Optional[str] = None
    ecoPoints: int = 0
    visitedCount: int = 0
    favoritesCount: int = 0


class AdminUserOut(BaseModel):
    uid: str
    email: Optional[str] = None
    ecoPoints: int = 0
    visitedCount: int = 0
    favoritesCount: int = 0
    createdAt: Optional[str] = None


class CenoteCreate(BaseModel):
    name: str
    distance_km: int
    type: Literal["Abierto", "Caverna"]
    history_visit: int
    kidsFriendly: bool = False
    restaurant: bool = False
    activity: Literal["Nado", "Snorkel", "Buceo", "Rappel", "Cualquiera"] = "Cualquiera"
    recommended: bool = False
    img: str = ""
