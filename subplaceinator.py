import os
import sys
from subprocess import run, Popen
from pathlib import Path
from argparse import ArgumentParser
from requests import post, HTTPError
from urllib.parse import urlparse
from tkinter import messagebox, Tk

__version__ = "1.0"

parser = ArgumentParser("subplaceinator")

parser.add_argument("-t", "--token", required=False, help="set the login token value temporarily")
parser.add_argument("-p", "--placeid", required=False, help="set the Place ID to join", default=1818)
parser.add_argument("-e", "--edit-token", required=False, help="edit roblosecurity token", action='store_true')
parser.add_argument("url", nargs='?', default=None, help="used by the subplaceinator extension")

root = Tk()
root.withdraw()
args = parser.parse_args()

placeId = args.placeid

def error(message):
    messagebox.showerror("Subplaceinator Error", message)
    root.update()

if args.url and args.url.startswith("subplaceinator://"):
    try:
        error(int(urlparse(args.url).netloc))
        placeId = int(urlparse(args.url).netloc)
    except:
        error("Invalid Place ID from launcher URL")
        sys.exit(1)


print("This is the Subplaceinator, version " + __version__)

if sys.platform == "darwin":
    CONFIG_PATH = Path.home() / ".config" / "subplaceinator"
elif sys.platform == "win32":
    CONFIG_PATH = Path(os.getenv('LOCALAPPDATA')) / "Subplaceinator"
else:
    print("Your system does not support the Subplaceinator. Please use MacOS or Windows.")
    sys.exit(1)

def symlink(source, link_name):
    if callable(getattr(os, "symlink", None)):
        getattr(os, "symlink", None)(source, link_name)
    elif sys.platform == "win32":
        import ctypes

        CreateSymbolicLinkW = ctypes.windll.kernel32.CreateSymbolicLinkW
        CreateSymbolicLinkW.argtypes = (ctypes.c_wchar_p, ctypes.c_wchar_p, ctypes.c_uint32)
        CreateSymbolicLinkW.restype = ctypes.c_ubyte

        flags = 1 if os.path.isdir(source) else 0
        if CreateSymbolicLinkW(link_name, source, flags) == 0:
            raise ctypes.WinError()

def editToken():
    if sys.platform == "darwin":
        run(["open", "-W", "-n", "-t", "-e", (CONFIG_PATH / "token")])
    elif sys.platform == "win32":
        # i hate windows
        try:
            symlink((CONFIG_PATH / "token"), (CONFIG_PATH / "token.txt"))
        except FileExistsError:
            pass
        os.startfile((CONFIG_PATH / "token.txt"), "edit")
    
    sys.exit(0)

if args.edit_token == True:
    _ = editToken()

try:
    if args.token:
        token = {".ROBLOSECURITY": args.token}
    if (CONFIG_PATH / "token").is_file():
        with open(CONFIG_PATH / "token", "r") as file:
            token = {".ROBLOSECURITY": file.readlines()[0].strip()}
    else:
        os.makedirs((CONFIG_PATH), exist_ok=True)
        with open((CONFIG_PATH / "token"), "w") as file:
            file.write("""
You seem to not have a ROBLOSECURITY token (or yours got invalidated by roblox) saved in the Subplaceinator's settings.
This token can be found by going to https://roblox.com, then:
  - Firefox: Ctrl+Shift+I or F12 (MacOS) then Storage -> Cookies -> https://roblox.com -> Double-click on Value next to .ROBLOSECURITY
  - Chromium based browsers: Do the same thing as for Firefox but go to Application instead of Storage
and paste it into the FIRST LINE OF THIS FILE!

Note: You will have to reopen the Subplaceinator to do the action you were trying to do before updating your token!
            """)
        editToken()

    csrfRequest = post("https://roblox.com", cookies=token)
    csrfToken = csrfRequest.headers.get('X-Csrf-Token', '')
    if csrfToken == "":
        error("Roblox didn't deliver a CSRF token. Is your ROBLOSECURITY valid? (editable by running subplaceinator with -e)")
        sys.exit(1)

    ticketRequest = post("https://auth.roblox.com/v1/authentication-ticket", headers={
        "X-Csrf-Token": csrfToken.strip(),
        "Content-Type": "application/json",
        "Referer": "https://www.roblox.com"
    }, cookies=token)
    ticketRequest.raise_for_status()
    ticketTicket = ticketRequest.headers.get('Rbx-Authentication-Ticket', '')
    if ticketTicket == "":
        error("Roblox didn't deliver an authentication ticket. Is your ROBLOSECURITY valid? (editable by running subplaceinator with -e)")
        sys.exit(1)

    final_url = f"roblox-player:1+launchmode:play+gameinfo:{ticketTicket}+placelauncherurl:https%3A%2F%2Fwww.roblox.com%2FGame%2FPlaceLauncher.ashx%3Frequest%3DRequestGame%26placeId%3D{placeId}+LaunchExp:InApp"
    print("Roblox is now loading... Get ready!")
    if sys.platform == "win32":
        os.startfile(final_url)
    elif sys.platform == "darwin":
        run(["open", final_url])
except HTTPError as e:
    if e.response.status_code == 401:
        error("Your ROBLOX token has been invalidated by Roblox (usually caused by using VPNs, etc). Subplaceinator will now open a text editor for you to paste your token in.")
        _ = editToken()
except Exception as e: 
    error("An unexpected error happened and the Subplaceinator needs to quit. We're sorry!")
    print(repr(e))
    sys.exit(1)