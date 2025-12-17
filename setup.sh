#!/bin/bash
# setup.sh - Quick setup script for the Diabetes Tracker backend

echo "🚀 Diabetes Tracker - Backend Setup Script"
echo "==========================================="
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.10 or higher."
    exit 1
fi

echo "✅ Python found"

# Navigate to backend directory
cd "$(dirname "$0")/back/diabete" || exit 1

echo ""
echo "📦 Installing dependencies..."
pip install -r requirements.txt

if [ $? -ne 0 ]; then
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo "✅ Dependencies installed"

echo ""
echo "🗄️  Running database migrations..."
python manage.py migrate

if [ $? -ne 0 ]; then
    echo "❌ Failed to run migrations"
    exit 1
fi

echo "✅ Database migrations completed"

echo ""
echo "👤 Creating superuser..."
echo "Follow the prompts to create an admin account:"
python manage.py createsuperuser

echo ""
echo "==========================================="
echo "✅ Setup Complete!"
echo "==========================================="
echo ""
echo "🚀 To start the development server, run:"
echo "   python manage.py runserver"
echo ""
echo "📖 Backend will be available at:"
echo "   API: http://localhost:8000/api/v1/"
echo "   Admin: http://localhost:8000/admin"
echo "   Docs: http://localhost:8000/api/docs/"
echo ""
echo "📚 For more information, see:"
echo "   - README_INDEX.md (documentation guide)"
echo "   - QUICK_START.md (5-minute setup)"
echo "   - BACKEND_README.md (detailed guide)"
echo ""
echo "Happy coding! 💪"
