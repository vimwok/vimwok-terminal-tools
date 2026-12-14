-- Native terminal buffers, reused by project and task without an extra plugin.
local M = {}
local settings = {}

function M.setup(opts) settings = opts or {} end
local modal = require("nvim_editor_core.modal")

local function float_terminal(buf, width, height)
    local function config()
        return modal.config(width(), height(), { title = " Terminal " })
    end
    local win = vim.api.nvim_open_win(buf, true, config())
    modal.resize(win, function() vim.api.nvim_win_set_config(win, config()) end)
    return win
end

local terminals = {}
local function open(key, argv, direction)
    local cwd = vim.fn.getcwd()
    key = cwd .. ":" .. key
    local item = terminals[key]
    -- A user may have switched buffers in the original split.
    if item and item.win and vim.api.nvim_win_is_valid(item.win)
        and vim.api.nvim_win_get_buf(item.win) == item.buf then
        if vim.fn.winnr("$") == 1 and vim.api.nvim_win_get_config(item.win).relative == ""
            and #vim.api.nvim_list_tabpages() == 1 then
            vim.api.nvim_win_call(item.win, function() vim.cmd("hide enew") end)
        else
            vim.api.nvim_win_hide(item.win)
        end
        item.win = nil
        return
    end
    if not item or not vim.api.nvim_buf_is_valid(item.buf) then
        item = { buf = vim.api.nvim_create_buf(false, true) }
        terminals[key] = item
    end
    if direction == "horizontal" then
        vim.cmd("botright " .. math.max(3, math.floor(vim.o.lines * 0.3)) .. "split")
        item.win = vim.api.nvim_get_current_win()
        vim.api.nvim_win_set_buf(item.win, item.buf)
    elseif direction == "vertical" then
        vim.cmd("botright vsplit")
        item.win = vim.api.nvim_get_current_win()
        vim.api.nvim_win_set_buf(item.win, item.buf)
    else
        item.win = float_terminal(item.buf, function() return math.floor(vim.o.columns * 0.85) end,
            function() return math.floor(vim.o.lines * 0.7) end)
    end
    vim.wo[item.win].number = false
    vim.wo[item.win].relativenumber = false
    vim.wo[item.win].signcolumn = "no"
    if not item.job then
        local job_options = {
            cwd = cwd,
            on_exit = function(_, code)
                item.job = nil
                vim.schedule(function()
                    if terminals[key] == item then
                        -- Leave finished output visible; a new invocation starts a fresh job.
                        terminals[key] = nil
                    end
                    if code ~= 0 then vim.notify("Terminal exited with status " .. code, vim.log.levels.WARN) end
                end)
            end,
        }
        local spawn = vim.fn.termopen
        if vim.fn.has("nvim-0.11") == 1 then
            spawn = vim.fn.jobstart
            job_options.term = true
        end
        local ok, job = pcall(spawn, argv, job_options)
        if not ok or job <= 0 then
            if item.win and vim.api.nvim_win_is_valid(item.win) then vim.api.nvim_win_close(item.win, true) end
            pcall(vim.api.nvim_buf_delete, item.buf, { force = true })
            terminals[key] = nil
            vim.notify("Could not start terminal", vim.log.levels.ERROR)
            return
        end
        item.job = job
        vim.bo[item.buf].bufhidden = "hide"
    end
    vim.cmd("startinsert")
end
local function open_shell(direction)
    if direction == "float" then
        local buf = vim.api.nvim_create_buf(false, true)
        float_terminal(buf, function() return math.min(100, vim.o.columns - 6) end,
            function() return math.min(20, vim.o.lines - 6) end)
    elseif direction == "vertical" then vim.cmd("vsplit") else vim.cmd("belowright split") end
    vim.cmd("terminal")
    vim.cmd("startinsert")
end

function M.toggle(direction)
    direction = direction or "float"
    if settings.new_shell then return open_shell(direction) end
    return open(direction, { vim.o.shell }, direction)
end
function M.run(task)
    local python = task ~= "node" and settings.python and settings.python() or "python3"
    local commands = {
        python = { python }, node = { "node" },
        django = { python, "manage.py", "shell" },
        runserver = { python, "manage.py", "runserver" },
    }
    assert(commands[task], "Unknown terminal task: " .. tostring(task))
    open(task, commands[task], task == "runserver" and "horizontal" or "float")
end
return M
