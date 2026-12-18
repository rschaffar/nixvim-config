{
  plugins.treesitter-textobjects.enable = true;

  # The standalone plugin no longer reads keymaps from nvim-treesitter's settings.
  extraConfigLua = ''
    do
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })
      local select_object = require("nvim-treesitter-textobjects.select").select_textobject
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")
      local repeat_move = require("nvim-treesitter-textobjects.repeatable_move")

      for key, name in pairs({ f = "function", c = "class", a = "parameter", i = "conditional", l = "loop", b = "block" }) do
        vim.keymap.set({ "x", "o" }, "a" .. key, function()
          select_object("@" .. name .. ".outer")
        end, { desc = "Around " .. name })
        vim.keymap.set({ "x", "o" }, "i" .. key, function()
          select_object("@" .. name .. ".inner")
        end, { desc = "Inside " .. name })
      end

      local modes = { "n", "x", "o" }
      local repeat_ts = false
      local function motion(key, jump, capture, desc)
        vim.keymap.set(modes, key, function()
          jump(capture)
          repeat_ts = true
        end, { desc = desc })
      end
      motion("]m", move.goto_next_start, "@function.outer", "Next function start")
      motion("[m", move.goto_previous_start, "@function.outer", "Previous function start")
      motion("]M", move.goto_next_end, "@function.outer", "Next function end")
      motion("[M", move.goto_previous_end, "@function.outer", "Previous function end")
      motion("]]", move.goto_next_start, "@class.outer", "Next class start")
      motion("[[", move.goto_previous_start, "@class.outer", "Previous class start")
      motion("][", move.goto_next_end, "@class.outer", "Next class end")
      motion("[]", move.goto_previous_end, "@class.outer", "Previous class end")
      motion("]a", move.goto_next_start, "@parameter.inner", "Next parameter")
      motion("[a", move.goto_previous_start, "@parameter.inner", "Previous parameter")

      vim.keymap.set("n", "<leader>sa", function()
        swap.swap_next("@parameter.inner")
      end, { desc = "Swap with next parameter" })
      vim.keymap.set("n", "<leader>sA", function()
        swap.swap_previous("@parameter.inner")
      end, { desc = "Swap with previous parameter" })

      -- Share `;` and `,` with Flash: repeat whichever kind of motion ran last.
      local repeats = {
        [";"] = repeat_move.repeat_last_move_next,
        [","] = repeat_move.repeat_last_move_previous,
      }
      for _, key in ipairs({ "f", "F", "t", "T", ";", "," }) do
        local flash = assert(vim.fn.maparg(key, "n", false, true).callback, "Missing Flash mapping: " .. key)
        vim.keymap.set(modes, key, function()
          if repeats[key] and repeat_ts then
            return repeats[key]()
          end
          repeat_ts = false
          flash()
        end, { silent = true })
      end
    end
  '';
}
