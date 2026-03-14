local Config = {}

-- Root package for physical switch/control plugins.
-- Child packages own their own config and tags. This file exists so the Switches
-- package follows the same structure as the other top-level plugins.
Config.Enabled = true

return Config
