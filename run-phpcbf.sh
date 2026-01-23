#!/bin/bash

# PHP CodeSniffer Beautifier (phpcbf) script for Drupal modules
# This script provides various phpcbf command examples for testing and fixing code

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print header
print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================${NC}"
}

# Function to print section
print_section() {
    echo -e "\n${YELLOW}--- $1 ---${NC}"
}

# Check if we're in the right directory
if [ ! -f "vendor/bin/phpcbf" ]; then
    echo -e "${RED}Error: phpcbf not found. Please run this script from the project root directory.${NC}"
    echo "Expected location: ./vendor/bin/phpcbf"
    exit 1
fi

# Check if web/modules/custom exists
if [ ! -d "web/modules/custom" ]; then
    echo -e "${RED}Error: web/modules/custom directory not found.${NC}"
    exit 1
fi

print_header "PHP CodeSniffer Beautifier (phpcbf) Script"
echo "Project: $(pwd)"
echo "Date: $(date)"

# Menu options
while true; do
    print_section "Available Commands"
    echo "1. Fix all custom modules with Drupal + DrupalPractice standards"
    echo "2. Fix specific module (my_module)"
    echo "3. Fix with verbose output (shows what's being fixed)"
    echo "4. Fix with Drupal standard only"
    echo "5. Fix and show diff (what changed)"
    echo "6. Check coding standards without fixing"
    echo "7. List available coding standards"
    echo "8. Run on current directory only (no recursion)"
    echo "9. Exit"

    echo -e "\n${GREEN}Please select an option (1-9): ${NC}"
    read -r choice

    case $choice in
        1)
            print_header "Fixing all custom modules with Drupal + DrupalPractice standards"
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice web/modules/custom/"
            ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice web/modules/custom/
            ;;
        2)
            print_header "Fixing specific module"
            echo -e "${GREEN}Enter the module machine name: ${NC}"
            read -r module_name
            if [ -z "$module_name" ]; then
                echo -e "${RED}Module name cannot be empty.${NC}"
                continue
            fi
            module_path="web/modules/custom/$module_name"
            if [ ! -d "$module_path" ]; then
                echo -e "${RED}Module directory $module_path not found.${NC}"
                echo -e "${YELLOW}Available modules:$(ls -1 web/modules/custom/ | grep -v "^\\.")${NC}"
                continue
            fi
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice $module_path/"
            ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice "$module_path/"
            ;;
        3)
            print_header "Fixing with verbose output"
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --verbose web/modules/custom/"
            ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --verbose web/modules/custom/
            ;;
        4)
            print_header "Fixing with Drupal standard only"
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal web/modules/custom/"
            ./vendor/bin/phpcbf --standard=Drupal web/modules/custom/
            ;;
        5)
            print_header "Fixing and showing diff"
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --report=diff web/modules/custom/"
            ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --report=diff web/modules/custom/
            ;;
        6)
            print_header "Checking coding standards without fixing (phpcs)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice web/modules/custom/
            ;;
        7)
            print_header "Available coding standards"
            ./vendor/bin/phpcbf -i
            ;;
        8)
            print_header "Fixing current directory only (no recursion)"
            echo "Command: ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --basepath=. web/modules/custom/"
            ./vendor/bin/phpcbf --standard=Drupal,DrupalPractice --basepath=. web/modules/custom/
            ;;
        9)
            print_header "Exiting"
            echo "Goodbye!"
            break
            ;;
        *)
            echo -e "${RED}Invalid option. Please select 1-9.${NC}"
            ;;
    esac

    echo -e "\n${GREEN}Press Enter to continue...${NC}"
    read
done
