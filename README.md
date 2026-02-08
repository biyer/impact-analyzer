# Impact Analyzer — Claude Code Skill

**Know what breaks before you break it.**

A Claude Code skill that analyzes the blast radius and ripple effects of code changes across your entire codebase. Before you modify a file, function, API endpoint, or database schema, Impact Analyzer maps every dependent, every affected test, and every downstream consumer — then gives you a prioritized action plan.

## Why This Exists

Code review tools look at diffs in isolation. They tell you *what* changed, not *what that change affects*. Impact Analyzer fills that gap:

- **50,000+ installs** on code review skills prove developers want quality gates
- **71,000+ installs** on Context7 prove developers want better codebase understanding
- But nothing answers: *"What breaks if I change this?"*

Impact Analyzer does.

## What It Does

Given a change target (file, function, API endpoint, DB schema, or config key), it:

1. **Maps direct dependents** — Every file that imports or references the target
2. **Traces transitive impact** — The full dependency chain up to 3 levels deep
3. **Identifies affected tests** — Direct, indirect, and E2E tests to run
4. **Analyzes API surface** — Breaking changes, versioning, downstream clients
5. **Checks config/infra** — Env vars, Docker, CI/CD, feature flags
6. **Assesses database impact** — Schema changes, migration safety, data risk
7. **Scores risk** — 5-factor risk matrix with actionable severity levels
8. **Generates dependency graph** — ASCII tree + Mermaid diagram
9. **Produces action checklist** — Prioritized steps to safely ship the change

## Installation

### Via Plugin System (Recommended)

Install directly from GitHub inside Claude Code:

```
/plugin marketplace add balajiiyer/impact-analyzer
/plugin install impact-analyzer@impact-analyzer
```

Or from the terminal:

```bash
claude plugin install impact-analyzer@impact-analyzer
```

### Manual — Project-Level

Copy the skill into your project's `.claude/skills/` directory:

```bash
# From your project root
mkdir -p .claude/skills
cp -r path/to/impact-analyzer/skills/impact-analyzer .claude/skills/impact-analyzer
```

### Manual — Personal (All Projects)

Install it globally for your user:

```bash
mkdir -p ~/.claude/skills
cp -r path/to/impact-analyzer/skills/impact-analyzer ~/.claude/skills/impact-analyzer
```

## Usage

### Basic — Analyze a File

```
/impact-analyzer src/auth/middleware.ts
```

### Analyze a Function

```
/impact-analyzer authenticateUser
```

### Analyze a Recent Commit

```
/impact-analyzer HEAD~1
```

### Analyze an API Endpoint

```
/impact-analyzer "POST /api/users"
```

### Analyze a Database Table

```
/impact-analyzer "users table"
```

### Analyze a Config Key

```
/impact-analyzer DATABASE_URL
```

## Options

| Flag | Values | Default | Description |
|------|--------|---------|-------------|
| `--depth` | `shallow`, `deep` | `deep` | `shallow` = direct dependents only; `deep` = full transitive graph |
| `--format` | `brief`, `full` | `full` | `brief` = summary with key concerns; `full` = detailed report |
| `--scope` | `imports`, `tests`, `api`, `all` | `all` | Limit analysis to specific dimensions |

### Examples with Options

```
# Quick check — just direct dependents
/impact-analyzer src/utils/format.ts --depth shallow --format brief

# Only care about test impact
/impact-analyzer src/models/user.ts --scope tests

# Full deep analysis of a critical change
/impact-analyzer src/database/connection.ts --depth deep --format full
```

## Risk Scoring

Impact Analyzer scores changes on 5 dimensions (1-4 scale):

| Factor | What It Measures |
|--------|-----------------|
| **Blast Radius** | How many files are affected (1-3: Low, 4-10: Medium, 11-25: High, 25+: Critical) |
| **API Breakage** | Whether external consumers are affected |
| **Test Coverage** | How well the affected code is tested |
| **Data Risk** | Whether data or schemas are at risk |
| **Reversibility** | How easy it is to roll back |

**Overall risk = maximum individual score.**

| Level | Score | Action |
|-------|-------|--------|
| LOW | 1 | Proceed with normal review |
| MEDIUM | 2 | Ensure tests pass, get one reviewer |
| HIGH | 3 | Thorough review, staged rollout recommended |
| CRITICAL | 4 | Architecture review required, rollback plan mandatory |

## Language Support

| Language | Import Tracing | Test Discovery | API Detection |
|----------|---------------|----------------|---------------|
| JavaScript/TypeScript | `import`/`require`/dynamic imports, barrel files, path aliases | Jest, Vitest, Mocha, Playwright | Express, Fastify, Next.js, GraphQL |
| Python | `import`/`from`, `importlib`, `__init__.py` | pytest, unittest | Django, Flask, FastAPI |
| Go | Package imports, interface implementations | `_test.go` files | `net/http`, Gin, Echo |
| Rust | `use`/`mod`, trait implementations | `#[cfg(test)]`, `tests/` | Actix, Axum, Rocket |
| Java/Kotlin | Package imports, annotations, DI | JUnit, TestNG | Spring Boot, Ktor |

## File Structure

```
impact-analyzer/
  .claude-plugin/
    plugin.json                 # Plugin manifest for distribution
  skills/
    impact-analyzer/
      SKILL.md                  # Core skill definition
      templates/
        report-full.md          # Full report template
        report-brief.md         # Brief summary template
        risk-scoring.md         # Risk scoring reference guide
      scripts/
        trace-imports.sh        # Multi-language import tracer
        find-tests.sh           # Test file discovery helper
        dep-graph.sh            # Dependency graph generator
        api-surface.sh          # API endpoint scanner
      examples/
        example-output.md       # Sample full report output
  README.md
  LICENSE
```

## How It Works Under the Hood

Impact Analyzer runs as a forked subagent (`context: fork`) using the `general-purpose` agent type. This means:

1. It gets its own isolated context — won't bloat your main conversation
2. It can use Grep, Glob, Read, and targeted Bash commands to explore your codebase
3. The helper scripts accelerate common analysis patterns (import tracing, test discovery)
4. It returns a single structured report when done

The skill leverages Claude's code comprehension abilities combined with systematic search patterns to trace dependencies that static analysis tools often miss — like string-based imports, dynamic requires, DI container wiring, and convention-based file relationships.

## Auto-Invocation

Impact Analyzer can also activate automatically when Claude detects you're about to make a significant change. The `disable-model-invocation: false` setting allows Claude to proactively suggest an impact analysis when you're modifying high-traffic files, shared utilities, or API contracts.

## Contributing

Found a language or framework that isn't well supported? PRs welcome:

1. Add detection patterns to `SKILL.md` under the language-specific strategies section
2. Update the helper scripts in `scripts/` if shell-level tracing is needed
3. Add examples in `examples/` showing the output for that language
4. Update this README's language support table

## License

MIT
