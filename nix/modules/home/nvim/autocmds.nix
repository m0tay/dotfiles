{...}: {
  programs.nixvim = {
    autoCmd = [
      {
        event = "TextYankPost";
        command = "silent! lua vim.highlight.on_yank()";
        desc = "highlight yanked text";
      }
      {
        event = "VimResized";
        command = "wincmd =";
        desc = "auto resize splits when window is resized";
      }
      {
        event = "FileType";
        pattern = "help";
        command = "wincmd L";
        desc = "open help in vertical split";
      }
      {
        event = "CompleteChanged";
        callback = {
          __raw = ''
            function()
              local max_width = 80
              local max_height = 15

              vim.schedule(function()
                -- Neovim returns preview_winid together with "selected".
                local info = vim.fn.complete_info({ "selected" })
                local win = tonumber(info.preview_winid) or 0

                if win ~= 0 and vim.api.nvim_win_is_valid(win) then
                  local config = vim.api.nvim_win_get_config(win)
                  pcall(function()
                    local width = math.min(config.width, max_width)
                    local height = 0
                    local buffer = vim.api.nvim_win_get_buf(win)

                    for _, line in ipairs(vim.api.nvim_buf_get_lines(buffer, 0, -1, false)) do
                      height = height + math.max(1, math.ceil(vim.fn.strdisplaywidth(line) / width))
                    end

                    vim.api.nvim_win_set_config(win, {
                      border = "rounded",
                      width = width,
                      height = math.min(height, max_height),
                    })
                  end)
                end
              end)
            end
          '';
        };
        desc = "style native completion info popup";
      }
    ];
  };
}
