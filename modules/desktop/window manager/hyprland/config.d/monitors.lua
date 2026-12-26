-- P14s monitor
hl.monitor({
  output   = "eDP-1",
  mode     = "1920x1200@60",
  position = "0x0",
  scale    = 1,
  -- dms reserves nothing while autoHide is on: 40 px bar (innerPadding 4) + 4 px spacing
  reserved = { top = 44 },
})

-- office monitor mirror
-- hl.monitor({
--   output   = "HDMI-A-1",
--   mode     = "1920x1080@60",
--   position = "auto",
--   scale    = 1,
--   mirro    = true,
--   source   = "eDP-1",
-- })

-- LG TV Gentilly
-- hl.monitor({
--   output   = "HDMI-A-1",
--   mode     = "1920x1080@60",
--   position = "1920x0",
--   scale    = 1,
-- })
