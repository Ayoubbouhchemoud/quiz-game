#!/bin/bash
# Quiz Game Setup Script
# Run this after cloning the repository.

echo "== Quiz Game Setup =="
echo ""

# Check for Node.js
if ! command -v node &> /dev/null; then
  echo "ERROR: Node.js is not installed."
  echo "Install it from https://nodejs.org/ (v18 or later)"
  exit 1
fi

echo "Node.js $(node -v) detected."
echo ""

# Check for .env.local
if [ ! -f .env.local ]; then
  echo "Creating .env.local from template..."
  cp .env.local.example .env.local
  echo "EDIT .env.local with your Supabase project credentials before running."
  echo ""
fi

# Install dependencies
echo "Installing dependencies..."
npm install

echo ""
echo "== Setup complete! =="
echo ""
echo "Next steps:"
echo "  1. Edit .env.local with your Supabase URL and anon key"
echo "  2. Run the SQL in scripts/schema.sql in your Supabase SQL editor"
echo "  3. Run 'npm run dev' to start the development server"
echo ""
