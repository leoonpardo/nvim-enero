

_G.input_activo = false

function _G.toggle_input_relativo()
    local buf = vim.api.nvim_get_current_buf()
    local keys = { m= "8", n= "7", b= "9", u= "6", o= "5", p= "4", j= "3", g= "2", l= "1", y= "0" }

    if not _G.input_activo then
        for key, val in pairs(keys) do
            vim.api.nvim_buf_set_keymap(buf, "i", key, val, { noremap = true, silent = true })
        end
    else
        for key, _ in pairs(keys) do
            -- Solo eliminar si el mapeo existe
            if vim.fn.maparg(key, "i", false, true).buffer == 1 then
                vim.api.nvim_buf_del_keymap(buf, "i", key)
            end
        end
    end

    _G.input_activo = not _G.input_activo
end

vim.api.nvim_set_keymap("i", "2", "<Esc>:lua _G.toggle_input_relativo()<CR>a", { noremap = true, silent = true })

_G.toggle_buscar = false
 
function _G.get_search_next()
    vim.fn.feedkeys("/\\c" .. vim.fn.escape(pal_buscar, "/\\") .. "\n", "n")
end
 
vim.api.nvim_set_keymap("n", "<Tab>", ":lua _G.get_search_next()<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<Space>", ":lua _G.get_search_prev()<CR>", { noremap = true, silent = true })

vim.api.nvim_set_keymap('n',';', 'i', { noremap = true, silent = true })
vim.api.nvim_set_keymap('v',';', '<Esc>', { noremap = true, silent = true })
vim.api.nvim_set_keymap("v", "z", "<Exc><C-f>v", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "z", "<C-d>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "c", "<C-u>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("v", "c", "<Exc><C-b>v", { noremap = true, silent = true })


