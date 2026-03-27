local function smart_jump_with_folds()
    local bufnr = vim.api.nvim_get_current_buf()
    local ns_id = vim.api.nvim_create_namespace("SmartJumpFolds")
    
    local labels = {}
    for i = 97, 122 do table.insert(labels, string.char(i)) end
    for i = 65, 90 do table.insert(labels, string.char(i)) end

    local label_map = {}
    local current_label_idx = 1
    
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

    -- 2. Capturar input
    local ok, input = pcall(vim.fn.input, "Ir a (e) o Rango (ex): ")
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)

    if not ok or input == "" then return end

    -- 3. Lógica de salto o selección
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
end

vim.keymap.set('n', 'i', smart_jump_with_folds, { desc = "Salto con soporte para folds" })
vim.keymap.set('v', 'i', smart_jump_with_folds, { desc = "Salto con soporte para folds" })

-- En modo normal: marcar posición con 'm'
vim.api.nvim_set_keymap('n', 'd', 'mx', { noremap = true, silent = true })

-- En modo normal: seleccionar desde marca 'a' hasta cursor
vim.api.nvim_set_keymap('n', 'f',"V`x", { noremap = true, silent = true })
