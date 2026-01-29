# Using Router Skills with Claude Code

## Installation

### Option 1: Personal Skills (Recommended)

Install skills globally for all your projects:

```bash
# Create skills directory if it doesn't exist
mkdir -p ~/.claude/skills

# Clone or symlink this repo
ln -s ~/router-skills/quectel-modem-autoconnect-fix ~/.claude/skills/quectel-modem-autoconnect-fix
```

### Option 2: Project-Specific Skills

For a specific project:

```bash
# In your project directory
mkdir -p .github/skills
ln -s ~/router-skills/quectel-modem-autoconnect-fix .github/skills/quectel-modem-autoconnect-fix
```

## How It Works

When you describe a problem to Claude Code that matches the skill description, it will automatically apply the skill's knowledge. For example:

**You:** "My Quectel modem won't connect, getting error 241"

**Claude:** *[Automatically recognizes the issue and applies the quectel-modem-autoconnect-fix skill]*

The AI will:
1. Walk through the diagnostic steps
2. Check for autoconnect status
3. Apply the fix (AT+QMAPWAC=0)
4. Verify the connection works

## Available Skills

### quectel-modem-autoconnect-fix

**Triggers when:**
- User mentions QMI error 241
- quectel-CM connection failures
- Modem registered but interface down
- "interface-in-use" errors

**What it does:**
- Diagnoses autoconnect issues
- Disables AT+QMAPWAC
- Configures TTL bypass
- Verifies connection

## Adding New Skills

1. Create a new directory: `mkdir my-new-skill`
2. Create `my-new-skill/SKILL.md` with frontmatter:

```markdown
---
name: my-skill-name
description: Clear description of when to use this skill
---

# Skill Instructions

Detailed steps, commands, and examples...
```

3. Commit and push:

```bash
git add my-new-skill/
git commit -m "Add my-new-skill"
git push
```

4. Update symlinks if using personal skills directory

## Best Practices

- **Be Specific**: Write clear skill descriptions so Claude knows when to use them
- **Include Examples**: Show actual commands and expected output
- **Add References**: Link to official docs and forum discussions
- **Keep Under 500 Lines**: Optimal for AI processing
- **Test Thoroughly**: Make sure commands actually work before committing

## Repository Structure

```
router-skills/
├── README.md                              # Project overview
├── USAGE.md                               # This file
├── .gitignore
└── quectel-modem-autoconnect-fix/
    └── SKILL.md                           # Skill definition
```

## Contributing

To add your own skills to this repository:

1. Fork the repo
2. Create a new skill directory
3. Write a comprehensive SKILL.md
4. Test it with Claude Code
5. Submit a pull request

## References

- [Claude Code Documentation](https://docs.anthropic.com/claude/docs)
- [skill.md Format Specification](https://github.com/anthropics/claude-code)
