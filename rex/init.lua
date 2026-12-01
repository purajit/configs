local prefix_key = "ctrl+t"

-- tmux-like shortcuts
rex.bind(prefix_key .. ">3", "pane.split", { direction = "right" })
rex.bind(prefix_key .. ">2", "pane.split", { direction = "down" })
rex.bind(prefix_key .. ">o", "pane.focus_next")
rex.bind(prefix_key .. ">0", "pane.close")
rex.bind(prefix_key .. ">f", "client.tab.new")
rex.bind(prefix_key .. ">n", "client.tab.next")
rex.bind(prefix_key .. ">p", "client.tab.previous")

-- Emacs-style copy mode
rex.bind("copy/ctrl+b", "pane.copy_mode.move", { to = "left" })
rex.bind("copy/ctrl+f", "pane.copy_mode.move", { to = "right" })
rex.bind("copy/ctrl+p", "pane.copy_mode.move", { to = "up" })
rex.bind("copy/ctrl+n", "pane.copy_mode.move", { to = "down" })
rex.bind("copy/alt+b", "pane.copy_mode.move", { to = "word_backward" })
rex.bind("copy/alt+f", "pane.copy_mode.move", { to = "word_forward" })
rex.bind("copy/ctrl+a", "pane.copy_mode.move", { to = "line_start" })
rex.bind("copy/ctrl+e", "pane.copy_mode.move", { to = "line_end" })
rex.bind("copy/alt+shift+,", "pane.copy_mode.move", { to = "history_top" })
rex.bind("copy/alt+shift+.", "pane.copy_mode.move", { to = "history_bottom" })
rex.bind("copy/ctrl+v", "pane.copy_mode.move", { to = "page_down" })
rex.bind("copy/alt+v", "pane.copy_mode.move", { to = "page_up" })
rex.bind("copy/ctrl+space", "pane.copy_mode.select", { mode = "char" })

-- tmux-fingers
local home = assert(os.getenv("HOME"), "HOME environment variable is not set")
package.path = package.path .. ";" .. home .. "/code/purajit/rex-fingers/?.lua"
require("rex-fingers")

-- Emacs incremental-search keys: the first C-s/C-r starts a search; later
-- presses move to the next/previous match of that search.
local copy_search_started = false
local copy_search_direction = nil

rex.action{
  name = "emacs_copy_search",
  args = { direction = "string", restart = "boolean?" },
  title = "Emacs Copy Mode Search",
  run = function(ctx, args)
    if copy_search_started and not args.restart then
      local direction = args.direction == copy_search_direction and "same" or "opposite"
      rex.client.queue("pane.copy_mode.search_again", { direction = direction })
    else
      rex.client.queue("pane.copy_mode.search", { direction = args.direction })
      copy_search_started = true
      copy_search_direction = args.direction
    end
  end,
}

rex.action{
  name = "emacs_copy_mode_enter",
  title = "Enter Copy Mode (Emacs bindings)",
  run = function(ctx, args)
    copy_search_started = false
    copy_search_direction = nil
    rex.client.queue("pane.copy_mode.enter")
  end,
}

rex.action{
  name = "emacs_copy_mode_exit",
  title = "Exit Copy Mode (Emacs bindings)",
  run = function(ctx, args)
    copy_search_started = false
    copy_search_direction = nil
    rex.client.queue("pane.copy_mode.exit")
  end,
}

rex.action{
  name = "emacs_copy_mode_yank",
  title = "Yank Copy Mode Selection (Emacs bindings)",
  run = function(ctx, args)
    copy_search_started = false
    copy_search_direction = nil
    rex.client.queue("pane.copy_mode.yank")
  end,
}

rex.bind("ctrl+t>[", "emacs_copy_mode_enter")
rex.bind("shift+cmd+c", "emacs_copy_mode_enter")
rex.bind("copy/ctrl+s", "emacs_copy_search", { direction = "forward" })
rex.bind("copy/ctrl+r", "emacs_copy_search", { direction = "backward" })
rex.bind("copy//", "emacs_copy_search", { direction = "forward", restart = true })
rex.bind("copy/shift+/", "emacs_copy_search", { direction = "backward", restart = true })
rex.bind("copy/ctrl+g", "emacs_copy_mode_exit")
rex.bind("copy/escape", "emacs_copy_mode_exit")
rex.bind("copy/q", "emacs_copy_mode_exit")
rex.bind("copy/ctrl+w", "emacs_copy_mode_yank")
rex.bind("copy/alt+w", "emacs_copy_mode_yank")
