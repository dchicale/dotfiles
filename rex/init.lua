-- Rex configuration, migrated from tmux, Herdr and Ghostty.
-- Prefix: ctrl+a (tmux and Herdr both used it).

-- Send a literal ctrl+a to the program in the pane.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Splits (Herdr config.toml:18-19; same keys as tmux.conf:3-4)
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })

-- Settings (Herdr config.toml:21)
rex.bind("ctrl+a>shift+s", "client.settings")

-- Pane focus (Herdr config.toml:24-27; same keys as tmux.conf:5-8)
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })

-- Tabs (Herdr config.toml:31-36)
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>shift+t", "client.tab.rename")
rex.bind("ctrl+a>shift+7", "client.tab.close")
rex.bind("ctrl+a>shift+x", "client.tab.close")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>ctrl+n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>ctrl+p", "client.tab.previous")
