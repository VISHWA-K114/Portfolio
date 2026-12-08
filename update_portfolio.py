#!/usr/bin/env python3
"""
Portfolio Content Updater
Applies portfolio-config.json to index.html using a template approach.
"""

import json
import re
import sys
from pathlib import Path
from datetime import datetime

PORTFOLIO_DIR = Path(__file__).parent
CONFIG_FILE = PORTFOLIO_DIR / "portfolio-config.json"
INDEX_FILE = PORTFOLIO_DIR / "index.html"
TEMPLATE_FILE = PORTFOLIO_DIR / "index.template.html"

def load_config():
    with open(CONFIG_FILE) as f:
        return json.load(f)

def load_template():
    if TEMPLATE_FILE.exists():
        with open(TEMPLATE_FILE) as f:
            return f.read()
    # If no template, read current index.html
    with open(INDEX_FILE) as f:
        return f.read()

def render_template(template, config):
    """Replace template placeholders with config values."""
    # Meta
    template = template.replace("{{META_NAME}}", config["meta"]["name"])
    template = template.replace("{{META_TITLE}}", config["meta"]["title"])
    template = template.replace("{{META_LOCATION}}", config["meta"]["location"])
    template = template.replace("{{META_EMAIL}}", config["meta"]["email"])
    template = template.replace("{{META_PHONE}}", config["meta"]["phone"])
    template = template.replace("{{META_GITHUB}}", config["meta"]["github"])
    template = template.replace("{{META_LINKEDIN}}", config["meta"]["linkedin"])
    template = template.replace("{{META_THEME_COLOR}}", config["meta"]["themeColor"])

    # Hero
    template = template.replace("{{HERO_EYEBROW}}", config["hero"]["eyebrow"])
    template = template.replace("{{HERO_HEADLINE}}", config["hero"]["headline"])
    template = template.replace("{{HERO_SUBTEXT}}", config["hero"]["subtext"])
    template = template.replace("{{HERO_CTA_PRIMARY_TEXT}}", config["hero"]["cta"]["primary"]["text"])
    template = template.replace("{{HERO_CTA_PRIMARY_HREF}}", config["hero"]["cta"]["primary"]["href"])
    template = template.replace("{{HERO_CTA_SECONDARY_TEXT}}", config["hero"]["cta"]["secondary"]["text"])
    template = template.replace("{{HERO_CTA_SECONDARY_HREF}}", config["hero"]["cta"]["secondary"]["href"])

    # About
    template = template.replace("{{ABOUT_PHOTO}}", config["about"]["photo"])
    template = template.replace("{{ABOUT_BIO_0}}", config["about"]["bio"][0])
    template = template.replace("{{ABOUT_BIO_1}}", config["about"]["bio"][1])
    template = template.replace("{{ABOUT_BIO_2}}", config["about"]["bio"][2])

    # Facts
    for i, fact in enumerate(config["about"]["facts"]):
        template = template.replace(f"{{{{FACT_{i}_NUM}}}}", fact["number"])
        template = template.replace(f"{{{{FACT_{i}_LABEL}}}}", fact["label"])

    # Featured case study
    fcs = config["featuredCaseStudy"]
    template = template.replace("{{FCS_ID}}", fcs["id"])
    template = template.replace("{{FCS_TITLE}}", fcs["title"])
    template = template.replace("{{FCS_SUBTITLE}}", fcs["subtitle"])
    template = template.replace("{{FCS_DESC}}", fcs["description"])
    template = template.replace("{{FCS_ROLE}}", fcs["role"])
    template = template.replace("{{FCS_STACK}}", ", ".join(fcs["stack"]))
    template = template.replace("{{FCS_OUTCOME}}", fcs["outcome"])
    template = template.replace("{{FCS_TECH_BADGE}}", fcs["techBadge"])
    template = template.replace("{{FCS_CASE_STUDY}}", fcs["links"]["caseStudy"])
    template = template.replace("{{FCS_GITHUB}}", fcs["links"]["github"])

    # Stats
    for i, stat in enumerate(fcs["stats"]):
        template = template.replace(f"{{{{STAT_{i}_VAL}}}}", stat["value"])
        template = template.replace(f"{{{{STAT_{i}_LABEL}}}}", stat["label"])
        accent_class = "accent" if stat.get("accent") else ""
        template = template.replace(f"{{{{STAT_{i}_CLASS}}}}", accent_class)

    # Chart data
    template = template.replace("{{CHART_DATA}}", ",".join(map(str, fcs["chartData"])))

    # Projects
    projects_html = []
    for p in config["projects"]:
        tags = "".join(f'<span class="tag">{t}</span>' for t in p["stack"])
        links = []
        for key, val in p["links"].items():
            ext = ' target="_blank" rel="noopener"' if val.startswith("http") else ""
            dw = ' download' if key == "caseStudy" else ""
            links.append(f'<a href="{val}" class="btn btn-{"primary" if key=="caseStudy" else "secondary"}"{ext}{dw}>{key.title()}</a>')
        links_html = "".join(links)

        featured_badge = '<span class="project-badge project-badge--featured">FEATURED</span>' if p.get("featured") else ""

        projects_html.append(f'''
        <article class="project project-card" id="project-{p['id']}">
          <div class="project-visual project-visual--{p['visual']['type']}">{featured_badge}</div>
          <div class="project-content">
            <h3 class="project-title">{p['title']}</h3>
            <p class="project-problem">{p['problem']}</p>
            <div class="project-tags">{tags}</div>
            <p class="project-outcome">{p['outcome']}</p>
            <div class="project-actions">{links_html}</div>
          </div>
        </article>''')

    template = template.replace("{{PROJECTS_GRID}}", "\n".join(projects_html))

    # Skills
    skills_html = []
    for cat in config["skills"]["categories"]:
        pills = "".join(f'<span class="pill">{item}</span>' for item in cat["items"])
        skills_html.append(f'''
        <article class="capability-card">
          <div class="capability-icon"><svg class="icon icon--{cat['icon']} icon-2xl icon-accent"></svg></div>
          <h3>{cat['name']}</h3>
          <p>Clean, responsive interfaces from design to browser.</p>
          <div class="skill-pills">{pills}</div>
        </article>''')
    template = template.replace("{{SKILLS_GRID}}", "\n".join(skills_html))

    # Process
    process_html = []
    for step in config["process"]["steps"]:
        process_html.append(f'''
        <article class="process-step">
          <p class="step-number">{step["number"]}</p>
          <h3>{step["title"]}</h3>
          <p>{step["description"]}</p>
        </article>
        <div class="process-connector" aria-hidden="true"></div>''')
    # Remove last connector
    if process_html:
        process_html.pop()
    template = template.replace("{{PROCESS_STEPS}}", "\n".join(process_html))

    # Experience
    exp_html = []
    for exp in config["experience"]:
        bullets = "\n".join(f'<li>{b}</li>' for b in exp["bullets"])
        exp_html.append(f'''
        <article class="timeline-item">
          <div class="timeline-marker"></div>
          <div class="timeline-content">
            <time class="timeline-date" datetime="{exp["date"].split("–")[0].strip()}">{exp["date"]}</time>
            <h3 class="timeline-title">{exp["title"]}</h3>
            <p class="timeline-company">{exp["company"]}</p>
            <ul class="timeline-bullets">{bullets}</ul>
          </div>
        </article>''')
    template = template.replace("{{EXPERIENCE_ITEMS}}", "\n".join(exp_html))

    # Education
    edu = config["education"]
    template = template.replace("{{EDU_DEGREE}}", edu["degree"])
    template = template.replace("{{EDU_SCHOOL}}", edu["school"])
    template = template.replace("{{EDU_PERIOD}}", edu["period"])
    template = template.replace("{{EDU_CGPA}}", edu["cgpa"])

    # Certifications
    certs_html = []
    for c in config["certifications"]:
        certs_html.append(f'''
        <article class="cert-card">
          <div class="cert-icon"><svg class="icon icon--{c['icon']} icon-xl icon-accent"></svg></div>
          <h4 class="cert-name">{c["name"]}</h4>
          <p class="cert-issuer">{c["issuer"]} · {c["year"]}</p>
          <p class="cert-why">{c["description"]}</p>
        </article>''')
    template = template.replace("{{CERTS_GRID}}", "\n".join(certs_html))

    # Exploring
    explore_html = []
    for e in config["exploring"]:
        explore_html.append(f'''
        <article class="exploration-card">
          <div class="exploration-icon"><svg class="icon icon--{e['icon']} icon-3xl icon-accent"></svg></div>
          <h3>{e["title"]}</h3>
          <p>{e["description"]}</p>
        </article>''')
    template = template.replace("{{EXPLORING_GRID}}", "\n".join(explore_html))

    # Contact
    ct = config["contact"]
    template = template.replace("{{CONTACT_HEADLINE}}", ct["headline"])
    template = template.replace("{{CONTACT_SUBTEXT}}", ct["subtext"])
    template = template.replace("{{CONTACT_FORM_ACTION}}", ct["formAction"])

    contact_links = []
    for link in ct["links"]:
        ext = ' target="_blank" rel="noopener"' if link.get("external") else ""
        contact_links.append(f'<li><a href="{link["href"]}"{ext}><span class="icon icon--{link["icon"]} icon-md icon-muted"></span> {link["text"]}</a></li>')
    template = template.replace("{{CONTACT_LINKS}}", "\n".join(contact_links))

    # Footer
    ft = config["footer"]
    template = template.replace("{{FOOTER_COPYRIGHT}}", ft["copyright"])
    template = template.replace("{{FOOTER_EXPLORING}}", ft["exploring"])

    footer_links = []
    for link in ft["links"]:
        ext = ' target="_blank" rel="noopener"' if link.get("external") else ""
        dw = ' download' if link.get("download") else ""
        current = ' aria-current="page"' if link.get("current") else ""
        footer_links.append(f'<a href="{link["href"]}"{ext}{dw}{current}>{link["text"]}</a>')
    template = template.replace("{{FOOTER_LINKS}}", "\n        ".join(footer_links))

    return template

def main():
    print("🔄 Loading config...")
    config = load_config()

    print("📄 Loading template...")
    template = load_template()

    print("✨ Rendering...")
    output = render_template(template, config)

    # Backup
    backup = INDEX_FILE.with_suffix(f".html.backup.{datetime.now():%Y%m%d-%H%M%S}")
    INDEX_FILE.rename(backup)
    print(f"💾 Backed up to {backup.name}")

    # Write
    with open(INDEX_FILE, "w") as f:
        f.write(output)

    print(f"✅ Updated {INDEX_FILE.name}")
    print("🎉 Done! Test with: python3 -m http.server 8080")

if __name__ == "__main__":
    main()