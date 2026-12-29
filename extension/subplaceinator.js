const buttonParent = document.querySelector(
  'a.btn[href^="https://www.roblox.com/games/"]',
).parentElement;
const launchButton = document.createElement("div");
const launchAnchor = document.createElement("a");
launchButton.style.paddingTop = "4px"
launchAnchor.classList.add("btn", "btn-flat-light-blue", "rounded-pill", "shadow-none");
launchAnchor.role = "button";
launchAnchor.rel = "noopener";
launchAnchor.textContent = "Launch with Subplaceinator";
launchAnchor.href = "subplaceinator://" + window.location.pathname.toString().replace("place/", "").replace("/", "");
launchButton.appendChild(launchAnchor);
buttonParent.appendChild(launchButton);