#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Source directory containing the template files
TEMPLATE_DIR="/Users/michaelthomas/.gemini/antigravity/scratch/postgres-ai-graph"

# Check if target directory is provided
if [ -z "$1" ]; then
    echo "Usage: create-postgres-ai <target-directory> [database-name]"
    exit 1
fi

TARGET_DIR="$1"
DB_NAME="${2:-postgres_ai}"

# Convert target directory to absolute path
TARGET_DIR=$(mkdir -p "$TARGET_DIR" && cd "$TARGET_DIR" && pwd)

echo "🚀 Initializing new Postgres AI + Graph backend in: $TARGET_DIR"
echo "📦 Using Database Name: $DB_NAME"

# Copy files
cp "$TEMPLATE_DIR/Dockerfile" "$TARGET_DIR/Dockerfile"
cp "$TEMPLATE_DIR/docker-compose.yml" "$TARGET_DIR/docker-compose.yml"
cp "$TEMPLATE_DIR/init.sql" "$TARGET_DIR/init.sql"
cp "$TEMPLATE_DIR/app_example.py" "$TARGET_DIR/app_example.py"
cp "$TEMPLATE_DIR/app_example.js" "$TARGET_DIR/app_example.js"

# Customize database name in docker-compose.yml and example files
# Using different sed syntax for compatibility across macOS (BSD) and Linux
if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/docker-compose.yml"
    sed -i '' "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/app_example.py"
    sed -i '' "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/app_example.js"
else
    sed -i "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/docker-compose.yml"
    sed -i "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/app_example.py"
    sed -i "s/postgres_ai/$DB_NAME/g" "$TARGET_DIR/app_example.js"
fi

# Make example files executable
chmod +x "$TARGET_DIR/app_example.py"
chmod +x "$TARGET_DIR/app_example.js"

echo "✅ Scaffolding completed successfully!"
echo ""
echo "Next steps to run your database:"
echo "  1. cd $TARGET_DIR"
echo "  2. docker-compose up -d"
echo "  3. Run the python example: python3 app_example.py"
echo "  4. Run the node example:   node app_example.js"
