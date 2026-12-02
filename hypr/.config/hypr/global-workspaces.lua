-- Plain global workspace numbering (1-10, where 10 is "0"), instead of
-- Omarchy's per-monitor blocks. Which monitor shows which workspace is decided
-- by the rules in workspace.lua; with a monitor unplugged, Hyprland moves its
-- workspaces onto the remaining one on its own.
--
-- Loaded before default.hypr.omarchy, so its require of
-- default.hypr.monitor-workspaces gets this instead and nothing renumbers.

package.preload["default.hypr.monitor-workspaces"] = function()
  local M = { slots = 10 }

  local function action(fn, expression)
    o.bind_expressions[fn] = expression
    return fn
  end

  function M.focus(slot)
    return action(function()
      hl.dispatch(hl.dsp.focus({ workspace = tostring(slot) }))
    end, "o.workspaces.focus(" .. slot .. ")")
  end

  function M.move_window(slot, follow)
    return action(function()
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(slot), follow = follow ~= false }))
    end, "o.workspaces.move_window(" .. slot .. (follow == false and ", false" or "") .. ")")
  end

  function M.move_to_monitor(direction)
    return action(function()
      hl.dispatch(hl.dsp.workspace.move({ monitor = direction }))
    end, string.format("o.workspaces.move_to_monitor(%q)", direction))
  end

  function M.move_window_to_monitor(direction)
    return action(function()
      hl.dispatch(hl.dsp.window.move({ monitor = direction }))
    end, string.format("o.workspaces.move_window_to_monitor(%q)", direction))
  end

  o.workspaces = M
  return M
end
