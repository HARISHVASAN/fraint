#!/usr/bin/env python3
"""
Test Script for FRA Sentinel System Integration
Tests the unified API endpoints and module integration
"""

import requests
import json
import os
import sys
from datetime import datetime

# Configuration
BASE_URL = "http://localhost:8000"
TEST_IMAGE_PATH = "vasan/uploads/exp patta 2.png"  # Sample test image

def test_root_endpoint():
    """Test the root endpoint"""
    print("🔍 Testing root endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Root endpoint working: {data['message']}")
            print(f"   Modules: {data['modules']}")
            return True
        else:
            print(f"❌ Root endpoint failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Root endpoint error: {e}")
        return False

def test_health_endpoint():
    """Test the health endpoint"""
    print("🔍 Testing health endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/health")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Health endpoint working: {data['status']}")
            print(f"   Modules: {data['modules']}")
            return True
        else:
            print(f"❌ Health endpoint failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Health endpoint error: {e}")
        return False

def test_vasan_patta_health():
    """Test vasan patta module health"""
    print("🔍 Testing vasan patta module health...")
    try:
        response = requests.get(f"{BASE_URL}/vasan/patta/health/")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Vasan patta module healthy: {data['status']}")
            return True
        else:
            print(f"❌ Vasan patta module failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Vasan patta module error: {e}")
        return False

def test_vasan_scheme_health():
    """Test vasan scheme module health"""
    print("🔍 Testing vasan scheme module health...")
    try:
        response = requests.get(f"{BASE_URL}/vasan/scheme/health")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Vasan scheme module healthy: {data['status']}")
            return True
        else:
            print(f"❌ Vasan scheme module failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Vasan scheme module error: {e}")
        return False

def test_kissan_health():
    """Test kissan module health"""
    print("🔍 Testing kissan module health...")
    try:
        response = requests.get(f"{BASE_URL}/kissan/health")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Kissan module healthy: {data['status']}")
            return True
        else:
            print(f"❌ Kissan module failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Kissan module error: {e}")
        return False

def test_scheme_suggestion():
    """Test scheme suggestion endpoint"""
    print("🔍 Testing scheme suggestion...")
    
    sample_household_data = {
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
        "cultivates_crops": "Yes",
        "crops_list": "Rice, Wheat",
        "tap_water": "No",
        "toilet_facility": "Open Defecation",
        "electricity": "Yes",
        "clean_fuel": "No",
        "ration_card": "Yes",
        "bank_account": "Yes",
        "tribal_district": "Yes",
        "collects_forest_produce": "Yes",
        "forest_products": "Bamboo, Honey",
        "survey_numbers": "123, 456",
        "secc_code": "SECC123456",
        "enrolled_schemes": "PM-KISAN, MGNREGA",
        "willing_mgnrega": "Yes"
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/vasan/scheme/suggest",
            json=sample_household_data,
            headers={"Content-Type": "application/json"}
        )
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Scheme suggestion working: {data['total_schemes']} schemes found")
            if data['recommendations']:
                top_scheme = data['recommendations'][0]
                print(f"   Top recommendation: {top_scheme['scheme_name']} (Score: {top_scheme['eligibility_score']})")
            return True
        else:
            print(f"❌ Scheme suggestion failed: {response.status_code}")
            print(f"   Response: {response.text}")
            return False
    except Exception as e:
        print(f"❌ Scheme suggestion error: {e}")
        return False

def test_patta_upload():
    """Test patta document upload"""
    print("🔍 Testing patta document upload...")
    
    if not os.path.exists(TEST_IMAGE_PATH):
        print(f"⚠️ Test image not found: {TEST_IMAGE_PATH}")
        print("   Skipping patta upload test")
        return True
    
    try:
        with open(TEST_IMAGE_PATH, 'rb') as f:
            files = {'file': ('test_patta.png', f, 'image/png')}
            response = requests.post(f"{BASE_URL}/vasan/patta/upload_patta/", files=files)
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Patta upload working: {data['status']}")
            if 'extracted_data' in data:
                print(f"   Extracted data: {len(data['extracted_data'])} fields")
            return True
        else:
            print(f"❌ Patta upload failed: {response.status_code}")
            print(f"   Response: {response.text}")
            return False
    except Exception as e:
        print(f"❌ Patta upload error: {e}")
        return False

def test_api_documentation():
    """Test API documentation endpoints"""
    print("🔍 Testing API documentation...")
    
    endpoints = ["/docs", "/redoc"]
    for endpoint in endpoints:
        try:
            response = requests.get(f"{BASE_URL}{endpoint}")
            if response.status_code == 200:
                print(f"✅ API docs available at: {BASE_URL}{endpoint}")
            else:
                print(f"❌ API docs failed at {endpoint}: {response.status_code}")
        except Exception as e:
            print(f"❌ API docs error at {endpoint}: {e}")

def main():
    """Main test function"""
    print("🧪 FRA Sentinel Integration Test Suite")
    print("=" * 50)
    
    # Check if server is running
    try:
        response = requests.get(f"{BASE_URL}/", timeout=5)
        if response.status_code != 200:
            print("❌ Server is not running or not accessible")
            print("   Please start the server with: uvicorn main:app --reload")
            sys.exit(1)
    except requests.exceptions.RequestException:
        print("❌ Server is not running or not accessible")
        print("   Please start the server with: uvicorn main:app --reload")
        sys.exit(1)
    
    # Run tests
    tests = [
        test_root_endpoint,
        test_health_endpoint,
        test_vasan_patta_health,
        test_vasan_scheme_health,
        test_kissan_health,
        test_scheme_suggestion,
        test_patta_upload,
        test_api_documentation
    ]
    
    passed = 0
    total = len(tests)
    
    for test in tests:
        try:
            if test():
                passed += 1
        except Exception as e:
            print(f"❌ Test {test.__name__} failed with exception: {e}")
        print()
    
    # Summary
    print("=" * 50)
    print(f"📊 Test Results: {passed}/{total} tests passed")
    
    if passed == total:
        print("🎉 All tests passed! Integration is working correctly.")
    else:
        print("⚠️ Some tests failed. Check the logs above for details.")
    
    print(f"\n📋 Next steps:")
    print(f"1. Visit {BASE_URL}/docs for interactive API documentation")
    print(f"2. Test the endpoints using the provided examples")
    print(f"3. Check the database for stored data")

if __name__ == "__main__":
    main()
