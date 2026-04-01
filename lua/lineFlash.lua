
-- En modo normal: marcar posición con 'm'
vim.api.nvim_set_keymap('n', 'd', 'mx', { noremap = true, silent = true })

-- En modo normal: seleccionar desde marca 'a' hasta cursor
vim.api.nvim_set_keymap('n', 'i',"V`x", { noremap = true, silent = true })
        
            

local original_buf = nil
local original_win = nil
local input_buf = nil
local input_win = nil
local bufnr = nil
local ns_id = nil
local labels = {} 
local label_map = {}
local current_label_idx = 1

function _G.smart_jump_letras()
    bufnr = vim.api.nvim_get_current_buf()
    ns_id = vim.api.nvim_create_namespace("SmartJumpFolds")
    
    for i = 97, 122 do table.insert(labels, string.char(i)) end
    for i = 65, 90 do table.insert(labels, string.char(i)) end

    local first_line = vim.fn.line("w0")
    local last_line = vim.fn.line("w$")

    -- 1. Dibujar etiquetas considerando Folds
    local line = first_line
    while line <= last_line and current_label_idx <= #labels do
        local fold_end = vim.fn.foldclosedend(line)
        
        -- Guardamos la relación etiqueta -> línea
        local char = labels[current_label_idx]
        label_map[char] = line
        
        -- Colocamos el texto virtual
        vim.api.nvim_buf_set_extmark(bufnr, ns_id, line - 1, 0, {
            virt_text = {{ " " .. char .. " ", "Search" }},
            virt_text_pos = "overlay",
        })

        current_label_idx = current_label_idx + 1
        
        -- Si la línea es parte de un fold, saltamos al final del fold
        if fold_end ~= -1 then
            line = fold_end + 1
        else
            line = line + 1
        end
    end

    vim.cmd("redraw")
end
function _G.input_flash_line()
    smart_jump_letras() 
    original_buf = vim.api.nvim_get_current_buf()
    original_win = vim.api.nvim_get_current_win()

    input_buf = vim.api.nvim_create_buf(false, true)

    local width, height = 30, 1
    local row, col = 0, vim.o.columns - width

    input_win = vim.api.nvim_open_win(input_buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.bo[input_buf].buftype = "prompt"
    vim.fn.prompt_setprompt(input_buf, "Buscar: ")
    -- Space → buscar y cerrar
    vim.keymap.set("i", "<Space>", function()
        _G.set_line_select()
    end, { buffer = input_buf })
    vim.cmd("startinsert")
end
function _G.set_line_select()
    local line = vim.api.nvim_get_current_line()
    local input = line:gsub("^Buscar:%s*", "")
    if input == "" then return end
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
        
    -- 3. Lógica de salto o selección
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
    if #input == 1 then
        local target_ln = label_map[input]
        if target_ln then
            vim.api.nvim_win_set_cursor(0, {target_ln, 0})
        end
    elseif #input >= 2 then
        local start_ln = label_map[input:sub(1, 1)]
        local end_ln = label_map[input:sub(2, 2)]

        if start_ln and end_ln then
            -- Si el destino es un fold, queremos seleccionar hasta el final del fold
           local final_destination = vim.fn.foldclosedend(end_ln)
            if final_destination == -1 then final_destination = end_ln end
            
            vim.api.nvim_win_set_cursor(0, {start_ln, 0})
            vim.cmd("normal! V")
            vim.api.nvim_win_set_cursor(0, {final_destination, 0})
        end
    end
    labels = {} 
    label_map = {}
    current_label_idx = 1
end
 
vim.api.nvim_set_keymap("n", "f", ":lua _G.input_flash_line()<CR>" ,{ noremap = true, silent= true})
vim.api.nvim_set_keymap("v", "f", "<Esc>:lua _G.input_flash_line()<CR>" ,{ noremap = true, silent= true})
