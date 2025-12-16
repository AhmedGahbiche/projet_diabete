# Quick Start Guide - 5 Minutes to Running Everything

## Backend Setup (2 minutes)

```bash
# Navigate to backend
cd back/diabete

# Install packages
pip install -r requirements.txt

# Run migrations (creates database)
python manage.py migrate

# Create admin account
python manage.py createsuperuser

# Start server
python manage.py runserver
```

✅ Backend ready at `http://localhost:8000`

---

## Frontend Setup (3 minutes)

### 1. Add Dependencies
Edit `front/pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  shared_preferences: ^2.2.2
```

Then run:
```bash
flutter pub get
```

### 2. Copy API Service
Copy `FLUTTER_API_SERVICE.dart` to `front/lib/services/api_service.dart`

### 3. Create Storage Service
Create `front/lib/services/storage_service.dart`:
```dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';

  static Future<void> saveToken(String token) async {
    (await SharedPreferences.getInstance()).setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    return (await SharedPreferences.getInstance()).getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    (await SharedPreferences.getInstance()).remove(_tokenKey);
  }
}
```

### 4. Test It Out
```bash
flutter run
```

---

## Key API Endpoints

### Authentication
```
POST /api/v1/auth/register/      - Create account
POST /api/v1/auth/login/         - Login
POST /api/v1/auth/logout/        - Logout
GET  /api/v1/auth/users/me/      - Get profile
POST /api/v1/auth/users/update_profile/ - Update profile
```

### Daily Entries
```
GET  /api/v1/entries/            - Get all entries
POST /api/v1/entries/            - Create entry
GET  /api/v1/entries/today/      - Today's entries
GET  /api/v1/entries/this_week/  - Week entries
GET  /api/v1/entries/statistics/ - Average stats
```

### Medical Analysis
```
GET  /api/v1/analyses/           - Get all analyses
POST /api/v1/analyses/           - Create analysis
GET  /api/v1/analyses/latest/    - Latest of each type
```

---

## Example: Complete Registration & Login

### Backend:
```bash
# Create user via API
curl -X POST http://localhost:8000/api/v1/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "SecurePass123!",
    "password2": "SecurePass123!"
  }'

# Returns:
{
  "token": "abcd1234...",
  "user": {"id": 1, "username": "john_doe", "email": "john@example.com"},
  "message": "User registered successfully"
}
```

### Flutter:
```dart
// In login_page.dart
final result = await ApiService.register(
  username: "john_doe",
  email: "john@example.com",
  password: "SecurePass123!",
  password2: "SecurePass123!",
);

if (result['success']) {
  await StorageService.saveToken(result['data']['token']);
  Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage()));
}
```

---

## Example: Save Daily Entry

### Backend API:
```bash
curl -X POST http://localhost:8000/api/v1/entries/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token abcd1234..." \
  -d '{
    "date": "2024-01-15",
    "time": "07:15",
    "glycemia_matinale": 1.15,
    "glycemia_2h": 1.65,
    "novo_rapid": 6,
    "lantus": 24,
    "alimentation": "Breakfast with orange juice",
    "activites": "Morning walk",
    "notes": "Felt good today"
  }'
```

### Flutter:
```dart
final result = await ApiService.createDailyEntry(
  date: "2024-01-15",
  time: "07:15",
  glycemiaMatinale: 1.15,
  glycemia2h: 1.65,
  novoRapid: 6,
  lantus: 24,
  alimentation: "Breakfast with orange juice",
  activites: "Morning walk",
  notes: "Felt good today",
);

if (result['success']) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Entry saved!'))
  );
}
```

---

## File Structure Created

```
back/diabete/
├── users/
│   ├── models.py        ← CustomUser model
│   ├── views.py         ← Auth endpoints
│   ├── serializers.py   ← Data validation
│   └── urls.py
├── entries/
│   ├── models.py        ← DailyEntry, MedicalAnalysis
│   ├── views.py         ← Entry endpoints
│   ├── serializers.py   ← Data validation
│   └── urls.py
├── diabete/
│   ├── settings.py      ← CORS, REST config
│   └── urls.py          ← Main routing
├── manage.py
└── requirements.txt

front/lib/
├── services/
│   ├── api_service.dart       ← NEW: API client
│   ├── storage_service.dart   ← NEW: Token storage
│   └── daily_entry_service.dart
├── pages/
│   ├── login_page.dart        ← UPDATE: Add API calls
│   ├── register_page.dart     ← UPDATE: Add API calls
│   ├── home_page.dart         ← UPDATE: Add API calls
│   └── ...
└── main.dart                  ← UPDATE: Initialize token
```

---

## What's Included

✅ **User Authentication**
- Registration with validation
- Login with token
- Logout
- Profile management
- Password change

✅ **Daily Entry Management**
- Create/Read/Update/Delete entries
- Filter by date range
- Get statistics
- Track glucose and insulin

✅ **Medical Analysis**
- Record test results
- Track multiple analysis types
- Get latest results

✅ **Admin Dashboard**
- Manage users and data
- View all entries and analyses
- User statistics

✅ **Full API Documentation**
- 30+ endpoints
- Example requests/responses
- Error handling

---

## Admin Access

```
URL: http://localhost:8000/admin
Username: (what you created with createsuperuser)
Password: (what you created with createsuperuser)
```

### In Admin You Can:
- Create/Edit/Delete users
- View all daily entries
- View all medical analyses
- Filter by date and user
- Search by username/email

---

## Common Commands

```bash
# Backend
python manage.py runserver          # Start server
python manage.py migrate            # Apply database changes
python manage.py createsuperuser    # Create admin account
python manage.py test               # Run tests

# Frontend
flutter pub get                     # Install packages
flutter run                         # Run app
flutter clean                       # Clean build cache
```

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| `ModuleNotFoundError: rest_framework` | Run `pip install -r requirements.txt` |
| `No module named users` | Run `python manage.py migrate` |
| Connection refused from Flutter | Check backend is running on port 8000 |
| 401 Unauthorized errors | Check token is being sent in Authorization header |
| CORS errors | Update `CORS_ALLOWED_ORIGINS` in settings.py |
| No data saving | Check token is authenticated before API calls |

---

## Next: Update Flutter Pages

Replace dummy navigation with real API calls:

```dart
// OLD: Dummy navigation
void signUserIn(BuildContext context) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => const HomePage()));
}

// NEW: Real authentication
void signUserIn(BuildContext context) async {
  final result = await ApiService.login(
    username: usernameController.text,
    password: passwordController.text,
  );
  
  if (result['success']) {
    await StorageService.saveToken(result['data']['token']);
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage()));
    }
  }
}
```

---

## Success Checklist

- [ ] Backend running at `http://localhost:8000`
- [ ] Admin panel accessible at `http://localhost:8000/admin`
- [ ] Can register via API
- [ ] Can login via API
- [ ] Flutter dependencies added
- [ ] ApiService.dart in lib/services/
- [ ] StorageService.dart in lib/services/
- [ ] Login page updated with API calls
- [ ] Flutter app runs and can register/login

---

## You're Done! 🎉

Your Diabetes Tracker now has:
- ✅ Full user authentication
- ✅ Secure token-based access
- ✅ Database for users and entries
- ✅ Complete REST API
- ✅ Admin dashboard
- ✅ Ready for production deployment

For detailed documentation, see:
- `API_DOCUMENTATION.md` - Complete API reference
- `BACKEND_README.md` - Detailed backend guide  
- `INTEGRATION_GUIDE.md` - Step-by-step integration

Happy coding! 💪
