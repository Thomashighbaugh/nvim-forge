return {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'echasnovski/mini.nvim' },
    ft = 'markdown',
    opts = {
        -- Only render markdown visuals in normal/visual mode, not insert.
        -- The old `render_modes = true` included ALL modes, which meant a
        -- buffer-wide visual re-render on every insert-mode keystroke.
        render_modes = { 'n', 'v' },
        debounce = 200,
        -- Handle all markdown highlighting without system syntax
        enabled = true,
        max_file_size = 10.0,
        -- Work without treesitter markdown parser to avoid conflicts
        highlights = {
            heading = {
                enabled = true,
                sign = false,
                backgrounds = { 'DiffAdd' },
                foregrounds = { 'markdownH1', 'markdownH2', 'markdownH3', 'markdownH4', 'markdownH5', 'markdownH6' },
            },
            code = {
                enabled = true,
                sign = false,
                style = 'normal',
                position = 'left',
                width = 'full',
                height = 'block',
                min_width = 0,
                pad = 0,
                border = 'thin',
                above = '▄',
                below = '▀',
                highlight = 'RenderMarkdownCode',
                highlight_inline = 'RenderMarkdownCodeInline',
            },
        },
    },
    config = function(_, opts)
        require('render-markdown').setup(opts)
    end,
}
