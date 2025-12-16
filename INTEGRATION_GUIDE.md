# Diabetes Tracker - Full Stack Integration Guide

## Backend Setup (Django)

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

### 3. Create Admin User
```bash
python manage.py createsuperuser
```

### 4. Start Backend Server
```bash
python manage.py runserver
```
- Backend will be at: `http://localhost:8000`
- Admin panel: `http://localhost:8000/admin`

---

## Frontend Integration (Flutter)

### 1. Add HTTP Package
Edit `front/pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  intl: ^0.19.0
  fl_chart: ^1.1.1
  http: ^1.1.0  # Add this
  shared_preferences: ^2.2.2  # For token storage
```

Run:
```bash
flutter pub get
```

### 2. Add API Service
Copy the `FLUTTER_API_SERVICE.dart` file to `front/lib/services/api_service.dart`

### 3. Create Secure Token Storage
Create `front/lib/services/storage_service.dart`:
```dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<bool> hasToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }
}
```

### 4. Update Login Page
Update `front/lib/pages/login_page.dart`:
```dart
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/storage_service.dart';

// In the signUserIn method:
void signUserIn(BuildContext context) async {
  final username = usernameController.text;
  final password = passwordController.text;

  if (username.isEmpty || password.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter username and password')),
    );
    return;
  }

  final result = await ApiService.login(
    username: username,
    password: password,
  );

  if (result['success']) {
    // Save token
    await StorageService.saveToken(result['data']['token']);
    
    // Navigate to home
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${result['error']}')),
      );
    }
  }
}
```

### 5. Update Register Page
Update `front/lib/pages/register_page.dart`:
```dart
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/storage_service.dart';

// In the signUserUp method:
void signUserUp(BuildContext context) async {
  // ... validation code ...
  
  final result = await ApiService.register(
    username: usernameController.text,
    email: emailController.text,
    password: passwordController.text,
    password2: confirmPasswordController.text,
    dateOfBirth: selectedDate?.toString().split(' ')[0],
    gender: selectedGender,
  );

  if (result['success']) {
    // Save token
    await StorageService.saveToken(result['data']['token']);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful!')),
      );
      
      Navigator.pop(context);
    }
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed: ${result['error']}')),
      );
    }
  }
}
```

### 6. Update Home Page (Daily Entry)
Update `front/lib/pages/home_page.dart`:
```dart
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/storage_service.dart';

// When saving a daily entry:
void saveDailyEntry() async {
  final result = await ApiService.createDailyEntry(
    date: selectedDate,
    time: selectedTime,
    glycemiaMatinale: double.parse(glycemiaMatinaleController.text),
    glycemia2h: double.parse(glycemia2hController.text),
    novoRapid: double.parse(novoRapidController.text),
    lantus: double.parse(lantusController.text),
    alimentation: alimentationController.text,
    activites: activitesController.text,
    notes: notesController.text,
  );

  if (result['success']) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry saved successfully!')),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to save: ${result['error']}')),
    );
  }
}
```

### 7. Initialize Token on App Startup
Update `front/lib/main.dart`:
```dart
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load saved token
  final token = await StorageService.getToken();
  if (token != null) {
    ApiService.authToken = token;
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _getInitialPage(),
    );
  }

  Widget _getInitialPage() {
    // If token exists and is valid, go to home, else go to login
    return ApiService.isAuthenticated() ? const HomePage() : LoginPage();
  }
}
```

### 8. Update Profile Page
Update `front/lib/pages/profile_page.dart` to fetch real user data:
```dart
import 'package:flutter_application_1/services/api_service.dart';

@override
void initState() {
  super.initState();
  _loadUserProfile();
}

Future<void> _loadUserProfile() async {
  final result = await ApiService.getProfile();
  if (result['success']) {
    final userData = result['data'];
    // Update ProfileData with real data
    ProfileData.name = userData['first_name'] ?? userData['username'];
    ProfileData.age = _calculateAge(userData['date_of_birth']);
  }
}

int _calculateAge(String? dateOfBirth) {
  if (dateOfBirth == null) return 0;
  final birthDate = DateTime.parse(dateOfBirth);
  final today = DateTime.now();
  int age = today.year - birthDate.year;
  if (today.month < birthDate.month ||
      (today.month == birthDate.month && today.day < birthDate.day)) {
    age--;
  }
  return age;
}
```

### 9. Update Chart Page for Real Data
Update `front/lib/pages/chart_page.dart`:
```dart
import 'package:flutter_application_1/services/api_service.dart';

@override
void initState() {
  super.initState();
  _loadStatistics();
}

Future<void> _loadStatistics() async {
  final result = await ApiService.getStatistics();
  if (result['success']) {
    final stats = result['data'];
    setState(() {
      averageGlycemiaMatinale = stats['average_glycemia_matinale'] ?? 0;
      averageGlycemia2h = stats['average_glycemia_2h'] ?? 0;
    });
  }
}
```

### 10. Add Logout Functionality
Update logout button to clear token:
```dart
void _logout() async {
  await ApiService.logout();
  await StorageService.clearToken();
  if (context.mounted) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }
}
```

---

## Testing the Integration

### 1. Test Backend Endpoints
```bash
# Register
curl -X POST http://localhost:8000/api/v1/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "TestPassword123!",
    "password2": "TestPassword123!"
  }'

# Login
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "TestPassword123!"
  }'

# Create entry (use token from login)
curl -X POST http://localhost:8000/api/v1/entries/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token YOUR_TOKEN" \
  -d '{
    "date": "2024-01-15",
    "time": "07:15",
    "glycemia_matinale": 1.15,
    "glycemia_2h": 1.65,
    "novo_rapid": 6,
    "lantus": 24,
    "alimentation": "Breakfast",
    "activites": "Walk",
    "notes": "Felt good"
  }'
```

### 2. Test in Flutter
1. Start the backend: `python manage.py runserver`
2. Update `ApiService.baseUrl` if needed
3. Run the Flutter app: `flutter run`
4. Test registration and login flows

---

## Important Considerations

### 1. CORS Configuration
The backend is configured to accept requests from Flutter. If you're running on different ports, update `CORS_ALLOWED_ORIGINS` in `settings.py`

### 2. Token Management
- Store tokens securely using `shared_preferences` or `flutter_secure_storage`
- Always include token in Authorization header: `Token YOUR_TOKEN`
- Clear token on logout

### 3. Error Handling
Implement proper error handling for:
- Network errors
- 401 Unauthorized (invalid/expired token)
- 400 Bad Request (validation errors)
- 500 Server errors

### 4. Date/Time Formats
- Dates: `YYYY-MM-DD`
- Times: `HH:MM`
- Glucose: `g/L`
- Insulin: `units`

### 5. Security
- Never hardcode API URLs
- Use environment variables for configuration
- Validate all user inputs on both frontend and backend
- Use HTTPS in production
- Implement token refresh mechanism (future enhancement)

---

## Database Structure

Your app will create these tables automatically:

```
CustomUser (users_customuser)
├── id
├── username (unique)
├── email (unique)
├── password (hashed)
├── first_name
├── last_name
├── date_of_birth
├── gender
├── phone
├── diabetes_type
├── diagnosis_date
├── hba1c
├── target_glucose_min
├── target_glucose_max
├── created_at
└── updated_at

DailyEntry (entries_dailyentry)
├── id
├── user_id (FK to CustomUser)
├── date
├── time
├── glycemia_matinale
├── glycemia_2h
├── novo_rapid
├── lantus
├── alimentation
├── activites
├── notes
├── created_at
└── updated_at

MedicalAnalysis (entries_medicalanalysis)
├── id
├── user_id (FK to CustomUser)
├── analysis_type
├── analysis_date
├── result
├── normal_range
├── status
├── notes
├── created_at
└── updated_at
```

---

## Troubleshooting

### Problem: "Connection refused" from Flutter
**Solution:** Ensure backend is running and use correct IP/port

### Problem: "Unauthorized" errors
**Solution:** Check token is being saved and sent correctly

### Problem: CORS errors
**Solution:** Update `CORS_ALLOWED_ORIGINS` in settings.py

### Problem: Validation errors on registration
**Solution:** Ensure all required fields are provided with valid data

---

## Next Steps

1. ✅ Backend API created and ready
2. ✅ Frontend structure ready for integration
3. Implement real-time sync (optional)
4. Add push notifications (optional)
5. Implement data backup (optional)
6. Add offline support (optional)
7. Deploy to production

---

## Helpful Links

- [Django REST Framework Documentation](https://www.django-rest-framework.org/)
- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Flutter SharedPreferences](https://pub.dev/packages/shared_preferences)
- [Django Token Authentication](https://www.django-rest-framework.org/api-guide/authentication/#tokenauthentication)

---

## Support

For issues with:
- **Backend**: Check Django logs with `python manage.py runserver`
- **Frontend**: Check Flutter console output
- **Database**: Use Django admin to view/edit data
- **API**: Use Postman or curl to test endpoints

Good luck with your Diabetes Tracker application! 🎯
