#!/bin/bash

# Build Script for Portfolio Deployment
# Prepares the project for production deployment

set -e

PORTFOLIO_DIR="/home/vishwa/Documents/portfolio-fsd"
BUILD_DIR="$PORTFOLIO_DIR/dist"
SRC_DIR="$PORTFOLIO_DIR"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== Portfolio Build Script ===${NC}"
echo "Source: $SRC_DIR"
echo "Build:  $BUILD_DIR"
echo ""

# Clean previous build
if [ -d "$BUILD_DIR" ]; then
    echo -e "${YELLOW}Cleaning previous build...${NC}"
    rm -rf "$BUILD_DIR"
fi

# Create build directory
mkdir -p "$BUILD_DIR"

# Files to copy (production assets)
echo -e "${GREEN}Copying production files...${NC}"

# Core files
cp "$SRC_DIR/index.html" "$BUILD_DIR/"
cp "$SRC_DIR/index.css" "$BUILD_DIR/"
cp "$SRC_DIR/script.js" "$BUILD_DIR/"
cp "$SRC_DIR/halftone-reveal.js" "$BUILD_DIR/"
cp "$SRC_DIR/halftone-reveal.css" "$BUILD_DIR/"

# Asset files
cp "$SRC_DIR/resume.pdf" "$BUILD_DIR/"
cp "$SRC_DIR/photo.jpg" "$BUILD_DIR/"
cp -r "$SRC_DIR/background.md" "$BUILD_DIR/"

# Configuration & SEO
cp "$SRC_DIR/sw.js" "$BUILD_DIR/"
cp "$SRC_DIR/sitemap.xml" "$BUILD_DIR/"
cp "$SRC_DIR/robots.txt" "$BUILD_DIR/"
cp -r "$SRC_DIR/.well-known" "$BUILD_DIR/"

# Guidelines & Terms
cp "$SRC_DIR/guidelines.html" "$BUILD_DIR/"
cp "$SRC_DIR/terms.html" "$BUILD_DIR/"

# Build metadata
cat > "$BUILD_DIR/build-info.json" << EOF
{
  "buildDate": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "version": "$(date +"%Y.%m.%d")",
  "commit": "$(cd "$SRC_DIR" && git rev-parse --short HEAD 2>/dev/null || echo 'unknown')",
  "branch": "$(cd "$SRC_DIR" && git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'unknown')"
}
EOF

# Generate compressed versions (requires gzip)
if command -v gzip &> /dev/null; then
    echo -e "${GREEN}Generating gzipped assets...${NC}"
    for file in "$BUILD_DIR"/*.html "$BUILD_DIR"/*.css "$BUILD_DIR"/*.js "$BUILD_DIR"/*.xml "$BUILD_DIR"/*.txt; do
        if [ -f "$file" ]; then
            gzip -c -9 "$file" > "$file.gz"
        fi
    done
fi

# Generate brotli if available
if command -v brotli &> /dev/null; then
    echo -e "${GREEN}Generating brotli assets...${NC}"
    for file in "$BUILD_DIR"/*.html "$BUILD_DIR"/*.css "$BUILD_DIR"/*.js "$BUILD_DIR"/*.xml "$BUILD_DIR"/*.txt; do
        if [ -f "$file" ]; then
            brotli -q 11 -o "$file.br" "$file"
        fi
    done
fi

# Verify build
echo -e "${GREEN}Verifying build...${NC}"
REQUIRED_FILES=(
    "index.html"
    "index.css"
    "script.js"
    "halftone-reveal.js"
    "halftone-reveal.css"
    "sw.js"
    "sitemap.xml"
    "robots.txt"
    "resume.pdf"
    "photo.jpg"
    "guidelines.html"
    "terms.html"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$BUILD_DIR/$file" ]; then
        echo -e "  ${GREEN}✓${NC} $file"
    else
        echo -e "  ${RED}✗${NC} $file (MISSING)"
    fi
done

# Size report
echo ""
echo -e "${BLUE}Build Size Report:${NC}"
du -sh "$BUILD_DIR"
echo ""
echo -e "${BLUE}File Sizes:${NC}"
find "$BUILD_DIR" -type f -exec ls -lh {} \; | awk '{print $9 " " $5}' | sort -k2 -hr

echo ""
echo -e "${GREEN}=== Build Complete ===${NC}"
echo "Output: $BUILD_DIR"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Test locally: cd $BUILD_DIR && python3 -m http.server 8080"
echo "  2. Deploy to your platform (see DEPLOYMENT.md)"
EOF

chmod +x /home/vishwa/Documents/portfolio-fsd/build.sh
echo "Created build.sh"