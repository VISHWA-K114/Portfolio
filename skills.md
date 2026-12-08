# OpenCode Shared Skills Configuration

This file organizes all installed skills in the shared location for use by any OpenCode project. Each skill provides specialized capabilities for different aspects of web development.

**Shared Location:** `/home/vishwa/Documents/opencode-shared/.agents/skills/`

---

## Installed Skills

### 1. frontend-design
**Source:** `anthropics/skills`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/frontend-design/`  
**Purpose:** Guidance for distinctive, intentional visual design when building new UI or reshaping an existing one. Helps with aesthetic direction, typography, and making choices that don't read as templated defaults.

**When to use:**
- Designing new pages or components
- Creating a visual identity for the project
- Typography and color palette decisions
- Layout and composition choices
- Avoiding generic/AI-default design patterns

---

### 2. web-design-guidelines
**Source:** `vercel-labs/agent-skills`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/web-design-guidelines/`  
**Purpose:** Review UI code for Web Interface Guidelines compliance. Covers spacing, typography, interaction, accessibility, and responsive design.

**When to use:**
- Reviewing UI for accessibility compliance
- Auditing design against best practices
- Checking spacing, typography, contrast
- Verifying responsive behavior
- Pre-delivery UI quality checks

---

### 3. ui-ux-pro-max
**Source:** `nextlevelbuilder/ui-ux-pro-max-skill`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/ui-ux-pro-max/`  
**Purpose:** Comprehensive UI/UX design intelligence with 80 searchable styles, 194 product palettes, 74 font pairings, 141 UX guidelines, 20 GSAP presets, 25 chart types, and 23 technology stacks.

**When to use:**
- New project/page visual direction (use `--design-system`)
- Component-level UX bugs or improvements
- Accessibility, touch targets, interaction patterns
- Animation and motion design (GSAP)
- Color, typography, layout decisions
- Stack-specific implementation guidance (React, Next.js, Tailwind, etc.)
- Design tokens generation (CSS variables or W3C DTCG JSON)

**Key commands:**
```bash
# Generate design system for new project
python scripts/search.py "<product_type> <industry> <keywords>" --design-system -p "Project Name"

# Targeted UX concern
python scripts/search.py "<keyword>" --domain ux

# Stack-specific guidance
python scripts/search.py "<keyword>" --stack nextjs
```

---

### 4. supabase
**Source:** `supabase/agent-skills`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/supabase/`  
**Purpose:** Complete Supabase guidance covering Database, Auth, Edge Functions, Realtime, Storage, Vectors, Cron, Queues, and all client integrations.

**When to use:**
- Any Supabase-related task (Database, Auth, Edge Functions, Realtime, Storage)
- Schema design, migrations, RLS policies
- Supabase CLI or MCP server usage
- Debugging Supabase errors (HTTP, Postgres, RLS, Edge Functions)
- Security audits for auth, RLS, views, storage
- Declarative schemas or imperative migrations

**Key principles:**
- Always verify against changelog and current docs
- Enable RLS on every exposed table
- Never use `user_metadata` for authorization
- Use `TO authenticated` with ownership predicates
- Prefer `SECURITY INVOKER` functions

---

### 5. webapp-testing
**Source:** `anthropics/skills`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/webapp-testing/`  
**Purpose:** Toolkit for interacting with and testing local web applications using Playwright. Supports verifying frontend functionality, debugging UI behavior, capturing screenshots, and viewing browser logs.

**When to use:**
- Writing Playwright tests for web applications
- Automating browser interactions
- Visual regression testing
- Debugging UI behavior
- Capturing console logs during automation
- Testing static HTML or dynamic webapps

**Helper scripts:**
- `scripts/with_server.py` - Manages server lifecycle for testing

---

### 6. agent-browser
**Source:** `vercel-labs/agent-browser`  
**Path:** `/home/vishwa/Documents/opencode-shared/.agents/skills/agent-browser/`  
**Purpose:** Fast browser automation CLI for AI agents. Chrome/Chromium via CDP with accessibility-tree snapshots and compact `@eN` element refs. Use for navigating pages, filling forms, clicking buttons, taking screenshots, extracting data, testing web apps, or automating any browser task. Also supports Electron desktop apps (VS Code, Slack, Discord, Figma, Notion, Spotify), Slack automation, exploratory testing, and cloud browsers (Vercel Sandbox, AWS Bedrock AgentCore).

**When to use:**
- Browser automation tasks (navigate, click, fill, screenshot, scrape)
- Testing web applications programmatically
- Automating Electron desktop apps
- Slack workspace automation
- Exploratory testing, QA, bug hunts
- Running browser automation in Vercel Sandbox or AWS AgentCore

**Key commands:**
```bash
# Install CLI
npm i -g agent-browser && agent-browser install

# Load core workflow (REQUIRED before first use)
agent-browser skills get core

# Specialized skills
agent-browser skills get electron    # Electron apps (VS Code, Slack, etc.)
agent-browser skills get slack       # Slack automation
agent-browser skills get dogfood     # Exploratory testing/QA
agent-browser skills list            # List all available skills
```

**Why agent-browser:**
- Fast native Rust CLI, not a Node.js wrapper
- Works with any AI agent (Cursor, Claude Code, Codex, Continue, Windsurf, etc.)
- Chrome/Chromium via CDP with no Playwright or Puppeteer dependency
- Accessibility-tree snapshots with element refs for reliable interaction
- Sessions, authentication vault, state persistence, video recording
- Specialized skills for Electron apps, Slack, exploratory testing, cloud providers

---

## Skill Selection Guide

| Task Category | Primary Skill | Secondary Skills |
|--------------|--------------|------------------|
| New project design | `frontend-design`, `ui-ux-pro-max` (--design-system) | `web-design-guidelines` |
| UI review/audit | `web-design-guidelines` | `frontend-design`, `ui-ux-pro-max` |
| Component design | `ui-ux-pro-max` (--domain), `frontend-design` | `web-design-guidelines` |
| Supabase backend | `supabase` | - |
| Testing/E2E (Playwright) | `webapp-testing` | `ui-ux-pro-max` (for UX test patterns) |
| Browser automation (CLI) | `agent-browser` | `webapp-testing` |
| Accessibility | `web-design-guidelines`, `ui-ux-pro-max` (--domain ux) | `frontend-design` |
| Animation/Motion | `ui-ux-pro-max` (--domain gsap, --motion) | `frontend-design` |
| Design tokens | `ui-ux-pro-max` (--tokens) | - |
| Electron app automation | `agent-browser` (skills get electron) | - |
| Slack automation | `agent-browser` (skills get slack) | - |

---

## Usage in OpenCode Projects

### Option 1: Symlink the shared skills into your project
```bash
# From your project directory
ln -s /home/vishwa/Documents/opencode-shared/.agents .agents
ln -s /home/vishwa/Documents/opencode-shared/.opencode .opencode
```

### Option 2: Configure OpenCode to use shared skills directory
Add to your project's `.opencode/opencode.jsonc`:
```json
{
  "skills": {
    "directory": "/home/vishwa/Documents/opencode-shared/.agents/skills"
  }
}
```

### Option 3: Use npx skills add with the shared directory
```bash
# Install new skills to shared location
cd /home/vishwa/Documents/opencode-shared && npx skills add <owner/repo> --skill <skill-name>
```

### Option 4: Reference skills directly in prompts
When working in any project, you can reference the skills by their absolute path:
- `/home/vishwa/Documents/opencode-shared/.agents/skills/frontend-design`
- `/home/vishwa/Documents/opencode-shared/.agents/skills/ui-ux-pro-max`
- etc.

---

## Adding New Skills to Shared Location

```bash
cd /home/vishwa/Documents/opencode-shared
npx skills add <owner/repo> --skill <skill-name>
```

To list installed skills:
```bash
npx skills list
```

---

## Project-Specific Notes (Example: portfolio-fsd)

For a **portfolio-fsd** (Full Stack Developer portfolio) project, recommended skill usage:

1. **Design phase:** Use `ui-ux-pro-max --design-system` with keywords like "developer portfolio minimal technical" to establish visual direction
2. **Implementation:** Use `frontend-design` for distinctive design choices, `web-design-guidelines` for compliance checks
3. **Backend:** If using Supabase, use `supabase` skill for all database/auth/realtime work
4. **Testing:** Use `webapp-testing` for Playwright E2E tests, `agent-browser` for CLI-based browser automation
5. **Pre-launch:** Run `web-design-guidelines` review and `ui-ux-pro-max` pre-delivery checklist (`references/pro-rules.md`)

---

*Shared skills location: `/home/vishwa/Documents/opencode-shared/.agents/skills/`*
*Configuration: `/home/vishwa/Documents/opencode-shared/.opencode/`*
*Skills installed via `npx skills add` from the shared directory*