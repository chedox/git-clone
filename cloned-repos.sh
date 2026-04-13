#!/bin/bash

# Set base target directory
BASE_DIR="./cloned-repos"
mkdir -p "$BASE_DIR"

# Clean line endings (macOS-safe)
sed -i '' $'s/\r$//' repos.txt

# Read repos.txt line by line
while IFS='|' read -r REPO_URL DIR_NAME BRANCH; do
  # Skip empty lines or comment lines
  [[ -z "$REPO_URL" || "$REPO_URL" =~ ^# ]] && continue

  # Determine final target directory
  TARGET_DIR="$BASE_DIR/${DIR_NAME}_${BRANCH}"

  if [ -d "$TARGET_DIR/.git" ]; then
    cd "$TARGET_DIR" || continue

    CURRENT_REMOTE=$(git config --get remote.origin.url)
    CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

    if [[ "$CURRENT_REMOTE" == "$REPO_URL" && "$CURRENT_BRANCH" == "$BRANCH" ]]; then
      echo "⏩ Skipping: $DIR_NAME (already cloned with branch '$BRANCH')"
      cd - > /dev/null
      echo "------------------------------"
      continue
    fi

    cd - > /dev/null
  fi

  echo "📦 Cloning $REPO_URL into '$TARGET_DIR' ..."
  git clone --branch "$BRANCH" "$REPO_URL" "$TARGET_DIR"

  if [ $? -eq 0 ]; then
    echo "✅ Finished: ${DIR_NAME} (branch: $BRANCH)"
  else
    echo "❌ Failed to clone: $REPO_URL (branch: $BRANCH)"
  fi

  echo "------------------------------"
done < repos.txt

echo "🎉 All repositories processed."
