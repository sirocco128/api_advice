#!/bin/bash

# Quick Git Commands for AI Development
# Usage: ./git-quick.sh [command]

case "$1" in
    "save")
        echo "💾 Saving current progress..."
        git add .
        git commit -m "AI Progress: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "✅ Progress saved!"
        ;;
    "rollback")
        echo "🔄 Rolling back to previous version..."
        git reset --hard HEAD~1
        echo "⏪ Rolled back 1 commit"
        ;;
    "rollback2")
        echo "🔄 Rolling back 2 versions..."
        git reset --hard HEAD~2
        echo "⏪ Rolled back 2 commits"
        ;;
    "rollback3")
        echo "🔄 Rolling back 3 versions..."
        git reset --hard HEAD~3
        echo "⏪ Rolled back 3 commits"
        ;;
    "status")
        echo "📊 Current Git Status:"
        git status --short
        ;;
    "history")
        echo "📜 Recent commits:"
        git log --oneline -10
        ;;
    "backup")
        echo "💾 Creating backup branch..."
        BACKUP_NAME="backup-$(date +%Y%m%d-%H%M%S)"
        git branch $BACKUP_NAME
        echo "✅ Backup created: $BACKUP_NAME"
        ;;
    "restore")
        if [ -z "$2" ]; then
            echo "❌ Please specify backup branch name"
            echo "Usage: ./git-quick.sh restore [backup-branch-name]"
        else
            echo "🔄 Restoring from backup: $2"
            git checkout $2
            git checkout -b restored-$(date +%H%M%S)
            echo "✅ Restored to new branch"
        fi
        ;;
    *)
        echo "🚀 Quick Git Commands for AI Development"
        echo ""
        echo "Commands:"
        echo "  save      - Save current progress"
        echo "  rollback  - Go back 1 version"
        echo "  rollback2 - Go back 2 versions"
        echo "  rollback3 - Go back 3 versions"
        echo "  status    - Show current status"
        echo "  history   - Show recent commits"
        echo "  backup    - Create backup branch"
        echo "  restore   - Restore from backup"
        echo ""
        echo "Example: ./git-quick.sh save"
        ;;
esac