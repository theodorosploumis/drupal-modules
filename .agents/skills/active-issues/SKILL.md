---
name: active-issues
description: List open drupal.org issues for every custom module maintained under web/modules/custom. Run when the user asks for open issues, issue queue status, or what needs attention on the maintained modules.
---

# Active issues on maintained Drupal modules

Report the open drupal.org issue queue of each module under `web/modules/custom/`.

## Steps

1. Find drupal.org projects: loop over `web/modules/custom/*/` and read the git
   origin remote. A remote of the form `git@git.drupal.org:project/<name>.git`
   identifies the drupal.org project machine name `<name>`.
   - Folders without a git remote or with a non-drupal.org remote are local
     only: report them as "not on drupal.org", do not query.
2. Query open issues for each project:

   ```bash
   drupalorg project:issues <machine-name> all --limit 20 --format=md
   ```

   Run queries sequentially to respect drupal.org rate limits. A project that
   only prints its title header has zero open issues.
3. If a project returns "not found", verify with the registry API before
   claiming it does not exist:

   ```bash
   curl -s "https://www.drupal.org/api-d7/node.json?field_project_machine_name=<name>"
   ```

   An empty `list` confirms there is no such project (unpublished or sandbox
   only).
4. Report as one table per module with open issues: issue number, status,
   title, link (`https://www.drupal.org/node/<nid>`). Then list modules with
   zero open issues and modules that could not be queried, each with the
   reason. Flag duplicate-titled automated compatibility issues (for example
   duplicate Drupal 12 bot patches) as possible duplicates to close.

## Notes

- Requires the `drupalorg` CLI (drupalorg-cli skill) and SSH access to
  git.drupal.org for the remote check.
- Read-only: never comment, close, or re-open issues from this skill.
- Directory paths are relative to this repository root.
