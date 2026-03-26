#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <game-slug> <entry-title> [summary]" >&2
  echo "Example: $0 meme-dash-arena \"Implemented mutator manager\"" >&2
  exit 1
fi

GAME_SLUG="$1"
ENTRY_TITLE="$2"
shift 2

LOG_FILE="games/${GAME_SLUG}/LOG.md"

if [ ! -f "$LOG_FILE" ]; then
  echo "Error: log file not found: $LOG_FILE" >&2
  exit 1
fi

TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S %Z %z')"
BODY_FROM_ARGS="${*:-}"

if [ ! -t 0 ]; then
  BODY="$(cat)"
elif [ -n "$BODY_FROM_ARGS" ]; then
  BODY="$BODY_FROM_ARGS"
else
  BODY="No detailed summary provided."
fi

{
  echo ""
  echo "## [$TIMESTAMP] $ENTRY_TITLE"
  echo ""
  echo "### What Was Done"
  echo "$BODY"
  echo ""
  echo "### Commands Run"
  echo "- Add exact commands and a short output summary."
  echo ""
  echo "### Files Changed"
  echo "- Add changed file paths."
  echo ""
  echo "### Why This Step"
  echo "- Explain intent and expected impact."
  echo ""
  echo "### Next Step"
  echo "- One concrete follow-up action."
} >> "$LOG_FILE"

echo "Entry appended to $LOG_FILE at $TIMESTAMP"

