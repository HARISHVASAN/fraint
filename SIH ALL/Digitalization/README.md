# FRA Sentinel - Unified Backend System

## Overview
This is a unified FastAPI backend that integrates two modules:
- **vasan/**: Patta extraction/verification + scheme suggestion
- **kissan/**: FRA Sentinel system with additional functionalities

## Project Structure

```
project_root/
│
├── main.py                          # Main FastAPI application entry point
├── requirements.txt                  # Unified dependencies for both modules
├── README.md                        # This file
│
├── vasan/                           # Vasan's modules (patta extraction + scheme suggestion)
│   ├── __init__.py
│   ├── digitization/
│   │   ├── __init__.py
│   │   ├── patta_module.py          # Patta extraction API endpoints
│   │   ├── scheme_module.py         # Government scheme suggestion API
│   │   ├── ocr_service.py           # OCR service for Tamil documents
│   │   └── ai_extractor.py          # AI-powered field extraction
│   └── uploads/                     # Uploaded patta documents
│
├── kissan/                          # Kissan's modules (FRA Sentinel system)
│   ├── FRA-SENTINEL/
│   │   ├── webgis/
│   │   │   ├── app.py               # Flask application
│   │   │   ├── api/
│   │   │   │   ├── __init__.py
│   │   │   │   └── patta_api.py     # Patta API endpoints
│   │   │   ├── templates/           # HTML templates
│   │   │   ├── static/              # CSS/JS files
│   │   │   └── uploads/             # Uploaded files
│   │   ├── digitization/            # OCR/NER modules
│   │   ├── patta_verification/      # Verification modules
│   │   ├── dss/                     # Decision support system
│   │   ├── monitoring/              # Real-time monitoring
│   │   └── visualization/           # Data visualization
│   └── requirements_enhanced.txt    # Kissan's dependencies
│
└── database/                        # Unified database models and configuration
    ├── __init__.py
    ├── models.py                    # SQLAlchemy models for all modules
    └── db.py                        # Database connection and utilities
```

## API Endpoints

### Main Endpoints
- `GET /` - Root endpoint with system status
- `GET /health` - Health check endpoint
- `GET /docs` - API documentation (Swagger UI)
- `GET /redoc` - Alternative API documentation

### Vasan Module Endpoints
- `POST /vasan/patta/upload_patta/` - Upload and process patta documents
- `GET /vasan/patta/health/` - Patta module health check
- `POST /vasan/scheme/suggest` - Get government scheme recommendations
- `GET /vasan/scheme/schemes` - List all available schemes
- `GET /vasan/scheme/schemes/{scheme_id}` - Get specific scheme details
- `GET /vasan/scheme/health` - Scheme module health check

### Kissan Module Endpoints
- `GET /kissan/health` - Kissan module health check
- Additional endpoints from Flask app (converted to FastAPI)

## Installation and Setup

### 1. Install Dependencies
```bash
pip install -r requirements.txt
```

### 2. Install Tesseract OCR
**Windows:**
- Download from: https://github.com/UB-Mannheim/tesseract/wiki
- Install with Tamil language support
- Add to PATH or configure in code

**Linux/Mac:**
```bash
sudo apt-get install tesseract-ocr tesseract-ocr-tam
```

### 3. Set Environment Variables
```bash
# Optional: Set OpenAI API key for AI extraction
export OPENAI_API_KEY="your-api-key-here"

# Optional: Set database URL (defaults to SQLite)
export DATABASE_URL="sqlite:///./fra_sentinel.db"
```

### 4. Initialize Database
```bash
python -c "from database.db import init_database; init_database()"
```

### 5. Run the Application
```bash
uvicorn main:app --reload
```

The API will be available at:
- Main API: http://localhost:8000
- Documentation: http://localhost:8000/docs
- Alternative docs: http://localhost:8000/redoc

## Usage Examples

### 1. Upload Patta Document
```bash
curl -X POST "http://localhost:8000/vasan/patta/upload_patta/" \
     -H "Content-Type: multipart/form-data" \
     -F "file=@path/to/patta_document.jpg"
```

### 2. Get Scheme Recommendations
```bash
curl -X POST "http://localhost:8000/vasan/scheme/suggest" \
     -H "Content-Type: application/json" \
     -d '{
       "head_name": "John Doe",
       "aadhaar_number": "123456789012",
       "mobile_number": "9876543210",
       "social_category": "ST",
       "complete_address": "Village, Taluk, District, State",
       "total_family_members": 5,
       "adults_count": 3,
       "elderly_count": 1,
       "bpl_status": "Yes",
       "has_widowed_disabled": false,
       "owns_house": "No",
       "house_type": "Kutcha",
       "land_area_hectares": 2.5,
       "cultivates_crops": "Yes",
       "tap_water": "No",
       "toilet_facility": "Open Defecation",
       "electricity": "Yes",
       "clean_fuel": "No",
       "ration_card": "Yes",
       "bank_account": "Yes",
       "tribal_district": "Yes",
       "collects_forest_produce": "Yes",
       "willing_mgnrega": "Yes"
     }'
```

### 3. Health Check
```bash
curl -X GET "http://localhost:8000/health"
```

## Features

### Vasan Module Features
- **Patta Document Processing**: OCR extraction from Tamil land documents
- **AI-Powered Extraction**: Hybrid approach using regex + OpenAI GPT
- **Scheme Recommendation**: Government scheme suggestions based on household data
- **Data Validation**: Comprehensive validation of extracted data

### Kissan Module Features
- **FRA Atlas**: Comprehensive forest rights data management
- **Document Verification**: Multi-level verification system
- **Decision Support System**: AI-powered recommendations
- **Real-time Monitoring**: System monitoring and analytics
- **WebGIS Integration**: Geographic information system

### Unified Features
- **FastAPI Backend**: Modern, fast API framework
- **Database Integration**: SQLAlchemy ORM with SQLite/PostgreSQL support
- **Error Handling**: Comprehensive error handling and logging
- **API Documentation**: Auto-generated Swagger/OpenAPI docs
- **CORS Support**: Cross-origin resource sharing enabled

## Database Schema

The unified database includes tables for:
- `patta_documents`: Patta document metadata
- `patta_extractions`: OCR extraction results
- `patta_verifications`: Verification results
- `household_data`: Household information
- `scheme_recommendations`: Government scheme recommendations
- `fra_atlas_data`: FRA Atlas data
- `system_logs`: System logs and monitoring

## Development

### Adding New Endpoints
1. Create new router in appropriate module
2. Import and include in main.py
3. Add proper error handling and validation
4. Update documentation

### Database Migrations
```bash
# Create new migration
alembic revision --autogenerate -m "Description"

# Apply migration
alembic upgrade head
```

### Testing
```bash
# Run tests
pytest tests/

# Run with coverage
pytest --cov=. tests/
```

## Troubleshooting

### Common Issues

1. **Tesseract not found**
   - Install Tesseract OCR
   - Configure path in ocr_service.py

2. **OpenAI API errors**
   - Set OPENAI_API_KEY environment variable
   - Check API key validity

3. **Database connection issues**
   - Check DATABASE_URL environment variable
   - Ensure database permissions

4. **Import errors**
   - Check Python path configuration
   - Verify module structure

### Logs
Check application logs for detailed error information:
```bash
tail -f logs/app.log
```

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Add tests
5. Submit pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation at `/docs` endpoint
