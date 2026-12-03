#!/usr/bin/env bash

set -euo pipefail

WORK_DIR="${1:-$HOME/work}"

REPOS=(
  # bheem-bharat
  "bheem-bharat/admin|git@github.com:amiteshore/bheem-bharat-admin.git"
  "bheem-bharat/api|git@github.com:netpiedev/bheem-bharat-backend.git"
  "bheem-bharat/app|git@github.com:netpiedev/bheem-bharat-app.git"

  # goldenhour
  "goldenhour/admin|git@github.com:amiteshore/goldenhour-admin.git"
  "goldenhour/api|git@github.com:himonshuuu/golden-hour-api.git"
  "goldenhour/partner-app|git@github.com:subhodeep2005s/golden-hour-partner-app.git"
  "goldenhour/user-app|git@github.com:subhodeep2005s/golden-hour-user-app.git"

  # launch-commerce
  "launch-commerce/app1|git@github.com:amiteshore/launch-commerce-app1.git"
  "launch-commerce/app2|git@github.com:amiteshore/launch-commerce-app2.git"
  "launch-commerce/app3|git@github.com:amiteshore/launch-commerce-app3.git"
  "launch-commerce/app4|git@github.com:amiteshore/launch-commerce-app4.git"
  "launch-commerce/app5|git@github.com:amiteshore/launch-commerce-app5.git"
  "launch-commerce/web1|git@github.com:amiteshore/launch-commerce-web1.git"
  "launch-commerce/web2|git@github.com:amiteshore/launch-commerce-web2.git"
  "launch-commerce/web3|git@github.com:amiteshore/launch-commerce-web3.git"
  "launch-commerce/web4|git@github.com:amiteshore/launch-commerce-web4.git"
  "launch-commerce/web5|git@github.com:amiteshore/launch-commerce-web5.git"

  # launchx100.com
  "launchx100.com|git@github.com:subhodeep2005s/launchx100.com.git"

  # neetkosh
  "neetkosh/app|git@github.com:amiteshore/neetkosh-app.git"
  "neetkosh/web|git@github.com:amiteshore/neetkosh-web.git"

  # parentscare
  "parentscare/api|git@github.com:himonshuuu/healthzen-api.git"
  "parentscare/app|git@github.com:subhodeep2005s/healthzen-app.git"
  "parentscare/web|git@github.com:amiteshore/parentscareai-web.git"

  # rkclinic
  "rkclinic/admin|git@github.com:amiteshore/rk-admin.git"
  "rkclinic/api|git@github.com:subhodeep2005s/rkclinik-backend.git"
  "rkclinic/app|git@github.com:amiteshore/rk-app.git"

  # studyswap
  "studyswap/admin|git@github.com:subhodeep2005s/study-swap-admin.git"
  "studyswap/api|git@github.com:subhodeep2005s/study-swap-backend.git"
  "studyswap/app|git@github.com:amiteshore/studyswap-app.git"
  "studyswap/web|git@github.com:subhodeep2005s/study-swap-website.git"
)

if ! command -v git &>/dev/null; then
  echo "❌ git is not installed."
  exit 1
fi

echo "📁 Ensuring work directory exists: $WORK_DIR"
mkdir -p "$WORK_DIR"

cloned=0
skipped=0
failed=()

for entry in "${REPOS[@]}"; do
  rel_path="${entry%%|*}"
  remote_url="${entry#*|}"
  target_dir="$WORK_DIR/$rel_path"
  parent_dir="$(dirname "$target_dir")"

  mkdir -p "$parent_dir"

  if [[ -d "$target_dir/.git" ]]; then
    echo "⏭️  Skipping $rel_path (already cloned)"
    skipped=$((skipped + 1))
    continue
  fi

  if [[ -e "$target_dir" ]]; then
    echo "⚠️  Skipping $rel_path ($target_dir exists and is not a git repo)"
    failed+=("$rel_path (target exists, not a git repo)")
    continue
  fi

  echo "⬇️  Cloning $rel_path <- $remote_url"
  if git clone "$remote_url" "$target_dir"; then
    cloned=$((cloned + 1))
  else
    echo "❌ Failed to clone $rel_path"
    failed+=("$rel_path")
  fi
done

echo ""
echo "Summary: $cloned cloned, $skipped skipped, ${#failed[@]} failed."

if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed repos:"
  for item in "${failed[@]}"; do
    echo "  - $item"
  done
  exit 1
fi
