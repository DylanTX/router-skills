#!/bin/bash
# Install router skills for Claude Code

set -e

SKILLS_DIR="${HOME}/.claude/skills"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing router skills to ${SKILLS_DIR}..."

# Create skills directory if it doesn't exist
mkdir -p "${SKILLS_DIR}"

# Install each skill
for skill_dir in "${REPO_DIR}"/*/; do
    if [ -f "${skill_dir}SKILL.md" ]; then
        skill_name=$(basename "${skill_dir}")
        echo "  → Installing ${skill_name}"

        # Remove existing symlink/directory if present
        rm -rf "${SKILLS_DIR}/${skill_name}"

        # Create symlink
        ln -s "${skill_dir}" "${SKILLS_DIR}/${skill_name}"
    fi
done

echo ""
echo "✓ Installation complete!"
echo ""
echo "Installed skills:"
ls -1 "${SKILLS_DIR}" | grep -v '^$'
echo ""
echo "These skills are now available to Claude Code globally."
