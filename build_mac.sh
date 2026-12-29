#!/usr/bin/env bash

# idek if this uses brew python or some crap
# it just #WorksOnMyMachine

rm -rf build dist

# it SHOULD work on macos python3 as long as you install py2app and setuptools
python3 setup.py py2app

create-dmg --no-version-in-filename --overwrite dist/Subplaceinator.app dist
