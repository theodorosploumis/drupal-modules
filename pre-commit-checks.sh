#!/bin/bash

# Git pre-commit hook script for Drupal module testing
# Runs phpcs, phpcbf (dry-run), phpstan, and cspell before allowing commits

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print section headers
print_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

# Function to print success
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Function to print error
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Function to print warning
print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Track overall success
OVERALL_SUCCESS=true

# Function to run checks on a git repository
run_checks_on_repository() {
    local REPO_PATH="$1"
    local REPO_NAME=$(basename "$REPO_PATH")
    local ORIGINAL_DIR=$(pwd)

    echo -e "\n${BLUE}--- Checking Repository: $REPO_NAME ---${NC}"

    cd "$REPO_PATH" || {
        print_error "Cannot change to directory: $REPO_PATH"
        return 1
    }

    # Get list of staged files in this repository
    local REPO_STAGED_PHP_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep '\.php$' || true)
    local REPO_STAGED_JS_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep '\.js$' || true)
    local REPO_STAGED_TS_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep '\.ts$' || true)
    local REPO_STAGED_CSS_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep '\.css$' || true)

    # Skip if no relevant files are staged
    if [ -z "$REPO_STAGED_PHP_FILES" ] && [ -z "$REPO_STAGED_JS_FILES" ] && [ -z "$REPO_STAGED_TS_FILES" ] && [ -z "$REPO_STAGED_CSS_FILES" ]; then
        print_success "No relevant files staged for commit in $REPO_NAME"
        cd "$ORIGINAL_DIR"
        return 0
    fi

    echo "Files being checked in $REPO_NAME:"
    [ -n "$REPO_STAGED_PHP_FILES" ] && echo "  PHP files: $REPO_STAGED_PHP_FILES"
    [ -n "$REPO_STAGED_JS_FILES" ] && echo "  JavaScript files: $REPO_STAGED_JS_FILES"
    [ -n "$REPO_STAGED_TS_FILES" ] && echo "  TypeScript files: $REPO_STAGED_TS_FILES"
    [ -n "$REPO_STAGED_CSS_FILES" ] && echo "  CSS files: $REPO_STAGED_CSS_FILES"

    local REPO_SUCCESS=true

    # Check if required tools exist in this repository
    if [ ! -f "vendor/bin/phpcs" ]; then
        print_error "PHP CodeSniffer not found in $REPO_NAME. Run 'composer install' first."
        REPO_SUCCESS=false
    fi

    if [ ! -f "vendor/bin/phpcbf" ]; then
        print_error "PHP CodeSniffer Beautifier not found in $REPO_NAME. Run 'composer install' first."
        REPO_SUCCESS=false
    fi

    if [ ! -f "vendor/bin/phpstan" ]; then
        print_error "PHPStan not found in $REPO_NAME. Run 'composer install' first."
        REPO_SUCCESS=false
    fi

    if [ "$REPO_SUCCESS" = false ]; then
        cd "$ORIGINAL_DIR"
        return 1
    fi

    # Run PHP CodeSniffer
    if [ -n "$REPO_STAGED_PHP_FILES" ]; then
        echo -e "\n${BLUE}PHP CodeSniffer (Coding Standards Check)${NC}"
        local PHPCS_OUTPUT=$(echo "$REPO_STAGED_PHP_FILES" | xargs ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full 2>&1)
        local PHPCS_EXIT_CODE=$?

        if [ $PHPCS_EXIT_CODE -eq 0 ]; then
            print_success "PHP CodeSniffer checks passed for $REPO_NAME"
        else
            print_error "PHP CodeSniffer found issues in $REPO_NAME:"
            echo "$PHPCS_OUTPUT"
            echo -e "\n${YELLOW}To fix these issues, run: ./quick-phpcbf.sh all${NC}"
            REPO_SUCCESS=false
        fi
    fi

    # Run PHPStan
    if [ -n "$REPO_STAGED_PHP_FILES" ]; then
        echo -e "\n${BLUE}PHPStan (Static Analysis)${NC}"

        # Check if we have a custom phpstan config
        local PHPSTAN_CONFIG="phpstan.neon"
        if [ ! -f "phpstan.neon" ] && [ -f "phpstan.neon.dist" ]; then
            PHPSTAN_CONFIG="phpstan.neon.dist"
        elif [ ! -f "phpstan.neon" ] && [ ! -f "phpstan.neon.dist" ]; then
            PHPSTAN_CONFIG="vendor/drupal/core/phpstan.neon"
        fi

        local PHPSTAN_OUTPUT=$(echo "$REPO_STAGED_PHP_FILES" | xargs ./vendor/bin/phpstan analyse --configuration="$PHPSTAN_CONFIG" --no-progress 2>&1)
        local PHPSTAN_EXIT_CODE=$?

        if [ $PHPSTAN_EXIT_CODE -eq 0 ]; then
            print_success "PHPStan analysis passed for $REPO_NAME"
        else
            print_error "PHPStan found issues in $REPO_NAME:"
            echo "$PHPSTAN_OUTPUT"
            echo -e "\n${YELLOW}To run PHPStan manually: ddev phpstan${NC}"
            REPO_SUCCESS=false
        fi
    fi

    # Run PHPUnit
    if [ -n "$REPO_STAGED_PHP_FILES" ]; then
        echo -e "\n${BLUE}PHPUnit (Tests)${NC}"

        local PHPUNIT_OUTPUT=""
        local PHPUNIT_EXIT_CODE=0

        if command -v ddev &> /dev/null && [ -d ".ddev" ]; then
            PHPUNIT_OUTPUT=$(ddev phpunit 2>&1)
            PHPUNIT_EXIT_CODE=$?
        elif [ -f "vendor/bin/phpunit" ]; then
            PHPUNIT_OUTPUT=$(./vendor/bin/phpunit 2>&1)
            PHPUNIT_EXIT_CODE=$?
        else
            print_warning "PHPUnit not available in $REPO_NAME. Skipping (use 'ddev phpunit' or install via composer)."
            PHPUNIT_EXIT_CODE=0
        fi

        if [ $PHPUNIT_EXIT_CODE -eq 0 ]; then
            print_success "PHPUnit tests passed for $REPO_NAME"
        else
            print_error "PHPUnit tests failed for $REPO_NAME:"
            echo "$PHPUNIT_OUTPUT"
            REPO_SUCCESS=false
        fi
    fi

    # Run spell check with cspell (optional)
    local CSPELL_AVAILABLE=false
    local CSPELL_CMD=""

    if [ -x "node_modules/.bin/cspell" ]; then
        CSPELL_AVAILABLE=true
        CSPELL_CMD="node_modules/.bin/cspell"
    elif command -v cspell &> /dev/null; then
        CSPELL_AVAILABLE=true
        CSPELL_CMD="cspell"
    fi

    if [ "$CSPELL_AVAILABLE" = true ]; then
        if ([ -n "$REPO_STAGED_PHP_FILES" ] || [ -n "$REPO_STAGED_JS_FILES" ] || [ -n "$REPO_STAGED_TS_FILES" ] || [ -n "$REPO_STAGED_CSS_FILES" ]); then
            echo -e "\n${BLUE}Spell Check (cspell)${NC}"

            # Combine all relevant files for spell checking
            local ALL_FILES_TO_CHECK=""
            [ -n "$REPO_STAGED_PHP_FILES" ] && ALL_FILES_TO_CHECK="$ALL_FILES_TO_CHECK $REPO_STAGED_PHP_FILES"
            [ -n "$REPO_STAGED_JS_FILES" ] && ALL_FILES_TO_CHECK="$ALL_FILES_TO_CHECK $REPO_STAGED_JS_FILES"
            [ -n "$REPO_STAGED_TS_FILES" ] && ALL_FILES_TO_CHECK="$ALL_FILES_TO_CHECK $REPO_STAGED_TS_FILES"
            [ -n "$REPO_STAGED_CSS_FILES" ] && ALL_FILES_TO_CHECK="$ALL_FILES_TO_CHECK $REPO_STAGED_CSS_FILES"

            local CSPELL_CONFIG=""
            if [ -f "cspell.json" ]; then
                CSPELL_CONFIG="cspell.json"
            fi

            local CSPELL_OUTPUT=$($CSPELL_CMD $CSPELL_CONFIG $ALL_FILES_TO_CHECK 2>&1)
            local CSPELL_EXIT_CODE=$?

            if [ $CSPELL_EXIT_CODE -eq 0 ]; then
                print_success "Spell check passed for $REPO_NAME"
            else
                print_warning "Spell check found potential issues in $REPO_NAME:"
                echo "$CSPELL_OUTPUT"
                # Don't fail the commit for spell check issues, just warn
            fi
        fi
    fi

    # Check for TODO/FIXME comments
    local TODO_OUTPUT=$(git diff --cached --name-only 2>/dev/null | xargs grep -l "TODO\|FIXME" 2>/dev/null || true)
    if [ -n "$TODO_OUTPUT" ]; then
        echo -e "\n${BLUE}TODO/FIXME Check${NC}"
        print_warning "Found TODO/FIXME comments in $REPO_NAME:"
        echo "$TODO_OUTPUT"
        echo -e "${YELLOW}Consider addressing these before committing${NC}"
    fi

    if [ "$REPO_SUCCESS" = true ]; then
        print_success "All checks passed for $REPO_NAME ✓"
    else
        print_error "Some checks failed for $REPO_NAME ✗"
    fi

    cd "$ORIGINAL_DIR"
    return $([ "$REPO_SUCCESS" = true ] && echo 0 || echo 1)
}

print_header "Drupal Pre-Commit Checks (Recursive)"

# First, check the main repository
MAIN_REPO_STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null || true)
MAIN_REPO_RELEVANT_FILES=$(echo "$MAIN_REPO_STAGED_FILES" | grep -E '\.(php|js|ts|css)$' || true)

if [ -z "$MAIN_REPO_RELEVANT_FILES" ]; then
    print_success "No relevant files staged in main repository"
else
    print_success "Checking main repository"
    if ! run_checks_on_repository "."; then
        OVERALL_SUCCESS=false
    fi
fi

# Find and check nested git repositories
NESTED_GIT_REPOS=$(find . -name ".git" -not -path "./.git" -type d | sed 's|/\.git$||' | sort)

if [ -n "$NESTED_GIT_REPOS" ]; then
    echo -e "\n${BLUE}Found nested git repositories:${NC}"
    echo "$NESTED_GIT_REPOS"

    for REPO_DIR in $NESTED_GIT_REPOS; do
        echo -e "\n${YELLOW}Checking nested repository: $REPO_DIR${NC}"

        # Skip if the nested repository's .git directory is being ignored
        if git check-ignore "$REPO_DIR/.git" &>/dev/null; then
            print_warning "Skipping $REPO_DIR (repository .git directory is ignored)"
            continue
        fi

        # Check if there are any staged files in the main repo that belong to this nested repo
        REPO_RELATIVE_PATH=$(echo "$REPO_DIR" | sed 's|^\./||')
        REPO_STAGED_IN_MAIN=$(echo "$MAIN_REPO_STAGED_FILES" | grep "^$REPO_RELATIVE_PATH/" || true)

        if [ -n "$REPO_STAGED_IN_MAIN" ]; then
            print_warning "Files from nested repository $REPO_RELATIVE_PATH are being committed from main repo:"
            echo "$REPO_STAGED_IN_MAIN"
            print_warning "Consider committing directly within the nested repository instead"
        fi

        # Run checks on the nested repository
        if ! run_checks_on_repository "$REPO_DIR"; then
            OVERALL_SUCCESS=false
        fi
    done
else
    print_success "No nested git repositories found"
fi

# Final result
print_header "Pre-Commit Summary"

if [ "$OVERALL_SUCCESS" = true ]; then
    print_success "All pre-commit checks passed! ✓"
    echo -e "\n${GREEN}You can now commit your changes.${NC}"
    exit 0
else
    print_error "Some pre-commit checks failed! ✗"
    echo -e "\n${RED}Please fix the issues above before committing.${NC}"
    echo -e "${YELLOW}Tips:${NC}"
    echo "  - Run './quick-phpcbf.sh all' to auto-fix coding standards"
    echo "  - Run './quick-phpcs.sh all' to check coding standards"
    echo "  - Run 'ddev phpstan' for detailed PHPStan analysis"
    echo "  - Run 'npm run spellcheck web/modules/custom/' for spell checking"
    exit 1
fi