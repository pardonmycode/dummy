from sqlalchemy import Column, String, Float, DateTime, ForeignKey, Integer
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base


class TrackerEntry(Base):
    __tablename__ = "tracker_entries"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(String(255), ForeignKey("users.email"), index=True)
    tracker_type = Column(String(50), index=True)
    value = Column(Float, nullable=False)
    unit = Column(String(20), nullable=False)
    timestamp = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    note = Column(String(500))
    meal_name = Column(String(100))

    user = relationship("User", back_populates="tracker_entries")


class TrackerGoal(Base):
    __tablename__ = "tracker_goals"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(String(255), ForeignKey("users.email"), index=True)
    tracker_type = Column(String(50), index=True)
    daily_goal = Column(Float, nullable=False)
    unit = Column(String(20), nullable=False)

    user = relationship("User", back_populates="tracker_goals")
