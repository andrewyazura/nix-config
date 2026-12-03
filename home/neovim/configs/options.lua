local ukrainian_langmap = table.concat({
	-- Lowercase
	"йq,цw,уe,кr,еt,нy,гu,шi,щo,зp,х[,ї],",
	"фa,іs,вd,аf,пg,рh,оj,лk,дl,ж\\;,є',",
	"яz,чx,сc,мv,иb,тn,ьm,б\\,,ю.,",

	-- Uppercase
	"ЙQ,ЦW,УE,КR,ЕT,НY,ГU,ШI,ЩO,ЗP,Х{,Ї},",
	'ФA,ІS,ВD,АF,ПG,РH,ОJ,ЛK,ДL,Ж:,Є",',
	"ЯZ,ЧX,СC,МV,ИB,ТN,ЬM,Б<,Ю>",
})

vim.opt.langmap = ukrainian_langmap
vim.g.mapleader = " "
vim.g.maplocalleader = ""

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.autoread = true

vim.opt.tabstop = 2
vim.opt.expandtab = true
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2

vim.opt.timeout = true
vim.opt.timeoutlen = 300

vim.api.nvim_create_autocmd("FileType", {
	pattern = "kotlin",
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.shiftwidth = 4
	end,
})

vim.opt.conceallevel = 0
vim.opt.termguicolors = true

vim.opt.background = "dark"

local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
	capabilities = capabilities,
	root_markers = { ".git" },
})

vim.lsp.enable("lua_ls")
vim.lsp.config("lua_ls", {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	settings = {
		Lua = {
			diagnostics = {
				globals = {
					"vim",
				},
			},
		},
	},
})

vim.lsp.enable("gopls")
vim.lsp.config("gopls", {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
})

vim.lsp.enable("nil_ls")
vim.lsp.config("nil_ls", {
	cmd = { "nil" },
	filetypes = { "nix" },
})

vim.lsp.enable("ruff")
vim.lsp.config("ruff", {
	cmd = { "ruff", "server", "--preview" },
	filetypes = { "python" },
})

vim.lsp.enable("ty")
vim.lsp.config("ty", {
	cmd = { "ty", "server" },
	filetypes = { "python" },
	settings = {
		ty = {
			diagnosticMode = "openFilesOnly",
		},
	},
})

vim.lsp.enable("tsc")
vim.lsp.config("tsc", {
	cmd = { "tsc", "--lsp", "--stdio" },
	filetypes = { "typescript" },
})

vim.lsp.enable("kotlin_ls")
vim.lsp.config("kotlin_ls", {
	cmd = { "kotlin-lsp", "--stdio" },
	filetypes = { "kotlin" },
	root_markers = { "settings.gradle.kts", "settings.gradle", "build.gradle.kts", "build.gradle", ".git" },
})

vim.lsp.enable("zls")
vim.lsp.config("zls", {
	cmd = { "zls" },
	filetypes = { "zig" },
	root_markers = { "build.zig" },
})

vim.lsp.enable("qmlls")
vim.lsp.config("qmlls", {
	cmd = { "qmlls" },
	filetypes = { "qml" },
	handlers = {
		["textDocument/publishDiagnostics"] = function(err, result, ctx)
			result.diagnostics = vim.tbl_filter(function(diagnostic)
				return diagnostic.source == "domParsing"
			end, result.diagnostics)
			vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
		end,
	},
})

vim.keymap.set("n", "grd", vim.lsp.buf.definition, { desc = "vim.lsp.buf.definition()" })
vim.keymap.set("n", "grl", vim.lsp.buf.declaration, { desc = "Go to declaration" })
vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })

vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		source = "if_many",
		spacing = 2,
	},
	signs = true,
	underline = true,
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	jump = {
		on_jump = function(diagnostic, bufnr)
			if diagnostic then
				vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
			end
		end,
	},
})
