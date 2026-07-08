sedwards@sedwards-mini gftp % ./gFTP.app/Contents/MacOS/gFTP 
dyld[14743]: Library not loaded: /opt/homebrew/opt/glib/lib/libglib-2.0.0.dylib
  Referenced from: <C5CB3AA2-0164-3B58-9790-D84BC257574B> /Users/sedwards/source/gftp/gFTP.app/Contents/Resources/bin/gftp-gtk
  Reason: tried: '/opt/homebrew/opt/glib/lib/libglib-2.0.0.dylib' (no such file), '/System/Volumes/Preboot/Cryptexes/OS/opt/homebrew/opt/glib/lib/libglib-2.0.0.dylib' (no such file), '/opt/homebrew/opt/glib/lib/libglib-2.0.0.dylib' (no such file)
zsh: abort      ./gFTP.app/Contents/MacOS/gFTP
sedwards@sedwards-mini gftp % 


#!/bin/bash

APP="gFTP.app"
LIB_DIR="$APP/Contents/Resources/lib"
SAFE_LIST="safe.csv"

touch "$SAFE_LIST"

echo "Starting library removal testing..."
echo "Safe files will be recorded in $SAFE_LIST"
echo ""

cd "$LIB_DIR" || exit 1

for lib in *.dylib
do
    echo ""
    echo "--------------------------------------"
    echo "Testing: $lib"
    echo "--------------------------------------"

    # Rename library
    mv "$lib" "$lib.bak"

    echo "Opening gFTP..."
    open "../../../../$APP"

    echo ""
    read -p "Did gFTP open successfully? (1=yes / 0=no): " result

    if [ "$result" == "1" ]; then
        echo "SAFE TO REMOVE: $lib"

        # record original filename
        echo "$lib" >> "../../../../../$SAFE_LIST"

        # remove the .bak permanently
        rm "$lib.bak"

    else
        echo "Required library. Restoring..."

        # restore original file
        mv "$lib.bak" "$lib"
    fi

    echo "Closing gFTP..."
    osascript -e 'tell application "gFTP" to quit' 2>/dev/null

done

echo ""
echo "======================================"
echo "Testing complete."
echo "Safe libraries saved in: $SAFE_LIST"
echo "======================================"


