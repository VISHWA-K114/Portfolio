# Deployment Guide

This guide covers deploying the portfolio to various platforms.

---

## 🚀 Quick Start

```bash
# 1. Build the project
./build.sh

# 2. Test the build locally
cd dist && python3 -m http.server 8080
# Visit http://localhost:8080

# 3. Deploy to your chosen platform
```

---

## 🌐 Platform-Specific Deployment

### Netlify (Recommended - Easiest)

**Option 1: Drag & Drop**
1. Run `./build.sh`
2. Go to [app.netlify.com/drop](https://app.netlify.com/drop)
3. Drag the `dist` folder

**Option 2: Git Integration**
1. Push repo to GitHub
2. Connect repo in Netlify
3. Build settings:
   - Build command: `./build.sh`
   - Publish directory: `dist`
4. Add environment variables if needed

**netlify.toml** (auto-configured):
```toml
[build]
  command = "./build.sh"
  publish = "dist"

[[headers]]
  for = "/*"
  [headers.values]
    X-Frame-Options = "DENY"
    X-Content-Type-Options = "nosniff"
    Referrer-Policy = "strict-origin-when-cross-origin"
    Permissions-Policy = "camera=(), microphone=(), geolocation=()"

[[headers]]
  for = "/sw.js"
  [headers.values]
    Service-Worker-Allowed = "/"

[[redirects]]
  from = "/guidelines"
  to = "/guidelines.html"
  status = 200

[[redirects]]
  from = "/terms"
  to = "/terms.html"
  status = 200
```

---

### Vercel

**Option 1: Vercel CLI**
```bash
npm i -g vercel
cd dist
vercel --prod
```

**Option 2: Git Integration**
1. Push to GitHub
2. Import in Vercel
3. Framework: "Other"
4. Build command: `./build.sh`
4. Output directory: `dist`

**vercel.json**:
```json
{
  "buildCommand": "./build.sh",
  "outputDirectory": "dist",
  "framework": null,
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        { "key": "X-Frame-Options", "value": "DENY" },
        { "key": "X-Content-Type-Options", "value": "nosniff" }
      ]
    },
    {
      "source": "/sw.js",
      "headers": [{ "key": "Service-Worker-Allowed", "value": "/" }]
    }
  ],
  "rewrites": [
    { "source": "/guidelines", "destination": "/guidelines.html" },
    { "source": "/terms", "destination": "/terms.html" }
  ]
}
```

---

### GitHub Pages

```bash
# 1. Build
./build.sh

# 2. Deploy to gh-pages branch
cd dist
git init
git add -A
git commit -m "Deploy $(date)"
git push -f git@github.com:USERNAME/REPO.git master:gh-pages
```

**GitHub Actions** (`.github/workflows/deploy.yml`):
```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build
        run: ./build.sh
      - uses: actions/upload-pages-artifact@v3
        with:
          path: dist

  deploy:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/deploy-pages@v4
```

---

### Docker

**Dockerfile**:
```dockerfile
# Build stage
FROM node:20-alpine AS builder
WORKDIR /app
COPY . .
RUN ./build.sh

# Production stage
FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

**nginx.conf**:
```nginx
server {
    listen 80;
    server_name localhost;
    root /usr/share/nginx/html;
    index index.html;

    # Security headers
    add_header X-Frame-Options "DENY";
    add_header X-Content-Type-Options "nosniff";
    add_header Referrer-Policy "strict-origin-when-cross-origin";

    # Service Worker
    location /sw.js {
        add_header Service-Worker-Allowed "/";
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }

    # Gzip
    gzip on;
    gzip_types text/plain text/css application/javascript application/json image/svg+xml;
    gzip_min_length 1000;

    # Brotli (if compiled with --with-http_brotli_module)
    # brotli on;
    # brotli_types text/plain text/css application/javascript;

    # Static assets caching
    location ~* \.(jpg|jpeg|png|gif|ico|pdf|webp|avif)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    location ~* \.(css|js)$ {
        expires 1y;
        add_header Cache-Control "public";
    }

    # HTML no cache
    location ~* \.html$ {
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Clean URLs
    rewrite ^/guidelines$ /guidelines.html last;
    rewrite ^/terms$ /terms.html last;
}
```

**Build & Run**:
```bash
docker build -t portfolio .
docker run -p 8080:80 portfolio
# Visit http://localhost:8080
```

---

### AWS S3 + CloudFront

```bash
# 1. Build
./build.sh

# 2. Sync to S3
aws s3 sync dist/ s3://your-bucket-name \
  --delete \
  --cache-control "public, max-age=31536000" \
  --exclude "*.html" \
  --exclude "sw.js" \
  --exclude "sitemap.xml" \
  --exclude "robots.txt"

# 3. Upload HTML with no-cache
aws s3 cp dist/index.html s3://your-bucket-name/index.html \
  --cache-control "no-cache, no-store, must-revalidate" \
  --content-type "text/html"

aws s3 cp dist/sw.js s3://your-bucket-name/sw.js \
  --cache-control "no-cache, no-store, must-revalidate" \
  --content-type "application/javascript"

# 4. Invalidate CloudFront
aws cloudfront create-invalidation --distribution-id YOUR_DIST_ID --paths "/*"
```

---

### Firebase Hosting

```bash
# 1. Install CLI
npm i -g firebase-tools

# 2. Login & init
firebase login
firebase init hosting
# Public directory: dist
# Single-page app: No
# Overwrite index.html: No

# 3. Deploy
firebase deploy
```

**firebase.json**:
```json
{
  "hosting": {
    "public": "dist",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "headers": [
      {
        "source": "**/*",
        "headers": [
          {"key": "X-Frame-Options", "value": "DENY"},
          {"key": "X-Content-Type-Options", "value": "nosniff"}
        ]
      },
      {
        "source": "/sw.js",
        "headers": [{"key": "Service-Worker-Allowed", "value": "/"}]
      }
    ],
    "rewrites": [
      {"source": "/guidelines", "destination": "/guidelines.html"},
      {"source": "/terms", "destination": "/terms.html"}
    ]
  }
}
```

---

## ⚙️ Environment Configuration

### Required Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `FORM_ENDPOINT` | Yes | Formspree endpoint URL |
| `GA_MEASUREMENT_ID` | No | Google Analytics ID |
| `SITE_URL` | Yes | Production URL (e.g., `https://vishwa-k.dev`) |

### Platform-Specific Setup

**Netlify**: Site Settings → Environment Variables
**Vercel**: Project Settings → Environment Variables
**GitHub Pages**: Repository Settings → Secrets → Actions
**Docker**: `--env-file .env` or Docker secrets
**AWS**: Parameter Store / Secrets Manager

---

## 🔒 Security Checklist

- [ ] HTTPS enforced (HSTS header)
- [ ] CSP header configured
- [ ] Security headers present (X-Frame-Options, etc.)
- [ ] Service Worker registered securely
- [ ] Form endpoint validated (Formspree)
- [ ] No sensitive data in client-side code
- [ ] Dependencies scanned for vulnerabilities
- [ ] Content Security Policy tested

---

## 📊 Performance Checklist

- [ ] Images optimized (WebP/AVIF)
- [ ] CSS/JS minified (build script does this)
- [ ] Gzip/Brotli compression enabled
- [ ] Static assets cached (1 year)
- [ ] HTML no-cache headers
- [ ] Service Worker caches assets
- [ ] Preload critical resources
- [ ] DNS prefetch for external domains
- [ ] Lighthouse score > 90

---

## 🧪 Pre-Deployment Testing

```bash
# 1. Build
./build.sh

# 2. Test locally
cd dist && python3 -m http.server 8080

# 3. Run Lighthouse
npx lighthouse http://localhost:8080 --view

# 4. Test Service Worker
# - Open DevTools → Application → Service Workers
# - Check "Update on reload"
# - Test offline mode

# 5. Test forms
# - Submit contact form
# - Verify Formspree receives it

# 6. Test all pages
# - / (home)
# - /guidelines.html
# - /terms.html
# - /resume.pdf download

# 7. Cross-browser test
# - Chrome, Firefox, Safari, Edge
# - Mobile responsive
```

---

## 📦 Post-Deployment

1. **Verify live site**
2. **Submit sitemap** to Google Search Console
3. **Set up analytics** (GA4 / Plausible / Umami)
4. **Monitor** Core Web Vitals
5. **Set up uptime monitoring** (UptimeRobot, Pingdom)
6. **Configure error tracking** (Sentry, if needed)

---

## 🔄 Rollback Procedure

```bash
# Netlify/Vercel: Dashboard → Deploys → Rollback
# GitHub Pages: Revert commit & redeploy
# Docker: docker tag portfolio:previous portfolio:latest && docker push
# Firebase: firebase hosting:clone SOURCE_SITE:VERSION_ID TARGET_SITE
```

---

## 📞 Support

For deployment issues:
- Check platform status pages
- Review build logs
- Verify environment variables
- Check DNS propagation (if custom domain)