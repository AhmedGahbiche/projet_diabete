# Testing Checklist

## Backend Setup Verification

### Database & Migrations
- [ ] Run `python manage.py migrate` successfully
- [ ] Check `db.sqlite3` created in `back/diabete/`
- [ ] Admin panel accessible at `http://localhost:8000/admin`
- [ ] Can login with superuser credentials

### Server Status
- [ ] Backend runs without errors: `python manage.py runserver`
- [ ] No import errors or missing dependencies
- [ ] Server accessible at `http://localhost:8000`
- [ ] API docs available at `http://localhost:8000/api/docs/`

---

## API Endpoint Testing

### Registration Endpoint
```bash
curl -X POST http://localhost:8000/api/v1/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "TestPassword123!",
    "password2": "TestPassword123!"
  }'
```

Expected: ✅ 201 status with token

- [ ] Test passes
- [ ] Token returned
- [ ] User created in database
- [ ] User visible in admin panel

### Login Endpoint
```bash
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "TestPassword123!"
  }'
```

Expected: ✅ 200 status with token

- [ ] Test passes
- [ ] Token returned
- [ ] Token is same for same user

### Get Profile Endpoint
```bash
curl -X GET http://localhost:8000/api/v1/auth/users/me/ \
  -H "Authorization: Token YOUR_TOKEN"
```

Expected: ✅ 200 status with user data

- [ ] Test passes (use token from login)
- [ ] Correct user data returned
- [ ] Can't access without token (401 error)
- [ ] Invalid token gives 401 error

### Create Entry Endpoint
```bash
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
    "alimentation": "Test meal",
    "activites": "Test activity",
    "notes": "Test notes"
  }'
```

Expected: ✅ 201 status with entry data

- [ ] Test passes
- [ ] Entry created in database
- [ ] Entry linked to correct user
- [ ] Can view in admin panel

### Get Today's Entries
```bash
curl -X GET http://localhost:8000/api/v1/entries/today/ \
  -H "Authorization: Token YOUR_TOKEN"
```

Expected: ✅ 200 status with list of today's entries

- [ ] Test passes
- [ ] Shows entries from today
- [ ] Returns empty list if no entries today
- [ ] Respects user isolation

### Get Statistics
```bash
curl -X GET http://localhost:8000/api/v1/entries/statistics/ \
  -H "Authorization: Token YOUR_TOKEN"
```

Expected: ✅ 200 status with statistics

- [ ] Test passes
- [ ] Shows correct counts and averages
- [ ] Statistics calculated from user's entries
- [ ] Empty stats if no entries

### Create Analysis
```bash
curl -X POST http://localhost:8000/api/v1/analyses/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token YOUR_TOKEN" \
  -d '{
    "analysis_type": "HBA1C",
    "analysis_date": "2024-01-15",
    "result": "7.2%",
    "normal_range": "< 7%",
    "status": "Complete analysis",
    "notes": "Test analysis"
  }'
```

Expected: ✅ 201 status with analysis data

- [ ] Test passes
- [ ] Analysis created in database
- [ ] Visible in admin panel
- [ ] Type choices working

### Logout Endpoint
```bash
curl -X POST http://localhost:8000/api/v1/auth/logout/ \
  -H "Authorization: Token YOUR_TOKEN"
```

Expected: ✅ 200 status

- [ ] Test passes
- [ ] Token invalidated after logout
- [ ] Can't use token after logout (401 error)

---

## Admin Panel Testing

- [ ] Login with superuser credentials
- [ ] Can view Users list
- [ ] Can see CustomUser fields (diabetes_type, hba1c, etc.)
- [ ] Can create new users
- [ ] Can edit user profile
- [ ] Can view DailyEntry list
- [ ] Can filter entries by date
- [ ] Can search by username
- [ ] Can view MedicalAnalysis list
- [ ] Can see all analysis types

---

## Data Validation Testing

### Registration Validation
- [ ] Empty username rejected (400 error)
- [ ] Empty email rejected (400 error)
- [ ] Invalid email rejected (400 error)
- [ ] Duplicate username rejected (400 error)
- [ ] Duplicate email rejected (400 error)
- [ ] Password mismatch rejected (400 error)
- [ ] Short password rejected (400 error)

### Entry Validation
- [ ] Missing required fields rejected (400 error)
- [ ] Invalid date format rejected (400 error)
- [ ] Invalid time format rejected (400 error)
- [ ] Non-numeric glucose values rejected (400 error)
- [ ] Duplicate entries rejected (400 error - unique constraint)

---

## Security Testing

### Authentication
- [ ] Can't access profile without token (401 error)
- [ ] Invalid token rejected (401 error)
- [ ] Can't access other user's entries
- [ ] Users can only modify their own data

### CORS
- [ ] Backend accepts requests from Flutter
- [ ] Preflight requests handled correctly
- [ ] Cross-origin requests work

### Password Security
- [ ] Passwords hashed in database (not readable)
- [ ] Can change password successfully
- [ ] Old password required to change
- [ ] Invalid old password rejected

---

## Flutter Integration Testing

### Setup
- [ ] `http` package added to pubspec.yaml
- [ ] `shared_preferences` package added
- [ ] `ApiService.dart` copied to lib/services/
- [ ] `StorageService.dart` created in lib/services/
- [ ] No import errors

### Token Management
- [ ] Token saved after registration
- [ ] Token saved after login
- [ ] Token retrieved on app startup
- [ ] Token cleared on logout
- [ ] Token not readable in plain text

### Registration Flow
- [ ] App can register new user
- [ ] Token returned and saved
- [ ] User created in backend database
- [ ] Can login after registration
- [ ] Error message shown on invalid registration

### Login Flow
- [ ] Can login with correct credentials
- [ ] Token saved and used for requests
- [ ] Navigate to home on successful login
- [ ] Error message shown on invalid login
- [ ] Can't login without account

### Daily Entry Flow
- [ ] Can create daily entry from Flutter app
- [ ] Entry appears in backend database
- [ ] Entry visible in admin panel
- [ ] Can fetch today's entries
- [ ] Statistics calculated correctly

### Profile Flow
- [ ] Can fetch current user profile
- [ ] Can update profile information
- [ ] Changes saved to database
- [ ] Updated data reflected in API

### Logout Flow
- [ ] Can logout from app
- [ ] Token cleared from storage
- [ ] Redirected to login page
- [ ] Can't access protected pages after logout

---

## Performance Testing

- [ ] API responds quickly (< 500ms)
- [ ] Pagination works with large datasets
- [ ] Database queries optimized (check with admin actions)
- [ ] No memory leaks on repeated requests
- [ ] Concurrent users don't interfere

---

## Error Handling Testing

### Invalid Input
- [ ] Invalid JSON returns 400 error
- [ ] Missing required fields return 400 error
- [ ] Invalid data types return 400 error
- [ ] Error messages are helpful

### Not Found
- [ ] Accessing non-existent entry returns 404
- [ ] Accessing non-existent analysis returns 404
- [ ] Error message clear

### Server Errors
- [ ] Server crashes handled gracefully
- [ ] 500 errors with helpful messages
- [ ] Logs available for debugging

---

## Documentation Testing

- [ ] API_DOCUMENTATION.md is complete
- [ ] BACKEND_README.md covers all topics
- [ ] INTEGRATION_GUIDE.md is clear
- [ ] QUICK_START.md works as described
- [ ] Code examples are accurate
- [ ] All endpoints documented

---

## Final Verification

- [ ] Backend setup documented and working
- [ ] All 30+ endpoints functional
- [ ] Database schema correct
- [ ] Admin panel accessible
- [ ] User isolation working
- [ ] Security measures in place
- [ ] Documentation complete
- [ ] Ready for production deployment

---

## Sign-Off

- [ ] Backend Developer: _________________ Date: _________
- [ ] Project Lead: _________________ Date: _________

**Status**: ✅ Ready for Production / 🔄 Needs Fixes / ❌ Not Ready
