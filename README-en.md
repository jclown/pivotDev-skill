# pivotDev

A Claude Code Skill that automatically generates full-stack (frontend + backend) code from a PRD (Product Requirements Document).

## Features

- **Requirements Analysis** — Reads a Markdown PRD file and automatically breaks it down into independent, verifiable User Stories
- **Tech Stack Detection** — Automatically identifies frontend (React/Vue/Angular/Next.js, etc.) and backend (Spring Boot/Express/FastAPI, etc.) tech stacks
- **Development Guide Generation** — Generates frontend and backend development guides to ensure consistency across enums, status codes, and data structures
- **Parallel Code Generation** — Two background agents simultaneously generate frontend and backend code along with unit tests
- **Automated Testing** — Runs the project's test framework to verify generated code
- **Code Review** — Performs automated quality review on generated code (security, performance, conventions, etc.)
- **Monitoring & Retry** — Continuously monitors the generation and testing process, automatically retries on failure

## Project Structure

```
pivotDev-skill/
├── SKILL.md          # Skill definition file (core)
└── scripts/
    ├── monitor.sh    # Linux/macOS monitoring & retry script
    └── monitor.ps1   # Windows monitoring & retry script
```

## Output Directory

Generated files are saved in the `pivotDev/<PRD-name>/` directory:

```
pivotDev/<PRD-name>/
├── prd-source.md                           # PRD source file copy
├── <PRD-name>-frontend-dev-guide.md
├── <PRD-name>-backend-dev-guide.md
├── progress.txt                            # Execution progress log
├── dev-progress.json                       # Development progress tracking (JSON)
├── test-reports/                           # Test reports
├── code-review/                            # Code review reports
├── logs/                                   # Runtime logs
└── outputs/                                # Staging area for generated code
```

## Workflow

| Step | Description |
|------|-------------|
| 1. Scan existing tasks | Check `pivotDev/` directory for incomplete progress |
| 2. Select task | Continue an existing task or start a new one |
| 3. Read PRD | Parse data structures, enums, and statuses from the requirements document |
| 4. Initialize directory | Create the output directory structure |
| 5. Scan project structure | Detect frontend and backend tech stacks |
| 6. Generate development guides | Split by User Story, generate frontend and backend guides |
| 7. Confirm execution | Display a summary and wait for user confirmation |
| 8. Parallel code generation | Frontend and backend agents generate code + unit tests simultaneously |
| 9. Run unit tests | Verify the generated code |
| 10. Code review | Security, performance, and conventions review |
| 11. Monitoring & retry | Automatic retry on failure until success |
| 12. Update execution record | Record progress and learned patterns |

## Installation

### Option 1: Install via GitHub

Install the skill directly from GitHub:

```bash
npx skills add jclown/pivotDev-skill
```

### Option 2: Manual Copy

Copy the `pivotDev-skill/` directory into your project's `.claude/skills/` directory:

```bash
cp -r pivotDev-skill .claude/skills/
```

## Usage

Trigger in a Claude Code conversation:

```
/pivotDev
```

Or describe the need directly in the conversation, such as:

- "Generate code from PRD"
- "Execute this PRD"
- "Develop according to the requirements document"

## Technical Characteristics

- **Cross-platform** — Supports Windows (PowerShell) and Linux/macOS (Bash) monitoring scripts
- **Incremental development** — Progress recorded via `progress.txt`, supports resuming from checkpoints
- **Consistency guarantee** — Frontend and backend enums, status codes, and data structures are enforced to stay consistent
- **Quality closed-loop** — Complete flow: code generation → testing → review → fix → pass
