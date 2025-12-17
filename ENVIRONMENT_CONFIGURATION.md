# Environment & Configuration Guide

## Development Environment Setup

### 1. Python Environment

#### Using venv (Recommended)
```bash
# Create virtual environment
python -m venv venv

# Activate it
# On macOS/Linux:
source venv/bin/activate

# On Windows:
venv\Scripts\activate

# Verify activation (you should see (venv) in prompt)
```

#### Using conda
```bash
conda create -n diabetes python=3.10
conda activate diabetes
```

### 2. Install Dependencies
```bash
cd back/diabete
pip install -r requirements.txt
```

### 3. Verify Installation
```bash
python -c "import django; import rest_framework; print('All packages installed!')"
```

---

## Django Configuration

### settings.py Overview

```python
# SECURITY SETTINGS
DEBUG = True                    # Set to False in production
SECRET_KEY = 'your-secret-key' # Change in production
ALLOWED_HOSTS = ['*']          # Restrict in production

# INSTALLED APPS
INSTALLED_APPS = [
    # Django built-in
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    
    # Third-party
    'rest_framework',
    'rest_framework.authtoken',
    'corsheaders',
    
    # Local
    'users.apps.UsersConfig',
    'entries.apps.EntriesConfig',
]

# DATABASE
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

# REST FRAMEWORK
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': [
        'rest_framework.authentication.TokenAuthentication',
    ],
    'DEFAULT_PERMISSION_CLASSES': [
        'rest_framework.permissions.IsAuthenticated',
    ],
}

# CORS - For Flutter/Mobile development
CORS_ALLOWED_ORIGINS = [
    "http://localhost:3000",
    "http://localhost:8080",
]

# CUSTOM USER MODEL
AUTH_USER_MODEL = 'users.CustomUser'
```

---

## Database Configuration

### Default (Development) - SQLite

SQLite is already configured. No additional setup needed.

```bash
# Create database tables
python manage.py migrate

# Create admin user
python manage.py createsuperuser
```

### For Production - PostgreSQL

#### 1. Install PostgreSQL
```bash
# macOS
brew install postgresql

# Ubuntu/Debian
sudo apt-get install postgresql postgresql-contrib

# Windows
Download from https://www.postgresql.org/download/windows/
```

#### 2. Create Database & User
```bash
# Start PostgreSQL
sudo service postgresql start  # or brew services start postgresql

# Create database user
createuser diabetes_user -P
# Enter password when prompted

# Create database
createdb diabetes_db -O diabetes_user

# Verify
psql -U diabetes_user -d diabetes_db -c "SELECT version();"
```

#### 3. Update settings.py
```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'diabetes_db',
        'USER': 'diabetes_user',
        'PASSWORD': 'your_password',
        'HOST': 'localhost',
        'PORT': '5432',
    }
}
```

#### 4. Install psycopg2
```bash
pip install psycopg2-binary
```

#### 5. Run Migrations
```bash
python manage.py migrate
```

---

## Environment Variables

### Create `.env` File

Create `back/diabete/.env`:
```
DEBUG=True
SECRET_KEY=your-secret-key-here
ALLOWED_HOSTS=localhost,127.0.0.1
DATABASE_URL=sqlite:///db.sqlite3

# For PostgreSQL:
# DATABASE_URL=postgresql://user:password@localhost:5432/diabetes_db

CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:8080
CSRF_TRUSTED_ORIGINS=http://localhost:3000,http://localhost:8080

# Email (for password reset - optional)
EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USE_TLS=True
EMAIL_HOST_USER=your-email@gmail.com
EMAIL_HOST_PASSWORD=your-app-password
```

### Install python-decouple
```bash
pip install python-decouple
```

### Update settings.py to Use .env
```python
from decouple import config

DEBUG = config('DEBUG', default=False, cast=bool)
SECRET_KEY = config('SECRET_KEY')
ALLOWED_HOSTS = config('ALLOWED_HOSTS', default='localhost').split(',')

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

CORS_ALLOWED_ORIGINS = config(
    'CORS_ALLOWED_ORIGINS',
    default='http://localhost:3000'
).split(',')
```

---

## Static Files Configuration

### Development
```python
STATIC_URL = '/static/'
STATIC_ROOT = BASE_DIR / 'staticfiles'
```

### Production
```bash
# Collect static files
python manage.py collectstatic --noinput
```

Serve with Whitenoise:
```bash
pip install whitenoise
```

Add to MIDDLEWARE in settings.py:
```python
MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'whitenoise.middleware.WhiteNoiseMiddleware',  # Add this
    # ... rest of middleware
]
```

---

## CORS Configuration

### Current Configuration (Flutter Development)
```python
CORS_ALLOWED_ORIGINS = [
    "http://localhost:3000",
    "http://localhost:8080",
    "http://127.0.0.1:3000",
    "http://127.0.0.1:8080",
]

CORS_ALLOW_CREDENTIALS = True

CORS_ALLOW_HEADERS = [
    'accept',
    'accept-encoding',
    'authorization',
    'content-type',
    'dnt',
    'origin',
    'user-agent',
    'x-csrftoken',
    'x-requested-with',
]
```

### For Production
```python
# Use environment variable
CORS_ALLOWED_ORIGINS = config(
    'CORS_ALLOWED_ORIGINS',
    default='https://yourdomain.com'
).split(',')
```

---

## Security Settings for Production

### Before Deploying:

```python
# settings.py

# 1. Debug Mode
DEBUG = False

# 2. Secret Key (generate new one)
# python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
SECRET_KEY = 'your-new-secret-key-here'

# 3. Allowed Hosts
ALLOWED_HOSTS = ['yourdomain.com', 'www.yourdomain.com']

# 4. HTTPS
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_SECURITY_POLICY = {
    'default-src': ("'self'",),
}

# 5. HSTS (optional but recommended)
SECURE_HSTS_SECONDS = 31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True

# 6. CORS (restrict to your domain)
CORS_ALLOWED_ORIGINS = [
    'https://yourdomain.com',
    'https://www.yourdomain.com',
]

# 7. Allowed Hosts for CSRF
CSRF_TRUSTED_ORIGINS = [
    'https://yourdomain.com',
    'https://www.yourdomain.com',
]
```

---

## Logging Configuration

### Add to settings.py:
```python
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'file': {
            'level': 'DEBUG',
            'class': 'logging.FileHandler',
            'filename': BASE_DIR / 'debug.log',
            'formatter': 'verbose',
        },
        'console': {
            'level': 'INFO',
            'class': 'logging.StreamHandler',
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['console', 'file'],
        'level': 'INFO',
    },
}
```

---

## Testing Configuration

### Run Tests
```bash
# All tests
python manage.py test

# Specific app
python manage.py test users
python manage.py test entries

# With coverage
pip install coverage

coverage run --source='.' manage.py test
coverage report
coverage html  # Generate HTML report
```

### Test Settings
Add to settings.py:
```python
# Use in-memory database for tests (faster)
if 'test' in sys.argv:
    DATABASES['default'] = {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': ':memory:',
    }
```

---

## Server Configuration

### Development
```bash
python manage.py runserver 0.0.0.0:8000
```

### Production Options

#### Gunicorn
```bash
pip install gunicorn

# Run with gunicorn
gunicorn diabete.wsgi:application --bind 0.0.0.0:8000 --workers 4
```

#### uWSGI
```bash
pip install uwsgi

# Run with uWSGI
uwsgi --http :8000 --wsgi-file diabete/wsgi.py --master --processes 4 --threads 2
```

#### Using Procfile (Heroku)
```
web: gunicorn diabete.wsgi:application
```

---

## Database Backup & Restore

### Backup SQLite
```bash
cp back/diabete/db.sqlite3 back/diabete/db.sqlite3.backup
```

### Backup PostgreSQL
```bash
pg_dump -U diabetes_user diabetes_db > backup.sql
```

### Restore PostgreSQL
```bash
psql -U diabetes_user diabetes_db < backup.sql
```

---

## Deployment Checklist

- [ ] SECRET_KEY changed to unique value
- [ ] DEBUG set to False
- [ ] ALLOWED_HOSTS configured
- [ ] CORS_ALLOWED_ORIGINS restricted to domain
- [ ] Database migrated on server
- [ ] Static files collected
- [ ] Superuser created
- [ ] HTTPS enabled
- [ ] Email configured (optional)
- [ ] Logging configured
- [ ] Backup strategy in place
- [ ] Monitoring/alerts set up
- [ ] Load testing passed
- [ ] Security headers configured

---

## Useful Management Commands

```bash
# Database
python manage.py migrate              # Apply migrations
python manage.py makemigrations       # Create migrations
python manage.py migrate [app]        # Migrate specific app
python manage.py migrate [app] [number] # Rollback migrations

# Users
python manage.py createsuperuser      # Create admin
python manage.py changepassword [user] # Change user password
python manage.py dumpdata > data.json # Export data
python manage.py loaddata data.json   # Import data

# Maintenance
python manage.py collectstatic        # Collect static files
python manage.py clearsessions        # Clear expired sessions
python manage.py flush                # Clear database
python manage.py test                 # Run tests
python manage.py shell                # Open Python shell

# Other
python manage.py runserver            # Start dev server
python manage.py dbshell              # Database shell
python manage.py showmigrations       # View migration status
```

---

## Performance Optimization

### Database Optimization
```python
# Add indexes to frequently queried fields
class DailyEntry(models.Model):
    class Meta:
        indexes = [
            models.Index(fields=['user', '-date']),
        ]
```

### API Response Caching
```bash
pip install django-redis
```

```python
CACHES = {
    'default': {
        'BACKEND': 'django_redis.cache.RedisCache',
        'LOCATION': 'redis://127.0.0.1:6379/1',
    }
}
```

### Pagination
```python
REST_FRAMEWORK = {
    'DEFAULT_PAGINATION_CLASS': 'rest_framework.pagination.PageNumberPagination',
    'PAGE_SIZE': 20,
}
```

---

## Troubleshooting

### Port Already in Use
```bash
# Find process using port 8000
lsof -i :8000

# Use different port
python manage.py runserver 8001
```

### Database Locked
```bash
# Reset database (development only!)
python manage.py flush
python manage.py migrate
```

### Import Errors
```bash
# Reinstall packages
pip install --force-reinstall -r requirements.txt
```

### Static Files Not Loading
```bash
# Collect static files
python manage.py collectstatic --clear --noinput
```

---

## References

- [Django Settings Documentation](https://docs.djangoproject.com/en/5.2/ref/settings/)
- [Django Deployment Documentation](https://docs.djangoproject.com/en/5.2/howto/deployment/)
- [DRF Configuration](https://www.django-rest-framework.org/api-guide/settings/)
- [Gunicorn Documentation](https://docs.gunicorn.org/)
