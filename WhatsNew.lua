-- Generated from CHANGELOG.md by tools/release-notes.cjs --write.
local addon, ns = ...
local notes = {
    {"version", "1.1.2"},
    {"heading", "New"},
    {"item", "Open What's New in settings to read recent changes in game."},
    {"version", "1.1.1"},
    {"item", "Show whether styling is on, off or waiting for Forge or Zygor. Only offer Zygor options when they are available."},
}
function ns.ShowWhatsNew()
    LibStub("StewardProfiles-1.0"):ShowNews(addon, "Zygor Forge Skin", notes)
end
