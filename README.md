# GitHub Versioning Template

Automatic semantic versioning for your projects using GitHub Actions. Version bumps happen automatically when PRs are merged to main, based on labels you add to the PR.

## How It Works

1. Developer creates a PR and adds exactly one version label: `major`, `minor`, or `patch`
2. The validation workflow checks that exactly one version label exists
3. When the PR is merged to main, the versioning workflow:
   - Bumps the version in `package.json` according to the label
   - Commits the change to main
   - Creates a git tag (e.g., `v1.2.3`)

## Prerequisites

Your project needs:
- A `package.json` file with a `version` field (format: `x.y.z`)
- Node.js installed (the workflows use Node.js to read/write `package.json`)

## Quick Setup

### One-Shot Installation

From your project root directory:

```bash
git clone https://github.com/YOUR_USERNAME/github-versioning-template.git /tmp/gvt
/tmp/gvt/setup.sh
rm -rf /tmp/gvt
```

The script will copy the workflow files to `.github/workflows/` and display next steps.

### Manual Setup

Alternatively, copy these files manually:
```
.github/workflows/validate-version-label.yml
.github/workflows/version-and-tag.yml
```

## Configuration

### 1. Create GitHub Labels

Create three labels in your GitHub repository:

| Label | Description | Use For |
|-------|-------------|---------|
| `major` | Breaking changes | `x.0.0` |
| `minor` | New features | `0.x.0` |
| `patch` | Bug fixes | `0.0.x` |

**To create labels:**
1. Go to your repository on GitHub
2. Click "Issues" → "Labels"
3. Click "New label"
4. Create each label with the exact names: `major`, `minor`, `patch`

### 2. Create Personal Access Token

The workflow needs permission to push commits and tags back to your repository.

**Create a PAT:**
1. Go to GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Click "Generate new token (classic)"
3. Name it (e.g., "GitHub Actions Versioning")
4. Select scopes: `repo` (full control of private repositories)
5. Click "Generate token"
6. Copy the token (you won't see it again)

**Add the token to your repository:**
1. Go to your repository → Settings → Secrets and variables → Actions
2. Click "New repository secret"
3. Name: `PERSONAL_ACCESS_TOKEN`
4. Value: paste your token
5. Click "Add secret"

## Usage

### For Each Pull Request

1. Create your PR as usual
2. Add exactly one version label: `major`, `minor`, or `patch`
3. The validation workflow will check that you have exactly one label
4. When you merge the PR, the version will be bumped automatically

### Version Bump Examples

Starting version: `1.2.3`

- `patch` label → `1.2.4` (bug fixes, small changes)
- `minor` label → `1.3.0` (new features, backwards compatible)
- `major` label → `2.0.0` (breaking changes)

## Customization

### Change Target Branch

If you use a different main branch (e.g., `develop`), update both workflow files:

```yaml
on:
  pull_request:
    branches: [develop]  # Change 'main' to your branch
```

And in `version-and-tag.yml`, update the push command:
```bash
git push origin develop  # Change 'main' to your branch
```

### Change Node.js Version

In `version-and-tag.yml`, update the Node.js version:

```yaml
- name: Setup Node.js
  uses: actions/setup-node@v4
  with:
    node-version: '20'  # Change to your preferred version
```

### Customize Commit Message

In `version-and-tag.yml`, modify the commit message:

```bash
git commit -m "Bump version to ${{ steps.version.outputs.new_version }}"
# Change to your preferred format, e.g.:
# git commit -m "chore: release v${{ steps.version.outputs.new_version }}"
```

## Troubleshooting

**"No version label found" error:**
- Make sure you added exactly one label: `major`, `minor`, or `patch`
- Check that the label names are exactly as specified (lowercase, no extra spaces)

**"Failed to push version commit" error:**
- Verify that `PERSONAL_ACCESS_TOKEN` is set in repository secrets
- Ensure the token has `repo` scope permissions
- Check that branch protection rules allow the GitHub Action to push

**"Invalid version format" error:**
- Ensure `package.json` has a `version` field
- Version must be in format `x.y.z` (e.g., `1.0.0`, not `v1.0.0` or `1.0`)

## Non-Node.js Projects

This template uses `package.json` for version storage, but you can adapt it for other project types:

- **Python**: Modify workflows to read/write `pyproject.toml` or `setup.py`
- **Go**: Use `go.mod` or a `VERSION` file
- **Other**: Store version in a plain text file and update the bash scripts accordingly

The core logic (label validation, version bumping, git tagging) remains the same.
