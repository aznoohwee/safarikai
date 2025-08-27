#!/bin/bash

# Setup script for Safarikai development environment
# This script injects your development team ID into the Xcode project

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Setting up Safarikai development environment...${NC}"

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}Creating .env file from template...${NC}"
    cp .env.example .env
    echo -e "${RED}Please edit .env file and add your DEVELOPMENT_TEAM_ID${NC}"
    echo -e "${YELLOW}You can find your team ID in Xcode -> Preferences -> Accounts${NC}"
    exit 1
fi

# Source the environment variables
source .env

# Check if DEVELOPMENT_TEAM_ID is set
if [ -z "$DEVELOPMENT_TEAM_ID" ] || [ "$DEVELOPMENT_TEAM_ID" = "YOUR_TEAM_ID_HERE" ]; then
    echo -e "${RED}Error: DEVELOPMENT_TEAM_ID not set in .env file${NC}"
    echo -e "${YELLOW}Please edit .env and set your development team ID${NC}"
    exit 1
fi

echo -e "${GREEN}Injecting development team ID: $DEVELOPMENT_TEAM_ID${NC}"

# Create a clean backup with all team IDs removed
if [ ! -f "Safarikai.xcodeproj/project.pbxproj.original" ]; then
    # First, clean any existing team IDs from the current project file
    sed 's/DEVELOPMENT_TEAM = "[^"]*";/DEVELOPMENT_TEAM = "";/g' Safarikai.xcodeproj/project.pbxproj | \
    sed 's/DEVELOPMENT_TEAM = [A-Z0-9][A-Z0-9]*;/DEVELOPMENT_TEAM = "";/g' > Safarikai.xcodeproj/project.pbxproj.original
fi

# Replace empty DEVELOPMENT_TEAM with the one from .env for all targets
sed "s/DEVELOPMENT_TEAM = \"\";/DEVELOPMENT_TEAM = \"$DEVELOPMENT_TEAM_ID\";/g" \
    Safarikai.xcodeproj/project.pbxproj.original > Safarikai.xcodeproj/project.pbxproj

# Handle quoted team IDs
sed -i '' "s/DEVELOPMENT_TEAM = \"[^\"]*\";/DEVELOPMENT_TEAM = \"$DEVELOPMENT_TEAM_ID\";/g" \
    Safarikai.xcodeproj/project.pbxproj

# Handle unquoted team IDs (like W7872LDNCH without quotes)
sed -i '' "s/DEVELOPMENT_TEAM = [A-Z0-9][A-Z0-9]*;/DEVELOPMENT_TEAM = \"$DEVELOPMENT_TEAM_ID\";/g" \
    Safarikai.xcodeproj/project.pbxproj

echo -e "${GREEN}✅ Development environment setup complete!${NC}"
echo -e "${YELLOW}You can now build the project in Xcode${NC}"
