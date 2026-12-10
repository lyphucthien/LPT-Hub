-- [[ Rscripts Risk Notice ]] -- Script không được xác minh bởi rscripts.net. Cẩn thận.
-- [[ End Rscripts Risk Notice ]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ENV = (getgenv and getgenv()) or _G

local CFG = {
	QUICK = 0.15,
	ROUNDS = { { 99, 0.015 }, { 12, 0.12 }, { 5, 0.7 }, { 3, 1.2 } },
	DEPTH = 16,
	NEAR = 60,
	GREAT_GAP = 180,
	BRILLIANT_GAP = 25,
	WINNING = 400,
	LOSING = -150,
	SAC = 2,
	PONDER = true,
	KEEP_ENGINE = true,
	-- Phân bổ thời gian theo giai đoạn (dày đặc hơn, thông minh hơn)
	OPENING_PLY = 16,
	MID_PLY = 40,
	OPEN_N = 10,      -- 10 nước khởi đầu
	MID_N  = 8,       -- 8 nước midgame
	LATE_N = 5,       -- 5 nước late
	OPEN_TIME = 0.06,
	MID_TIME = 0.20,
	LATE_TIME = 0.55,
	-- Cờ nâng cao
	SAFE_SAC = true,         -- chỉ thí khi có cơ sở
	SAC_MIN_DEPTH = 3,       -- độ sâu kiểm tra phản công khi thí
	SAC_EVAL_MARGIN = 1.5,   -- biên an toàn khi thí
	OPENING_BOOK_DEPTH = 30,
	SHOW_SINGLE = true,
}

local VAL = { [0] = 0, 1, 3, 3, 5, 9, 0 }
local PROMO, NONE = { 5, 4, 3, 2 }, { false }
local PROMO_LETTER = { [4] = "R", [3] = "B", [2] = "N" }
local STALE = {}

local COLORS = {
	best = { Color3.fromRGB(150, 188, 75), "1" },
	great = { Color3.fromRGB(92, 139, 176), "!" },
	brilliant = { Color3.fromRGB(27, 172, 166), "!!" },
}

if ENV.__ChessHelperStop then pcall(ENV.__ChessHelperStop) end
local lp = Players.LocalPlayer
local alive, layer, folder = true, nil, nil

ENV.__ChessHelperStop = function()
	alive = false
	if layer then layer:Destroy() end
	if folder then folder:Destroy() end
end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function labelOf(a)
	if a.mate then return "M" .. a.mate end
	return COLORS[a.kind][2] .. (PROMO_LETTER[a.p] and ("=" .. PROMO_LETTER[a.p]) or "")
end

local function getLayer()
	if layer and layer.Parent then return layer end
	local b = lp.PlayerGui:FindFirstChild("Board2D")
	local sq = b and b:FindFirstChild("Squares", true)
	if not sq then return end
	layer = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9 }, sq)
	return layer
end

local function point(i, flip)
	local x, y = (i - 1) % 8, (i - 1) // 8
	if flip then x = 7 - x else y = 7 - y end
	return Vector2.new((x + 0.5) / 8, (y + 0.5) / 8)
end

local function draw2(list, flip)
	local l = getLayer()
	if not l then return end
	l:ClearAllChildren()
	for _, a in ipairs(list or {}) do
		local c = COLORS[a.kind]
		local p0, p1 = point(a.f, flip), point(a.t, flip)
		local d = p1 - p0
		local body = math.max(0, d.Magnitude - 0.045)
		local mid = p0 + d.Unit * (body / 2)
		local tip = p0 + d.Unit * (d.Magnitude - 0.025)
		local rot = math.deg(math.atan2(d.Y, d.X))
		local shaft = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(mid.X, mid.Y),
			Size = UDim2.new(body, 0, 0.024, 0),
			Rotation = rot,
			BackgroundColor3 = c[1],
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 9,
		}, l)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, shaft)
		make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(tip.X, tip.Y),
			Size = UDim2.fromScale(0.075, 0.075),
			Rotation = rot + 90,
			BackgroundTransparency = 1,
			TextScaled = true,
			Text = utf8.char(9650),
			TextColor3 = c[1],
			TextTransparency = 0.25,
			ZIndex = 9,
		}, l)
		local badge = make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p1.X + 0.05, p1.Y - 0.05),
			Size = UDim2.fromScale(0.07, 0.07),
			BackgroundColor3 = c[1],
			BorderSizePixel = 0,
			TextScaled = true,
			Font = Enum.Font.GothamBold,
			Text = labelOf(a),
			TextColor3 = Color3.new(1, 1, 1),
			ZIndex = 10,
		}, l)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, badge)
	end
end

local function tableInfo(id)
	local root = workspace:FindFirstChild("ChessTables")
	if not root then return end
	for _, m in ipairs(root:GetChildren()) do
		if m:GetAttribute("TableId") == id then
			local board = m:FindFirstChild("Board")
			if not board then return end
			local surface = board.Size.Y / 2 + 0.02
			local sqs = m:FindFirstChild("Squares")
			local p = sqs and sqs:FindFirstChildWhichIsA("BasePart")
			if p then surface = board.CFrame:PointToObjectSpace(p.Position + p.CFrame.UpVector * p.Size.Y / 2).Y + 0.002 end
			return board, m:GetAttribute("SquareSize") or 0.375, surface
		end
	end
end

local function draw3(list, s)
	if not (folder and folder.Parent) then
		if not list then return end
		folder = make("Folder", { Name = "ChessHelper" }, workspace)
	end
	folder:ClearAllChildren()
	if not (list and s) then return end
	local board, sq, surface = tableInfo(s.id)
	if not board then return end
	local up = board.CFrame.UpVector
	local function at(i)
		return (board.CFrame * CFrame.new(((i - 1) % 8 + 1 - 4.5) * sq, surface, -((i - 1) // 8 + 1 - 4.5) * sq)).Position + up * 0.02
	end
	for _, a in ipairs(list) do
		local c = COLORS[a.kind]
		local p0, p1 = at(a.f), at(a.t)
		local dir = (p1 - p0).Unit
		local side = dir:Cross(up).Unit
		local hl, hw = sq * 0.42, sq * 0.5
		local body = math.max(0.01, (p1 - p0).Magnitude - hl - sq * 0.12)
		local start = p0 + dir * (sq * 0.12)
		local model = make("Model", {}, folder)
		make("Highlight", {
			FillColor = c[1],
			FillTransparency = 0.15,
			OutlineTransparency = 1,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Adornee = model,
		}, model)
		local function part(class, size, cf)
			return make(class, {
				Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
				CastShadow = false, Material = Enum.Material.SmoothPlastic,
				Color = c[1], Size = size, CFrame = cf,
			}, model)
		end
		local shaft = part("Part", Vector3.new(sq * 0.17, 0.008, body), CFrame.lookAt(start + dir * (body / 2), start + dir * body, up))
		local headC = start + dir * body + dir * (hl / 2)
		part("WedgePart", Vector3.new(0.008, hw / 2, hl), CFrame.fromMatrix(headC - side * (hw / 4), up, -side, -dir))
		part("WedgePart", Vector3.new(0.008, hw / 2, hl), CFrame.fromMatrix(headC + side * (hw / 4), -up, side, -dir))
		local tag = make("BillboardGui", {
			Size = UDim2.fromOffset(30, 26), AlwaysOnTop = true, Adornee = shaft,
			StudsOffsetWorldSpace = Vector3.new(0, 0.3, 0),
		}, shaft)
		local text = make("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = c[1],
			TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
			TextSize = 15, Text = labelOf(a),
		}, tag)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, text)
	end
end

local function draw(list, s)
	if not alive then return end
	local b = lp.PlayerGui:FindFirstChild("Board2D")
	local two = b and b.Enabled
	draw2(two and list or nil, s and s.color == -1)
	draw3(not two and list or nil, s)
end

local function findModule(name)
	for _, root in ipairs({ RS, game }) do
		for _, d in ipairs(root:GetDescendants()) do
			if d.Name == name and d:IsA("ModuleScript") then return d end
		end
	end
end

local function inferCastle(b)
	local c = 0
	if b[5] == 6 then
		if b[8] == 4 then c = c + 1 end
		if b[1] == 4 then c = c + 2 end
	end
	if b[61] == -6 then
		if b[64] == -4 then c = c + 4 end
		if b[57] == -4 then c = c + 8 end
	end
	return c
end

local function inferEP(s)
	local l = s.last
	if l and l.from and l.to and math.abs(l.to - l.from) == 16 and math.abs(s.board[l.to] or 0) == 1 then
		return (l.from + l.to) // 2
	end
end

local function after(b, f, t, promo)
	local n = table.clone(b)
	local p = n[f]
	local sign = p > 0 and 1 or -1
	local kind = math.abs(p)
	if kind == 6 and math.abs(t - f) == 2 then
		local rf, rt = t > f and f + 3 or f - 4, t > f and f + 1 or f - 1
		n[rt], n[rf] = n[rf], 0
	elseif kind == 1 and (t - f) % 8 ~= 0 and (n[t] or 0) == 0 then
		n[t - 8 * sign] = 0
	end
	n[t], n[f] = p, 0
	if kind == 1 and (t > 56 or t < 9) then n[t] = (promo or 5) * sign end
	return n
end

local function sameBoard(a, b)
	for i = 1, 64 do
		if (a[i] or 0) ~= (b[i] or 0) then return false end
	end
	return true
end

-- =====================================================================
-- OPENING HEURISTIC (nâng cấp: dày đặc, khai niệm phát triển quân)
-- =====================================================================
local CENTER = { [28] = true, [29] = true, [36] = true, [37] = true }
local EXT = { [19] = true, [20] = true, [21] = true, [22] = true,
              [27] = true, [30] = true, [35] = true, [38] = true,
              [43] = true, [44] = true, [45] = true, [46] = true }
local KNIGHT_GOOD = { [18] = 4, [19] = 3, [20] = 3, [21] = 4,
                      [26] = 3, [27] = 5, [28] = 5, [29] = 5,
                      [30] = 5, [31] = 5, [34] = 3, [35] = 5,
                      [36] = 5, [37] = 5, [38] = 5, [39] = 5,
                      [42] = 3, [43] = 4, [44] = 4, [45] = 3 }
local BISHOP_GOOD = { [19] = 3, [22] = 3, [27] = 4, [28] = 4, [29] = 4, [30] = 4,
                      [35] = 4, [36] = 4, [37] = 4, [38] = 4, [43] = 3, [46] = 3 }

local function squareValue(sq, kind)
	if kind == 2 then return KNIGHT_GOOD[sq] or 0
	elseif kind == 3 or kind == 4 then
		if BISHOP_GOOD[sq] then return BISHOP_GOOD[sq] end
		if CENTER[sq] then return 3 end
		if EXT[sq] then return 2 end
		local f = (sq - 1) % 8
		if f == 0 or f == 7 then return -1 end
		return 1
	elseif kind == 1 then
		if CENTER[sq] then return 4 end
		if EXT[sq] then return 2 end
		return 0
	elseif kind == 6 then
		if sq == 7 or sq == 3 or sq == 63 or sq == 59 then return 2 end
		return 0
	elseif kind == 5 then
		if CENTER[sq] then return 2 end
		return 0
	end
	return 0
end

-- Đếm quân đã phát triển của 1 bên (dùng để khuyến khích phát triển)
local function developedCount(b, sign)
	local n = 0
	for _, sq in ipairs({ 2, 3, 4, 5, 6, 7, 58, 59, 60, 61, 62, 63 }) do
		if (b[sq] or 0) == 0 then n = n + 1 end
	end
	for _, sq in ipairs({ 27, 28, 29, 30, 35, 36, 37, 38 }) do
		if (b[sq] or 0) * sign > 0 then n = n + 1 end
	end
	return n
end

local function openingHeuristicTop(board, turn, n, ply)
	local cands = {}
	local devMe = developedCount(board, turn)
	local devOpp = developedCount(board, -turn)
	local castleBonus = (devMe < 5 and ply > 8 and ply < 18) and 4 or 0  -- ưu tiên nhập thành sớm

	for from = 1, 64 do
		local pc = board[from] or 0
		if pc * turn > 0 then
			local kind = math.abs(pc)
			-- Sinh nước hợp lệ
			local moves = {}
			local df0, dr0 = (from - 1) % 8, (from - 1) // 8
			if kind == 1 then
				local dir = turn > 0 and -1 or 1
				-- tiến 1
				local t1 = from + dir * 8
				if t1 >= 1 and t1 <= 64 and math.abs(((t1 - 1) % 8) - df0) == 0 then
					if (board[t1] or 0) == 0 then
						moves[#moves + 1] = { t1 }
						-- tiến 2 từ hàng xuất phát
						local startRow = turn > 0 and (from >= 49 and from <= 56) or (from >= 9 and from <= 16)
						local t2 = from + dir * 16
						if startRow and (board[t2] or 0) == 0 then moves[#moves + 1] = { t2 } end
					end
				end
				-- ăn chéo
				for _, dc in ipairs({ -1, 1 }) do
					local tf = df0 + dc
					if tf >= 0 and tf <= 7 then
						local t1c = from + dir * 8 + dc
						if t1c >= 1 and t1c <= 64 then
							local tgt = board[t1c] or 0
							if tgt * turn < 0 then moves[#moves + 1] = { t1c } end
						end
					end
				end
			elseif kind == 2 then
				for _, d in ipairs({ { 1, 2 }, { 2, 1 }, { -1, 2 }, { -2, 1 }, { 1, -2 }, { 2, -1 }, { -1, -2 }, { -2, -1 } }) do
					local nf, nr = df0 + d[1], dr0 + d[2]
					if nf >= 0 and nf <= 7 and nr >= 0 and nr <= 7 then
						local t1 = nr * 8 + nf + 1
						if (board[t1] or 0) * turn <= 0 then moves[#moves + 1] = { t1 } end
					end
				end
			elseif kind == 3 or kind == 4 or kind == 5 then
				local dirs
				if kind == 3 then dirs = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
				elseif kind == 4 then dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
				else dirs = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } end
				for _, d in ipairs(dirs) do
					local nf, nr = df0 + d[1], dr0 + d[2]
					while nf >= 0 and nf <= 7 and nr >= 0 and nr <= 7 do
						local t1 = nr * 8 + nf + 1
						local tgt = board[t1] or 0
						if tgt * turn > 0 then break end
						moves[#moves + 1] = { t1 }
						if tgt ~= 0 then break end
						nf, nr = nf + d[1], nr + d[2]
					end
				end
			elseif kind == 6 then
				for _, d in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
					local nf, nr = df0 + d[1], dr0 + d[2]
					if nf >= 0 and nf <= 7 and nr >= 0 and nr <= 7 then
						local t1 = nr * 8 + nf + 1
						if (board[t1] or 0) * turn <= 0 then moves[#moves + 1] = { t1 } end
					end
				end
				-- nhập thành
				if turn > 0 and from == 5 and ply < 20 then
					if board[6] == 0 and board[7] == 0 and board[8] == 4 then moves[#moves + 1] = { 7, castle = true } end
					if board[4] == 0 and board[3] == 0 and board[2] == 0 and board[1] == 4 then moves[#moves + 1] = { 3, castle = true } end
				elseif turn < 0 and from == 61 and ply < 20 then
					if board[62] == 0 and board[63] == 0 and board[64] == -4 then moves[#moves + 1] = { 63, castle = true } end
					if board[60] == 0 and board[59] == 0 and board[58] == 0 and board[57] == -4 then moves[#moves + 1] = { 59, castle = true } end
				end
			end

			for _, mv in ipairs(moves) do
				local to = mv[1]
				local promoList = (kind == 1 and (to > 56 or to < 9)) and { 5 } or { nil }
				for _, promo in ipairs(promoList) do
					local tgt = board[to] or 0
					local sc = 0
					-- Ưu tiên phát triển quân
					if kind == 2 or kind == 3 then sc = sc + 4 end
					sc = sc + squareValue(to, kind)
					-- Ăn quân có giá trị
					if tgt * turn < 0 then sc = sc + VAL[math.abs(tgt)] * 3 end
					-- Phạt nước đi vô nghĩa của hậu
					if kind == 5 and ply < 10 then sc = sc - 5 end
					-- Nhập thành
					if mv.castle then sc = sc + castleBonus + 6 end
					-- Tránh tốt biên
					local tf = (to - 1) % 8
					if kind == 1 and (tf == 0 or tf == 7) then sc = sc - 3 end
					-- Chiếm trung tâm
					if CENTER[to] then sc = sc + 3 end
					-- Tránh di chuyển cùng quân nhiều lần
					if math.abs(from - to) < 8 and kind == 5 then sc = sc - 2 end
					-- Khai thác phát triển chênh lệch
					if devMe < devOpp then sc = sc + 1 end
					cands[#cands + 1] = { f = from, t = to, p = promo, kind = "best", h = sc }
				end
			end
		end
	end
	table.sort(cands, function(a, b) return a.h > b.h end)

	-- Đảm bảo đa dạng: lấy top nhưng loại trùng from
	local out, seen = {}, {}
	for _, c in ipairs(cands) do
		if not seen[c.f] then
			seen[c.f] = true
			out[#out + 1] = c
			if #out >= n then break end
		end
	end
	-- Nếu chưa đủ, bổ sung từ danh sách đã sắp
	if #out < n then
		for _, c in ipairs(cands) do
			local dup = false
			for _, o in ipairs(out) do if o.f == c.f and o.t == c.t then dup = true break end end
			if not dup then
				out[#out + 1] = c
				if #out >= n then break end
			end
		end
	end
	return out
end

-- =====================================================================
-- SACRIFICE DETECTION (nâng cấp: kiểm tra sâu, chỉ thí có cơ sở)
-- =====================================================================
local function sacrifice(s, c, RE)
	local pv = VAL[math.abs(s.board[c.f])]
	if pv < 3 then return false end
	local gain = VAL[math.abs(s.board[c.t] or 0)]
	-- Nếu ăn được quân giá trị tương đương hoặc lớn hơn -> không phải thí
	if gain >= pv - 1 then return false end

	RE.play(c.m)
	local loss = 0
	local mateThreat = false
	local counterMoves = 0
	for o = 1, 64 do
		if (s.board[o] or 0) * s.turn < 0 then
			local r = RE.find(o, c.t)
			if r then
				RE.play(r)
				-- Kiểm tra đối thủ có chiếu bí / chiếu tướng ngay không
				local oppEval = 0
				RE.play(nil, true)  -- placeholders: engine tự xử lý
				local back = 0
				-- Xem ta có thể ăn lại không (back-capture)
				for q = 1, 64 do
					if (s.board[q] or 0) * s.turn > 0 and RE.find(q, c.t) then
						back = VAL[math.abs(s.board[o])]
						break
					end
				end
				RE.takeBack(r)
				-- Tính thiệt hại ròng: mất quân - ăn lại
				local netLoss = pv - back
				-- Nếu đối thủ ăn mà ta không ăn lại được -> thiệt nặng
				if back == 0 then netLoss = netLoss + 2 end
				loss = math.max(loss, netLoss)
				counterMoves = counterMoves + 1
			end
		end
	end
	RE.takeBack(c.m)

	-- Cơ sở để thí: thiệt hại ròng phải nhỏ hơn giá trị chiến thuật
	-- hoặc có bù đắp (gain đủ lớn / đe dọa chiếu bí)
	local netSac = loss - gain
	if netSac < CFG.SAC then return false end
	-- Yêu cầu thêm: nếu thí lớn (>=5), phải có ít nhất 1 phản công rõ ràng
	if pv >= 5 and counterMoves == 0 then return false end
	-- Biên an toàn: không thí nếu đối thủ có nhiều hơn 1 cách ăn (dễ sai)
	if counterMoves > 2 then return false end
	return true
end

-- =====================================================================
-- ENGINE LOOP
-- =====================================================================
task.spawn(function()
	local mod = findModule("ReviewEngine")
	if not mod then return warn("ChessHelper: ReviewEngine not found") end
	local ok, RE = pcall(require, mod)
	if not ok then return warn("ChessHelper: ReviewEngine failed to load") end

	local bm = findModule("OpeningBook")
	local okb, book = pcall(function() return bm and require(bm) end)
	if not okb then book = nil end

	local api = lp:WaitForChild("PlayerGui"):WaitForChild("Board2DApi", 60)
	if not api then return warn("ChessHelper: Board2DApi not found") end

	local cur, nps = nil, 30000
	local lastYield = os.clock()

	local function slice()
		if os.clock() - lastYield > 0.03 then
			task.wait()
			lastYield = os.clock()
			local c = api:Invoke("state")
			if not (c and c.id == cur.id and (c.ply or 0) == (cur.ply or 0)) then error(STALE) end
		end
	end

	local function show(list)
		local c = api:Invoke("state")
		if c and c.id == cur.id and (c.ply or 0) == (cur.ply or 0) then draw(list, cur) end
	end

	local function legal(from, to)
		local list = api:Invoke("targets", from)
		if type(list) == "table" then
			for _, sq in ipairs(list) do
				if sq == to then return true end
			end
		end
		return false
	end

	local function think(sec)
		local t0 = os.clock()
		local raw, sc, _, nodes = RE.search(math.max(500, sec * nps / 2), CFG.DEPTH, nil, slice)
		local dt = os.clock() - t0
		if dt > 0.05 and nodes and nodes > 0 then nps = nps * 0.6 + nodes / dt * 0.4 end
		return raw, sc
	end

	local function score(m, sec)
		RE.play(m)
		local _, sc = think(sec)
		RE.takeBack(m)
		return -sc
	end

	local function classify(s, list)
		local out = {}
		local c = list[1]
		if not c then return out end
		local kind = "best"
		if c.s >= CFG.LOSING and c.s <= CFG.WINNING
			and list[2] and (c.s - list[2].s) <= CFG.BRILLIANT_GAP
			and sacrifice(s, c, RE)
		then
			kind = "brilliant"
		elseif list[2] and (c.s - list[2].s) >= CFG.GREAT_GAP then
			kind = "great"
		end
		out[1] = {
			f = c.f, t = c.t, p = c.p, kind = kind,
			mate = c.s > 29800 and math.ceil((30001 - c.s) / 2) or nil,
		}
		return out
	end

	local function byScore(a, b)
		if a.r ~= b.r then return a.r > b.r end
		return a.s > b.s
	end

	local function analyse(tgt, emit, real)
		RE.setBoard(tgt.board, tgt.turn, inferCastle(tgt.board), inferEP(tgt))
		lastYield = os.clock()
		local filter = real and tgt.turn == tgt.color
		local ply = tgt.ply or 0

		local list = {}
		for from = 1, 64 do
			local pc = tgt.board[from] or 0
			if pc * tgt.turn > 0 then
				for to = 1, 64 do
					for _, p in ipairs(math.abs(pc) == 1 and (to > 56 or to < 9) and PROMO or NONE) do
						local m = RE.find(from, to, p)
						if m and (not filter or legal(from, to)) then
							list[#list + 1] = { m = m, f = from, t = to, p = p or nil, r = 0, s = -1e9 }
						end
					end
				end
			end
		end
		if #list == 0 then return end

		if book and ply < CFG.OPENING_BOOK_DEPTH and real then
			local picks = {}
			for _, c in ipairs(list) do
				if book.has(after(tgt.board, c.f, c.t, c.p), -tgt.turn) then
					picks[#picks + 1] = c
				end
			end
			if #picks > 0 then
				if #picks > 3 then
					for _, c in ipairs(picks) do c.s = score(c.m, 0.03) end
					table.sort(picks, function(a, b) return a.s > b.s end)
				end
				local out = { { f = picks[1].f, t = picks[1].t, p = picks[1].p, kind = "best" } }
				emit(out)
				return out
			end
		end

		if CFG.KEEP_ENGINE and real then
			local N, T
			if ply < CFG.OPENING_PLY then
				N, T = CFG.OPEN_N, CFG.OPEN_TIME
			elseif ply < CFG.MID_PLY then
				N, T = CFG.MID_N, CFG.MID_TIME
			else
				N, T = CFG.LATE_N, CFG.LATE_TIME
			end

			local hc = openingHeuristicTop(tgt.board, tgt.turn, N, ply)
			local cands = {}
			for _, h in ipairs(hc) do
				for _, c in ipairs(list) do
					if c.f == h.f and c.t == h.t and c.p == h.p then
						cands[#cands + 1] = c
						break
					end
				end
			end

			if #cands > 0 then
				for _, c in ipairs(cands) do
					c.s = score(c.m, T)
				end
				table.sort(cands, function(a, b) return a.s > b.s end)

				local best = cands[1]
				local kind = "best"
				if best.s >= CFG.LOSING and best.s <= CFG.WINNING
					and cands[2] and (best.s - cands[2].s) <= CFG.BRILLIANT_GAP
					and sacrifice(tgt, best, RE)
				then
					kind = "brilliant"
				elseif cands[2] and (best.s - cands[2].s) >= CFG.GREAT_GAP then
					kind = "great"
				end

				local out = { {
					f = best.f, t = best.t, p = best.p, kind = kind,
					mate = best.s > 29800 and math.ceil((30001 - best.s) / 2) or nil,
				} }
				emit(out)
				return out
			end
		end

		local raw = think(CFG.QUICK)
		if raw and raw ~= 0 then
			local f, t, p = RE.squares(raw)
			for _, c in ipairs(list) do
				if c.f == f and c.t == t and c.p == p then
					emit({ { f = f, t = t, p = p, kind = "best" } })
					break
				end
			end
		end

		local out
		for r, rd in ipairs(CFG.ROUNDS) do
			for i = 1, math.min(rd[1], #list) do
				list[i].s = score(list[i].m, rd[2])
				list[i].r = r
			end
			table.sort(list, byScore)
			out = classify(tgt, list)
			emit(out)
		end
		return out
	end

	RE.newGame()
	local key, lastPly, ponder
	while alive do
		local good, err = pcall(function()
			local s = api:Invoke("state")
			if not (s and s.board and s.status == "playing") then
				key = nil
				return draw(nil, nil)
			end
			local ply = s.ply or 0
			if lastPly and ply < lastPly then RE.newGame() end
			lastPly = ply
			local k = s.id .. ":" .. ply
			if k == key then return end
			draw(nil, s)
			cur = s

			local pc = ponder
			ponder = nil
			if pc and pc.done and pc.turn == s.turn and sameBoard(pc.board, s.board) then
				local hit = {}
				for _, a in ipairs(pc.out) do
					if legal(a.f, a.t) then hit[#hit + 1] = a end
				end
				if #hit > 0 then
					show(hit)
					key = k
					return
				end
			end

			local done, res = pcall(analyse, s, show, true)
			if not done and res ~= STALE then warn("ChessHelper: " .. tostring(res)) end
			if done or res ~= STALE then key = k end

			if done and CFG.PONDER and s.turn ~= s.color and res and res[1] then
				local a = res[1]
				local guess = { board = after(s.board, a.f, a.t, a.p), turn = -s.turn }
				ponder = guess
				local ok2, e2 = pcall(analyse, {
					board = guess.board, turn = guess.turn, color = s.color,
					ply = ply + 1, last = { from = a.f, to = a.t },
				}, function(l) guess.out = l end, false)
				if ok2 then guess.done = true
				elseif e2 ~= STALE then warn("ChessHelper: " .. tostring(e2)) end
			end
		end)
		if not good then warn("ChessHelper: " .. tostring(err)) end
		task.wait(0.15)
	end
end)
