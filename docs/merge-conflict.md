# Merge Conflict Demonstration

## Scenario
The feature/docs-deployment and feature/docs-security
branches independently modified the same README line.
The deployment branch was merged into main first.

## Conflict
Running git merge main from feature/docs-security caused
a content conflict in README.md.

    <<<<<<< HEAD
    Deploy and secure a Python web application with HTTPS and restricted network access
    =======
    Deploy and maintain a Python web application with automated server provisioning
    >>>>>>> main

## Resolution
The resolved line combined both changes:

    Deploy and secure a Python web application with automated provisioning, HTTPS and restricted network access

The conflict markers were removed and README.md was staged and committed.

Resolution commit: 7ab388f

## Git History

    * 89897f6 (HEAD -> fix/review-feedback) Correct deployed monitoring documentation
    * d417ffd Make package installation noninteractive
    * c7c28e0 Configure daily rotation for monitoring logs
    * 362b8e4 Log monitoring failures and make disk path configurable
    * 47f1d69 Fix
    * 2d7f67b (origin/main, main) Update README.md
    * 04b0a77 Enhance project README
    *   ab01faf Merge pull request #3 from AyushC-0/feature/docs-security
    |\
    | * caeff29 (origin/feature/docs-security, feature/docs-security) Document deliberate Git merge conflict and resolution
    | *   7ab388f Resolve README merge conflict by combining deployment and security changes
    | |\
    | |/
    |/|
    * |   eeade0b Merge deployment README improvement
    |\ \
    | * | f1b6fef (feature/docs-deployment) Expand deployment overview in README
    |/ /
    | * a984254 Expand security overview in README
    |/
    *   a3c448f Merge pull request #2 from AyushC-0/feature/setup-script
    |\
    | * 9044fda (origin/feature/setup-script, feature/setup-script) Automate reproducible server deployment with setup script
    |/
    *   7bc3e9c Merge pull request #1 from AyushC-0/feature/health-monitor
    |\
    | * a432178 (origin/feature/health-monitor, feature/health-monitor) Implement automated resource and application health monitoring
    |/
    * c05f806 Document backend outage and nginx misconfiguration troubleshooting
    * f2573eb Harden SSH authentication and document firewall policy
    * 372d3fd Harden SSH authentication and document firewall policy~
    * acb605d Configure nginx reverse proxy with HTTP and HTTPS support
    * 0278243 Configure systemd service with restricted user and automatic restart
    * 9e80a85 Add Python web application and external configuration
    * a263e32 Initialize project structure, README and gitignore

## Evidence

- [Original merge conflict](screenshots/33-git-merge-conflict.png)
- [Conflict resolution](screenshots/34-merge-conflict-resolved.png)
- [Merged pull request](screenshots/35-conflict-pr-merged.png)
