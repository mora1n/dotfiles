-- ╭─────────────────────────────────────────────────────────╮
-- │                  Yazi Initialization                    │
-- ╰─────────────────────────────────────────────────────────╯

-- ═══════════════════════════════════════════════════════════
--  UI Enhancements
-- ═══════════════════════════════════════════════════════════

-- Integrate Starship prompt at bottom
require("starship"):setup()

-- Enable full border display
require("full-border"):setup()

-- Show repository status beside each file, after the normal linemode.
require("git"):setup({ order = 1500 })

-- ═══════════════════════════════════════════════════════════
--  Jump to Visible Files
-- ═══════════════════════════════════════════════════════════
local ok, easyjump = pcall(require, "easyjump")
if not ok then
	error("easyjump.yazi is not installed. Run: ya pkg install\n" .. tostring(easyjump))
end
easyjump:setup()
