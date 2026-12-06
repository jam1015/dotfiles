--vim.notify("setting up telescope\n")
local status_ok, telescope = pcall(require, "telescope")
if not status_ok then
  vim.notify("couldn't find telescope\n")
  vim.cmd([[colorscheme delek]])
  return
end

local actions = require "telescope.actions"
--local actions = require "telescope.actions"
telescope.setup {
  defaults = {
    -- Default configuration for telescope goes here:
    -- config_key = value,
    dynamic_preview_title = true,

    mappings = {
      i = {
        ["<C-j>"] = actions.cycle_history_next,
        ["<C-k>"] = actions.cycle_history_prev,

        ["<C-n>"] = actions.move_selection_next,
        ["<C-p>"] = actions.move_selection_previous,

        ["<C-c>"] = actions.close,

        ["<Down>"] = actions.move_selection_next,
        ["<Up>"] = actions.move_selection_previous,

        ["<CR>"] = actions.select_default,
        ["<C-x>"] = actions.select_horizontal,
        ["<C-v>"] = actions.select_vertical,
        ["<C-t>"] = actions.select_tab,

        ["<C-u>"] = actions.preview_scrolling_up,
        ["<C-d>"] = actions.preview_scrolling_down,

        ["<PageUp>"] = actions.results_scrolling_up,
        ["<PageDown>"] = actions.results_scrolling_down,

        ["<Tab>"] = actions.toggle_selection + actions.move_selection_worse,
        ["<S-Tab>"] = actions.toggle_selection + actions.move_selection_better,
        ["<C-q>"] = actions.send_to_qflist + actions.open_qflist,
        ["<M-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
        ["<C-l>"] = actions.complete_tag,
        ["<C-_>"] = actions.which_key, -- keys from pressing <C-/>
      },

      n = {
        ["<esc>"] = actions.close,
        ["<CR>"] = actions.select_default,
        ["<C-x>"] = actions.select_horizontal,
        ["<C-v>"] = actions.select_vertical,
        ["<C-t>"] = actions.select_tab,

        ["<C-p>"] = actions.toggle_selection + actions.move_selection_worse,
        ["<C-n>"] = actions.toggle_selection + actions.move_selection_better,
        ["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
        ["<M-q>"] = actions.send_selected_to_qflist + actions.open_qflist,

        ["j"] = actions.move_selection_next,
        ["k"] = actions.move_selection_previous,
        ["H"] = actions.move_to_top,
        ["M"] = actions.move_to_middle,
        ["L"] = actions.move_to_bottom,

        ["<Down>"] = actions.move_selection_next,
        ["<Up>"] = actions.move_selection_previous,
        ["gg"] = actions.move_to_top,
        ["G"] = actions.move_to_bottom,

        ["<C-u>"] = actions.preview_scrolling_up,
        ["<C-d>"] = actions.preview_scrolling_down,

        ["<PageUp>"] = actions.results_scrolling_up,
        ["<PageDown>"] = actions.results_scrolling_down,

        ["?"] = actions.which_key,
      },
    }
  },
  pickers = {
    -- Default configuration for builtin pickers goes here:
    -- picker_name = {
    --   picker_config_key = value,
    --   ...
    -- }
    -- Now the picker_config_key will be applied every time you call this
    colorscheme = {
      enable_preview = true
    }, -- builtin picker
    find_files = {
      --theme = "ivy"
      hidden = true,
    },
    live_grep = {
      file_ignore_patterns = { 'node_modules', '.git', '.venv' },
      additional_args = function(_)
        return { "--hidden" }
      end
    },
    buffers = {
      --theme = 'ivy',
      on_complete = {
        function(picker)
          local index = 0
          for _ in picker.manager:iter() do
            index = index + 1
            if index > 1 then
              break
            end
          end
          if index == 1 then
            local bufno = tonumber(picker.prompt_bufnr)
            local to_call = require('telescope.actions').select_default
            local _ = pcall(to_call, bufno)
          end
        end
      }
    },
  },
  extensions = {
    file_browser = {
      --theme = "ivy",
      -- disables netrw and use telescope-file-browser in its place
      hijack_netrw = false,
      mappings = {
        ["i"] = {
          -- your custom insert mode mappings
        },
        ["n"] = {
          -- your custom normal mode mappings
        },
      },
    },
    arecibo = {
      ["selected_engine"]   = 'google',
      ["url_open_command"]  = 'xdg-open',
      ["show_http_headers"] = false,
      ["show_domain_icons"] = false,
    },
    fzf = {
      fuzzy = true,                   -- false will only do exact matching
      override_generic_sorter = true, -- override the generic sorter
      override_file_sorter = true,    -- override the file sorter
      case_mode = "smart_case",       -- or "ignore_case" or "respect_case"
      -- the default case_mode is "smart_case"
    },
    media_files = {
      -- filetypes whitelist
      ---- defaults to {"png", "jpg", "mp4", "webm", "pdf"}
      --filetypes = { "png", "webp", "jpg", "jpeg" },
      --find_cmd = "rg" -- find command (defaults to `fd`)
    }
    -- Your extension configuration goes here:
    -- extension_name = {
    --   extension_config_key = value,
    -- }
    -- please take a look at the readme of the extension you want to configure
  }
}

telescope.load_extension('file_browser')
-- fzf-native may be absent (e.g. Termux without make/cc): don't error, fall back to the default sorter
pcall(telescope.load_extension, 'fzf')
