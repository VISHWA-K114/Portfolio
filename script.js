/* ==========================================================================
   PORTFOLIO — VISHWA K
   Vanilla JavaScript: interactions, animations, form handling
   ========================================================================== */

(function () {
  'use strict';

  // -------------------------------------------------------------------------
  // 0. UTILITIES & CONSTANTS
  // -------------------------------------------------------------------------
  const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const isTouchDevice = window.matchMedia('(hover: none), (pointer: coarse)').matches;

  const $ = (sel, ctx = document) => ctx.querySelector(sel);
  const $$ = (sel, ctx = document) => Array.from(ctx.querySelectorAll(sel));

  // -------------------------------------------------------------------------
  // 0.1 THEME MANAGEMENT
  // -------------------------------------------------------------------------
  const THEME_KEY = 'portfolio-theme';
  const DARK_CLASS = 'dark';
  const SWITCHING_CLASS = 'theme-switching';

  function getSystemTheme() {
    return window.matchMedia('(prefers-color-scheme: dark)').matches ? DARK_CLASS : 'light';
  }

  function getStoredTheme() {
    try {
      return localStorage.getItem(THEME_KEY);
    } catch {
      return null;
    }
  }

  function setStoredTheme(theme) {
    try {
      localStorage.setItem(THEME_KEY, theme);
    } catch {
      // Ignore storage errors (e.g., private browsing)
    }
  }

  function applyTheme(theme, skipTransition = false) {
    const html = document.documentElement;
    if (skipTransition) html.classList.add(SWITCHING_CLASS);

    if (theme === DARK_CLASS) {
      html.setAttribute('data-theme', DARK_CLASS);
      $('#theme-toggle')?.setAttribute('aria-label', 'Switch to light mode');
      $('#theme-toggle')?.setAttribute('aria-checked', 'true');
    } else {
      html.removeAttribute('data-theme');
      $('#theme-toggle')?.setAttribute('aria-label', 'Switch to dark mode');
      $('#theme-toggle')?.setAttribute('aria-checked', 'false');
    }

    // Force reflow to ensure transition disabling works
    if (skipTransition) {
      html.offsetHeight; // trigger reflow
      html.classList.remove(SWITCHING_CLASS);
    }
  }

  function initTheme() {
    const stored = getStoredTheme();
    const system = getSystemTheme();
    const initialTheme = stored || system;
    applyTheme(initialTheme, true); // skip transition on initial load

    // Listen for system theme changes (only if user hasn't set a preference)
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
      if (!getStoredTheme()) {
        applyTheme(e.matches ? DARK_CLASS : 'light');
      }
    });

    // Theme toggle button
    const toggle = $('#theme-toggle');
    if (toggle) {
      toggle.addEventListener('click', () => {
        const currentTheme = document.documentElement.getAttribute('data-theme') === DARK_CLASS ? DARK_CLASS : 'light';
        const newTheme = currentTheme === DARK_CLASS ? 'light' : DARK_CLASS;
        setStoredTheme(newTheme);
        applyTheme(newTheme);
      });
    }
  }

  // -------------------------------------------------------------------------
  // 1. CUSTOM CURSOR DOT (desktop only)
  // -------------------------------------------------------------------------
  function initCursorDot() {
    if (prefersReducedMotion || isTouchDevice) return;

    const dot = $('.cursor-dot');
    if (!dot) return;

    let mouseX = 0, mouseY = 0;
    let dotX = 0, dotY = 0;
    let rafId = null;

    function animate() {
      dotX += (mouseX - dotX) * 0.2;
      dotY += (mouseY - dotY) * 0.2;
      dot.style.transform = `translate(${dotX - 5}px, ${dotY - 5}px)`;
      rafId = requestAnimationFrame(animate);
    }

    document.addEventListener('mousemove', (e) => {
      mouseX = e.clientX;
      mouseY = e.clientY;
      if (!dot.classList.contains('visible')) dot.classList.add('visible');
    });

    document.addEventListener('mouseleave', () => dot.classList.remove('visible'));
    document.addEventListener('mouseenter', () => dot.classList.add('visible'));

    animate();
  }

  // -------------------------------------------------------------------------
  // 2. STICKY NAV + SCROLL SHADOW
  // -------------------------------------------------------------------------
  function initNav() {
    const nav = $('.nav');
    if (!nav) return;

    let lastScrollY = window.scrollY;
    const threshold = 20;

    function onScroll() {
      const currentY = window.scrollY;
      if (currentY > threshold) nav.classList.add('scrolled');
      else nav.classList.remove('scrolled');
      lastScrollY = currentY;
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll(); // initial check
  }

  // -------------------------------------------------------------------------
  // 3. HAMBURGER MENU TOGGLE
  // -------------------------------------------------------------------------
  function initHamburger() {
    const toggle = $('.nav-toggle');
    const menu = $('#nav-menu');
    if (!toggle || !menu) return;

    function closeMenu() {
      toggle.setAttribute('aria-expanded', 'false');
      menu.classList.remove('open');
      document.body.style.overflow = '';
    }

    function openMenu() {
      toggle.setAttribute('aria-expanded', 'true');
      menu.classList.add('open');
      document.body.style.overflow = 'hidden';
    }

    toggle.addEventListener('click', () => {
      const expanded = toggle.getAttribute('aria-expanded') === 'true';
      expanded ? closeMenu() : openMenu();
    });

    // Close on link click
    $$('.nav-link', menu).forEach(link => {
      link.addEventListener('click', closeMenu);
    });

    // Close on Escape
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && menu.classList.contains('open')) {
        closeMenu();
        toggle.focus();
      }
    });

    // Close when clicking outside menu (on backdrop)
    document.addEventListener('click', (e) => {
      if (menu.classList.contains('open') &&
          !menu.contains(e.target) &&
          !toggle.contains(e.target)) {
        closeMenu();
      }
    });

    // Close menu on resize if desktop breakpoint reached
    let resizeTimer;
    window.addEventListener('resize', () => {
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(() => {
        if (window.innerWidth > 768 && menu.classList.contains('open')) {
          closeMenu();
        }
      }, 100);
    });

    // Trap focus inside menu when open (accessibility)
    menu.addEventListener('keydown', (e) => {
      if (!menu.classList.contains('open') || e.key !== 'Tab') return;

      const focusableElements = menu.querySelectorAll(
        'a[href], button, textarea, input, select, [tabindex]:not([tabindex="-1"])'
      );
      const firstEl = focusableElements[0];
      const lastEl = focusableElements[focusableElements.length - 1];

      if (e.shiftKey && document.activeElement === firstEl) {
        e.preventDefault();
        lastEl.focus();
      } else if (!e.shiftKey && document.activeElement === lastEl) {
        e.preventDefault();
        firstEl.focus();
      }
    });
  }

  // -------------------------------------------------------------------------
  // 4. SMOOTH SCROLL + ACTIVE NAV LINK HIGHLIGHT
  // -------------------------------------------------------------------------
  function initActiveNav() {
    const sections = $$('main section[id]');
    const navLinks = $$('.nav-link');
    if (!sections.length || !navLinks.length) return;

    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          const id = entry.target.getAttribute('id');
          navLinks.forEach(link => {
            link.classList.toggle('active', link.getAttribute('href') === `#${id}`);
          });
        }
      });
    }, { rootMargin: '-40% 0px -55% 0px', threshold: 0 });

    sections.forEach(section => observer.observe(section));
  }

  // -------------------------------------------------------------------------
  // 5. REVEAL ANIMATIONS (IntersectionObserver)
  // -------------------------------------------------------------------------
  function initReveal() {
    if (prefersReducedMotion) {
      $$('.reveal').forEach(el => el.classList.add('visible'));
      return;
    }

    const revealElements = $$('.reveal');
    if (!revealElements.length) return;

    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('visible');
          observer.unobserve(entry.target);
        }
      });
    }, { rootMargin: '0px 0px -10% 0px', threshold: 0.1 });

    revealElements.forEach(el => observer.observe(el));
  }

  // -------------------------------------------------------------------------
  // 6. HERO MARQUEE — DUPLICATE FOR SEAMLESS LOOP
  // -------------------------------------------------------------------------
  function initMarquee() {
    const track = $('#marquee-track');
    const marquee = $('.hero-marquee');
    if (!track || !marquee) return;

    const skills = [
      'React', 'Java', 'Python', 'SQL', 'MongoDB', 'Node.js',
      'JavaScript', 'HTML/CSS', 'Git', 'GitHub', 'Figma', 'VS Code'
    ];

    function createPill(text) {
      const span = document.createElement('span');
      span.className = 'marquee-pill';
      span.textContent = text;
      span.setAttribute('aria-hidden', 'true');
      return span;
    }

    // Create two sets for seamless loop
    skills.forEach(text => track.appendChild(createPill(text)));
    skills.forEach(text => track.appendChild(createPill(text)));

    // Pause on hover (desktop) and touch (mobile)
    let isPaused = false;

    function pause() {
      if (!isPaused) {
        track.style.animationPlayState = 'paused';
        isPaused = true;
      }
    }

    function resume() {
      if (isPaused) {
        track.style.animationPlayState = 'running';
        isPaused = false;
      }
    }

    marquee.addEventListener('mouseenter', pause);
    marquee.addEventListener('mouseleave', resume);
    marquee.addEventListener('touchstart', pause, { passive: true });
    marquee.addEventListener('touchend', resume, { passive: true });

    // Pause when tab is not visible (performance)
    document.addEventListener('visibilitychange', () => {
      if (document.hidden) pause();
      else resume();
    });
  }

  // -------------------------------------------------------------------------
  // 7. CONTACT FORM — AJAX SUBMIT (Formspree)
  // -------------------------------------------------------------------------
  function initContactForm() {
    const form = $('#contactForm');
    const statusEl = $('.form-status', form);
    if (!form) return;

    form.addEventListener('submit', async (e) => {
      e.preventDefault();

      const submitBtn = $('.btn-submit', form);
      const originalText = submitBtn.textContent;
      submitBtn.disabled = true;
      submitBtn.textContent = 'Sending…';
      statusEl.textContent = '';
      statusEl.className = 'form-status';

      const formData = new FormData(form);

      try {
        const response = await fetch(form.action, {
          method: 'POST',
          body: formData,
          headers: { 'Accept': 'application/json' }
        });

        if (response.ok) {
          statusEl.textContent = 'Message sent — thank you!';
          statusEl.classList.add('success');
          form.reset();
        } else {
          const data = await response.json().catch(() => ({}));
          throw new Error(data.error || 'Submission failed');
        }
      } catch (err) {
        statusEl.textContent = 'Something went wrong. Please try again or email directly.';
        statusEl.classList.add('error');
        console.error('Form submit error:', err);
      } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = originalText;
      }
    });
  }

  // -------------------------------------------------------------------------
  // 8. HERO SVG PULSE ANIMATIONS (CSS-driven, but ensure they run)
  // -------------------------------------------------------------------------
  // Animations are defined in CSS @keyframes and applied via .pulse classes.
  // No JS needed, but we can pause them if reduced motion.
  function initHeroPulses() {
    if (prefersReducedMotion) {
      $$('.pulse').forEach(el => el.style.animationPlayState = 'paused');
    }
  }

  // -------------------------------------------------------------------------
  // 9. PARALLAX / SUBTLE HERO BG MOVEMENT (optional, subtle)
  // -------------------------------------------------------------------------
  function initHeroParallax() {
    if (prefersReducedMotion || isTouchDevice) return;

    const bg = $('.hero-bg-photo');
    if (!bg) return;

    let ticking = false;
    function onMove(e) {
      if (ticking) return;
      ticking = true;
      requestAnimationFrame(() => {
        const x = (e.clientX / window.innerWidth - 0.5) * 20;
        const y = (e.clientY / window.innerHeight - 0.5) * 15;
        bg.style.transform = `translate(${x}px, ${y}px) scale(1.05)`;
        ticking = false;
      });
    }
    document.addEventListener('mousemove', onMove, { passive: true });
  }

  // -------------------------------------------------------------------------
  // 10. MOBILE FORM ENHANCEMENTS
  // -------------------------------------------------------------------------
  function initMobileFormEnhancements() {
    const form = $('#contactForm');
    if (!form) return;

    // Auto-focus first invalid field on submit
    form.addEventListener('submit', (e) => {
      const firstInvalid = form.querySelector(':invalid');
      if (firstInvalid) {
        firstInvalid.focus();
        firstInvalid.scrollIntoView({ behavior: 'smooth', block: 'center' });
      }
    });

    // Clear error status when user starts typing
    $$('input, textarea', form).forEach(field => {
      field.addEventListener('input', () => {
        const statusEl = $('.form-status', form);
        if (statusEl && statusEl.classList.contains('error')) {
          statusEl.textContent = '';
          statusEl.className = 'form-status';
        }
        field.style.borderColor = '';
      });
    });
  }

  // -------------------------------------------------------------------------
  // 10. LOADING OVERLAY — Halftone Logo Reveal
  // -------------------------------------------------------------------------
  function initLoadingOverlay() {
    const overlay = $('#loading-overlay');
    if (!overlay) return;

    // Generate halftone dot grid (12x12 = 144 dots)
    const dotsContainer = $('.loader-dots');
    if (dotsContainer) {
      const dotCount = 144;
      const fragment = document.createDocumentFragment();
      for (let i = 0; i < dotCount; i++) {
        const dot = document.createElement('div');
        dot.className = 'loader-dot';
        fragment.appendChild(dot);
      }
      dotsContainer.appendChild(fragment);
    }

    // Total animation duration: logo 2s + ring 2.2s + text fade 1.5s starting at 1.8s
    // Reduced for snappier feel
    const minLoadTime = 2500;
    const startTime = performance.now();

    function hideOverlay() {
      const elapsed = performance.now() - startTime;
      const remaining = Math.max(0, minLoadTime - elapsed);

      setTimeout(() => {
        overlay.classList.add('hidden');
        // Remove from DOM after transition
        setTimeout(() => {
          overlay.remove();
        }, 800);
      }, remaining);
    }

    // Hide when everything is loaded (including images, fonts, etc.)
    if (document.readyState === 'complete') {
      hideOverlay();
    } else {
      window.addEventListener('load', hideOverlay, { once: true });
    }

    // Fallback: force hide after 6s max
    setTimeout(hideOverlay, 6000);
  }

  // -------------------------------------------------------------------------
  // 11. INITIALIZE ALL
  // -------------------------------------------------------------------------
  function init() {
    // Initialize loading overlay immediately (before DOM ready)
    initLoadingOverlay();

    // DOM ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', init);
      return;
    }

    initTheme(); // Initialize theme first (before other components render)
    initCursorDot();
    initNav();
    initHamburger();
    initActiveNav();
    initReveal();
    initMarquee();
    initContactForm();
    initHeroPulses();
    initHeroParallax();
    initMobileFormEnhancements();

    // Ensure smooth scroll polyfill for older browsers (optional)
    // Not needed in modern browsers with scroll-behavior: smooth in CSS
  }

  init();
})();