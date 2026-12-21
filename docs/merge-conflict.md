# Merge Conflict Demonstration

## Scenario
Two branches independently modified the same README line:
- feature/docs-deployment
- feature/docs-security

The deployment branch was merged into main first.

## Conflict
Running git merge main from feature/docs-security caused
a content conflict in README.md.

Git displayed the conflicting changes using:
<<<<<<< HEAD
=======
>>>>>>> main

## Resolution
Combined the deployment and security descriptions into
a single statement, removed the conflict markers, staged
README.md and committed the merge resolution.

## Verification
git status confirmed a clean working tree.

Evidence: Screenshots 33 and 34.
