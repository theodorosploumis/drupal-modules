# Contrib Drupal modules development

## How to work

- Add issues on Drupal.org for each project
- Create git branches for each issue
- Create a PR for each issue
- Use the contribution suggestions. See https://new.drupal.org/user/USER-ID/contribution-records
- Merge the PR (if tests pass)
- Close the issue

## Tools

- https://github.com/ddev/ddev-drupal-contrib
- https://www.drupal.org/project/coder
- https://www.npmjs.com/package/eslint-plugin-drupal-contrib
- https://git.drupalcode.org/project/dtt
- https://drupal-mrn.dev (this is using the Drupal.org issues system only to log commits, contributors etc.)

## New Drupal project

- https://www.drupal.org/project/add
- Use agent skill: `drupal-contrib-validator-cskill`

## Git precommit hook

See also for patterns: https://www.conventionalcommits.org/en/v1.0.0/

```bash
./pre-commit-check.sh
```

## Code Analysis Scripts

This project includes bash scripts for running PHP CodeSniffer (phpcs) and
PHP CodeSniffer Beautifier (phpcbf) with Drupal coding standards.

### Scripts Available

#### Interactive Scripts
- `run-phpcs.sh` - Interactive menu for PHP CodeSniffer checks
- `run-phpcbf.sh` - Interactive menu for PHP CodeSniffer auto-fixing

#### Quick Command Scripts
- `quick-phpcs.sh` - Quick commands for PHP CodeSniffer checks
- `quick-phpcbf.sh` - Quick commands for PHP CodeSniffer auto-fixing

### Usage

#### Quick Commands (Recommended)

```bash
# Check coding standards for all custom modules
./quick-phpcs.sh all

# Fix coding standard issues for all custom modules
./quick-phpcbf.sh all

# Check or fix specific module (will prompt for module name)
./quick-phpcs.sh my_module
./quick-phpcbf.sh my_module

# Check with detailed output
./quick-phpcs.sh detailed

# Fix with verbose output
./quick-phpcbf.sh verbose

# List available coding standards
./quick-phpcs.sh standards
./quick-phpcbf.sh standards

# Show all available commands
./quick-phpcs.sh help
./quick-phpcbf.sh help
```

#### Interactive Scripts

```bash
# Interactive menu for code checking
./run-phpcs.sh

# Interactive menu for code fixing
./run-phpcbf.sh
```

## phpstan

```bash
ddev phpstan
```

## phpunit

```bash
ddev phpunit
```

## cspell

```bash
npm install cspell
npm run spellcheck web/modules/custom/

```

## See also

- https://git.drupalcode.org/project/drupal/-/blob/11.x/composer.json
