# Diabetes Tracker - Backend Setup Guide

## Project Overview
This is a Django REST Framework backend for a Diabetes Tracker Flutter application. It provides complete authentication and data management for patients with diabetes.

## Features
✅ **User Authentication**
- User registration with validation
- Login/Logout with token-based authentication
- Profile management
- Password change functionality

✅ **Daily Entries**
- Record glucose levels (fasting and 2h after meals)
- Track insulin doses (NovoRapid and Lantus)
- Log meals and physical activities
- Add personal notes

✅ **Medical Analysis**
- Store HbA1c, glucose, cholesterol, and other medical test results
- Track analysis dates and normal ranges
- View latest results

✅ **Admin Dashboard**
- Full admin interface to manage users and data
- User management with diabetes-related fields

---

## Installation & Setup

### 1. Prerequisites
- Python 3.10+
- pip or conda

### 2. Clone/Navigate to Project
```bash
cd back/diabete
```

### 3. Create Virtual Environment (Recommended)
```bash
# Using venv
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Or using conda
conda create -n diabetes python=3.10
conda activate diabetes
```

### 4. Install Dependencies
```bash
pip install -r requirements.txt
```

### 5. Create Database & Run Migrations
```bash
python manage.py makemigrations
python manage.py migrate
```

### 6. Create Superuser (Admin)
```bash
python manage.py createsuperuser
```
Follow the prompts to create an admin account.

### 7. Run Development Server
```bash
python manage.py runserver
```

The API will be available at: **http://localhost:8000**
Admin panel: **http://localhost:8000/admin**

---

## Project Structure

```
back/diabete/
├── diabete/                 # Project settings
│   ├── settings.py         # Django configuration
│   ├── urls.py             # Main URL routing
│   ├── asgi.py
│   └── wsgi.py
├── users/                  # User authentication app
│   ├── models.py          # CustomUser model
│   ├── views.py           # Auth views
│   ├── serializers.py     # Serializers for API
│   ├── urls.py
│   ├── admin.py           # Admin configuration
│   └── tests.py           # Tests
├── entries/               # Daily entries app
│   ├── models.py         # DailyEntry & MedicalAnalysis models
│   ├── views.py          # ViewSets for entries
│   ├── serializers.py    # Serializers
│   ├── urls.py
│   ├── admin.py
│   └── tests.py
├── manage.py
└── requirements.txt
```

---

## API Endpoints Overview

### Authentication
- `POST /api/v1/auth/register/` - Register new user
- `POST /api/v1/auth/login/` - Login user
- `POST /api/v1/auth/logout/` - Logout user
- `GET /api/v1/auth/users/me/` - Get current user profile
- `POST /api/v1/auth/users/update_profile/` - Update profile
- `POST /api/v1/auth/users/change_password/` - Change password

### Daily Entries
- `GET /api/v1/entries/` - Get all entries
- `POST /api/v1/entries/` - Create new entry
- `GET /api/v1/entries/{id}/` - Get entry detail
- `PUT /api/v1/entries/{id}/` - Update entry
- `DELETE /api/v1/entries/{id}/` - Delete entry
- `GET /api/v1/entries/today/` - Get today's entries
- `GET /api/v1/entries/this_week/` - Get week's entries
- `GET /api/v1/entries/this_month/` - Get month's entries
- `GET /api/v1/entries/by_date/?date=YYYY-MM-DD` - Get entries by date
- `GET /api/v1/entries/statistics/` - Get glucose statistics

### Medical Analysis
- `GET /api/v1/analyses/` - Get all analyses
- `POST /api/v1/analyses/` - Create new analysis
- `GET /api/v1/analyses/{id}/` - Get analysis detail
- `PUT /api/v1/analyses/{id}/` - Update analysis
- `DELETE /api/v1/analyses/{id}/` - Delete analysis
- `GET /api/v1/analyses/by_type/?type=HBA1C` - Filter by analysis type
- `GET /api/v1/analyses/latest/` - Get latest of each type

---

## Authentication Flow

### 1. Register
```bash
curl -X POST http://localhost:8000/api/v1/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "securePassword123!",
    "password2": "securePassword123!"
  }'
```

Response includes a token to use for all future requests.

### 2. Save Token
Store the returned token securely in the Flutter app (preferably in secure storage).

### 3. Use Token in Requests
```bash
curl -X GET http://localhost:8000/api/v1/auth/users/me/ \
  -H "Authorization: Token YOUR_TOKEN_HERE"
```

---

## Database Models

### CustomUser
Extended Django User model with diabetes-related fields:
- `username`, `email`, `password`
- `first_name`, `last_name`
- `date_of_birth`, `gender`, `phone`
- `diabetes_type` (Type1, Type2)
- `diagnosis_date`
- `hba1c` (hemoglobin A1c percentage)
- `target_glucose_min` (default: 0.7 g/L)
- `target_glucose_max` (default: 1.1 g/L)

### DailyEntry
Stores daily glucose and insulin tracking:
- `user` (ForeignKey to CustomUser)
- `date`, `time`
- `glycemia_matinale` (g/L)
- `glycemia_2h` (g/L)
- `novo_rapid` (units)
- `lantus` (units)
- `alimentation` (meal descriptions)
- `activites` (physical activities)
- `notes` (observations)

### MedicalAnalysis
Stores medical test results:
- `user` (ForeignKey to CustomUser)
- `analysis_type` (HBA1C, GLUCOSE_FASTING, CHOLESTEROL, TRIGLYCERIDES, KIDNEY, OTHER)
- `analysis_date`
- `result` (test result value)
- `normal_range` (expected range)
- `status` (interpretation)
- `notes`

---

## Running Tests

```bash
# Run all tests
python manage.py test

# Run tests for specific app
python manage.py test users
python manage.py test entries

# Run with verbose output
python manage.py test -v 2
```

---

## Admin Panel

Access the admin panel at `http://localhost:8000/admin` with your superuser credentials.

### Features:
- ✅ Manage users with diabetes-related fields
- ✅ View and edit all daily entries
- ✅ Manage medical analysis records
- ✅ Filter entries by user and date
- ✅ Search by username or email

---

## Deployment

### Production Checklist
- [ ] Set `DEBUG = False` in settings.py
- [ ] Update `SECRET_KEY` with a secure random value
- [ ] Configure `ALLOWED_HOSTS`
- [ ] Use environment variables for sensitive data
- [ ] Set up a production database (PostgreSQL recommended)
- [ ] Configure CORS for your frontend domain
- [ ] Use HTTPS in production
- [ ] Set up static files serving
- [ ] Configure email for password reset (future feature)

### Environment Variables (.env file)
```
DEBUG=False
SECRET_KEY=your-secret-key-here
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
DATABASE_URL=postgresql://user:password@host:port/dbname
CORS_ALLOWED_ORIGINS=https://yourdomain.com
```

---

## Common Issues & Solutions

### Issue: "ModuleNotFoundError: No module named 'rest_framework'"
**Solution:** Ensure you've installed requirements: `pip install -r requirements.txt`

### Issue: "AttributeError: 'CustomUser' has no attribute 'auth_token'"
**Solution:** Run migrations: `python manage.py migrate`

### Issue: CORS errors when connecting from Flutter
**Solution:** Update `CORS_ALLOWED_ORIGINS` in settings.py with your frontend URL

### Issue: "Forbidden (403) CSRF verification failed"
**Solution:** This is expected for API requests. The token authentication bypasses CSRF.

---

## Frontend Integration

Your Flutter app should:

1. **Register/Login**
   - Call POST `/api/v1/auth/register/` or `/api/v1/auth/login/`
   - Store returned token securely

2. **Make API Requests**
   - Include token in Authorization header: `Authorization: Token YOUR_TOKEN`
   - Handle 401 responses by redirecting to login

3. **Daily Entries**
   - POST `/api/v1/entries/` to save daily data
   - GET `/api/v1/entries/` to fetch history
   - GET `/api/v1/entries/statistics/` for charts

4. **Medical Analysis**
   - POST `/api/v1/analyses/` to save test results
   - GET `/api/v1/analyses/latest/` to display recent results

---

## Useful Django Commands

```bash
# Create new app
python manage.py startapp appname

# Make migrations (detect model changes)
python manage.py makemigrations

# Apply migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run development server
python manage.py runserver [port]

# Open Django shell
python manage.py shell

# Collect static files (production)
python manage.py collectstatic

# Flush database (careful!)
python manage.py flush

# Reset specific app (careful!)
python manage.py migrate appname zero
```

---

## API Documentation

For detailed API endpoint documentation, see `API_DOCUMENTATION.md`

---

## Support & Documentation

- [Django REST Framework Docs](https://www.django-rest-framework.org/)
- [Django Documentation](https://docs.djangoproject.com/)
- [Token Authentication](https://www.django-rest-framework.org/api-guide/authentication/#tokenauthentication)

---

## License
This project is part of the Diabetes Tracker application.

---

## Next Steps

1. ✅ Backend is ready for the Flutter frontend
2. Set up Flutter to connect to these API endpoints
3. Implement token storage in Flutter (e.g., using secure storage)
4. Create Flutter services to call these endpoints
5. Add error handling for network requests
6. Implement auto-login with stored tokens
