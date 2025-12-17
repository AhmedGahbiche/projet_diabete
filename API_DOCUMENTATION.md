# Diabetes Tracker Backend - API Documentation

## Setup Instructions

### 1. Install Dependencies
```bash
cd back/diabete
pip install -r requirements.txt
```

### 2. Run Migrations
```bash
python manage.py makemigrations
python manage.py migrate
```

### 3. Create Superuser (Admin)
```bash
python manage.py createsuperuser
```

### 4. Run Development Server
```bash
python manage.py runserver
```

The API will be available at: `http://localhost:8000`
Admin panel: `http://localhost:8000/admin`

---

## Authentication Endpoints

### 1. Register New User
**POST** `/api/v1/auth/register/`

Request:
```json
{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "securePassword123!",
  "password2": "securePassword123!",
  "first_name": "John",
  "last_name": "Doe",
  "date_of_birth": "1990-05-15",
  "gender": "M"
}
```

Response:
```json
{
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com"
  },
  "token": "9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b",
  "message": "User registered successfully"
}
```

---

### 2. Login User
**POST** `/api/v1/auth/login/`

Request:
```json
{
  "username": "john_doe",
  "password": "securePassword123!"
}
```

Response:
```json
{
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com"
  },
  "token": "9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b",
  "message": "Login successful"
}
```

---

### 3. Logout User
**POST** `/api/v1/auth/logout/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Response:
```json
{
  "message": "Logout successful"
}
```

---

### 4. Get Current User Profile
**GET** `/api/v1/auth/users/me/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Response:
```json
{
  "id": 1,
  "username": "john_doe",
  "email": "john@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "date_of_birth": "1990-05-15",
  "gender": "M",
  "phone": "+212612345678",
  "diabetes_type": "Type1",
  "diagnosis_date": "2015-03-20",
  "hba1c": 7.2,
  "target_glucose_min": 0.7,
  "target_glucose_max": 1.1,
  "created_at": "2024-01-15T10:30:00Z",
  "updated_at": "2024-01-15T10:30:00Z"
}
```

---

### 5. Update User Profile
**POST** `/api/v1/auth/users/update_profile/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Request:
```json
{
  "email": "newemail@example.com",
  "phone": "+212612345678",
  "diabetes_type": "Type1",
  "hba1c": 7.2,
  "target_glucose_min": 0.7,
  "target_glucose_max": 1.1
}
```

Response: Same as Get User Profile

---

### 6. Change Password
**POST** `/api/v1/auth/users/change_password/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Request:
```json
{
  "old_password": "securePassword123!",
  "new_password": "newSecurePassword456!"
}
```

Response:
```json
{
  "message": "Password changed successfully",
  "token": "newTokenAfterPasswordChange"
}
```

---

## Daily Entry Endpoints

### 1. Create Daily Entry
**POST** `/api/v1/entries/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Request:
```json
{
  "date": "2024-01-15",
  "time": "07:15",
  "glycemia_matinale": 1.15,
  "glycemia_2h": 1.65,
  "novo_rapid": 6,
  "lantus": 24,
  "alimentation": "Breakfast: cereal with milk and orange juice",
  "activites": "Morning walk for 30 minutes",
  "notes": "Felt good today, energy levels normal"
}
```

Response:
```json
{
  "id": 1,
  "date": "2024-01-15",
  "time": "07:15",
  "glycemia_matinale": 1.15,
  "glycemia_2h": 1.65,
  "novo_rapid": 6,
  "lantus": 24,
  "alimentation": "Breakfast: cereal with milk and orange juice",
  "activites": "Morning walk for 30 minutes",
  "notes": "Felt good today, energy levels normal",
  "created_at": "2024-01-15T10:30:00Z",
  "updated_at": "2024-01-15T10:30:00Z"
}
```

---

### 2. Get All Entries
**GET** `/api/v1/entries/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Query Parameters (optional):
- `page`: Page number (default: 1)

Response:
```json
{
  "count": 150,
  "next": "http://localhost:8000/api/v1/entries/?page=2",
  "previous": null,
  "results": [...]
}
```

---

### 3. Get Today's Entries
**GET** `/api/v1/entries/today/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 4. Get This Week's Entries
**GET** `/api/v1/entries/this_week/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 5. Get This Month's Entries
**GET** `/api/v1/entries/this_month/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 6. Get Entries by Date
**GET** `/api/v1/entries/by_date/?date=2024-01-15`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 7. Get Statistics
**GET** `/api/v1/entries/statistics/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Response:
```json
{
  "count": 150,
  "average_glycemia_matinale": 1.12,
  "average_glycemia_2h": 1.58,
  "average_novo_rapid": 6.2,
  "average_lantus": 23.8
}
```

---

### 8. Get Entry Detail
**GET** `/api/v1/entries/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 9. Update Entry
**PUT** `/api/v1/entries/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Request: Same fields as Create

---

### 10. Delete Entry
**DELETE** `/api/v1/entries/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

## Medical Analysis Endpoints

### 1. Create Medical Analysis
**POST** `/api/v1/analyses/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Request:
```json
{
  "analysis_type": "HBA1C",
  "analysis_date": "2024-01-15",
  "result": "7.2%",
  "normal_range": "< 7%",
  "status": "Complete analysis",
  "notes": "Patient's diabetes control is acceptable"
}
```

Analysis Types:
- `HBA1C`: Hemoglobin A1c
- `GLUCOSE_FASTING`: Fasting Glucose
- `CHOLESTEROL`: Cholesterol
- `TRIGLYCERIDES`: Triglycerides
- `KIDNEY`: Kidney Function
- `OTHER`: Other Analysis

Response:
```json
{
  "id": 1,
  "analysis_type": "HBA1C",
  "analysis_date": "2024-01-15",
  "result": "7.2%",
  "normal_range": "< 7%",
  "status": "Complete analysis",
  "notes": "Patient's diabetes control is acceptable",
  "created_at": "2024-01-15T10:30:00Z",
  "updated_at": "2024-01-15T10:30:00Z"
}
```

---

### 2. Get All Analyses
**GET** `/api/v1/analyses/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 3. Get Analyses by Type
**GET** `/api/v1/analyses/by_type/?type=HBA1C`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 4. Get Latest Analyses
**GET** `/api/v1/analyses/latest/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

Returns the most recent analysis for each type.

---

### 5. Get Analysis Detail
**GET** `/api/v1/analyses/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 6. Update Analysis
**PUT** `/api/v1/analyses/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

### 7. Delete Analysis
**DELETE** `/api/v1/analyses/{id}/`

Headers: `Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b`

---

## Important Notes

1. **Authentication**: All endpoints except `/register/` and `/login/` require the token in the Authorization header
2. **Token Format**: `Authorization: Token YOUR_TOKEN_HERE`
3. **Date Format**: Use `YYYY-MM-DD` for dates
4. **Time Format**: Use `HH:MM` for times
5. **Glucose Levels**: In g/L (grams per liter)
6. **Insulin Doses**: In units

---

## Common Error Responses

### 401 Unauthorized
```json
{
  "detail": "Authentication credentials were not provided."
}
```

### 400 Bad Request
```json
{
  "field_name": ["Error message"]
}
```

### 404 Not Found
```json
{
  "detail": "Not found."
}
```

---

## Testing with cURL

```bash
# Register
curl -X POST http://localhost:8000/api/v1/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "securePassword123!",
    "password2": "securePassword123!"
  }'

# Login
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "securePassword123!"
  }'

# Create Entry (use token from login)
curl -X POST http://localhost:8000/api/v1/entries/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token YOUR_TOKEN_HERE" \
  -d '{
    "date": "2024-01-15",
    "time": "07:15",
    "glycemia_matinale": 1.15,
    "glycemia_2h": 1.65,
    "novo_rapid": 6,
    "lantus": 24,
    "alimentation": "Breakfast",
    "activites": "Morning walk",
    "notes": "Felt good"
  }'
```

---

## Frontend Integration

The Flutter frontend should:
1. Call `/api/v1/auth/register/` when user registers
2. Store the token returned from registration/login
3. Include the token in all subsequent API requests
4. Use the token endpoints for user management
5. Use the entry endpoints for daily data entry
6. Use the analysis endpoints for medical data

---

## Database Models

### CustomUser
- Extends Django's built-in User model
- Additional fields: date_of_birth, gender, phone, diabetes_type, diagnosis_date, hba1c, target_glucose_min, target_glucose_max

### DailyEntry
- date: DateField
- time: TimeField
- glycemia_matinale: FloatField (g/L)
- glycemia_2h: FloatField (g/L)
- novo_rapid: FloatField (units)
- lantus: FloatField (units)
- alimentation: TextField
- activites: TextField
- notes: TextField

### MedicalAnalysis
- analysis_type: CharField (HBA1C, GLUCOSE_FASTING, CHOLESTEROL, TRIGLYCERIDES, KIDNEY, OTHER)
- analysis_date: DateField
- result: CharField
- normal_range: CharField
- status: CharField
- notes: TextField
