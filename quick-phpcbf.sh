#!/bin/bash

# Quick phpcbf commands for Drupal modules
# Usage: ./quick-phpcbf.sh [option]

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

case "${1:-all}" in
    "all")
        echo -e "${BLUE}Running phpcbf on all custom modules...${NC}"
        ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice web/modules/custom/
        ;;
    "single")
        echo -e "${GREEN}Enter the module machine name: ${NC}"
        read -r module_name
        if [ -z "$module_name" ]; then
            echo -e "${RED}Module name cannot be empty.${NC}"
            echo "Usage: ./quick-phpcbf.sh my_module"
            exit 1
        fi
        module_path="web/modules/custom/$module_name"
        if [ ! -d "$module_path" ]; then
            echo -e "${RED}Module directory $module_path not found.${NC}"
            echo -e "${YELLOW}Available modules:$(ls -1 web/modules/custom/ | grep -v "^\\.")${NC}"
            exit 1
        fi
        echo -e "${BLUE}Running phpcbf on module: $module_name${NC}"
        ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice "$module_path"
        ;;
    "verbose")
        echo -e "${BLUE}Running phpcbf with verbose output...${NC}"
        ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --verbose web/modules/custom/
        ;;
    "drupal-only")
        echo -e "${BLUE}Running phpcbf with Drupal standard only...${NC}"
        ./vendor/bin/phpcbf --standard=Drupal web/modules/custom/
        ;;
    "diff")
        echo -e "${BLUE}Running phpcbf and showing diff...${NC}"
        ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --report=diff web/modules/custom/
        ;;
    "check")
        echo -e "${BLUE}Checking coding standards (no fixes)...${NC}"
        ./vendor/bin/phpcs --standard=Drupal,DrupalPractice web/modules/custom/
        ;;
    "standards")
        echo -e "${BLUE}Available coding standards:${NC}"
        ./vendor/bin/phpcbf -i
        ;;
    "help")
        echo -e "${GREEN}Quick phpcbf commands:${NC}"
        echo "  ./quick-phpcbf.sh all           - Fix all custom modules (default)"
        echo "  ./quick-phpcbf.sh single        - Fix specific module (prompts for name)"
        echo "  ./quick-phpcbf.sh verbose       - Fix with verbose output"
        echo "  ./quick-phpcbf.sh drupal-only   - Fix with Drupal standard only"
        echo "  ./quick-phpcbf.sh diff          - Fix and show what changed"
        echo "  ./quick-phpcbf.sh check         - Check standards without fixing"
        echo "  ./quick-phpcbf.sh standards     - List available standards"
        ;;
    *)
        echo -e "${GREEN}Usage: ./quick-phpcbf.sh [all|single|verbose|drupal-only|diff|check|standards|help]${NC}"
        echo "Default: all"
        ;;
esac
