local uv = vim.uv
local api = vim.api
local fn = vim.fn

local M = {}

-- 默认输入法
local default_input_source
-- 用来保存离开插入模式时的输入法
local prev_input_source

-- 离开插入模式时记录当前输入法，并切换到默认输入法
local function leave_insert()
  local handle = io.popen("macism") -- 获取当前输入法
  if not handle then
    return
  end

  local result = handle:read("*a")
  handle:close()
  local input_source = result:match("%S+") -- 获取非空的输入法名称

  -- 如果当前输入法不是默认输入法，记录当前输入法
  if input_source ~= default_input_source then
    prev_input_source = input_source
    fn.system("macism " .. default_input_source) -- 切换到默认输入法
  end
end

-- 进入插入模式时恢复之前的输入法
local function enter_insert()
  if prev_input_source and prev_input_source ~= default_input_source then
    -- 恢复之前的输入法
    fn.system("macism " .. prev_input_source)
  end
end

-- 配置插件
M.setup = function(opts)
  -- 如果是 SSH 会话，则不切换输入法
  if uv.os_getenv("SSH_TTY") ~= nil then
    return
  end

  -- 如果不是 macOS，则不切换输入法
  if not string.find(uv.os_uname().sysname, "Darwin") then
    return
  end

  -- 设置默认输入法，默认为 "com.apple.keylayout.Colemak"
  default_input_source = opts.default_input_source or "com.apple.keylayout.Colemak"

  -- 设置自动命令组
  local macism_augroup = api.nvim_create_augroup("macism_augroup", { clear = true })
  api.nvim_create_autocmd("InsertEnter", { callback = enter_insert, group = macism_augroup })
  api.nvim_create_autocmd("InsertLeave", { callback = leave_insert, group = macism_augroup })
end

return M

