--  ----------------------------------------------------------------------------------------------------
--  ui_box.lua
--  Reusable on-screen panel showing: player name, job name, state keybinds and shortcut keybinds.
--
--  Usage (in user_setup, AFTER your state.X definitions):
--
--      include('ui_box.lua')
--      ui_box.setup({
--          states = {
--              {key = '^f9',  state = 'IdleMode'},                             --  List mode  -> shows current value
--              {key = '^f10', state = 'OffenseMode'},
--              {key = '^`',   state = 'Schere', label = 'Schere Earring'},     --  Boolean mode -> On (green) / Off (yellow)
--          },
--          shortcuts = {
--              {key = '^c', label = 'Divine Caress'},
--              {key = '@b', label = 'Benediction'},
--          },
--      })
--
--  Then:
--      ui_box.refresh()   wherever the UI should update (e.g. job_handle_equipping_gear)
--      ui_box.unload()    from user_unload
--
--  Entry fields
--      states:    key (required), state (required, name in the `state` table), label (optional,
--                 defaults to the mode's description), command (optional, see bind_keys)
--      shortcuts: key (required), label (required), command (optional, see bind_keys)
--
--  Keys use Windower bind syntax: ^ = Ctrl, ! = Alt, @ = Win, ~ = Shift, # = Apps
--
--  Optional config
--      bind_keys = true    Also bind the keys (and unbind them in ui_box.unload()).
--                          States default to 'gs c toggle X' (boolean) or 'gs c cycle X' (list).
--                          Shortcuts are only bound if they have a `command`.
--      visible   = false   Create the box hidden (e.g. pocket mode). Use ui_box.show()/hide().
--      pos       = {x = 1725, y = 1152}
--      font_size = 10
--      padding   = 8       Space between the text and the edge of the box, in pixels
--      bg_alpha  = 75
--  ----------------------------------------------------------------------------------------------------

texts = texts or require('texts')
res   = res   or require('resources')

--  Keep the existing table (and its box) if this file is included again, e.g. on subjob change
ui_box = ui_box or {}

local ENABLED  = '\\cs(0,255,128)'   --  Green
local DISABLED = '\\cs(255,200,0)'   --  Dirty Yellow
local RESET    = '\\cr'

local modifier_names = {
    ['^'] = 'Ctrl',
    ['!'] = 'Alt',
    ['@'] = 'Win',
    ['~'] = 'Shift',
    ['#'] = 'Apps',
}

--  ----------------------------------------------------------------------------------------------------
--  Helpers
--  ----------------------------------------------------------------------------------------------------
local function capitalise(str)
    return (tostring(str):gsub('^%l', string.upper))
end

local function pad(str, width)
    return str .. string.rep(' ', width - #str)
end

--  '^f9' -> 'Ctrl + F9', '!@a' -> 'Alt + Win + A', '^`' -> 'Ctrl + `'
local function format_key(key)
    local parts = {}
    local i = 1
    --  `i < #key` so a bare modifier symbol used as the key itself (e.g. '^~') is kept as the key
    while i < #key and modifier_names[key:sub(i, i)] do
        parts[#parts + 1] = modifier_names[key:sub(i, i)]
        i = i + 1
    end
    parts[#parts + 1] = key:sub(i):upper()
    return table.concat(parts, ' + ')
end

local function is_boolean(mode)
    return mode._track._type == 'boolean'
end

--  Widest value a mode can display, so the box doesn't change width when cycling
local function max_value_width(mode)
    if is_boolean(mode) then
        return 3   --  'Off'
    end
    local width = #tostring(mode.current)
    if mode._track._type == 'list' then
        for i = 1, mode._track._count do
            width = math.max(width, #tostring(mode[i]))
        end
    end
    return width
end

local function format_value(mode)
    if is_boolean(mode) then
        if mode.value then
            return ENABLED .. 'On' .. RESET
        end
        return DISABLED .. 'Off' .. RESET
    end
    return ENABLED .. capitalise(mode.current) .. RESET
end

local function get_job_name()
    if player.main_job_full then
        return player.main_job_full
    end
    local job = res.jobs[player.main_job_id]
    return job and job.en or player.main_job
end

local function default_state_command(entry)
    local mode = state[entry.state]
    if mode and is_boolean(mode) then
        return 'gs c toggle ' .. entry.state
    end
    return 'gs c cycle ' .. entry.state
end

local function get_box_settings(config)
    return {
        pos = config.pos or {x = 1725, y = 1152},
        padding = config.padding or 8,
        text = {
            font = 'Lucida Console',    --  Mono-spaced font keeps the columns aligned
            size = config.font_size or 10,
            stroke = {
                width = 2,
                alpha = 255
            },
            Fonts = {
                'Lucida Console',
            },
        },
        bg = {
            --  75-100 gives a nice transparency level for the background. Higher is darker
            alpha = config.bg_alpha or 75
        },
        flags = {}
    }
end

--  ----------------------------------------------------------------------------------------------------
--  Text building
--  ----------------------------------------------------------------------------------------------------
function ui_box.build_text()
    local config = ui_box._config
    local key_width, label_width, value_width = 0, 0, 0

    --  Resolve state rows (skipping states that don't exist)
    local state_rows = {}
    for _, entry in ipairs(config.states or {}) do
        local mode = state[entry.state]
        if mode then
            local row = {
                key   = '(' .. format_key(entry.key) .. ')',
                label = entry.label or mode.description or entry.state,
                mode  = mode,
            }
            state_rows[#state_rows + 1] = row
            key_width   = math.max(key_width, #row.key)
            label_width = math.max(label_width, #row.label)
            value_width = math.max(value_width, max_value_width(mode))
        end
    end

    local shortcut_rows = {}
    for _, entry in ipairs(config.shortcuts or {}) do
        local row = {
            key   = '(' .. format_key(entry.key) .. ')',
            label = entry.label or '',
        }
        shortcut_rows[#shortcut_rows + 1] = row
        key_width = math.max(key_width, #row.key)
    end

    --  Overall width, used to centre the title and keep the box a constant size
    local title = player.name .. ': ' .. get_job_name()
    local width = #title
    if #state_rows > 0 then
        width = math.max(width, key_width + 3 + label_width + 3 + value_width)
    end
    for _, row in ipairs(shortcut_rows) do
        width = math.max(width, key_width + 3 + #row.label)
    end

    local lines = {}
    local indent = math.floor((width - #title) / 2)
    lines[#lines + 1] = pad(string.rep(' ', indent) .. title, width)   --  Padded so the box never shrinks

    if #state_rows > 0 then
        lines[#lines + 1] = ''
        for _, row in ipairs(state_rows) do
            lines[#lines + 1] = pad(row.key, key_width) .. ' | ' .. pad(row.label, label_width) .. ' | ' .. format_value(row.mode)
        end
    end

    if #shortcut_rows > 0 then
        lines[#lines + 1] = ''
        lines[#lines + 1] = 'Shortcuts'
        for _, row in ipairs(shortcut_rows) do
            lines[#lines + 1] = pad(row.key, key_width) .. ' | ' .. row.label
        end
    end

    return table.concat(lines, '\n')
end

--  ----------------------------------------------------------------------------------------------------
--  Key binding
--  ----------------------------------------------------------------------------------------------------
local function bind_keys(config)
    ui_box._bound = {}
    for _, entry in ipairs(config.states or {}) do
        if state[entry.state] then
            send_command('bind ' .. entry.key .. ' ' .. (entry.command or default_state_command(entry)))
            ui_box._bound[#ui_box._bound + 1] = entry.key
        end
    end
    for _, entry in ipairs(config.shortcuts or {}) do
        if entry.command then
            send_command('bind ' .. entry.key .. ' ' .. entry.command)
            ui_box._bound[#ui_box._bound + 1] = entry.key
        end
    end
end

local function unbind_keys()
    for _, key in ipairs(ui_box._bound or {}) do
        send_command('unbind ' .. key)
    end
    ui_box._bound = nil
end

--  ----------------------------------------------------------------------------------------------------
--  Public API
--  ----------------------------------------------------------------------------------------------------
function ui_box.setup(config)
    --  Clean up any previous box/binds (e.g. subjob change re-runs user_setup)
    ui_box.unload()

    ui_box._config = config or {}

    for _, entry in ipairs(ui_box._config.states or {}) do
        if not state[entry.state] then
            add_to_chat(123, 'ui_box: state.' .. tostring(entry.state) .. ' does not exist, skipping')
        end
    end

    if ui_box._config.bind_keys then
        bind_keys(ui_box._config)
    end

    ui_box._box = texts.new(get_box_settings(ui_box._config))
    ui_box._box:text(ui_box.build_text())
    if ui_box._config.visible ~= false then
        ui_box._box:show()
    end
end

--  Update the text in place (keeps current visibility)
function ui_box.refresh()
    if ui_box._box and ui_box._config then
        ui_box._box:text(ui_box.build_text())
    end
end

function ui_box.show()
    if ui_box._box then
        ui_box.refresh()
        ui_box._box:show()
    end
end

function ui_box.hide()
    if ui_box._box then
        ui_box._box:hide()
    end
end

--  Move the box, e.g. when cycling a screen resolution state
function ui_box.set_position(x, y)
    if ui_box._box then
        ui_box._box:pos(x, y)
    end
end

function ui_box.unload()
    unbind_keys()
    if ui_box._box then
        ui_box._box:hide()
        ui_box._box:destroy()
        ui_box._box = nil
    end
end
