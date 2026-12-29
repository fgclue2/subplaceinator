# The Subplaceinator

A tool that allows you to join ROBLOX subplaces via the terminal (or the extension)

## Demo

### Extension

![Video demonstration of the Subplaceinator extension for Firefox and Chrome](demos/extdemo.mp4)

### CLI

![Video demonstration of the Subplaceinator CLI](demos/clidemo.mp4)

## Installation

### Extension Installation

- Firefox: Install from Mozilla Addons (not avaible yet)
- Chrome: See Build - Web Extension - Chrome - Installing locally

### Extension: MacOS

1. Install the extension (See above)
2. Download the Subplaceinator dmg in the releases
3. Drag Subplaceinator.app to Applications
4. Done!

### Extension: Windows

Not available yet
<!-- 1. Install the extension (See above)
2. Download Subplaceinator Setup.exe from the releases
3. Run it and follow the steps
4. Done! -->

## CLI tool

To use the CLI tool, simply download the `subplaceinator.py` file in the releases and run it with python. Make sure you have Python installed ([available from python.org](https://python.org)), then install requests (`pip3 -U requests`).

## Build

### Subplace Launcher

#### MacOS

Subplaceinator uses `py2app` and sindresorhus' `create-dmg` and also `requests`
Make sure to install those before building (example uses [Homebrew](https://brew.sh)):

```sh
pip3 install -U py2app requests
brew install create
```

Then give the build script executable permission: `chmod +x build_mac.sh` and run it `./build_mac.sh`

#### Windows

Subplaceinator uses `py2app` and sindresorhus' `create-dmg` and also `requests`
Make sure to install those before building (example uses [Homebrew](https://brew.sh)):

```sh
pip3 install -U py2app requests
brew install create
```

Then give the build script executable permission: `chmod +x build_mac.sh` and run it `./build_mac.sh`

### Web Extension

#### Firefox

You will need [web-ext](https://extensionworkshop.com/documentation/develop/getting-started-with-web-ext/).

Add the executable permission to `build_ext.sh`: `chmod +x build_ext.sh`

And then run the script: `./build_ext.sh`

#### Chrome

Open `chrome://extensions`, toggle Developer Mode on, and then:

##### Installing locally

1. Click Load Unpacked
2. Select the `extension` folder
3. Done!

##### Packaging

1. Delete the `web-ext-artifacts` folder from `extension` if it exists
2. Click Pack Extensions
3. Set Extension root directory to `extension`
    - If you already have a private key which you want to use to pack the extension, set Private key file (optional) to that private key file!
4. Click Pack Extension
5. Done!
