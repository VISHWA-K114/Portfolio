#!/bin/bash

# Resume Update Script
# Usage: ./update-resume.sh /path/to/new-resume.pdf

set -e

PORTFOLIO_DIR="/home/vishwa/Documents/portfolio-fsd"
RESUME_DIR="$PORTFOLIO_DIR/resume"
CURRENT_RESUME="$PORTFOLIO_DIR/resume.pdf"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Resume Update Script ===${NC}"

# Check argument
if [ $# -eq 0 ]; then
    echo -e "${RED}Error: No resume file provided${NC}"
    echo "Usage: $0 /path/to/new-resume.pdf"
    exit 1
fi

NEW_RESUME="$1"

# Validate file exists
if [ ! -f "$NEW_RESUME" ]; then
    echo -e "${RED}Error: File not found: $NEW_RESUME${NC}"
    exit 1
fi

# Validate it's a PDF
if ! file "$NEW_RESUME" | grep -q "PDF document"; then
    echo -e "${RED}Error: File is not a PDF: $NEW_RESUME${NC}"
    exit 1
fi

# Check file size (warn if > 2MB)
SIZE=$(stat -c%s "$NEW_RESUME" 2>/dev/null || stat -f%z "$NEW_RESUME" 2>/dev/null)
MAX_SIZE=2097152  # 2MB
if [ "$SIZE" -gt "$MAX_SIZE" ]; then
    echo -e "${YELLOW}Warning: Resume is $(($SIZE / 1024))KB (>2MB). Consider compressing for faster loading.${NC}"
fi

# Create resume directory if not exists
mkdir -p "$RESUME_DIR"

# Generate versioned filename
TIMESTAMP=$(date +"%Y-%m-%d-%H%M")
VERSIONED_NAME="resume-$TIMESTAMP.pdf"
VERSIONED_PATH="$RESUME_DIR/$VERSIONED_NAME"

# Copy to versioned storage
cp "$NEW_RESUME" "$VERSIONED_PATH"
echo -e "${GREEN}✓ Saved versioned copy: $VERSIONED_NAME${NC}"

# Update current resume
cp "$NEW_RESUME" "$CURRENT_RESUME"
echo -e "${GREEN}✓ Updated current resume.pdf${NC}"

# Update README in resume directory
cat > "$RESUME_DIR/README.md" << EOF
# Resume Versions

This folder contains versioned copies of the resume.

## Current Version
- **File:** \`../resume.pdf\`
- **Updated:** $(date +"%Y-%m-%d %H:%M")

## History
- $VERSIONED_NAME - $(date +"%Y-%m-%d %H:%M")

## Usage
To update resume:
\`\`\`bash
./update-resume.sh /path/to/new-resume.pdf
\`\`\`

Or manually replace \`resume.pdf\` in the portfolio root.
EOF

echo -e "${GREEN}✓ Updated resume directory README${NC}"

# Show file info
echo ""
echo -e "${GREEN}=== Update Complete ===${NC}"
echo "Current resume: $CURRENT_RESUME"
echo "Versioned copy: $VERSIONED_PATH"
echo "Size: $(($SIZE / 1024))KB"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Test locally: python3 -m http.server 8080"
echo "2. Commit changes: git add -A && git commit -m 'Update resume' && git push"
EOF

chmod +x /home/vishwa/Documents/portfolio-fsd/update-resume.sh
echo "Created update-resume.sh"