local ts = require('nvim-treesitter')

ts.install({ 'c', 'lua', 'vim', 'vimdoc', 'query', 'odin' })

local max_filesize = 100 * 1024

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('pavlydev-treesitter', { clear = true }),
    callback = function(args)
        local buf = args.buf
        local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
        if not lang then
            return
        end

        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
        if ok and stats and stats.size > max_filesize then
            return
        end

        if not vim.tbl_contains(ts.get_installed('parsers'), lang)
            and vim.tbl_contains(ts.get_available(), lang) then
            ts.install({ lang }):await(function()
                if vim.api.nvim_buf_is_valid(buf) then
                    pcall(vim.treesitter.start, buf, lang)
                end
            end)
            return
        end

        pcall(vim.treesitter.start, buf, lang)
    end,
})
