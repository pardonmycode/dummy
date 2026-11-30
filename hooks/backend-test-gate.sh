#!/bin/bash
# Pre-commit hook: run backend tests before allowing commit
set -e

echo "Running backend tests..."
cd backend
if [ -d venv ]; then
    source venv/bin/activate
fi
python -m pytest tests/ -q 2>&1 | tail -5
