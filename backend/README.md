# Bug Beat Backend

FastAPI backend for Bug Beat pest detection mobile app.

## Features

- ✅ User authentication (register, login, JWT tokens)
- ✅ User profile management
- ✅ Scan result CRUD operations
- ✅ MongoDB integration
- ✅ Password hashing with bcrypt
- ✅ CORS enabled for mobile apps
- ✅ Complete API documentation (Swagger UI)

## Setup

### 1. Install Python Dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 2. Configure Environment (Optional)

Edit `.env` file to change JWT secret key:

```
JWT_SECRET=your-secret-key-here
```

### 3. Run the Server

```bash
python main.py
```

The server will start on **http://localhost:5000**

## API Documentation

Once the server is running, visit:
- **Swagger UI**: http://localhost:5000/docs
- **ReDoc**: http://localhost:5000/redoc

## API Endpoints

### Authentication

#### POST /auth/register
Register a new user
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "securepass123",
  "phone": "1234567890",
  "location": "28.6139° N, 77.2090° E"
}
```

**Response:**
```json
{
  "token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "1234567890",
    "location": "28.6139° N, 77.2090° E",
    "createdAt": "2025-12-01T10:30:00"
  }
}
```

#### POST /auth/login
Login existing user
```json
{
  "email": "john@example.com",
  "password": "securepass123"
}
```

**Response:** Same as register

#### PUT /auth/profile
Update user profile (requires JWT token in header)
```json
{
  "name": "John Updated",
  "phone": "9876543210",
  "location": "New Location"
}
```

**Headers:**
```
Authorization: Bearer eyJ0eXAiOiJKV1QiLCJhbGc...
```

### Scans

#### POST /scans
Create new scan result (requires JWT token)
```json
{
  "detectedPests": [
    {
      "pestType": "halys",
      "confidence": 0.92
    },
    {
      "pestType": "prasina",
      "confidence": 0.85
    }
  ],
  "timestamp": "2025-12-01T14:30:00",
  "location": "28.6139° N, 77.2090° E",
  "audioPath": "/storage/audio_123.wav"
}
```

#### GET /scans
Get all scans for current user (requires JWT token)

**Response:**
```json
{
  "scans": [
    {
      "id": "507f1f77bcf86cd799439011",
      "userId": "507f191e810c19729de860ea",
      "detectedPests": [...],
      "timestamp": "2025-12-01T14:30:00",
      "location": "28.6139° N, 77.2090° E",
      "audioPath": "/storage/audio_123.wav"
    }
  ]
}
```

#### GET /scans/{scan_id}
Get specific scan by ID (requires JWT token)

#### DELETE /scans/{scan_id}
Delete a scan (requires JWT token)

## Database Schema

### Users Collection
```javascript
{
  "_id": ObjectId,
  "name": String,
  "email": String (unique),
  "password": String (bcrypt hashed),
  "phone": String,
  "location": String,
  "createdAt": ISODate
}
```

### Scans Collection
```javascript
{
  "_id": ObjectId,
  "userId": ObjectId,
  "detectedPests": [
    {
      "pestType": String,
      "confidence": Number
    }
  ],
  "timestamp": String,
  "location": String,
  "audioPath": String,
  "createdAt": ISODate
}
```

## Security

- Passwords are hashed using **bcrypt** with salt
- JWT tokens expire after **30 days**
- Email uniqueness enforced at database level
- MongoDB indexes created for performance
- CORS enabled (configure origins in production)

## Testing with cURL

### Register
```bash
curl -X POST http://localhost:5000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "phone": "1234567890",
    "location": "Test Location"
  }'
```

### Login
```bash
curl -X POST http://localhost:5000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Create Scan
```bash
curl -X POST http://localhost:5000/scans \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d '{
    "detectedPests": [{"pestType": "halys", "confidence": 0.92}],
    "timestamp": "2025-12-01T14:30:00",
    "location": "Test Location"
  }'
```

## MongoDB Connection

The backend connects to:
```
mongodb+srv://sushil:sushil@bugbeat.ww639b4.mongodb.net/
```

Database name: **bugbeat**

Collections:
- **users** - User accounts
- **scans** - Scan results

## Production Deployment

1. **Change JWT secret** in `.env` file
2. **Configure CORS** origins in `main.py` (line 39)
3. **Use HTTPS** for production
4. **Update MongoDB credentials** if needed
5. **Set environment variables** on hosting platform
6. **Deploy** to services like:
   - Heroku
   - AWS EC2/Lambda
   - Google Cloud Run
   - DigitalOcean
   - Railway

## Troubleshooting

### MongoDB Connection Error
- Check internet connection
- Verify MongoDB URI is correct
- Ensure MongoDB Atlas IP whitelist includes your IP

### JWT Token Invalid
- Check if token is expired (30 days)
- Ensure token is sent in `Authorization: Bearer <token>` header

### CORS Errors
- Update `allow_origins` in `main.py` to include your domain
- For development, `["*"]` allows all origins

## License

MIT License - Bug Beat 2025
