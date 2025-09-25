"""
Database Models and Configuration for FRA Sentinel System
Unified database schema for both vasan and kissan modules
"""

from sqlalchemy import create_engine, Column, Integer, String, Float, Boolean, DateTime, Text, ForeignKey
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, relationship
from datetime import datetime, timezone
import os

# Database configuration
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./fra_sentinel.db")

# Create engine
engine = create_engine(DATABASE_URL, echo=True)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for models
Base = declarative_base()

# Patta Document Models
class PattaDocument(Base):
    """Model for storing patta document information"""
    __tablename__ = "patta_documents"
    
    id = Column(Integer, primary_key=True, index=True)
    filename = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    upload_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    processed_date = Column(DateTime)
    
    # Extracted data
    owner_name = Column(String(255))
    patta_number = Column(String(100))
    survey_number = Column(String(100))
    village = Column(String(255))
    taluk = Column(String(255))
    district = Column(String(255))
    state = Column(String(255))
    land_area = Column(Float)
    land_type = Column(String(100))
    
    # Verification status
    verification_status = Column(String(50), default="pending")
    verified_by = Column(String(255))
    verified_date = Column(DateTime)
    
    # Relationships
    extractions = relationship("PattaExtraction", back_populates="document")
    verifications = relationship("PattaVerification", back_populates="document")

class PattaExtraction(Base):
    """Model for storing OCR extraction results"""
    __tablename__ = "patta_extractions"
    
    id = Column(Integer, primary_key=True, index=True)
    document_id = Column(Integer, ForeignKey("patta_documents.id"))
    extraction_method = Column(String(50))  # regex, ai, hybrid
    confidence_score = Column(Float)
    extracted_data = Column(Text)  # JSON string
    extraction_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    
    # Relationships
    document = relationship("PattaDocument", back_populates="extractions")

class PattaVerification(Base):
    """Model for storing verification results"""
    __tablename__ = "patta_verifications"
    
    id = Column(Integer, primary_key=True, index=True)
    document_id = Column(Integer, ForeignKey("patta_documents.id"))
    verification_type = Column(String(50))  # manual, automated, cross_reference
    verification_result = Column(String(50))  # verified, rejected, pending
    verification_notes = Column(Text)
    verified_by = Column(String(255))
    verification_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    
    # Relationships
    document = relationship("PattaDocument", back_populates="verifications")

# Household Data Models
class HouseholdData(Base):
    """Model for storing household information"""
    __tablename__ = "household_data"
    
    id = Column(Integer, primary_key=True, index=True)
    head_name = Column(String(255), nullable=False)
    aadhaar_number = Column(String(12), unique=True, nullable=False)
    mobile_number = Column(String(10), nullable=False)
    social_category = Column(String(50), nullable=False)
    complete_address = Column(Text, nullable=False)
    
    # Family information
    total_family_members = Column(Integer, nullable=False)
    adults_count = Column(Integer, nullable=False)
    elderly_count = Column(Integer, default=0)
    bpl_status = Column(String(10), nullable=False)
    has_widowed_disabled = Column(Boolean, default=False)
    
    # Housing information
    owns_house = Column(String(10), nullable=False)
    house_type = Column(String(50), nullable=False)
    land_area_hectares = Column(Float)
    survey_numbers = Column(String(255))
    
    # Agriculture information
    cultivates_crops = Column(String(10), nullable=False)
    crops_list = Column(Text)
    
    # Basic amenities
    tap_water = Column(String(10), nullable=False)
    toilet_facility = Column(String(50), nullable=False)
    electricity = Column(String(10), nullable=False)
    clean_fuel = Column(String(10), nullable=False)
    
    # Documentation
    ration_card = Column(String(10), nullable=False)
    bank_account = Column(String(10), nullable=False)
    secc_code = Column(String(100))
    
    # Forest & Tribal information
    tribal_district = Column(String(10), nullable=False)
    collects_forest_produce = Column(String(10), nullable=False)
    forest_products = Column(Text)
    
    # Employment & Schemes
    willing_mgnrega = Column(String(10), nullable=False)
    enrolled_schemes = Column(Text)
    
    # Metadata
    created_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    updated_date = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc))
    
    # Relationships
    scheme_recommendations = relationship("SchemeRecommendation", back_populates="household")

# Scheme Recommendation Models
class SchemeRecommendation(Base):
    """Model for storing scheme recommendations"""
    __tablename__ = "scheme_recommendations"
    
    id = Column(Integer, primary_key=True, index=True)
    household_id = Column(Integer, ForeignKey("household_data.id"))
    scheme_name = Column(String(255), nullable=False)
    ministry = Column(String(255), nullable=False)
    eligibility_score = Column(Float, nullable=False)
    priority = Column(String(20), nullable=False)
    benefits = Column(Text)  # JSON string
    requirements = Column(Text)  # JSON string
    application_process = Column(Text)
    contact_info = Column(String(255))
    website = Column(String(255))
    
    # Status tracking
    application_status = Column(String(50), default="not_applied")
    application_date = Column(DateTime)
    approval_date = Column(DateTime)
    
    # Metadata
    created_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    updated_date = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc))
    
    # Relationships
    household = relationship("HouseholdData", back_populates="scheme_recommendations")

# FRA Atlas Models (from Kissan module)
class FRAAtlasData(Base):
    """Model for storing FRA Atlas data"""
    __tablename__ = "fra_atlas_data"
    
    id = Column(Integer, primary_key=True, index=True)
    state = Column(String(100), nullable=False)
    district = Column(String(100), nullable=False)
    block = Column(String(100), nullable=False)
    village = Column(String(100), nullable=False)
    
    # Patta holder information
    patta_holder_name = Column(String(255), nullable=False)
    tribal_group = Column(String(100))
    claim_type = Column(String(50))  # IFR, CFR, CR
    area_hectares = Column(Float, nullable=False)
    status = Column(String(50), nullable=False)  # Approved, Pending, Rejected
    
    # Coordinates
    latitude = Column(Float)
    longitude = Column(Float)
    
    # Socio-economic information
    literacy_level = Column(String(50))
    livelihood = Column(String(100))
    assets = Column(Text)  # JSON string
    
    # Metadata
    created_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    updated_date = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc))

# System Logs Model
class SystemLog(Base):
    """Model for storing system logs"""
    __tablename__ = "system_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    log_level = Column(String(20), nullable=False)  # INFO, WARNING, ERROR, DEBUG
    module = Column(String(50), nullable=False)  # vasan, kissan, main
    message = Column(Text, nullable=False)
    details = Column(Text)  # JSON string for additional details
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc))

# Database utility functions
def get_db():
    """Get database session"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def create_tables():
    """Create all database tables"""
    Base.metadata.create_all(bind=engine)

def drop_tables():
    """Drop all database tables"""
    Base.metadata.drop_all(bind=engine)

# Initialize database
if __name__ == "__main__":
    create_tables()
    print("Database tables created successfully!")
