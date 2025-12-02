#!/bin/bash

set -e

echo "🚀 GitHub Versioning Template Setup"
echo ""

# Determine script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if we're in the template repo itself
if [ -f "$SCRIPT_DIR/setup.sh" ] && [ -f "$SCRIPT_DIR/package.json" ]; then
  TEMPLATE_DIR="$SCRIPT_DIR"
  TARGET_DIR="$(pwd)"
  
  # Prevent running from within the template directory
  if [ "$SCRIPT_DIR" = "$TARGET_DIR" ]; then
    echo "❌ Error: Don't run this script from within the template directory."
    echo "   Run it from your target project directory instead."
    exit 1
  fi
else
  # Script was curled or copied elsewhere
  echo "❌ Error: This script must be run from the cloned template repository."
  echo ""
  echo "Usage:"
  echo "  git clone <template-repo-url> /tmp/gvt"
  echo "  cd /path/to/your/project"
  echo "  /tmp/gvt/setup.sh"
  echo "  rm -rf /tmp/gvt"
  exit 1
fi

# Create workflows directory
mkdir -p "$TARGET_DIR/.github/workflows"

# Check if workflows already exist
OVERWRITE=false
if [ -f "$TARGET_DIR/.github/workflows/validate-version-label.yml" ] || [ -f "$TARGET_DIR/.github/workflows/version-and-tag.yml" ]; then
  echo "⚠️  Warning: Workflow files already exist in $TARGET_DIR/.github/workflows/"
  read -p "   Overwrite? (y/N): " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    OVERWRITE=true
  else
    echo "❌ Setup cancelled."
    exit 1
  fi
fi

# Copy workflow files
echo "📋 Copying workflow files..."
cp "$TEMPLATE_DIR/.github/workflows/validate-version-label.yml" "$TARGET_DIR/.github/workflows/"
cp "$TEMPLATE_DIR/.github/workflows/version-and-tag.yml" "$TARGET_DIR/.github/workflows/"

echo "✅ Workflow files copied to .github/workflows/"
echo ""
echo "📝 Next steps:"
echo ""
echo "1. Create GitHub labels in your repository:"
echo "   • major (for breaking changes)"
echo "   • minor (for new features)"
echo "   • patch (for bug fixes)"
echo ""
echo "2. Create a Personal Access Token (PAT):"
echo "   • Go to GitHub Settings → Developer settings → Personal access tokens"
echo "   • Generate new token (classic) with 'repo' scope"
echo "   • Add it to your repository secrets as 'PERSONAL_ACCESS_TOKEN'"
echo ""
echo "3. Ensure your package.json has a version field (e.g., \"version\": \"0.1.0\")"
echo ""
echo "4. View full documentation:"
echo "   cat $TEMPLATE_DIR/README.md"
echo ""
echo "🎉 Setup complete!"
