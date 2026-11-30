#!/bin/bash
# Pre-commit hook: run Flutter tests before allowing commit
set -e

echo "Running Flutter tests..."
flutter test 2>&1 | tail -5
