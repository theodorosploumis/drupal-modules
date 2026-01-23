#!/bin/bash

# PHP CodeSniffer (phpcs) script for Drupal modules
# This script provides various phpcs command examples for checking code standards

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
if [ ! -f "vendor/bin/phpcs" ]; then
    echo -e "${RED}Error: phpcs not found. Please run this script from the project root directory.${NC}"
    echo "Expected location: ./vendor/bin/phpcs"
    exit 1
fi

# Check if web/modules/custom exists
if [ ! -d "web/modules/custom" ]; then
    echo -e "${RED}Error: web/modules/custom directory not found.${NC}"
    exit 1
fi

print_header "PHP CodeSniffer (phpcs) Script"
echo "Project: $(pwd)"
echo "Date: $(date)"

# Menu options
while true; do
    print_section "Available Commands"
    echo "1. Check all custom modules with Drupal + DrupalPractice standards"
    echo "2. Check specific module (my_module)"
    echo "3. Check with detailed output and colors"
    echo "4. Check with Drupal standard only"
    echo "5. Check with DrupalPractice standard only"
    echo "6. Check with summary report"
    echo "7. Check with source codes shown"
    echo "8. Check with full report including sniff codes"
    echo "9. Check with JSON output"
    echo "10. List available coding standards"
    echo "11. Show specific standard details"
    echo "12. Exit"

    echo -e "\n${GREEN}Please select an option (1-12): ${NC}"
    read -r choice

    case $choice in
        1)
            print_header "Checking all custom modules with Drupal + DrupalPractice standards (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore="*/tests/*" web/modules/custom/
            ;;
        2)
            print_header "Checking specific module (excluding tests)"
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
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore=\"*/tests/*\" $module_path/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --ignore="*/tests/*" "$module_path/"
            ;;
        3)
            print_header "Checking with detailed output and colors (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --colors --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --colors --ignore="*/tests/*" web/modules/custom/
            ;;
        4)
            print_header "Checking with Drupal standard only (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal --ignore="*/tests/*" web/modules/custom/
            ;;
        5)
            print_header "Checking with DrupalPractice standard only (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=DrupalPractice --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=DrupalPractice --ignore="*/tests/*" web/modules/custom/
            ;;
        6)
            print_header "Checking with summary report (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=summary --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=summary --ignore="*/tests/*" web/modules/custom/
            ;;
        7)
            print_header "Checking with source codes shown (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --source --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --source --ignore="*/tests/*" web/modules/custom/
            ;;
        8)
            print_header "Checking with full report including sniff codes (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --sniffs --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=full --sniffs --ignore="*/tests/*" web/modules/custom/
            ;;
        9)
            print_header "Checking with JSON output (excluding tests)"
            echo "Command: ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=json --ignore=\"*/tests/*\" web/modules/custom/"
            ./vendor/bin/phpcs --standard=Drupal,DrupalPractice --report=json --ignore="*/tests/*" web/modules/custom/
            ;;
        10)
            print_header "Available coding standards"
            ./vendor/bin/phpcs -i
            ;;
        11)
            print_header "Show specific standard details"
            echo -e "${GREEN}Enter standard name (e.g., Drupal, DrupalPractice): ${NC}"
            read -r standard_name
            echo "Command: ./vendor/bin/phpcs --standard=$standard_name --explain"
            ./vendor/bin/phpcs --standard="$standard_name" --explain
            ;;
        12)
            print_header "Exiting"
            echo "Goodbye!"
            break
            ;;
        *)
            echo -e "${RED}Invalid option. Please select 1-12.${NC}"
            ;;
    esac

    echo -e "\n${GREEN}Press Enter to continue...${NC}"
    read
done
