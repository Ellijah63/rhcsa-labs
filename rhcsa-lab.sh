#!/usr/bin/env bash
set -euo pipefail

LAB_ROOT="$HOME/rhcsa-labs"
TOPICS_DIR="$LAB_ROOT/topics"

usage() {
    echo "Usage: $(basename "$0") <command> [topic]"
    echo ""
    echo "Commands:"
    echo "  list             List available topic packs"
    echo "  task <topic>     Print the task instructions for a topic"
    echo "  setup <topic>    Run setup.sh for a topic"
    echo "  verify <topic>   Run verify.sh for a topic"
    echo "  reset <topic>    Run reset.sh for a topic"
    exit 1
}

CMD="${1:-}"
TOPIC="${2:-}"

if [[ -z "$CMD" ]]; then
    usage
fi

if [[ "$CMD" == "list" ]]; then
    echo "Available RHCSA topics:"
    for dir in "$TOPICS_DIR"/*/; do
        [[ -d "$dir" ]] && echo "  - $(basename "$dir")"
    done
    exit 0
fi

if [[ -z "$TOPIC" ]]; then
    echo "Error: Missing topic name."
    usage
fi

TOPIC_DIR="$TOPICS_DIR/$TOPIC"
if [[ ! -d "$TOPIC_DIR" ]]; then
    echo "Error: Topic '$TOPIC' not found in $TOPICS_DIR"
    exit 1
fi

case "$CMD" in
    task)
        cat "$TOPIC_DIR/task.txt"
        ;;
    setup|verify|reset)
        SCRIPT="$TOPIC_DIR/${CMD}.sh"
        if [[ ! -x "$SCRIPT" ]]; then
            echo "Error: $SCRIPT not found or not executable."
            echo "Fix with: chmod +x $SCRIPT"
            exit 1
        fi
        "$SCRIPT"
        ;;
    *)
        echo "Error: Unknown command '$CMD'"
        usage
        ;;
esac
