-- yazi in a Snacks float as a file picker: the files chosen with Enter open as buffers, q just closes.
-- --chooser-file makes yazi write the chosen paths there and exit instead of opening them itself.
local M = {}

function M.open()
  if vim.fn.executable("yazi") == 0 then
    vim.notify("yazi not found on PATH", vim.log.levels.ERROR)
    return
  end
  -- yazi given a file starts in its directory with that file hovered; unnamed or non-file buffers start in cwd
  local current = vim.api.nvim_buf_get_name(0)
  local target = vim.uv.fs_stat(current) and current or vim.fn.getcwd()
  local chooser = vim.fn.tempname()
  local win = Snacks.win({ style = "float", width = 0.9, height = 0.9, border = "rounded", enter = true })
  vim.fn.jobstart({ "yazi", "--chooser-file", chooser, target }, {
    term = true,
    on_exit = function()
      win:close()
      -- q writes no chooser file, so readfile fails and nothing opens
      local ok, files = pcall(vim.fn.readfile, chooser)
      os.remove(chooser)
      for _, f in ipairs(ok and files or {}) do
        if f ~= "" then
          vim.cmd.edit(vim.fn.fnameescape(f))
        end
      end
    end,
  })
  vim.cmd.startinsert()
end

return M
