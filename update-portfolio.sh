#!/bin/bash

# Portfolio Content Update Script
# Applies changes from portfolio-config.json to index.html

set -e

PORTFOLIO_DIR="/home/vishwa/Documents/portfolio-fsd"
CONFIG_FILE="$PORTFOLIO_DIR/portfolio-config.json"
INDEX_FILE="$PORTFOLIO_DIR/index.html"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== Portfolio Content Update Script ===${NC}"

# Check config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}Error: Config file not found: $CONFIG_FILE${NC}"
    exit 1
fi

# Validate JSON
if ! jq empty "$CONFIG_FILE" 2>/dev/null; then
    echo -e "${RED}Error: Invalid JSON in $CONFIG_FILE${NC}"
    jq empty "$CONFIG_FILE"
    exit 1
fi

echo -e "${GREEN}✓ Config file valid${NC}"

# Backup current index.html
BACKUP_FILE="$INDEX_FILE.backup.$(date +%Y%m%d-%H%M%S)"
cp "$INDEX_FILE" "$BACKUP_FILE"
echo -e "${GREEN}✓ Backed up current index.html to $(basename "$BACKUP_FILE")${NC}"

# Extract values from config using jq
META_NAME=$(jq -r '.meta.name' "$CONFIG_FILE")
META_TITLE=$(jq -r '.meta.title' "$CONFIG_FILE")
META_LOCATION=$(jq -r '.meta.location' "$CONFIG_FILE")
META_EMAIL=$(jq -r '.meta.email' "$CONFIG_FILE")
META_PHONE=$(jq -r '.meta.phone' "$CONFIG_FILE")
META_GITHUB=$(jq -r '.meta.github' "$CONFIG_FILE")
META_LINKEDIN=$(jq -r '.meta.linkedin' "$CONFIG_FILE")
META_THEME_COLOR=$(jq -r '.meta.themeColor' "$CONFIG_FILE")

HERO_EYEBROW=$(jq -r '.hero.eyebrow' "$CONFIG_FILE")
HERO_HEADLINE=$(jq -r '.hero.headline' "$CONFIG_FILE")
HERO_SUBTEXT=$(jq -r '.hero.subtext' "$CONFIG_FILE")
HERO_CTA_PRIMARY_TEXT=$(jq -r '.hero.cta.primary.text' "$CONFIG_FILE")
HERO_CTA_PRIMARY_HREF=$(jq -r '.hero.cta.primary.href' "$CONFIG_FILE")
HERO_CTA_SECONDARY_TEXT=$(jq -r '.hero.cta.secondary.text' "$CONFIG_FILE")
HERO_CTA_SECONDARY_HREF=$(jq -r '.hero.cta.secondary.href' "$CONFIG_FILE")
HERO_CTA_SECONDARY_DOWNLOAD=$(jq -r '.hero.cta.secondary.download' "$CONFIG_FILE")

ABOUT_BIO_0=$(jq -r '.about.bio[0]' "$CONFIG_FILE")
ABOUT_BIO_1=$(jq -r '.about.bio[1]' "$CONFIG_FILE")
ABOUT_BIO_2=$(jq -r '.about.bio[2]' "$CONFIG_FILE")
ABOUT_PHOTO=$(jq -r '.about.photo' "$CONFIG_FILE")

# Fact cards
FACT_0_NUM=$(jq -r '.about.facts[0].number' "$CONFIG_FILE")
FACT_0_LABEL=$(jq -r '.about.facts[0].label' "$CONFIG_FILE")
FACT_1_NUM=$(jq -r '.about.facts[1].number' "$CONFIG_FILE")
FACT_1_LABEL=$(jq -r '.about.facts[1].label' "$CONFIG_FILE")
FACT_2_NUM=$(jq -r '.about.facts[2].number' "$CONFIG_FILE")
FACT_2_LABEL=$(jq -r '.about.facts[2].label' "$CONFIG_FILE")
FACT_3_NUM=$(jq -r '.about.facts[3].number' "$CONFIG_FILE")
FACT_3_LABEL=$(jq -r '.about.facts[3].label' "$CONFIG_FILE")

# Featured case study
FCS_ID=$(jq -r '.featuredCaseStudy.id' "$CONFIG_FILE")
FCS_TITLE=$(jq -r '.featuredCaseStudy.title' "$CONFIG_FILE")
FCS_SUBTITLE=$(jq -r '.featuredCaseStudy.subtitle' "$CONFIG_FILE")
FCS_DESC=$(jq -r '.featuredCaseStudy.description' "$CONFIG_FILE")
FCS_ROLE=$(jq -r '.featuredCaseStudy.role' "$CONFIG_FILE")
FCS_STACK=$(jq -r '.featuredCaseStudy.stack | join(", ")' "$CONFIG_FILE")
FCS_OUTCOME=$(jq -r '.featuredCaseStudy.outcome' "$CONFIG_FILE")
FCS_TECH_BADGE=$(jq -r '.featuredCaseStudy.techBadge' "$CONFIG_FILE")
FCS_CASE_STUDY=$(jq -r '.featuredCaseStudy.links.caseStudy' "$CONFIG_FILE")
FCS_GITHUB=$(jq -r '.featuredCaseStudy.links.github' "$CONFIG_FILE")

# Stats
STAT_0_VAL=$(jq -r '.featuredCaseStudy.stats[0].value' "$CONFIG_FILE")
STAT_0_LABEL=$(jq -r '.featuredCaseStudy.stats[0].label' "$CONFIG_FILE")
STAT_0_ACCENT=$(jq -r '.featuredCaseStudy.stats[0].accent' "$CONFIG_FILE")
STAT_1_VAL=$(jq -r '.featuredCaseStudy.stats[1].value' "$CONFIG_FILE")
STAT_1_LABEL=$(jq -r '.featuredCaseStudy.stats[1].label' "$CONFIG_FILE")
STAT_1_ACCENT=$(jq -r '.featuredCaseStudy.stats[1].accent' "$CONFIG_FILE")
STAT_2_VAL=$(jq -r '.featuredCaseStudy.stats[2].value' "$CONFIG_FILE")
STAT_2_LABEL=$(jq -r '.featuredCaseStudy.stats[2].label' "$CONFIG_FILE")
STAT_2_ACCENT=$(jq -r '.featuredCaseStudy.stats[2].accent' "$CONFIG_FILE")

# Chart data
CHART_DATA=$(jq -r '.featuredCaseStudy.chartData | join(",")' "$CONFIG_FILE")

# Projects
PROJECTS_JSON=$(jq -c '.projects' "$CONFIG_FILE")

# Skills
SKILLS_JSON=$(jq -c '.skills.categories' "$CONFIG_FILE")

# Process
PROCESS_JSON=$(jq -c '.process.steps' "$CONFIG_FILE")

# Experience
EXPERIENCE_JSON=$(jq -c '.experience' "$CONFIG_FILE")

# Education
EDU_DEGREE=$(jq -r '.education.degree' "$CONFIG_FILE")
EDU_SCHOOL=$(jq -r '.education.school' "$CONFIG_FILE")
EDU_PERIOD=$(jq -r '.education.period' "$CONFIG_FILE")
EDU_CGPA=$(jq -r '.education.cgpa' "$CONFIG_FILE")

# Certifications
CERTS_JSON=$(jq -c '.certifications' "$CONFIG_FILE")

# Exploring
EXPLORING_JSON=$(jq -c '.exploring' "$CONFIG_FILE")

# Contact
CONTACT_HEADLINE=$(jq -r '.contact.headline' "$CONFIG_FILE")
CONTACT_SUBTEXT=$(jq -r '.contact.subtext' "$CONFIG_FILE")
CONTACT_FORM_ACTION=$(jq -r '.contact.formAction' "$CONFIG_FILE")

# Footer
FOOTER_COPYRIGHT=$(jq -r '.footer.copyright' "$CONFIG_FILE")
FOOTER_EXPLORING=$(jq -r '.footer.exploring' "$CONFIG_FILE")

echo -e "${GREEN}✓ Extracted all config values${NC}"

# Now apply to index.html using sed
# This is a simplified version - in practice you might want a proper template engine

echo -e "${YELLOW}Note: This script extracts config values.${NC}"
echo -e "${YELLOW}To fully automate, you would need a template engine.${NC}"
echo -e "${YELLOW}For now, edit portfolio-config.json and manually update index.html,${NC}"
echo -e "${YELLOW}or use a tool like 'jq' + 'sed' for specific fields.${NC}"
echo ""
echo -e "${BLUE}Extracted key values:${NC}"
echo "  Name: $META_NAME"
echo "  Title: $META_TITLE"
echo "  Location: $META_LOCATION"
echo "  Hero headline: ${HERO_HEADLINE:0:50}..."
echo "  About bio paragraphs: 3"
echo "  Facts: 4"
echo "  Featured project: $FCS_TITLE"
echo "  Projects: $(echo "$PROJECTS_JSON" | jq length)"
echo "  Skills categories: $(echo "$SKILLS_JSON" | jq length)"
echo "  Experience entries: $(echo "$EXPERIENCE_JSON" | jq length)"
echo "  Certifications: $(echo "$CERTS_JSON" | jq length)"
echo ""
echo -e "${GREEN}Config validation complete!${NC}"
echo -e "${YELLOW}Next: Manually update index.html with these values, or build a template system.${NC}"
EOF

chmod +x /home/vishwa/Documents/portfolio-fsd/update-portfolio.sh
echo "Created update-portfolio.sh"