#!/usr/bin/env python3
"""
Database Initialization Script for FRA Sentinel System
Run this script to set up the database tables and initial data
"""

import os
import sys
from datetime import datetime, timezone

# Add project root to Python path
PROJECT_ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.append(PROJECT_ROOT)

from database.db import init_database, get_db
from database.models import (
    PattaDocument, PattaExtraction, PattaVerification,
    HouseholdData, SchemeRecommendation, FRAAtlasData, SystemLog
)

def create_sample_data():
    """Create sample data for testing"""
    db = next(get_db())
    
    try:
        # Sample patta document
        sample_patta = PattaDocument(
            filename="sample_patta.pdf",
            file_path="uploads/sample_patta.pdf",
            upload_date=datetime.now(timezone.utc),
            processed_date=datetime.now(timezone.utc),
            owner_name="Sample Owner",
            patta_number="12345",
            survey_number="678",
            village="Sample Village",
            taluk="Sample Taluk",
            district="Sample District",
            state="Tamil Nadu",
            land_area=2.5,
            land_type="Dry Land",
            verification_status="verified",
            verified_by="admin",
            verified_date=datetime.now(timezone.utc)
        )
        db.add(sample_patta)
        
        # Sample household data
        sample_household = HouseholdData(
            head_name="Sample Head",
            aadhaar_number="123456789012",
            mobile_number="9876543210",
            social_category="ST",
            complete_address="Sample Village, Sample Taluk, Sample District, Tamil Nadu",
            total_family_members=5,
            adults_count=3,
            elderly_count=1,
            bpl_status="Yes",
            has_widowed_disabled=False,
            owns_house="No",
            house_type="Kutcha",
            land_area_hectares=2.5,
            cultivates_crops="Yes",
            crops_list="Rice, Wheat",
            tap_water="No",
            toilet_facility="Open Defecation",
            electricity="Yes",
            clean_fuel="No",
            ration_card="Yes",
            bank_account="Yes",
            tribal_district="Yes",
            collects_forest_produce="Yes",
            forest_products="Bamboo, Honey",
            willing_mgnrega="Yes"
        )
        db.add(sample_household)
        
        # Sample scheme recommendation
        sample_recommendation = SchemeRecommendation(
            household_id=1,
            scheme_name="Pradhan Mantri Kisan Samman Nidhi",
            ministry="Ministry of Agriculture & Farmers Welfare",
            eligibility_score=85.0,
            priority="High",
            benefits='["Rs. 6,000 annual support", "Direct bank transfer"]',
            requirements='["Land ownership documents", "Bank account", "Aadhaar card"]',
            application_process="Online registration at pmkisan.gov.in",
            contact_info="PM-KISAN Helpline: 1800-180-1551",
            website="https://pmkisan.gov.in"
        )
        db.add(sample_recommendation)
        
        # Sample FRA Atlas data
        sample_fra_data = FRAAtlasData(
            state="Madhya Pradesh",
            district="Khargone",
            block="Khargone",
            village="Khargone",
            patta_holder_name="Ram Singh",
            tribal_group="Bhil",
            claim_type="IFR",
            area_hectares=2.5,
            status="Approved",
            latitude=21.8225,
            longitude=75.6102,
            literacy_level="Primary",
            livelihood="Agriculture",
            assets='["Land", "Livestock"]'
        )
        db.add(sample_fra_data)
        
        # Sample system log
        sample_log = SystemLog(
            log_level="INFO",
            module="main",
            message="Database initialized successfully",
            details='{"timestamp": "2025-01-16T12:00:00Z", "version": "1.0.0"}'
        )
        db.add(sample_log)
        
        db.commit()
        print("✅ Sample data created successfully!")
        
    except Exception as e:
        db.rollback()
        print(f"❌ Error creating sample data: {e}")
    finally:
        db.close()

def main():
    """Main initialization function"""
    print("🚀 Initializing FRA Sentinel Database...")
    
    try:
        # Initialize database tables
        init_database()
        
        # Create sample data
        create_sample_data()
        
        print("✅ Database initialization completed successfully!")
        print("\n📋 Next steps:")
        print("1. Run the application: uvicorn main:app --reload")
        print("2. Visit http://localhost:8000/docs for API documentation")
        print("3. Test the endpoints using the provided examples")
        
    except Exception as e:
        print(f"❌ Database initialization failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
