# Git Workflow Guide - MedSync Pro

This guide outlines the Git workflow and commit conventions for MedSync Pro.

---

## 📋 Branch Strategy

We use **Git Flow** with the following branches:

```
main            → Production-ready code
develop         → Development integration branch
feature/*       → New features
bugfix/*        → Bug fixes
hotfix/*        → Emergency production fixes
release/*       → Release preparation
```

---

## 🚀 Initial Setup

### 1. Initialize Git Repository

```bash
cd /path/to/medsync-pro
git init
git add .
git commit -m "chore: Initial commit - MedSync Pro foundation"
```

### 2. Create Main Branches

```bash
# Create develop branch
git checkout -b develop

# Push both branches
git push -u origin main
git push -u origin develop
```

### 3. Set Up Remote

```bash
git remote add origin https://github.com/yourusername/medsync-pro.git
```

---

## 🔄 Feature Development Workflow

### 1. Create Feature Branch

```bash
# Always branch from develop
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/symptom-checker
```

### 2. Make Changes & Commit

```bash
# Stage changes
git add .

# Commit with conventional commit message
git commit -m "feat(symptom-checker): Add Core ML symptom analysis"
```

### 3. Push & Create PR

```bash
# Push feature branch
git push -u origin feature/symptom-checker

# Create Pull Request on GitHub
# - Base: develop
# - Compare: feature/symptom-checker
```

### 4. Merge & Clean Up

```bash
# After PR approval, merge on GitHub
# Then delete local branch
git checkout develop
git pull origin develop
git branch -d feature/symptom-checker
```

---

## 📝 Commit Message Convention

We use [Conventional Commits](https://www.conventionalcommits.org/):

### Format

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

### Types

| Type | Description | Example |
|------|-------------|---------|
| `feat` | New feature | `feat(appointments): Add booking flow` |
| `fix` | Bug fix | `fix(auth): Resolve biometric timeout` |
| `docs` | Documentation | `docs(readme): Update setup instructions` |
| `style` | Code style | `style(dashboard): Format with SwiftLint` |
| `refactor` | Code refactoring | `refactor(network): Extract APIClient protocol` |
| `test` | Add tests | `test(auth): Add login ViewModel tests` |
| `chore` | Build/tooling | `chore(deps): Update Swift packages` |
| `perf` | Performance | `perf(vitals): Optimize HealthKit queries` |
| `ci` | CI/CD changes | `ci(github): Add automated testing` |

### Scopes

Common scopes in MedSync Pro:

- `auth` - Authentication
- `dashboard` - Dashboard feature
- `appointments` - Appointments feature
- `vitals` - Health vitals
- `prescriptions` - Prescriptions
- `symptom-checker` - Symptom analysis
- `network` - Network layer
- `security` - Security features
- `healthkit` - HealthKit integration
- `ui` - UI components
- `design-system` - Design system

### Examples

```bash
# Feature
git commit -m "feat(vitals): Add interactive Swift Charts"

# Bug fix
git commit -m "fix(appointments): Correct date formatting issue"

# Multiple changes
git commit -m "feat(auth): Implement biometric authentication

- Add Face ID/Touch ID support
- Integrate with LocalAuthentication framework
- Update KeychainManager to store biometric preference
- Add biometric settings toggle

Closes #42"

# Breaking change
git commit -m "feat(api)!: Migrate to new API v2 endpoints

BREAKING CHANGE: API v1 endpoints are no longer supported.
Update all API calls to use new v2 format."
```

---

## 🏷️ Tagging Releases

### Semantic Versioning

We use **SemVer**: `MAJOR.MINOR.PATCH`

- `MAJOR` - Breaking changes
- `MINOR` - New features (backwards compatible)
- `PATCH` - Bug fixes

### Create Release

```bash
# Merge develop to main
git checkout main
git merge develop

# Create tag
git tag -a v1.0.0 -m "Release v1.0.0 - Initial public release"

# Push tag
git push origin v1.0.0
```

---

## 📦 Commit History

### Current Releases

```
v0.1.0 - Foundation & Architecture (March 15, 2026)
  - Core domain models
  - Network layer with mock data
  - Security (Keychain, Biometric)
  - HealthKit integration
  - Basic UI (Onboarding, Auth, Dashboard)

v0.2.0 - Core Features (Coming Soon)
  - Appointment booking
  - Vital charts
  - Prescription details
  
v1.0.0 - Production Release (Planned)
  - All features complete
  - Comprehensive testing
  - App Store ready
```

---

## 🔍 Commit Best Practices

### DO ✅

```bash
# Atomic commits (one logical change)
git commit -m "feat(auth): Add login form validation"

# Clear, descriptive messages
git commit -m "fix(vitals): Resolve heart rate calculation error

The calculation was dividing by 0 when no data was available.
Added null check before computation."

# Reference issues
git commit -m "feat(symptom-checker): Implement Core ML integration

Implements the symptom analysis feature using Core ML.

Closes #23
Relates to #45"
```

### DON'T ❌

```bash
# Vague messages
git commit -m "fix stuff"
git commit -m "updates"

# Too many changes in one commit
git commit -m "Add features, fix bugs, update docs, refactor code"

# Typos in commit messages
git commit -m "feat(auth): Add logn form"
```

---

## 🔀 Pull Request Template

Create `.github/pull_request_template.md`:

```markdown
## Description
Brief description of what this PR does.

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Checklist
- [ ] Code follows project style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex code
- [ ] Documentation updated
- [ ] Tests added/updated
- [ ] All tests passing
- [ ] No new warnings

## Screenshots (if applicable)
[Add screenshots here]

## Related Issues
Closes #[issue number]
```

---

## 🤖 Automated Workflows (Future)

### GitHub Actions

```yaml
# .github/workflows/ci.yml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build and Test
        run: |
          xcodebuild test -scheme MedSyncPro -destination 'platform=iOS Simulator,name=iPhone 15'
```

---

## 📊 Commit Statistics

Track your progress:

```bash
# View commit history
git log --oneline --graph --decorate --all

# Count commits by author
git shortlog -sn

# View files changed
git diff --stat

# View recent commits
git log --oneline -10
```

---

## 🎯 Example Workflow

Here's a complete workflow for adding a new feature:

```bash
# 1. Start from develop
git checkout develop
git pull origin develop

# 2. Create feature branch
git checkout -b feature/medication-reminders

# 3. Make changes... (code, code, code)

# 4. Stage and commit
git add Features/Prescriptions/MedicationReminderView.swift
git commit -m "feat(prescriptions): Add medication reminder UI"

git add Features/Prescriptions/MedicationReminderViewModel.swift
git commit -m "feat(prescriptions): Implement reminder notification logic"

# 5. Push to remote
git push -u origin feature/medication-reminders

# 6. Create Pull Request on GitHub

# 7. After approval and merge, clean up
git checkout develop
git pull origin develop
git branch -d feature/medication-reminders
```

---

## 📚 Resources

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Flow](https://nvie.com/posts/a-successful-git-branching-model/)
- [Semantic Versioning](https://semver.org/)

---

**Happy committing! 🎉**

*Last updated: March 15, 2026*
