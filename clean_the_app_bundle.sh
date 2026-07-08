#!/bin/bash

APP="gFTP.app"
LIB_DIR="$APP/Contents/Resources/lib"
BACKUP_DIR="backup"
SAFE_LIST="safe.csv"

mkdir -p "$BACKUP_DIR"
touch "$SAFE_LIST"

echo "Starting library test process..."
echo "Safe libraries will be written to $SAFE_LIST"
echo ""

cd "$LIB_DIR" || exit 1

# Collect unique library groups
groups=$(ls *.dylib | sed -E 's/^((lib[^._-]+)).*/\1/' | sort -u)

for group in $groups
do
    echo ""
    echo "=============================="
    echo "Testing group: $group"
    echo "=============================="

    files=$(ls ${group}*.dylib 2>/dev/null)

    if [ -z "$files" ]; then
        continue
    fi

    echo "Moving files:"
    echo "$files"

    for f in $files
    do
        mv "$f" "../../../$BACKUP_DIR/"
    done

    echo ""
    echo "Opening gFTP..."
    open "../../../$APP"

    echo ""
    read -p "Did gFTP load successfully? (1=yes / 0=no): " result

    if [ "$result" == "1" ]; then
        echo "$group" >> "../../../$SAFE_LIST"
        echo "Marked SAFE"
    else
        echo "Restoring files..."

        for f in $files
        do
            mv "../../../$BACKUP_DIR/$f" .
        done
    fi

    echo "Closing gFTP before next test..."
    osascript -e 'tell application "gFTP" to quit' 2>/dev/null

done

echo ""
echo "Testing complete!"
echo "Safe groups saved in $SAFE_LIST"


