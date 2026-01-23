#!/bin/bash

# Quick phpcs commands for Drupal modules
# Usage: ./quick-phpcs.sh [option]

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if phpcs exists
if [ ! -f "vendor/bin/phpcs" ]; then
    echo -e "${RED}Error: phpcs not found. Please run this script from the project root directory.${NC}"
    exit 1
fi

case "${1:-all}" in
    "all")
        echo -e "${BLUE}Running phpcs on all custom modules (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore="*/tests/*" web/modules/custom/
        ;;
    "single")
        echo -e "${GREEN}Enter the module machine name: ${NC}"
        read -r module_name
        if [ -z "$module_name" ]; then
            echo -e "${RED}Module name cannot be empty.${NC}"
            echo "Usage: ./quick-phpcs.sh my_module"
            exit 1
        fi
        module_path="web/modules/custom/$module_name"
        if [ ! -d "$module_path" ]; then
            echo -e "${RED}Module directory $module_path not found.${NC}"
            echo -e "${YELLOW}Available modules:$(ls -1 web/modules/custom/ | grep -v "^\\.")${NC}"
            exit 1
        fi
        echo -e "${BLUE}Running phpcs on module: $module_name (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore="*/tests/*" "$module_path"
        ;;
    "detailed")
        echo -e "${BLUE}Running phpcs with detailed output and colors (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --colors --ignore="*/tests/*" web/modules/custom/
        ;;
    "drupal-only")
        echo -e "${BLUE}Running phpcs with Drupal standard only (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal --ignore="*/tests/*" web/modules/custom/
        ;;
    "practice-only")
        echo -e "${BLUE}Running phpcs with DrupalPractice standard only (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=DrupalPractice --ignore="*/tests/*" web/modules/custom/
        ;;
    "summary")
        echo -e "${BLUE}Running phpcs with summary report (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=summary --ignore="*/tests/*" web/modules/custom/
        ;;
    "source")
        echo -e "${BLUE}Running phpcs with source codes shown (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --source --ignore="*/tests/*" web/modules/custom/
        ;;
    "sniffs")
        echo -e "${BLUE}Running phpcs with sniff codes (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --sniffs --ignore="*/tests/*" web/modules/custom/
        ;;
    "json")
        echo -e "${BLUE}Running phpcs with JSON output (excluding tests)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=json --ignore="*/tests/*" web/modules/custom/
        ;;
    "standards")
        echo -e "${BLUE}Available coding standards:${NC}"
        ./vendor/bin/phpcs -i
        ;;
    "explain")
        if [ -z "$2" ]; then
            echo -e "${YELLOW}Usage: ./quick-phpcs.sh explain [standard_name]${NC}"
            echo "Example: ./quick-phpcs.sh explain Drupal"
            echo "Available standards:"
            ./vendor/bin/phpcs -i | grep -E "^[A-Z]" | head -10
        else
            echo -e "${BLUE}Explaining standard: $2${NC}"
            ./vendor/bin/phpcs --standard="$2" --explain
        fi
        ;;
    "help")
        echo -e "${GREEN}Quick phpcs commands:${NC}"
        echo "  ./quick-phpcs.sh all           - Check all custom modules (default)"
        echo "  ./quick-phpcs.sh single        - Check specific module (prompts for name)"
        echo "  ./quick-phpcs.sh detailed      - Check with detailed output and colors"
        echo "  ./quick-phpcs.sh drupal-only   - Check with Drupal standard only"
        echo "  ./quick-phpcs.sh practice-only - Check with DrupalPractice standard only"
        echo "  ./quick-phpcs.sh summary       - Check with summary report"
        echo "  ./quick-phpcs.sh source        - Check with source codes shown"
        echo "  ./quick-phpcs.sh sniffs        - Check with sniff codes"
        echo "  ./quick-phpcs.sh json          - Check with JSON output"
        echo "  ./quick-phpcs.sh standards     - List available standards"
        echo "  ./quick-phpcs.sh explain [std] - Explain specific standard"
        echo ""
        echo -e "${YELLOW}Common Drupal standards:${NC}"
        echo "  - Drupal: Core Drupal coding standards"
        echo "  - DrupalPractice: Drupal best practices"
        echo "  - PSR2, PSR12: PHP-FIG standards"
        ;;
    *)
        echo -e "${GREEN}Usage: ./quick-phpcs.sh [all|single|detailed|drupal-only|practice-only|summary|source|sniffs|json|standards|explain|help]${NC}"
        echo "Default: all"
        ;;
esac
