"""
Bug Beat Backend API
FastAPI + MongoDB backend for pest detection app
"""

from fastapi import FastAPI, HTTPException, Depends, status, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime, timedelta
from pymongo import MongoClient
from bson import ObjectId
import jwt
import bcrypt
import os
from dotenv import load_dotenv
import certifi
from groq import Groq

# Import ML inference module
try:
    from ml_inference import predict_from_audio, class_names
    ML_ENABLED = True
    print("✅ ML inference module loaded successfully!")
except Exception as e:
    ML_ENABLED = False
    print(f"⚠️  ML inference disabled: {e}")

# Load environment variables
load_dotenv()

# Initialize Groq client for AI-generated tips
groq_client = Groq(api_key=os.getenv("GROQ_API_KEY"))

# Configuration
MONGO_URI = "mongodb+srv://sushil:sushil@bugbeat.ww639b4.mongodb.net/"
JWT_SECRET = os.getenv("JWT_SECRET", "your-secret-key-change-in-production")
JWT_ALGORITHM = "HS256"
JWT_EXPIRATION_DAYS = 30

# Initialize FastAPI
app = FastAPI(
    title="Bug Beat API",
    description="Backend API for Bug Beat pest detection app",
    version="1.0.0"
)

# CORS Configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, replace with specific origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# MongoDB Connection
mongo_client = None
users_collection = None
scans_collection = None

def init_database():
    """Initialize database connection with proper error handling"""
    global mongo_client, users_collection, scans_collection
    
    try:
        # Use certifi for SSL certificates with additional SSL settings
        mongo_client = MongoClient(
            MONGO_URI, 
            serverSelectionTimeoutMS=15000,
            tlsCAFile=certifi.where(),
            tls=True,
            tlsAllowInvalidCertificates=False
        )
        # Test connection
        mongo_client.admin.command('ping')
        
        db = mongo_client.bugbeat  # Database name
        users_collection = db.users
        scans_collection = db.scans
        
        # Create indexes
        users_collection.create_index("email", unique=True)
        scans_collection.create_index("userId")
        scans_collection.create_index("timestamp")
        
        print("✅ Connected to MongoDB successfully!")
        return True
    except Exception as e:
        print(f"⚠️  MongoDB connection failed: {str(e)[:200]}")
        print("⚠️  Running in OFFLINE mode - API will still work but data won't persist!")
        print("⚠️  To fix: Check your MongoDB Atlas network access settings or firewall")
        mongo_client = None
        users_collection = None
        scans_collection = None
        return False

# Initialize database on startup
init_database()

# Security
security = HTTPBearer()

# ==================== MODELS ====================

class UserRegister(BaseModel):
    name: str = Field(..., min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=6)
    phone: str = Field(..., min_length=10, max_length=15)
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    address: Optional[str] = None

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=2, max_length=100)
    phone: Optional[str] = Field(None, min_length=10, max_length=15)
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    address: Optional[str] = None

class DetectedPest(BaseModel):
    pestType: str
    confidence: float = Field(..., ge=0.0, le=1.0)

class ScanCreate(BaseModel):
    detectedPests: List[DetectedPest]
    timestamp: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    address: Optional[str] = None
    recordingDuration: float
    audioPath: Optional[str] = None
    preventionTips: Optional[str] = None

class UserResponse(BaseModel):
    id: str
    name: str
    email: str
    phone: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    address: Optional[str] = None
    createdAt: str

class ScanResponse(BaseModel):
    id: str
    userId: str
    detectedPests: List[dict]
    timestamp: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    address: Optional[str] = None
    recordingDuration: float
    audioPath: Optional[str] = None

# ==================== UTILITIES ====================

def hash_password(password: str) -> str:
    """Hash password using bcrypt"""
    salt = bcrypt.gensalt()
    return bcrypt.hashpw(password.encode('utf-8'), salt).decode('utf-8')

def verify_password(password: str, hashed: str) -> bool:
    """Verify password against hash"""
    return bcrypt.checkpw(password.encode('utf-8'), hashed.encode('utf-8'))

def create_jwt_token(user_id: str) -> str:
    """Create JWT token"""
    payload = {
        "user_id": user_id,
        "exp": datetime.utcnow() + timedelta(days=JWT_EXPIRATION_DAYS),
        "iat": datetime.utcnow()
    }
    return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

def verify_jwt_token(token: str) -> str:
    """Verify JWT token and return user_id"""
    try:
        payload = jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])
        return payload["user_id"]
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token has expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)):
    """Dependency to get current user from JWT token"""
    token = credentials.credentials
    user_id = verify_jwt_token(token)
    
    # Skip MongoDB check if connection failed
    if not mongo_client:
        return {"_id": ObjectId(user_id), "email": "offline_user"}
    
    user = users_collection.find_one({"_id": ObjectId(user_id)})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    return user

def serialize_user(user: dict) -> dict:
    """Convert MongoDB user document to API response"""
    return {
        "id": str(user["_id"]),
        "name": user["name"],
        "email": user["email"],
        "phone": user["phone"],
        "latitude": user.get("latitude"),
        "longitude": user.get("longitude"),
        "address": user.get("address"),
        "createdAt": user["createdAt"]
    }

def serialize_scan(scan: dict) -> dict:
    """Convert MongoDB scan document to API response"""
    return {
        "id": str(scan["_id"]),
        "userId": str(scan["userId"]),
        "detectedPests": scan["detectedPests"],
        "timestamp": scan["timestamp"],
        "latitude": scan.get("latitude"),
        "longitude": scan.get("longitude"),
        "address": scan.get("address"),
        "recordingDuration": scan.get("recordingDuration", 0.0),
        "audioPath": scan.get("audioPath"),
        "preventionTips": scan.get("preventionTips")
    }

def generate_prevention_tips(detected_pests: List[dict]) -> str:
    """
    Generate AI-powered prevention tips based on detected pests
    Returns 2-3 short bullet points for pest control
    """
    try:
        # Check if Groq is configured
        if not os.getenv("GROQ_API_KEY"):
            print("⚠️ GROQ_API_KEY not found, returning fallback tips")
            return "• Consult local agricultural experts\n• Regular monitoring is essential"
        
        # Get pest names
        pest_names = [pest['pestType'] for pest in detected_pests[:3]]
        pest_str = ", ".join(pest_names)
        
        print(f"🤖 Generating tips for: {pest_str}")
        
        # Simple prompt
        prompt = f"Give 3 short pest control tips for: {pest_str}. Format as bullet points with •"

        response = groq_client.chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[{"role": "user", "content": prompt}],
            temperature=0.7,
            max_tokens=150
        )
        
        tips = response.choices[0].message.content.strip()
        print(f"✅ Generated tips: {tips[:100]}...")
        return tips
        
    except Exception as e:
        print(f"❌ Error generating tips: {e}")
        return "• Monitor plants regularly\n• Remove infected debris\n• Consult pest experts"

# ==================== ROUTES ====================

@app.get("/")
def root():
    """Health check endpoint"""
    db_status = "offline"
    if mongo_client:
        try:
            mongo_client.server_info()
            db_status = "connected"
        except:
            db_status = "error"
    
    return {
        "status": "online",
        "message": "Bug Beat API is running",
        "version": "1.0.0",
        "database": db_status,
        "ml_model": "active" if ML_ENABLED else "inactive"
    }

@app.post("/auth/register", status_code=status.HTTP_201_CREATED)
def register(user_data: UserRegister):
    """Register a new user"""
    
    # Check database connection
    if not mongo_client or not users_collection:
        raise HTTPException(
            status_code=503, 
            detail="Database not available. Please check backend connection."
        )
    
    # Check if user already exists
    existing_user = users_collection.find_one({"email": user_data.email})
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # Hash password
    hashed_password = hash_password(user_data.password)
    
    # Create user document
    user_doc = {
        "name": user_data.name,
        "email": user_data.email,
        "password": hashed_password,
        "phone": user_data.phone,
        "latitude": user_data.latitude,
        "longitude": user_data.longitude,
        "address": user_data.address,
        "createdAt": datetime.utcnow().isoformat()
    }
    
    # Insert into database
    result = users_collection.insert_one(user_doc)
    user_id = str(result.inserted_id)
    
    # Generate JWT token
    token = create_jwt_token(user_id)
    
    # Get user data without password
    user_doc["_id"] = result.inserted_id
    user_response = serialize_user(user_doc)
    
    return {
        "token": token,
        "user": user_response
    }

@app.post("/auth/login")
def login(credentials: UserLogin):
    """Login user"""
    
    # Check database connection
    if not mongo_client or not users_collection:
        raise HTTPException(
            status_code=503, 
            detail="Database not available. Please check backend connection."
        )
    
    # Find user by email
    user = users_collection.find_one({"email": credentials.email})
    if not user:
        raise HTTPException(status_code=401, detail="Invalid email or password")
    
    # Verify password
    if not verify_password(credentials.password, user["password"]):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    
    # Generate JWT token
    token = create_jwt_token(str(user["_id"]))
    
    # Return token and user data
    user_response = serialize_user(user)
    
    return {
        "token": token,
        "user": user_response
    }

@app.put("/auth/profile")
def update_profile(update_data: UserUpdate, current_user: dict = Depends(get_current_user)):
    """Update user profile"""
    
    # Build update document
    update_doc = {}
    if update_data.name:
        update_doc["name"] = update_data.name
    if update_data.phone:
        update_doc["phone"] = update_data.phone
    if update_data.latitude is not None:
        update_doc["latitude"] = update_data.latitude
    if update_data.longitude is not None:
        update_doc["longitude"] = update_data.longitude
    if update_data.address:
        update_doc["address"] = update_data.address
    
    if not update_doc:
        raise HTTPException(status_code=400, detail="No fields to update")
    
    # Update user
    result = users_collection.update_one(
        {"_id": current_user["_id"]},
        {"$set": update_doc}
    )
    
    if result.modified_count == 0:
        raise HTTPException(status_code=400, detail="No changes made")
    
    # Get updated user
    updated_user = users_collection.find_one({"_id": current_user["_id"]})
    
    return {
        "message": "Profile updated successfully",
        "user": serialize_user(updated_user)
    }

@app.post("/scans", status_code=status.HTTP_201_CREATED)
def create_scan(scan_data: ScanCreate, current_user: dict = Depends(get_current_user)):
    """Create a new scan result"""
    
    # Generate AI prevention tips based on detected pests
    prevention_tips = generate_prevention_tips([pest.dict() for pest in scan_data.detectedPests])
    
    # Create scan document
    scan_doc = {
        "userId": current_user["_id"],
        "detectedPests": [pest.dict() for pest in scan_data.detectedPests],
        "timestamp": scan_data.timestamp,
        "latitude": scan_data.latitude,
        "longitude": scan_data.longitude,
        "address": scan_data.address,
        "recordingDuration": scan_data.recordingDuration,
        "audioPath": scan_data.audioPath,
        "preventionTips": prevention_tips,
        "createdAt": datetime.utcnow().isoformat()
    }
    
    # Insert into database
    result = scans_collection.insert_one(scan_doc)
    scan_doc["_id"] = result.inserted_id
    
    return {
        "message": "Scan saved successfully",
        "scan": serialize_scan(scan_doc)
    }

@app.get("/scans")
def get_scans(current_user: dict = Depends(get_current_user)):
    """Get all scans for current user"""
    
    scans = list(scans_collection.find({"userId": current_user["_id"]}).sort("timestamp", -1))
    
    return {
        "scans": [serialize_scan(scan) for scan in scans]
    }

@app.get("/scans/{scan_id}")
def get_scan(scan_id: str, current_user: dict = Depends(get_current_user)):
    """Get a specific scan by ID"""
    
    try:
        scan = scans_collection.find_one({
            "_id": ObjectId(scan_id),
            "userId": current_user["_id"]
        })
    except:
        raise HTTPException(status_code=400, detail="Invalid scan ID")
    
    if not scan:
        raise HTTPException(status_code=404, detail="Scan not found")
    
    return serialize_scan(scan)

@app.delete("/scans/{scan_id}")
def delete_scan(scan_id: str, current_user: dict = Depends(get_current_user)):
    """Delete a scan"""
    
    try:
        result = scans_collection.delete_one({
            "_id": ObjectId(scan_id),
            "userId": current_user["_id"]
        })
    except:
        raise HTTPException(status_code=400, detail="Invalid scan ID")
    
    if result.deleted_count == 0:
        raise HTTPException(status_code=404, detail="Scan not found")
    
    return {"message": "Scan deleted successfully"}

# ==================== ML INFERENCE ====================

@app.post("/predict")
async def predict_pest(
    audio_file: UploadFile = File(...)
):
    """
    Predict pest type from audio recording
    
    Accepts: WAV audio file (4 seconds recommended)
    Returns: Top 3 detected pests with confidence scores
    """
    
    if not ML_ENABLED:
        # Return mock data if ML module failed to load
        import random
        mock_pests = ["Mosquito", "Cricket", "Bee", "Fly", "Moth", "Beetle"]
        results = []
        remaining_prob = 1.0
        
        for i in range(3):
            conf = random.uniform(0.1, remaining_prob * 0.7) if i < 2 else remaining_prob
            results.append({
                "pestType": random.choice(mock_pests),
                "confidence": round(conf, 4)
            })
            remaining_prob -= conf
            
        return {
            "success": True,
            "predictions": results,
            "note": "Using mock predictions (ML module not loaded)"
        }
    
    try:
        # Read audio file
        audio_data = await audio_file.read()
        
        # Validate file size (max 10MB)
        if len(audio_data) > 10 * 1024 * 1024:
            raise HTTPException(status_code=400, detail="Audio file too large (max 10MB)")
        
        # Make prediction
        predictions = predict_from_audio(audio_data)
        
        return {
            "success": True,
            "predictions": predictions,
            "model": "insect_model_final_71acc.keras"
        }
        
    except Exception as e:
        print(f"❌ Prediction failed: {e}")
        raise HTTPException(status_code=500, detail=f"Prediction failed: {str(e)}")


@app.get("/model/info")
def get_model_info():
    """Get information about the ML model"""
    
    if not ML_ENABLED:
        return {
            "status": "disabled",
            "message": "ML inference module not loaded"
        }
    
    return {
        "status": "active",
        "model": "insect_model_final_71acc.keras",
        "classes": class_names,
        "num_classes": len(class_names),
        "accuracy": "71%"
    }

# ==================== STARTUP ====================

if __name__ == "__main__":
    import uvicorn
    print("🚀 Starting Bug Beat API...")
    print(f"📊 MongoDB URI: {MONGO_URI}")
    print("🔐 CORS enabled for all origins (change in production!)")
    print("\n✨ Server running on http://localhost:5000")
    print("📖 API Docs: http://localhost:5000/docs")
    uvicorn.run(app, host="0.0.0.0", port=5000)
