local input_buf, input_win
local term_buf, term_win, term_job

-- ========================
-- Abrir terminal flotante
-- ========================
local function open_terminal()
  term_buf = vim.api.nvim_create_buf(false, true)

  term_win = vim.api.nvim_open_win(term_buf, false, {
    relative = "editor",
    width = 90,
    height = 18,
    row = 2,
    col = 5,
    style = "minimal",
    border = "rounded",
  })

  vim.api.nvim_win_call(term_win, function()
    term_job = vim.fn.termopen("bash", {
      on_exit = function()
        vim.schedule(function()
          if term_win and vim.api.nvim_win_is_valid(term_win) then
            vim.api.nvim_win_close(term_win, true)
          end
        end)
      end
    })

    -- opciones visuales
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.bo.buflisted = false
    vim.bo.filetype = "terminal"
  end)
end

-- ========================
-- Scroll al final
-- ========================
local function scroll_term_bottom()
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    local line_count = vim.api.nvim_buf_line_count(term_buf)
    vim.api.nvim_win_set_cursor(term_win, {line_count, 0})
  end
end

-- ========================
-- Enviar comando
-- ========================
local function send_cmd()
  local path_filex = "/home/manuel/Documents/cppApps/nobgtk" 
  local cmd = "g++ -std=c++17 test.cpp -o nodos_app `pkg-config --cflags --libs gtkmm-3.0` -pthread"
  vim.api.nvim_chan_send(term_job,
    "cd " .. path_filex .. " && " .. cmd .. "\n"
  )
  vim.defer_fn(scroll_term_bottom, 60)
end

local function play_app()
  local path_filex = "/home/manuel/Documents/cppApps/nobgtk" 
  local cmd = "./nodos_app"
  vim.api.nvim_chan_send(term_job,
    "cd " .. path_filex .. " && " .. cmd .. "\n"
  )
  vim.defer_fn(scroll_term_bottom, 60)
end
-- ========================
-- Cerrar todo
-- ========================
local function close_inputx()
  if input_win and vim.api.nvim_win_is_valid(input_win) then
    vim.api.nvim_win_close(input_win, true)
  end

  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_win_close(term_win, true)
  end
end
    
local function view_init_error()
    vim.api.nvim_set_current_win(term_win)
    local pal_buscar = "@manuel"
    vim.fn.feedkeys("?\\c" .. vim.fn.escape(pal_buscar, "/\\") .. "\n", "n")
end 
    
_G.error_linea = 1 
local function buscar_primera_cpp()
  vim.api.nvim_win_call(term_win, function()
    vim.api.nvim_win_set_cursor(0, {1, 0})

    local lnum = vim.fn.search("\\.cpp:", "c")

    if lnum == 0 then
      print("No se encontró '.cpp:'")
    else
      print("Encontrado en línea: " .. lnum)

      -- 🔥 Obtener texto real de la línea
      local texto = vim.api.nvim_get_current_line()

      -- Extraer número
      local num = texto:match("%.cpp:(%d+)")

      if num then
        error_linea = num
        close_inputx() 
        vim.cmd(error_linea)         
      else
        print("No se encontró número después de .cpp:")
      end
    end
  end)
end
function input_run_compile()
  _G.path_filex = vim.fn.expand("%:p:h")

  open_terminal()

  input_buf = vim.api.nvim_create_buf(false, true)

  input_win = vim.api.nvim_open_win(input_buf, true, {
    relative = "editor",
    width = 45,
    height = 1,
    row = vim.o.lines - 4,
    col = 2,
    style = "minimal",
    border = "rounded",
  })
  send_cmd()
  vim.bo[input_buf].buftype = "prompt"
  vim.fn.prompt_setprompt(input_buf,
    "Git init? (Space=Yes / Enter=Exit): "
  )

  vim.keymap.set("n", "x", function()
    buscar_primera_cpp()
  end, {buffer = input_buf})

  vim.keymap.set("n", "z", function()
    play_app()
  end, {buffer = input_buf})

  vim.keymap.set("n", "<Space>", function()
    view_init_error()
  end, {buffer = input_buf})

  vim.keymap.set("n", "<CR>", function()
    close_inputx()
  end, {buffer = input_buf})
end

vim.keymap.set("v", "y", function()
    input_run_compile()
  end, {buffer = input_buf})

--vim.api.nvim_set_keymap('v','y', '<Esc>:lua _G.input_git_net()<CR>', { noremap = true, silent = true })
