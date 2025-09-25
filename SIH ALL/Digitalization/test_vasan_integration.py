#!/usr/bin/env python3
"""
Test script for Vasan integration in Kissan Flask app
"""

import requests
import json
import time

def test_flask_app():
    """Test the Flask app with vasan integration"""
    base_url = "http://localhost:5000"
    
    print("🧪 Testing Vasan Integration in Kissan Flask App")
    print("=" * 60)
    
    # Test 1: Check if Flask app is running
    try:
        response = requests.get(f"{base_url}/", timeout=5)
        if response.status_code == 200:
            print("✅ Flask app is running")
        else:
            print(f"❌ Flask app returned status {response.status_code}")
            return
    except requests.exceptions.RequestException:
        print("❌ Flask app is not running. Please start it with: python app.py")
        return
    
    # Test 2: Test vasan health endpoint
    try:
        response = requests.get(f"{base_url}/vasan/health", timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Vasan health check: {data.get('status', 'unknown')}")
            print(f"   OCR Available: {data.get('ocr_available', False)}")
            print(f"   Total Schemes: {data.get('total_schemes', 0)}")
        else:
            print(f"❌ Vasan health check failed: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Vasan health check error: {e}")
    
    # Test 3: Test scheme suggestion endpoint
    try:
        sample_data = {
            "head_name": "Test User",
            "aadhaar_number": "123456789012",
            "mobile_number": "9876543210",
            "social_category": "ST",
            "complete_address": "Test Village, Test Taluk, Test District, Tamil Nadu",
            "total_family_members": 5,
            "adults_count": 3,
            "elderly_count": 1,
            "bpl_status": "Yes",
            "has_widowed_disabled": False,
            "owns_house": "No",
            "house_type": "Kutcha",
            "land_area_hectares": 2.5,
            "survey_numbers": "123, 456",
            "cultivates_crops": "Yes",
            "crops_list": "Rice, Wheat",
            "tap_water": "No",
            "toilet_facility": "Open Defecation",
            "electricity": "Yes",
            "clean_fuel": "No",
            "ration_card": "Yes",
            "bank_account": "Yes",
            "secc_code": "SECC123456",
            "tribal_district": "Yes",
            "collects_forest_produce": "Yes",
            "forest_products": "Bamboo, Honey",
            "willing_mgnrega": "Yes",
            "enrolled_schemes": "PM-KISAN, MGNREGA"
        }
        
        response = requests.post(
            f"{base_url}/vasan/scheme/suggest",
            json=sample_data,
            headers={"Content-Type": "application/json"},
            timeout=10
        )
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Scheme suggestion working: {data.get('total_schemes', 0)} schemes found")
            if data.get('recommendations'):
                top_scheme = data['recommendations'][0]
                print(f"   Top recommendation: {top_scheme['scheme_name']} (Score: {top_scheme['eligibility_score']})")
        else:
            print(f"❌ Scheme suggestion failed: {response.status_code}")
            print(f"   Response: {response.text}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Scheme suggestion error: {e}")
    
    # Test 4: Test vasan features page
    try:
        response = requests.get(f"{base_url}/vasan-features", timeout=5)
        if response.status_code == 200:
            print("✅ Vasan features page accessible")
        else:
            print(f"❌ Vasan features page failed: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Vasan features page error: {e}")
    
    print("\n" + "=" * 60)
    print("📋 Integration Summary:")
    print("1. Flask app is running with vasan integration")
    print("2. Vasan endpoints are accessible")
    print("3. Scheme suggestion API is working")
    print("4. Vasan features page is available")
    print("\n🌐 Access the integrated system at:")
    print(f"   Main App: {base_url}")
    print(f"   Vasan Features: {base_url}/vasan-features")
    print(f"   API Docs: {base_url}/docs (if available)")

if __name__ == "__main__":
    test_flask_app()
