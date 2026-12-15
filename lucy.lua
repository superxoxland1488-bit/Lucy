-- LocalScript: поместите в StarterPlayer > StarterPlayerScripts

local player = game:GetService("Players").LocalPlayer
local PURPLE = Color3.new(0.4, 0, 0.7)
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local GREEN = Color3.fromRGB(0, 170, 0)
local RED = Color3.fromRGB(200, 0, 0)

-- удаляем меню от прошлых запусков
for _, old in ipairs(player:WaitForChild("PlayerGui"):GetChildren()) do
	if old.Name == "SpeedGUI" then
		old:Destroy()
	end
end

local SpeedGUI = Instance.new("ScreenGui")
SpeedGUI.Name = "SpeedGUI"
SpeedGUI.DisplayOrder = 1000
SpeedGUI.IgnoreGuiInset = true
SpeedGUI.ResetOnSpawn = false
SpeedGUI.Parent = player:WaitForChild("PlayerGui")

local function create(class, parent, props)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

-- все нажатия запоминаются, чтобы их мог вызывать сайт
local actions = {}
local function bind(button, fn)
	actions[(button.Text:gsub("\n", " "))] = fn
	button.MouseButton1Click:Connect(fn)
end

local SmallerFrame = create("Frame", SpeedGUI, {
	Size = UDim2.new(0, 50, 0, 50),
	Position = UDim2.new(0.12, 0, 0.9, -60),
	BackgroundColor3 = PURPLE,
	BackgroundTransparency = 0.5,
})

local PlusButton = create("TextButton", SmallerFrame, {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = PURPLE,
	TextColor3 = WHITE,
	Text = "+",
	TextSize = 18,
})

local SpeedLabel = create("TextLabel", SmallerFrame, {
	Size = UDim2.new(0, 200, 0, 50),
	Position = UDim2.new(1, 10, 0, 0),
	BackgroundColor3 = PURPLE,
	BackgroundTransparency = 0.5,
	TextColor3 = WHITE,
	Text = "Speed",
	TextSize = 18,
})

local FullFrame = create("Frame", SpeedGUI, {
	Size = UDim2.new(0, 350, 0, 150),
	Position = UDim2.new(0.12, 0, 0.5, -75),
	BackgroundColor3 = PURPLE,
	BackgroundTransparency = 0.5,
	Visible = false,
})

create("TextLabel", FullFrame, {
	Size = UDim2.new(1, 0, 0.2, 0),
	BackgroundColor3 = PURPLE,
	TextColor3 = WHITE,
	Text = "Set speed",
	TextSize = 18,
})

local SpeedInput = create("TextBox", FullFrame, {
	Size = UDim2.new(0.7, 0, 0.2, 0),
	Position = UDim2.new(0.15, 0, 0.3, 0),
	BackgroundColor3 = WHITE,
	PlaceholderText = "Enter",
	Text = "",
	TextSize = 18,
})

local SetSpeedButton = create("TextButton", FullFrame, {
	Size = UDim2.new(0.7, 0, 0.2, 0),
	Position = UDim2.new(0.15, 0, 0.6, 0),
	BackgroundColor3 = BLACK,
	TextColor3 = WHITE,
	Text = "Set speed",
	TextSize = 18,
})

local MinusButton = create("TextButton", FullFrame, {
	Size = UDim2.new(0.1, 0, 0.2, 0),
	Position = UDim2.new(0.9, 0, 0, 0),
	BackgroundColor3 = BLACK,
	TextColor3 = WHITE,
	Text = "-",
	TextSize = 18,
})

local function getHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function showFull(visible)
	FullFrame.Visible = visible
	SmallerFrame.Visible = not visible
end

bind(PlusButton, function()
	showFull(true)
end)

bind(MinusButton, function()
	showFull(false)
end)

bind(SetSpeedButton, function()
	local newSpeed = tonumber(SpeedInput.Text)
	local humanoid = getHumanoid()
	if newSpeed and humanoid then
		SpeedLabel.Text = "Speed: " .. newSpeed
		humanoid.WalkSpeed = newSpeed
	else
		warn("Неверный ввод скорости или нет персонажа")
	end
end)

-- Кнопки телепорта
local function makeTeleport(text, x, target)
	local button = create("TextButton", SpeedGUI, {
		Size = UDim2.new(0, 60, 0, 50),
		Position = UDim2.new(0.12, x, 0.9, -60),
		BackgroundColor3 = PURPLE,
		TextColor3 = WHITE,
		Text = text,
		TextSize = 18,
	})

	bind(button, function()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			character:PivotTo(CFrame.new(target))
		end
	end)
end

makeTeleport("safe", 340, Vector3.new(-1.9, 3.1, -21.2))
makeTeleport("end", 410, Vector3.new(4.4, 3.1, 8958.8))

-- Сохранение позиции: save запоминает, last s телепортирует
local savedCFrame = nil

local function getRoot()
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function makeButton(text, y)
	return create("TextButton", SpeedGUI, {
		Size = UDim2.new(0, 60, 0, 50),
		Position = UDim2.new(0.12, 270, 0.9, y),
		BackgroundColor3 = PURPLE,
		TextColor3 = WHITE,
		Text = text,
		TextSize = 18,
	})
end

bind(makeButton("save", -60), function()
	local root = getRoot()
	if root then
		savedCFrame = root.CFrame -- новое сохранение заменяет старое
	end
end)

bind(makeButton("load", -120), function()
	local root = getRoot()
	if root and savedCFrame then
		root.AssemblyLinearVelocity = Vector3.zero
		player.Character:PivotTo(savedCFrame)
	end
end)

-- fast s: на секунду в safe и обратно
local fastBusy = false

local fastButton = makeButton("safe &\nback", -120)
fastButton.Position = UDim2.new(0.12, 340, 0.9, -120)

bind(fastButton, function()
	local root = getRoot()
	if not root or fastBusy then return end
	fastBusy = true

	local character = player.Character
	local back = root.CFrame -- отдельно от save

	root.AssemblyLinearVelocity = Vector3.zero
	character:PivotTo(CFrame.new(-1.9, 3.1, -21.2))
	task.wait(3)

	-- не возвращаем, если за эту секунду персонаж сменился
	if player.Character == character and root.Parent then
		root.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(back)
	end
	fastBusy = false
end)

-- arcane: тп к ближайшей карточке "arcane pack"
local function worldPosition(obj)
	-- поднимаемся вверх, пока не найдём объект с позицией на карте
	while obj and obj ~= workspace do
		if obj:IsA("BillboardGui") and obj.Adornee then
			obj = obj.Adornee
		end
		if obj:IsA("Attachment") then return obj.WorldPosition end
		if obj:IsA("BasePart") then return obj.Position end
		if obj:IsA("Model") then return obj:GetPivot().Position end
		obj = obj.Parent
	end
end

-- в этой зоне карточки не ищем
local function inBlockedZone(p)
	return p.X >= -249.2 and p.X <= 249.1
		and p.Y >= 0 and p.Y <= 10
		and p.Z >= -179.1 and p.Z <= -1.0
end

local function findCard(word, from)
	local best, bestDist = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		local text = obj.Name
		if obj:IsA("TextLabel") then text = obj.Text end
		if obj:IsA("ProximityPrompt") then
			text = obj.ObjectText .. " " .. obj.ActionText .. " " .. obj.Name
		end
		if string.find(string.lower(text), word, 1, true) then
			local pos = worldPosition(obj)
			if pos and not inBlockedZone(pos) and (pos - from).Magnitude < bestDist then
				best, bestDist = pos, (pos - from).Magnitude
			end
		end
	end
	return best
end

local arcaneButton = makeButton("arcane", -120)
arcaneButton.Position = UDim2.new(0.12, 410, 0.9, -120)

-- ближайшая подсказка "Take" рядом с карточкой
local function promptNear(pos)
	local best, bestDist = nil, 10
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local p = worldPosition(obj)
			if p and (p - pos).Magnitude < bestDist then
				best, bestDist = obj, (p - pos).Magnitude
			end
		end
	end
	return best
end

local packBusy = false -- один пак за раз

-- тп к паку, взять, safe на секунду и обратно
local function collect(pos, root, returnToPack, stayAtSafe)
	local success = false
		local character = player.Character
		local back = root.CFrame -- где стояли до нажатия
		if returnToPack then
			back = CFrame.new(pos + Vector3.new(0, 3, 0)) -- место, где взяли пак
		end
		root.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)))
		task.wait(0.3) -- сервер должен увидеть, что вы рядом

		local prompt = promptNear(pos)
		if prompt then
			-- то же самое, что удерживать E / кнопку Take
			-- ждём, пока пак появится на персонаже или в инвентаре
			local taken = false
			local function onAdded(obj)
				if obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart") then
					taken = true
				end
			end
			local c1 = character.DescendantAdded:Connect(onAdded)
			local backpack = player:FindFirstChildOfClass("Backpack")
			local c2 = backpack and backpack.ChildAdded:Connect(onAdded)

			prompt:InputHoldBegin()
			local limit = os.clock() + prompt.HoldDuration + 3 -- защита от зависания
			repeat
				task.wait()
			until taken or os.clock() > limit
			prompt:InputHoldEnd()

			c1:Disconnect()
			if c2 then c2:Disconnect() end

			success = taken
			if taken and SpeedGUI.Parent and player.Character == character and root.Parent then
				root.AssemblyLinearVelocity = Vector3.zero
				character:PivotTo(CFrame.new(-1.9, 3.1, -21.2)) -- safe
				if stayAtSafe then
					return true, back, character -- Only cool: остаёмся на safe
				end
				task.wait(3)

				if SpeedGUI.Parent and player.Character == character and root.Parent then
					root.AssemblyLinearVelocity = Vector3.zero
					character:PivotTo(back)
				end
			end
		end
	return success, back, character
end

local function connectPack(button, name, words)
	bind(button, function()
		local root = getRoot()
		if not root or packBusy then return end
		packBusy = true

		local pos
		for _, word in ipairs(words) do
			pos = findCard(word, root.Position)
			if pos then break end
		end
		if pos then
			collect(pos, root)
		else
			button.Text = "нет"
			task.wait(1)
			button.Text = name
		end
		packBusy = false
	end)
end

local secretButton = makeButton("secret", -180)
secretButton.Position = UDim2.new(0.12, 410, 0.9, -180)

local eternalButton = makeButton("Eternal", -240)
eternalButton.Position = UDim2.new(0.12, 410, 0.9, -240)

connectPack(arcaneButton, "arcane", {"arcane pack", "arcane"})
connectPack(secretButton, "secret", {"secret pack"})
connectPack(eternalButton, "Eternal", {"eternal pack"})

local divineButton = makeButton("Divine", -240)
divineButton.Position = UDim2.new(0.12, 340, 0.9, -240)
connectPack(divineButton, "Divine", {"divine pack"})

local mythicButton = makeButton("Mythic", -180)
mythicButton.Position = UDim2.new(0.12, 340, 0.9, -180)
connectPack(mythicButton, "Mythic", {"mythic pack"})

-- 1000: над кнопкой Speed
local fixedButton = makeButton("1000", -120)
fixedButton.Position = UDim2.new(0.12, 60, 0.9, -120)

bind(fixedButton, function()
	local humanoid = getHumanoid()
	if humanoid then
		humanoid.WalkSpeed = 1000
		SpeedLabel.Text = "Speed: 1000"
	end
end)

-- цвета кнопок паков
divineButton.BackgroundColor3 = Color3.fromRGB(230, 180, 0)
mythicButton.BackgroundColor3 = RED
secretButton.BackgroundColor3 = BLACK


-- переливающиеся кнопки: градиент красит и фон, и буквы, видна только обводка
local animated = {
	{ eternalButton, Color3.fromRGB(255, 60, 170), Color3.fromRGB(40, 210, 90), BLACK },
	{ arcaneButton, Color3.fromRGB(255, 50, 165), Color3.fromRGB(255, 220, 238), BLACK },
	{ divineButton, Color3.fromRGB(255, 190, 0), WHITE, BLACK },
	{ mythicButton, Color3.fromRGB(230, 0, 0), BLACK, BLACK },
	{ secretButton, BLACK, WHITE, WHITE },
}

-- название secret отдельной надписью: рамка кнопки гасит обводку букв
local secretLabel = create("TextLabel", secretButton, {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "secret",
	TextSize = 18,
})
secretButton.TextTransparency = 1
secretButton:GetPropertyChangedSignal("Text"):Connect(function()
	secretLabel.Text = secretButton.Text
end)
-- серая обводка видна и на чёрном, и на белом
table.insert(animated, { secretLabel, BLACK, WHITE, Color3.fromRGB(150, 150, 150) })

for _, item in ipairs(animated) do
	local button = item[1]
	button.BackgroundColor3 = WHITE -- чтобы цвета градиента не темнели
	button.TextColor3 = WHITE
	button.TextStrokeColor3 = item[4]
	button.TextStrokeTransparency = 0
	item.gradient = create("UIGradient", button, {})
end

local gradientConnection
gradientConnection = game:GetService("RunService").RenderStepped:Connect(function()
	local t = (math.sin(os.clock() * 3) + 1) / 2
	for _, item in ipairs(animated) do
		local a, b = item[2], item[3]
		item.gradient.Color = ColorSequence.new(a:Lerp(b, t), b:Lerp(a, t))
	end
end)

-- Near: ближайший пак из списка
local NEAR_PACKS = {
	"legendary pack", "eternal pack", "mythic pack", "divine pack",
	"secret pack", "epic pack", "rare pack", "arcane pack",
}

local COOL_PACKS = { "eternal pack", "secret pack", "divine pack" }

local function findNear(from, packs)
	local best, bestDist = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local text = string.lower(obj.ObjectText .. " " .. obj.ActionText .. " " .. obj.Name)
			for _, word in ipairs(packs or NEAR_PACKS) do
				if string.find(text, word, 1, true) then
					local pos = worldPosition(obj)
					if pos and not inBlockedZone(pos) and (pos - from).Magnitude < bestDist then
						best, bestDist = pos, (pos - from).Magnitude
					end
					break
				end
			end
		end
	end
	return best
end

local function grabNear(packs, stayAtSafe)
	local root = getRoot()
	if not root or packBusy then return end
	local pos = findNear(root.Position, packs)
	if not pos then return end

	packBusy = true
	collect(pos, root, true, stayAtSafe)
	packBusy = false
end

local function cornerButton(text, y, color)
	return create("TextButton", SpeedGUI, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, y),
		Size = UDim2.new(0, 100, 0, 45),
		BackgroundColor3 = color,
		TextColor3 = WHITE,
		Text = text,
		TextSize = 18,
	})
end

bind(cornerButton("Near", 80, PURPLE), grabNear)

local autoButton = cornerButton("auto near", 135, GREEN)
local autoOn = false
local autoId = 0
local onlyCool = false -- фильтр только для auto near

bind(autoButton, function()
	autoOn = not autoOn
	autoId += 1
	local myId = autoId
	autoButton.BackgroundColor3 = autoOn and RED or GREEN

	while autoOn and myId == autoId and SpeedGUI.Parent do
		grabNear(onlyCool and COOL_PACKS or NEAR_PACKS, onlyCool)
		task.wait(1)
	end
end)


-- Only cool: auto near берёт только Eternal, Secret и Divine
local coolButton = cornerButton("Only cool", 190, GREEN)

bind(coolButton, function()
	onlyCool = not onlyCool
	coolButton.BackgroundColor3 = onlyCool and RED or GREEN
end)

-- Unload: слева, на высоте Near
local unloadButton = cornerButton("Unload", 80, PURPLE)
unloadButton.AnchorPoint = Vector2.new(0, 0)
unloadButton.Position = UDim2.new(0, 10, 0, 80)

-- Unload с подтверждением: первое нажатие "Sure ?", второе в течение 3 секунд выгружает
local timerLabel = create("TextLabel", SpeedGUI, {
	Position = UDim2.new(0, 10, 0, 130),
	Size = UDim2.new(0, 100, 0, 20),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(255, 70, 70),
	TextStrokeTransparency = 0.5,
	TextSize = 16,
	Text = "",
	Visible = false,
})

local confirming = false
local confirmId = 0

local function resetUnload()
	confirming = false
	unloadButton.Text = "Unload"
	unloadButton.TextColor3 = WHITE
	unloadButton.BackgroundColor3 = PURPLE
	timerLabel.Visible = false
end

bind(unloadButton, function()
	if confirming then
		confirmId += 1
		autoOn = false
		autoId += 1
		gradientConnection:Disconnect()
		SpeedGUI:Destroy()
		return
	end

	confirming = true
	confirmId += 1
	local myId = confirmId
	unloadButton.Text = "Sure ?"
	unloadButton.TextColor3 = Color3.fromRGB(255, 60, 60)
	unloadButton.BackgroundColor3 = Color3.fromRGB(25, 0, 45) -- темнеет
	timerLabel.Visible = true

	for left = 3, 1, -1 do
		timerLabel.Text = left .. " с"
		task.wait(1)
		if myId ~= confirmId then return end -- уже нажали или сбросили
	end
	resetUnload()
end)

-- hud: выключить всё и включить обратно
local hudButton = create("TextButton", SpeedGUI, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.new(0, 40, 0, 25),
	BackgroundColor3 = BLACK,
	TextColor3 = WHITE,
	Text = "hud",
	TextSize = 14,
})
create("UICorner", hudButton, { CornerRadius = UDim.new(0, 10) })

local hidden = nil
local resumeAuto = false

bind(hudButton, function()
	if hidden then
		for obj, wasVisible in pairs(hidden) do
			obj.Visible = wasVisible
		end
		hidden = nil
		if resumeAuto and not autoOn then
			task.spawn(actions["auto near"])
		end
	else
		hidden = {}
		for _, obj in ipairs(SpeedGUI:GetChildren()) do
			if obj:IsA("GuiObject") and obj ~= hudButton then
				hidden[obj] = obj.Visible
				obj.Visible = false
			end
		end
		resumeAuto = autoOn
		if autoOn then
			task.spawn(actions["auto near"])
		end
	end
end)

-- update: убрать это меню и скачать скрипт заново
local UPDATE_URL = "https://pastebin.com/raw/kaeRUu7D"

local updateButton = cornerButton("update", 80, PURPLE)
updateButton.AnchorPoint = Vector2.new(0, 0)
updateButton.Position = UDim2.new(0, 115, 0, 80)
updateButton.Size = UDim2.new(0, 70, 0, 45)

local updating = false

bind(updateButton, function()
	if updating then return end
	updating = true

	-- сначала скачиваем: при ошибке старое меню останется
	local ok, chunk = pcall(function()
		-- уникальный хвост, чтобы не получить старую копию из кэша
		local url = UPDATE_URL .. "?nocache=" .. os.time()
		return assert(loadstring(game:HttpGet(url, true)))
	end)
	if not ok then
		warn("Обновление не удалось: " .. tostring(chunk))
		updateButton.Text = "ошибка"
		task.wait(2)
		updateButton.Text = "update"
		updating = false
		return
	end

	autoOn = false
	autoId += 1
	gradientConnection:Disconnect()
	SpeedGUI:Destroy()
	task.spawn(chunk)
end)

-- верхняя панель: слева время и версия, справа сколько паков на карте
local VERSION = "v1.3"

local function infoLabel(anchorX, offsetX)
	local label = create("TextLabel", SpeedGUI, {
		AnchorPoint = Vector2.new(anchorX, 0),
		Position = UDim2.new(0.5, offsetX, 0, 10),
		Size = UDim2.new(0, 0, 0, 25),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = BLACK,
		BackgroundTransparency = 0.35,
		TextColor3 = WHITE,
		TextSize = 14,
		Text = "",
	})
	create("UICorner", label, { CornerRadius = UDim.new(0.4, 0) })
	create("UIPadding", label, {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	return label
end

local timeLabel = infoLabel(1, -30)
local countLabel = infoLabel(0, 30)

-- список подсказок собираем один раз и дальше только обновляем
local tracked = {}
for _, obj in ipairs(workspace:GetDescendants()) do
	if obj:IsA("ProximityPrompt") then tracked[obj] = true end
end
local addedConn = workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("ProximityPrompt") then tracked[obj] = true end
end)
local removingConn = workspace.DescendantRemoving:Connect(function(obj)
	tracked[obj] = nil
end)
SpeedGUI.Destroying:Connect(function()
	addedConn:Disconnect()
	removingConn:Disconnect()
end)

local COUNTED = {
	{ "S", "secret pack" },
	{ "E", "eternal pack" },
	{ "D", "divine pack" },
}

task.spawn(function()
	while SpeedGUI.Parent do
		local counts = { S = 0, E = 0, D = 0 }
		for prompt in pairs(tracked) do
			if prompt.Parent and prompt.Enabled then
				local text = string.lower(prompt.ObjectText .. " " .. prompt.ActionText .. " " .. prompt.Name)
				for _, item in ipairs(COUNTED) do
					if string.find(text, item[2], 1, true) then
						local pos = worldPosition(prompt)
						if pos and not inBlockedZone(pos) then
							counts[item[1]] += 1
						end
						break
					end
				end
			end
		end

		local parts = {}
		for _, item in ipairs(COUNTED) do
			local n = counts[item[1]]
			if n > 0 then
				table.insert(parts, item[1] .. ":" .. n)
			end
		end
		local text = table.concat(parts, " | ")

		timeLabel.Text = os.date("%H:%M:%S") .. " | " .. VERSION
		countLabel.Text = text
		if not hidden then -- при выключенном hud панель скрыта
			timeLabel.Visible = true
			countLabel.Visible = text ~= ""
		end
		task.wait(1)
	end
end)

-- оформление кнопок: тень снизу и стеклянный блик сверху (кроме hud)
local BUTTON_CORNER = UDim.new(0.3, 0)

local function decorate(button)
	create("UICorner", button, { CornerRadius = BUTTON_CORNER })

	local shadow = create("Frame", button.Parent, { -- в том же родителе, что и кнопка
		AnchorPoint = button.AnchorPoint,
		Position = button.Position + UDim2.fromOffset(0, 3),
		Size = button.Size,
		BthicButton, "Mythic", {"mythic pack"})

-- 1000: над кнопкой Speed
local fixedButton = makeButton("1000", -120)
fixedButton.Position = UDim2.new(0.12, 60, 0.9, -120)

bind(fixedButton, function()
	local humanoid = getHumanoid()
	if humanoid then
		humanoid.WalkSpeed = 1000
		SpeedLabel.Text = "Speed: 1000"
	end
end)

-- цвета кнопок паков
divineButton.BackgroundColor3 = Color3.fromRGB(230, 180, 0)
mythicButton.BackgroundColor3 = RED
secretButton.BackgroundColor3 = BLACK


-- переливающиеся кнопки: градиент красит и фон, и буквы, видна только обводка
local animated = {
	{ eternalButton, Color3.fromRGB(255, 60, 170), Color3.fromRGB(40, 210, 90), BLACK },
	{ arcaneButton, Color3.fromRGB(255, 50, 165), Color3.fromRGB(255, 220, 238), BLACK },
	{ divineButton, Color3.fromRGB(255, 190, 0), WHITE, BLACK },
	{ mythicButton, Color3.fromRGB(230, 0, 0), BLACK, BLACK },
	{ secretButton, BLACK, WHITE, WHITE },
}

-- название secret отдельной надписью: рамка кнопки гасит обводку букв
local secretLabel = create("TextLabel", secretButton, {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "secret",
	TextSize = 18,
})
secretButton.TextTransparency = 1
secretButton:GetPropertyChangedSignal("Text"):Connect(function()
	secretLabel.Text = secretButton.Text
end)
-- серая обводка видна и на чёрном, и на белом
table.insert(animated, { secretLabel, BLACK, WHITE, Color3.fromRGB(150, 150, 150) })

for _, item in ipairs(animated) do
	local button = item[1]
	button.BackgroundColor3 = WHITE -- чтобы цвета градиента не темнели
	button.TextColor3 = WHITE
	button.TextStrokeColor3 = item[4]
	button.TextStrokeTransparency = 0
	item.gradient = create("UIGradient", button, {})
end

local gradientConnection
gradientConnection = game:GetService("RunService").RenderStepped:Connect(function()
	local t = (math.sin(os.clock() * 3) + 1) / 2
	for _, item in ipairs(animated) do
		local a, b = item[2], item[3]
		item.gradient.Color = ColorSequence.new(a:Lerp(b, t), b:Lerp(a, t))
	end
end)

-- Near: ближайший пак из списка
local NEAR_PACKS = {
	"legendary pack", "eternal pack", "mythic pack", "divine pack",
	"secret pack", "epic pack", "rare pack", "arcane pack",
}

local COOL_PACKS = { "eternal pack", "secret pack", "divine pack" }

local function findNear(from, packs)
	local best, bestDist = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local text = string.lower(obj.ObjectText .. " " .. obj.ActionText .. " " .. obj.Name)
			for _, word in ipairs(packs or NEAR_PACKS) do
				if string.find(text, word, 1, true) then
					local pos = worldPosition(obj)
					if pos and not inBlockedZone(pos) and (pos - from).Magnitude < bestDist then
						best, bestDist = pos, (pos - from).Magnitude
					end
					break
				end
			end
		end
	end
	return best
end

local function grabNear(packs, stayAtSafe)
	local root = getRoot()
	if not root or packBusy then return end
	local pos = findNear(root.Position, packs)
	if not pos then return end

	packBusy = true
	collect(pos, root, true, stayAtSafe)
	packBusy = false
end

local function cornerButton(text, y, color)
	return create("TextButton", SpeedGUI, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, y),
		Size = UDim2.new(0, 100, 0, 45),
		BackgroundColor3 = color,
		TextColor3 = WHITE,
		Text = text,
		TextSize = 18,
	})
end

bind(cornerButton("Near", 80, PURPLE), grabNear)

local autoButton = cornerButton("auto near", 135, GREEN)
local autoOn = false
local autoId = 0
local onlyCool = false -- фильтр только для auto near

bind(autoButton, function()
	autoOn = not autoOn
	autoId += 1
	local myId = autoId
	autoButton.BackgroundColor3 = autoOn and RED or GREEN

	while autoOn and myId == autoId and SpeedGUI.Parent do
		grabNear(onlyCool and COOL_PACKS or NEAR_PACKS, onlyCool)
		task.wait(1)
	end
end)


-- Only cool: auto near берёт только Eternal, Secret и Divine
local coolButton = cornerButton("Only cool", 190, GREEN)

bind(coolButton, function()
	onlyCool = not onlyCool
	coolButton.BackgroundColor3 = onlyCool and RED or GREEN
end)

-- Unload: слева, на высоте Near
local unloadButton = cornerButton("Unload", 80, PURPLE)
unloadButton.AnchorPoint = Vector2.new(0, 0)
unloadButton.Position = UDim2.new(0, 10, 0, 80)

-- Unload с подтверждением: первое нажатие "Sure ?", второе в течение 3 секунд выгружает
local timerLabel = create("TextLabel", SpeedGUI, {
	Position = UDim2.new(0, 10, 0, 130),
	Size = UDim2.new(0, 100, 0, 20),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(255, 70, 70),
	TextStrokeTransparency = 0.5,
	TextSize = 16,
	Text = "",
	Visible = false,
})

local confirming = false
local confirmId = 0

local function resetUnload()
	confirming = false
	unloadButton.Text = "Unload"
	unloadButton.TextColor3 = WHITE
	unloadButton.BackgroundColor3 = PURPLE
	timerLabel.Visible = false
end

bind(unloadButton, function()
	if confirming then
		confirmId += 1
		autoOn = false
		autoId += 1
		gradientConnection:Disconnect()
		SpeedGUI:Destroy()
		return
	end

	confirming = true
	confirmId += 1
	local myId = confirmId
	unloadButton.Text = "Sure ?"
	unloadButton.TextColor3 = Color3.fromRGB(255, 60, 60)
	unloadButton.BackgroundColor3 = Color3.fromRGB(25, 0, 45) -- темнеет
	timerLabel.Visible = true

	for left = 3, 1, -1 do
		timerLabel.Text = left .. " с"
		task.wait(1)
		if myId ~= confirmId then return end -- уже нажали или сбросили
	end
	resetUnload()
end)

-- hud: выключить всё и включить обратно
local hudButton = create("TextButton", SpeedGUI, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.new(0, 40, 0, 25),
	BackgroundColor3 = BLACK,
	TextColor3 = WHITE,
	Text = "hud",
	TextSize = 14,
})
create("UICorner", hudButton, { CornerRadius = UDim.new(0, 10) })

local hidden = nil
local resumeAuto = false

bind(hudButton, function()
	if hidden then
		for obj, wasVisible in pairs(hidden) do
			obj.Visible = wasVisible
		end
		hidden = nil
		if resumeAuto and not autoOn then
			task.spawn(actions["auto near"])
		end
	else
		hidden = {}
		for _, obj in ipairs(SpeedGUI:GetChildren()) do
			if obj:IsA("GuiObject") and obj ~= hudButton then
				hidden[obj] = obj.Visible
				obj.Visible = false
			end
		end
		resumeAuto = autoOn
		if autoOn then
			task.spawn(actions["auto near"])
		end
	end
end)

-- update: убрать это меню и скачать скрипт заново
local UPDATE_URL = "https://pastebin.com/raw/kaeRUu7D"

local updateButton = cornerButton("update", 80, PURPLE)
updateButton.AnchorPoint = Vector2.new(0, 0)
updateButton.Position = UDim2.new(0, 115, 0, 80)
updateButton.Size = UDim2.new(0, 70, 0, 45)

local updating = false

bind(updateButton, function()
	if updating then return end
	updating = true

	-- сначала скачиваем: при ошибке старое меню останется
	local ok, chunk = pcall(function()
		-- уникальный хвост, чтобы не получить старую копию из кэша
		local url = UPDATE_URL .. "?nocache=" .. os.time()
		return assert(loadstring(game:HttpGet(url, true)))
	end)
	if not ok then
		warn("Обновление не удалось: " .. tostring(chunk))
		updateButton.Text = "ошибка"
		task.wait(2)
		updateButton.Text = "update"
		updating = false
		return
	end

	autoOn = false
	autoId += 1
	gradientConnection:Disconnect()
	SpeedGUI:Destroy()
	task.spawn(chunk)
end)

-- верхняя панель: слева время и версия, справа сколько паков на карте
local VERSION = "v1.2"

local function infoLabel(anchorX, offsetX)
	local label = create("TextLabel", SpeedGUI, {
		AnchorPoint = Vector2.new(anchorX, 0),
		Position = UDim2.new(0.5, offsetX, 0, 10),
		Size = UDim2.new(0, 0, 0, 25),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = BLACK,
		BackgroundTransparency = 0.35,
		TextColor3 = WHITE,
		TextSize = 14,
		Text = "",
	})
	create("UICorner", label, { CornerRadius = UDim.new(0.4, 0) })
	create("UIPadding", label, {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	return label
end

local timeLabel = infoLabel(1, -30)
local countLabel = infoLabel(0, 30)

-- список подсказок собираем один раз и дальше только обновляем
local tracked = {}
for _, obj in ipairs(workspace:GetDescendants()) do
	if obj:IsA("ProximityPrompt") then tracked[obj] = true end
end
local addedConn = workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("ProximityPrompt") then tracked[obj] = true end
end)
local removingConn = workspace.DescendantRemoving:Connect(function(obj)
	tracked[obj] = nil
end)
SpeedGUI.Destroying:Connect(function()
	addedConn:Disconnect()
	removingConn:Disconnect()
end)

local COUNTED = {
	{ "S", "secret pack" },
	{ "E", "eternal pack" },
	{ "D", "divine pack" },
}

task.spawn(function()
	while SpeedGUI.Parent do
		local counts = { S = 0, E = 0, D = 0 }
		for prompt in pairs(tracked) do
			if prompt.Parent and prompt.Enabled then
				local text = string.lower(prompt.ObjectText .. " " .. prompt.ActionText .. " " .. prompt.Name)
				for _, item in ipairs(COUNTED) do
					if string.find(text, item[2], 1, true) then
						local pos = worldPosition(prompt)
						if pos and not inBlockedZone(pos) then
							counts[item[1]] += 1
						end
						break
					end
				end
			end
		end

		local parts = {}
		for _, item in ipairs(COUNTED) do
			local n = counts[item[1]]
			if n > 0 then
				table.insert(parts, item[1] .. ":" .. n)
			end
		end
		local text = table.concat(parts, " | ")

		timeLabel.Text = os.date("%H:%M:%S") .. " | " .. VERSION
		countLabel.Text = text
		if not hidden then -- при выключенном hud панель скрыта
			timeLabel.Visible = true
			countLabel.Visible = text ~= ""
		end
		task.wait(1)
	end
end)

-- оформление кнопок: тень снизу и стеклянный блик сверху (кроме hud)
local BUTTON_CORNER = UDim.new(0.3, 0)

local function decorate(button)
	create("UICorner", button, { CornerRadius = BUTTON_CORNER })

	local shadow = create("Frame", button.Parent, { -- в том же родителе, что и кнопка
		AnchorPoint = button.AnchorPoint,
		Position = button.Position + UDim2.fromOffset(0, 3),
		Size = button.Size,
		BackgroundColor3 = BLACK,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 0,
	})
	create("UICorner", shadow, { CornerRadius = BUTTON_CORNER })

	local glass = create("Frame", button, {
		Position = UDim2.new(0, 3, 0, 2),
		Size = UDim2.new(1, -6, 0.5, 0),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	})
	create("UICorner", glass, { CornerRadius = UDim.new(0, 12) })
	create("UIGradient", glass, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
end

for _, obj in ipairs(SpeedGUI:GetDescendants()) do
	if obj:IsA("TextButton") and obj ~= hudButton then
		decorate(obj)
	end
end
-- подложка под "+", чтобы из-под кнопки не торчали углы
create("UICorner", SmallerFrame, { CornerRadius = BUTTON_CORNER })

-- скругление 40% у надписи Speed
create("UICorner", SpeedLabel, { CornerRadius = UDim.new(0.4, 0) })

-- DEV: надпись ровно под hud
create("TextLabel", SpeedGUI, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 38),
	Size = UDim2.new(0, 100, 0, 30),
	BackgroundTransparency = 1,
	Font = Enum.Font.Fondamento, -- каллиграфический шрифт
	Text = "DEV",
	TextSize = 28,
	TextColor3 = Color3.fromRGB(15, 15, 15),
	TextStrokeColor3 = WHITE,
	TextStrokeTransparency = 0.6,
})

-- тень под надписью Speed
local speedShadow = create("Frame", SmallerFrame, {
	Position = SpeedLabel.Position + UDim2.fromOffset(0, 3),
	Size = SpeedLabel.Size,
	BackgroundColor3 = BLACK,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 0,
})
create("UICorner", speedShadow, { CornerRadius = UDim.new(0.4, 0) })
