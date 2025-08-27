# Safarikai Development Setup

This document explains how to set up your development environment while keeping your Apple Developer Team ID private.

## Quick Start

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd safarikai
   ```

2. **Set up your development environment**
   ```bash
   ./setup-dev-env.sh
   ```
   
   This will:
   - Create a `.env` file from the template
   - Prompt you to add your development team ID
   - Inject your team ID into the Xcode project

3. **Find your Development Team ID**
   - Open Xcode
   - Go to **Xcode** → **Settings** → **Accounts**
   - Select your Apple ID
   - Your Team ID is shown next to your team name

4. **Edit `.env` file**
   ```bash
   # Example .env content
   DEVELOPMENT_TEAM_ID=W7872LDNCH
   ```

5. **Build the project**
   - Open `Safarikai.xcodeproj` in Xcode
   - Build and run normally

## Before Committing

**Always clean up before committing:**
```bash
./cleanup-dev-env.sh
git add .
git commit -m "Your commit message"
```

This removes your team ID from the project file, keeping it private.

## Alternative Methods

### Option 2: Xcode User-Defined Settings

1. In Xcode, go to project settings
2. Select **Build Settings** tab
3. Click **+** → **Add User-Defined Setting**
4. Name it `CUSTOM_DEVELOPMENT_TEAM`
5. Set your team ID as the value
6. In project configuration, use `$(CUSTOM_DEVELOPMENT_TEAM)` instead of hardcoded values

### Option 3: Git Hooks (Advanced)

Set up pre-commit hooks to automatically clean team IDs:

```bash
# In .git/hooks/pre-commit
#!/bin/bash
./cleanup-dev-env.sh
git add Safarikai.xcodeproj/project.pbxproj
```

## Files to Never Commit

The `.gitignore` is configured to exclude:
- `.env` (your team ID)
- `*.p12`, `*.cer` (certificates)
- `*.mobileprovision` (provisioning profiles)
- `DerivedData/`, `build/` (build artifacts)

## Troubleshooting

- **"No signing certificate found"**: Run `./setup-dev-env.sh` to inject your team ID
- **Team ID still showing**: Run `./cleanup-dev-env.sh` before committing
- **Build fails**: Check that your team ID is correctly set in `.env`
