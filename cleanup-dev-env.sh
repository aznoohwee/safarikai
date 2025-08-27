#!/bin/bash

# Cleanup script for Safarikai development environment
# This script removes your development team ID from the project before committing

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Cleaning up development environment...${NC}"

# Check if original backup exists
if [ ! -f "Safarikai.xcodeproj/project.pbxproj.original" ]; then
    echo -e "${YELLOW}No original backup found. Nothing to clean up.${NC}"
    exit 0
fi

# Restore the original project file (without team IDs)
cp Safarikai.xcodeproj/project.pbxproj.original Safarikai.xcodeproj/project.pbxproj

echo -e "${GREEN}✅ Development team IDs removed from project${NC}"
echo -e "${YELLOW}Project is now safe to commit${NC}"
