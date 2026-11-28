// Kestrel OS (DECISIONS.md D38): Firefox's own start page instead of Fedora's, and no pinned
// "Fedora Project - Start Page" tile. Loaded after firefox-redhat-default-prefs.js, so these win.
pref("browser.startup.homepage", "about:home");
pref("browser.newtabpage.pinned", "[]");
