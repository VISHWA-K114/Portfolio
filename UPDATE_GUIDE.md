# Portfolio Update Guide

This guide explains how to easily update your resume and portfolio content without modifying code.

---

## 📄 Updating Your Resume

### Method 1: Simple File Replacement (Recommended)

1. **Prepare your new resume** as a PDF file named `resume.pdf`
2. **Replace the file** at:
   ```
   /home/vishwa/Documents/portfolio-fsd/resume.pdf
   ```
3. **That's it!** The portfolio automatically uses the new file.

### Method 2: Using the Update Script

```bash
cd /home/vishwa/Documents/portfolio-fsd
./update-resume.sh /path/to/your/new-resume.pdf
```

### Method 3: Versioned Resumes (Keep History)

```bash
# Store versioned copies
cp /path/to/new-resume.pdf /home/vishwa/Documents/portfolio-fsd/resume/resume-2026-12.pdf
# Update current
cp /path/to/new-resume.pdf /home/vishwa/Documents/portfolio-fsd/resume.pdf
```

---

## 🎨 Updating Portfolio Content

### Quick Content Updates (No Code)

Edit `portfolio-config.json` for these common changes:

| Section | Config Key | Example |
|---------|------------|---------|
| Hero headline | `hero.headline` | `"Interfaces, logic & data—built end to end."` |
| Hero subtext | `hero.subtext` | `"Full-stack developer..."` |
| About bio | `about.bio` | Array of paragraphs |
| Skills | `skills.categories` | See config file |
| Projects | `projects` | Array of project objects |
| Experience | `experience` | Array of job objects |
| Education | `education` | Degree, school, dates |
| Certifications | `certifications` | Array of cert objects |
| Contact info | `contact` | Email, phone, links |

**After editing:** Run `./update-portfolio.sh` to apply changes.

### Adding a New Project

```json
{
  "id": "my-new-project",
  "title": "Project Name",
  "description": "Short description",
  "problem": "Problem statement",
  "role": "Your role",
  "stack": ["React", "Node.js", "MongoDB"],
  "outcome": "Result achieved",
  "links": {
    "github": "https://github.com/...",
    "demo": "https://demo.com",
    "caseStudy": "/projects/my-new-project/"
  },
  "featured": false
}
```

### Updating Skills

```json
"skills": {
  "categories": [
    {
      "name": "Programming Languages",
      "icon": "code",
      "items": ["Java", "Python", "TypeScript", "Go"]
    }
  ]
}
```

---

## 🔧 Advanced: Full Content Management

### Using the Portfolio Config

1. **Edit** `portfolio-config.json`
2. **Run** `./update-portfolio.sh`
3. **Commit** changes if using git

### Adding Case Study Pages

1. Create folder: `projects/your-project-name/`
2. Add `index.html` with case study content
3. Link in project config: `"caseStudy": "/projects/your-project-name/"`

---

## 🚀 Deployment Updates

### If Using Netlify/Vercel/Static Hosting

1. **Push to git** - auto-deploys on merge
2. **Or drag-drop** the folder to hosting dashboard

### If Using Custom Server

```bash
# Sync to server
rsync -avz --delete /home/vishwa/Documents/portfolio-fsd/ user@server:/var/www/portfolio/
```

---

## 📁 File Structure Reference

```
portfolio-fsd/
├── index.html                 # Main portfolio (auto-updated from config)
├── guidelines.html            # Community guidelines
├── terms.html                 # Terms & conditions
├── portfolio-config.json      # 👉 EDIT THIS for content updates
├── update-portfolio.sh        # Applies config changes
├── update-resume.sh           # Updates resume
├── resume.pdf                 # Current resume (replace directly)
├── resume/                    # Versioned resume storage
│   ├── resume-2026-12.pdf
│   └── README.md
├── background.md/             # Assets
│   ├── logo.png
│   └── background_image.png
├── photo.jpg                  # Profile photo
├── sw.js                      # Service worker
├── sitemap.xml                # SEO
├── robots.txt                 # Crawlers
└── .well-known/security.txt   # Security contact
```

---

## ⚡ Quick Commands

```bash
# Update resume
./update-resume.sh ~/Downloads/new-resume.pdf

# Update portfolio content
# 1. Edit portfolio-config.json
./update-portfolio.sh

# Check what changed
git diff

# Deploy (if using git)
git add -A && git commit -m "Update portfolio" && git push
```

---

## 🆘 Troubleshooting

| Issue | Solution |
|-------|----------|
| Resume not updating | Clear browser cache; check file is named `resume.pdf` |
| Config changes not showing | Run `./update-portfolio.sh` |
| Image not loading | Check path in `background.md/` folder |
| Theme not persisting | Check localStorage in DevTools |

---

## 📝 Notes

- **Always backup** before major changes
- **Test locally** before deploying: `python3 -m http.server 8080`
- **Keep resume.pdf** under 2MB for fast loading
- **Use descriptive commit messages** for git history