local map = vim.keymap.set
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("x", "<leader>p", [["_dP]])
map({ "n", "x" }, "<leader>y", [["+y]])
for key, direction in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
  map("n", "<C-" .. key .. ">", "<cmd>TmuxNavigate" .. direction .. "<cr>")
end

map("n", "<C-Up>", "<cmd>resize +2<cr>")
map("n", "<C-Down>", "<cmd>resize -2<cr>")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>")
map("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<leader>bl", "<cmd>buffers<cr>", { desc = "List buffers" })
map("n", "<leader>Y", [["+Y]])
map("x", "<leader>d", [["_d]])
map("n", "<leader>xd", [["_d]], { desc = "Delete without yanking" })
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("x", "<", "<gv")
map("x", ">", ">gv")

for key, motion in pairs({
  ["<M-Left>"] = "b", ["<M-Right>"] = "w", ["<M-b>"] = "b", ["<M-f>"] = "w",
  ["<D-Left>"] = "0", ["<D-Right>"] = "$",
}) do
  map({ "n", "x" }, key, motion)
  map("i", key, "<C-o>" .. motion)
end
