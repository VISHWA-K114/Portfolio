# Pre-Deployment Checklist

Complete all items before deploying to production.

---

## 🔧 Code Quality

- [ ] **HTML Validation**: No unclosed tags, proper nesting, semantic elements
- [ ] **CSS Validation**: No syntax errors, vendor prefixes where needed
- [ ] **JavaScript**: No console errors, strict mode, ES6+ compatibility
- [ ] **JSON Config**: `portfolio-config.json` validates, all required fields present
- [ ] **Sitemap/XML**: `sitemap.xml` valid, all URLs accessible
- [ ] **Robots.txt**: Valid syntax, correct sitemap reference

---

## 🎨 Visual & UX

- [ ] **Theme Toggle**: Works in both light/dark, persists in localStorage
- [ ] **Halftone Hero**: Loads, animates, hover reveal works, click burst works
- [ ] **Loading Animation**: Shows on fresh load, hides after min time
- [ ] **Responsive**: 375px, 768px, 1024px, 1440px breakpoints tested
- [ ] **Touch Devices**: Hover states have touch alternatives, no hover-only content
- [ ] **Reduced Motion**: All animations respect `prefers-reduced-motion`
- [ ] **Focus Visible**: All interactive elements have clear focus styles
- [ ] **Skip Link**: Works, first tab focus
- [ ] **Color Contrast**: 4.5:1 minimum for text, 3:1 for UI elements
- [ ] **Images**: Width/height attributes, alt text, optimized formats

---

## ♿ Accessibility (WCAG 2.1 AA)

- [ ] **Semantic HTML**: Proper heading hierarchy (h1→h2→h3)
- [ ] **ARIA Labels**: All icon-only buttons, form inputs
- [ ] **Form Labels**: Visible labels, proper `for`/`id` association
- [ ] **Keyboard Navigation**: Tab order logical, no traps
- [ ] **Focus Management**: Modal/dialog focus handling
- [ ] **Screen Reader**: Tested with NVDA/VoiceOver
- [ ] **Color Independence**: Information not conveyed by color alone
- [ ] **Text Resize**: Works at 200% zoom
- [ ] **Language**: `lang="en"` on html, proper `lang` on mixed content

---

## ⚡ Performance

- [ ] **Lighthouse Score**: > 90 all categories
- [ ] **LCP**: < 2.5s (hero image preloaded)
- [ ] **FID**: < 100ms
- [ ] **CLS**: < 0.1
- [ ] **Images**: Optimized (WebP/AVIF), proper dimensions
- [ ] **Fonts**: Preconnected, `font-display: swap`
- [ ] **CSS/JS**: Minified in build
- [ ] **Compression**: Gzip/Brotli configured on server
- [ ] **Caching**: Static assets 1 year, HTML no-cache
- [ ] **Service Worker**: Registers, caches assets, offline works
- [ ] **Preload**: Hero image, fonts, critical CSS

---

## 🔒 Security

- [ ] **HTTPS Only**: HSTS header, no mixed content
- [ ] **Security Headers**: CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy
- [ ] **Permissions Policy**: Camera, mic, geolocation disabled
- [ ] **Form Endpoint**: Formspree validated, no sensitive data exposed
- [ ] **No Secrets**: No API keys, tokens in client code
- [ ] **Dependencies**: No known vulnerabilities (`npm audit`)
- [ ] **Content Security Policy**: Tested, nonces if inline scripts
- [ ] **Cookie Security**: Secure, SameSite, HttpOnly if used

---

## 🌐 SEO & Meta

- [ ] **Title Tag**: Unique, descriptive, < 60 chars
- [ ] **Meta Description**: Unique, compelling, < 160 chars
- [ ] **Open Graph**: og:title, og:description, og:image, og:url
- [ ] **Twitter Cards**: summary_large_image, title, description, image
- [ ] **JSON-LD**: Person schema, valid
- [ ] **Canonical URLs**: Set correctly
- [ ] **Sitemap**: All pages listed, lastmod accurate
- [ ] **Robots.txt**: Allows crawling, references sitemap
- [ ] **Structured Data**: Tested in Google Rich Results Test

---

## 📱 Cross-Browser Testing

- [ ] **Chrome** (latest)
- [ ] **Firefox** (latest)
- [ ] **Safari** (latest)
- [ ] **Edge** (latest)
- [ ] **Mobile Chrome** (Android)
- [ ] **Mobile Safari** (iOS)
- [ ] **Tablet** (iPad, Android tablet)

---

## 📝 Forms & Interactions

- [ ] **Contact Form**: Submits, validation works, success/error states
- [ ] **Formspree**: Receives submissions, email notification
- [ ] **Theme Toggle**: Persists, syncs across tabs
- [ ] **Nav Toggle**: Mobile menu opens/closes, focus trap
- [ ] **Smooth Scroll**: Works, offset for fixed header
- [ ] **Marquee**: Pauses on hover/focus, touch
- [ ] **Reveal Animations**: Staggered, performant

---

## 📦 Build & Deploy

- [ ] **Build Script**: Runs without errors
- [ ] **Dist Folder**: All required files present
- [ ] **Gzip/Brotli**: Assets compressed
- [ ] **Build Info**: Version, date, commit in build-info.json
- [ ] **Netlify/Vercel Config**: Matches platform
- [ ] **Environment Variables**: Set in platform dashboard
- [ ] **Custom Domain**: DNS configured, SSL active
- [ ] **Redirects**: Clean URLs work (/guidelines → /guidelines.html)

---

## 📊 Post-Deploy Verification

- [ ] **Live Site Loads**: No console errors
- [ ] **All Pages Accessible**: Home, Guidelines, Terms, 404
- [ ] **Forms Work**: Contact form submits
- [ ] **Analytics**: Events firing (GA/Plausible/Umami)
- [ ] **Search Console**: Sitemap submitted, no errors
- [ ] **Core Web Vitals**: Monitor in Search Console
- [ ] **Uptime Monitoring**: Configured (UptimeRobot, etc.)
- [ ] **Error Tracking**: Sentry/LogRocket if applicable

---

## 🚀 Go/No-Go Decision

| Criteria | Status |
|----------|--------|
| All critical checks pass | ☐ Yes / ☐ No |
| Performance budget met | ☐ Yes / ☐ No |
| Accessibility audit clean | ☐ Yes / ☐ No |
| Security headers configured | ☐ Yes / ☐ No |
| Stakeholder approval | ☐ Yes / ☐ No |

**Decision**: ☐ **APPROVED FOR DEPLOYMENT** / ☐ **BLOCKED**

---

**Reviewer**: _______________ **Date**: _______________ **Signature**: _______________