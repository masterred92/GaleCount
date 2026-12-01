package.path = "./tests/?.lua;" .. package.path
local M = require("mock_wow")
M.install()
M.trees = { { 375, "Elemental", 0 }, { 373, "Enhancement", 31 }, { 374, "Restoration", 5 } }
local ns = M.loadAddon(".", "GaleCount")
local GC, UI = KennyGaleCount, ns.UI
local check = M.check
M.fire("PLAYER_LOGIN")
check(KennyGaleCountDB and KennyGaleCountDB.session, "saved variables set up")
check(UI.Frame() ~= nil, "window built")

-- theme: class first, then the tree with the most points
check(GC.theme.class == "SHAMAN" and GC.theme.tree == "Enhancement" and GC.theme.sound == 568049, "Enhancement storm theme")
M.trees = { { 375, "Elemental", 31 }, { 373, "Enhancement", 0 }, { 374, "Restoration", 20 } }
GC.UpdateTheme()
check(GC.theme.tree == "Elemental" and GC.theme.sound == 568516, "Elemental lightning theme")
M.trees = { { 9999, "Unknown", 0 }, { 9998, "Unknown2", 0 }, { 9997, "Water", 40 } }
GC.UpdateTheme()
check(GC.theme.sound == 569133, "unknown SkillLine IDs fall back to tree order (3rd = Restoration)")
M.trees = { { 375, "Elemental", 10 }, { 373, "Enhancement", 10 }, { 374, "Restoration", 0 } }
GC.UpdateTheme()
check(GC.theme.tree == nil and GC.theme.sound == 568049, "tie: class theme")
M.trees = nil
GC.UpdateTheme()
check(GC.theme.tree == nil and math.abs(GC.theme.frame[2] - 0x70 / 255) < 1e-6, "no talent data: Shaman class theme (0070DE)")
M.class = "MAGE"; M.trees = { { 237, "Arcane", 0 }, { 8, "Fire", 30 }, { 6, "Frost", 11 } }
GC.UpdateTheme()
check(GC.theme.class == "MAGE" and GC.theme.sound == 568461, "Mage Fire theme")
M.class = "WARLOCK"; M.trees = { { 355, "Affliction", 0 }, { 354, "Demonology", 0 }, { 593, "Destruction", 21 } }
GC.UpdateTheme()
check(GC.theme.sound == 568508 and GC.theme.accent[2] > GC.theme.accent[1], "Warlock Destruction fel fire (green)")
M.class = "NOTACLASS"; M.trees = nil
GC.UpdateTheme()
check(GC.theme.sound == 568049, "unknown class falls back to Shaman")
for class, th in pairs(ns.THEMES) do
  check(type(th.sound) == "number" and #th.frame == 6 and #th.accent == 6 and #th.order == 3, "theme data shape " .. class)
  for _, sl in ipairs(th.order) do check(th.trees[sl], class .. " tree " .. sl .. " has an entry") end
end
M.class = "SHAMAN"; M.trees = { { 375, "Elemental", 0 }, { 373, "Enhancement", 31 }, { 374, "Restoration", 0 } }
GC.UpdateTheme()

-- procs: weapon (2 swings) and totem (1), cast + aura deduped, unknown and secret spells ignored
M.fire("PLAYER_REGEN_DISABLED")
M.combat = true
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 16361)
M.fire("UNIT_AURA", "player", { addedAuras = { { spellId = 16361 } } })
check(GC.fight.procs == 1 and GC.fight.extra == 2, "one weapon proc, cast and aura deduped")
M.advance(1)
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-2", 10610)
check(GC.fight.procs == 2 and GC.fight.totem == 1 and GC.fight.extra == 3, "totem proc counts 1 extra swing")
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-3", 403) -- Lightning Bolt
M.fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "cast-4", 16361)
local secretID = {}; M.secret[secretID] = true
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-5", secretID)
check(GC.fight.procs == 2, "other spells, other units and secret IDs ignored")
-- streak thunder: 2 procs within 4s played the theme sound once
check(#M.sounds == 1 and M.sounds[1][1] == 568049, "streak thunder with the theme sound")
M.advance(1)
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-6", 16361)
check(#M.sounds == 1, "one rumble per streak")
-- live view with secret meter values: no maths, no error
local secretTotal = setmetatable({}, { __tostring = function() return "SECRET" end }); M.secret[secretTotal] = true
M.meter = { total = secretTotal, rows = { { 6603, secretTotal } } }
UI.RenderLive()
check(true, "live render with secret values")
-- fight ends: meter readable, Windfury rows present
M.combat = false
M.meter = { total = 10000, rows = { { 6603, 6000 }, { 16361, 2400 }, { 10610, 600 }, { 17364, 1000 } } }
M.fire("PLAYER_REGEN_ENABLED")
M.advance(1)
local f = GC.lastFight
check(f and f.procs == 3 and f.wf == 3000 and math.abs(f.share - 0.3) < 1e-9 and f.avg == 1000, "fight: Windfury damage, share, avg per proc")
local s = GC.SessionStats()
check(s.procs == 3 and s.wf == 3000 and s.total == 10000 and s.bestAvg == 1000, "session totals")
check(KennyGaleCountDB.meterSplits == true, "learned that the meter splits Windfury")
-- second fight, meter does NOT list Windfury: count only, no invented damage
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true
M.advance(5)
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c7", 16361)
M.combat = false
M.meter = { total = 5000, rows = { { 6603, 5000 } } }
M.fire("PLAYER_REGEN_ENABLED"); M.advance(1)
check(GC.lastFight.wf == nil and GC.lastFight.procs == 1, "no Windfury row: no damage number made up")
check(GC.SessionStats().wf == 3000 and GC.SessionStats().procs == 4, "session keeps only measured damage")
check(KennyGaleCountDB.meterSplits == false, "learned the meter doesn't split")
check(table.concat(UI.Lines(), "\n"):find("counting procs only", 1, true), "window says it is counting procs only")
-- meter still secret after combat: retries, then gives up without numbers
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true; M.advance(5)
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c8", 16361)
M.combat = false; M.meter = { total = secretTotal, rows = {} }
M.fire("PLAYER_REGEN_ENABLED"); M.advance(10)
check(GC.lastFight and GC.lastFight.total == nil and GC.lastFight.procs == 1, "secret meter: procs only, no numbers")

-- record thunder after a fight with a better average
GC.ResetSession()
GC.Settings().sound = "record"
M.sounds = {}
for i, wf in ipairs({ 2000, 3000 }) do
  M.fire("PLAYER_REGEN_DISABLED"); M.combat = true; M.advance(10)
  M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "r" .. i, 16361); M.advance(1)
  M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "s" .. i, 16361)
  M.combat = false; M.meter = { total = 10000, rows = { { 16361, wf } } }
  M.fire("PLAYER_REGEN_ENABLED"); M.advance(1)
end
check(#M.sounds == 1 and GC.SessionStats().bestAvg == 1500, "record thunder only when a best is beaten")
GC.Settings().sound = "streak"

-- slash commands
M.slash("/galecount", "reset")
check(GC.SessionStats().procs == 0 and GC.SessionStats().wf == 0, "/galecount reset clears the session")
M.slash("/gale", "size 300 200")
check(GC.Settings().width == 300 and GC.Settings().height == 200, "/gale size")
for i = 1, 5 do check(_G["SLASH_KENNYGALECOUNT" .. i] ~= "/gc", "/gc is not registered (game guild chat command)") end
check(SLASH_KENNYGALECOUNT1 == "/gale" and SLASH_KENNYGALECOUNT2 == "/galecount", "/gale primary, /galecount backup")
M.slash("/galecount", "size 9999 1")
check(GC.Settings().width == UI.MAX_W and GC.Settings().height == UI.MIN_H, "size is clamped")
M.slash("/galecount", "scale 5")
check(GC.Settings().scale == 2, "scale is clamped")
M.slash("/galecount", "lock")
check(GC.Settings().locked == true, "lock")
M.slash("/galecount", "streak 3 6")
check(GC.Settings().streakProcs == 3 and GC.Settings().streakSeconds == 6, "streak settings")
M.sounds = {}
M.slash("/galecount", "soundfile crack")
check(GC.Settings().soundFile == "crack" and M.sounds[1][1] == 565712, "sound file preview")
M.slash("/galecount", "sound bogus")
check(GC.Settings().sound == "streak", "unknown sound mode refused")
M.prints = {}
M.slash("/galecount", "meter")
check(M.printed("Windfury") , "/galecount meter lists rows")
M.combat = true; local before = GC.fight.procs
M.slash("/galecount", "test")
check(GC.fight.procs == before and M.printed("not in combat"), "no test preview in combat")
M.combat = false
M.slash("/galecount", "resetpos")
check(KennyGaleCountDB.point == nil and GC.Settings().scale == 1, "resetpos")
local h = KennyGaleCountDB.history
check(#h >= 5 and h[1].procs == 3 and h[1].wf == 3000, "history retains earlier measured fights across reset")
check(h[3].total == nil and h[3].wf == nil, "hidden meter data remains unknown in history")
local count = #h; GC.FinishFight(GC.fight, nil)
check(#h == count, "finished fight not counted twice")
M.prints = {}; M.slash("/gale", "history")
check(M.printed("observed procs"), "history command shows observed procs")
Enum.CooldownViewerCategory = { Essential = 0, Utility = 1, TrackedBuff = 2, TrackedBar = 3 }
C_CooldownViewer = {
  IsCooldownViewerAvailable = function() return true end,
  GetCooldownViewerCategorySet = function() return { 101, 102 } end,
  GetCooldownViewerCooldownInfo = function(id) return id == 101 and { spellID = 16361, linkedSpellIDs = { 10610 } } or { spellID = 403 } end,
}
local coverage = GC.CooldownCoverage()
check(coverage and coverage.scanned == 2 and #coverage.matched == 2, "cooldown metadata deduplicated across categories")
M.combat = true; check(GC.CooldownCoverage() == nil, "no cooldown metadata reads during combat"); M.combat = false
C_CooldownViewer = nil; check(GC.CooldownCoverage() == nil, "missing cooldown API is optional")

-- Regression: an old meter session must not be attributed to a new fight.
GC.ResetSession()
M.holdMeterSession = true
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "stale-meter-regression", 16361)
M.meter = { total = 99999, rows = { { 16361, 99999 } } }
M.combat = false; M.fire("PLAYER_REGEN_ENABLED"); M.advance(5)
check(GC.lastFight and GC.lastFight.total == nil, "stale meter session rejected")
-- Regression: a rapid second pull retains the observations of the first, without stale damage.
local previous = #GC.DB().history
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "rapid-pull-regression", 16361)
M.combat = false; M.fire("PLAYER_REGEN_ENABLED")
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true
check(#GC.DB().history == previous + 1 and GC.DB().history[previous + 1].total == nil, "rapid pull preserves previous observation")
M.holdMeterSession = false
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "new-pull-regression", 16361)
M.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "new-pull-regression", 16361)
check(GC.fight.procs == 1, "duplicate cast GUID counts once")
M.combat = false; M.meter = { total = 1000, rows = { { 16361, 300 } } }
M.fire("PLAYER_REGEN_ENABLED"); M.advance(1)
check(GC.lastFight.wf == 300, "fresh identified meter session accepted")
local average = GC.SessionStats().avg
check(average == 300, "matched session average uses observed sample")
-- A fight with readable damage but no visible procs/casts cannot inflate that average.
M.fire("PLAYER_REGEN_DISABLED"); M.combat = true
M.combat = false; M.meter = { total = 1000, rows = { { 16361, 700 } } }
M.fire("PLAYER_REGEN_ENABLED"); M.advance(1)
check(GC.SessionStats().avg == average, "unpaired damage excluded from average")
M.slash("/gale", "historyui")
check(UI.HistoryFrame() and UI.HistoryFrame():IsShown(), "graphical history opens")
check(UI.HistoryFrame().rows[1]:IsShown(), "recent history row visible")


M.done("GaleCount")
