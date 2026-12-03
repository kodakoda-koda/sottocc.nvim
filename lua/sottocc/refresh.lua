-- After Claude changes files, reload stale buffers and tell anyone else who
-- is listening. File explorers are left to watch the filesystem themselves
-- (oil's watch_for_changes, for one), or to listen for User SottoccFilesChanged.

local M = {}

local EDIT_TOOLS = { Edit = true, MultiEdit = true, Write = true, NotebookEdit = true }

---@param tool_name string
---@return boolean
function M.is_edit(tool_name)
  return EDIT_TOOLS[tool_name] == true
end

---Whether a tool can change the filesystem. Bash can move, delete and
---rewrite anything, but says nothing about which paths it touched.
---@param tool_name string
---@return boolean
function M.touches_files(tool_name)
  return M.is_edit(tool_name) or tool_name == "Bash"
end

---@param paths string[]? files known to have changed; empty after Bash
function M.run(paths)
  -- Reload any buffer whose file changed on disk. Buffers with unsaved
  -- changes are left alone and Neovim warns about them.
  pcall(vim.cmd, "checktime")

  pcall(vim.api.nvim_exec_autocmds, "User", {
    pattern = "SottoccFilesChanged",
    data = { paths = paths or {} },
  })
end

return M
