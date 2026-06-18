#!/usr/bin/env bash
#
# clean.sh — remove all local Terraform artifacts (the ones ignored by
# .gitignore): .terraform/ working dirs, state files + backups, and the
# provider dependency lock files. Runs from the repo root regardless of CWD.
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Cleaning Terraform artifacts under: $ROOT"

# .terraform working directories (-prune so find does not descend into a
# directory it is about to delete).
find . -type d -name ".terraform" -prune -exec rm -Rf {} +

# State files and their backups.
find . -type f \( -name "terraform.tfstate*" -o -name ".terraform.tfstate*" \) -exec rm -Rf {} +

# Provider dependency lock files.
find . -type f -name ".terraform.lock.hcl" -exec rm -Rf {} +

echo "Done."
