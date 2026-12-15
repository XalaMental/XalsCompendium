-- Xal's Compendium
-- Look.lua: the new settings-window look (the same family look as Xal's
-- Places): charcoal window, a ledger for the badge, big sidebar icons that
-- glow when picked, raised silver-rimmed switches / buttons / sliders with a
-- crimson fill. Only the settings window uses these; the tracker window keeps
-- its own look.

XComp.Look = XComp.Look or {}
local L = XComp.Look

L.ART = "Interface\\AddOns\\XalsCompendium\\Textures\\Look\\"
local ART = L.ART

-- Palette (the same one the Places mockup uses)
L.BG      = { 0.071, 0.071, 0.078 }
L.BAR     = { 0.102, 0.102, 0.114 }
L.SIDE    = { 0.090, 0.090, 0.102 }
L.HI      = { 0.137, 0.137, 0.153 }
L.ROW     = { 0.106, 0.106, 0.122 }
L.FIELD   = { 0.063, 0.063, 0.071 }
L.LINE    = { 0.169, 0.169, 0.188 }
L.EDGE    = { 0.227, 0.227, 0.255 }
L.TEXT    = { 0.894, 0.886, 0.871 }
L.DESC    = { 0.522, 0.518, 0.541 }
L.HEAD    = { 0.769, 0.471, 0.490 }
L.MARK    = { 0.706, 0.329, 0.353 }
L.SILVER  = { 0.914, 0.929, 0.957 }
L.GREEN   = { 0.498, 0.655, 0.486 }

L.TITLE_FONT = "Interface\\AddOns\\XalsCompendium\\Fonts\\Cinzel-Bold.ttf"
L.BODY_FONT  = "Interface\\AddOns\\XalsCompendium\\Fonts\\Inter-Regular.ttf"

function L.Text() return L.TEXT[1], L.TEXT[2], L.TEXT[3] end

-- Raised, silver-rimmed button. red = crimson fill (selected / main action).
function L.MakeButton(parent, width, height, text, onClick, red)
	local btn = CreateFrame("Button", nil, parent)
	btn:SetSize(width, height or 24)

	local face = btn:CreateTexture(nil, "BACKGROUND")
	face:SetAllPoints()
	face:SetTexture(ART .. (red and "ButtonRed.png" or "ButtonGray.png"))
	face:SetTextureSliceMargins(10, 10, 10, 10)
	face:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
	btn.face = face

	local glow = btn:CreateTexture(nil, "HIGHLIGHT")
	glow:SetAllPoints()
	glow:SetColorTexture(1, 1, 1, 0.10)

	local label = btn:CreateFontString(nil, "OVERLAY")
	label:SetFont(L.BODY_FONT, 12, "")
	label:SetPoint("CENTER", 0, 1)
	label:SetTextColor(L.TEXT[1], L.TEXT[2], L.TEXT[3], 1)
	label:SetShadowOffset(0, -1)
	label:SetShadowColor(0, 0, 0, 1)
	label:SetText(text or "")
	btn.label = label

	btn:SetScript("OnMouseDown", function() label:SetPoint("CENTER", 0, -1) end)
	btn:SetScript("OnMouseUp", function() label:SetPoint("CENTER", 0, 1) end)
	if onClick then btn:SetScript("OnClick", onClick) end

	function btn:SetRed(isRed)
		self.red = isRed
		face:SetTexture(ART .. (isRed and "ButtonRed.png" or "ButtonGray.png"))
	end
	return btn
end

-- Raised switch. Same API as the old checkbox: SetChecked / GetChecked, and
-- cb.OnToggle runs after the state has flipped.
function L.MakeCheckbox(parent, size)
	size = size or 22
	local cb = CreateFrame("Button", nil, parent)
	cb:SetSize(size, size)

	local face = cb:CreateTexture(nil, "ARTWORK")
	face:SetAllPoints()
	face:SetTexture(ART .. "BoxOff.png")

	local glow = cb:CreateTexture(nil, "HIGHLIGHT")
	glow:SetAllPoints()
	glow:SetColorTexture(1, 1, 1, 0.12)

	cb.checked = false
	function cb:SetChecked(state)
		self.checked = state and true or false
		face:SetTexture(ART .. (self.checked and "BoxOn.png" or "BoxOff.png"))
	end
	function cb:GetChecked()
		return self.checked
	end
	cb:SetScript("OnClick", function(self)
		self:SetChecked(not self.checked)
		if self.OnToggle then self.OnToggle(self) end
	end)
	return cb
end

-- Slider: dark groove, crimson fill, raised silver knob. Safe to call twice.
function L.StyleSlider(s)
	if s.xlStyled then return end
	s.xlStyled = true
	if s.SetBackdrop then s:SetBackdrop(nil) end

	local groove = s:CreateTexture(nil, "BACKGROUND")
	groove:SetColorTexture(0, 0, 0, 1)
	groove:SetPoint("LEFT", s, "LEFT", 0, 0)
	groove:SetPoint("RIGHT", s, "RIGHT", 0, 0)
	groove:SetHeight(10)
	local inner = s:CreateTexture(nil, "BORDER")
	inner:SetColorTexture(L.FIELD[1], L.FIELD[2], L.FIELD[3], 1)
	inner:SetPoint("TOPLEFT", groove, "TOPLEFT", 1, -1)
	inner:SetPoint("BOTTOMRIGHT", groove, "BOTTOMRIGHT", -1, 1)
	local fill = s:CreateTexture(nil, "ARTWORK")
	fill:SetColorTexture(0.55, 0.18, 0.21, 1)
	fill:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
	fill:SetPoint("BOTTOMLEFT", inner, "BOTTOMLEFT", 0, 0)
	fill:SetWidth(1)

	local thumb = s:GetThumbTexture()
	if thumb then
		thumb:SetTexture(ART .. "Knob.png")
		thumb:SetSize(20, 20)
	end

	local function Update()
		local lo, hi = s:GetMinMaxValues()
		if not hi or hi <= lo then return end
		local pct = (s:GetValue() - lo) / (hi - lo)
		fill:SetWidth(math.max(1, (inner:GetWidth() or 0) * pct))
	end
	s:HookScript("OnValueChanged", Update)
	s:HookScript("OnSizeChanged", Update)
	s.UpdateLook = Update
	Update()
	C_Timer.After(0, Update)
end

-- A 1px edge around a frame
function L.Edge(frame, color)
	local c = color or L.EDGE
	local function line(p1, p2, w, h)
		local t = frame:CreateTexture(nil, "BORDER")
		t:SetColorTexture(c[1], c[2], c[3], 1)
		t:SetPoint(p1, frame, p1, 0, 0)
		t:SetPoint(p2, frame, p2, 0, 0)
		if w then t:SetWidth(w) end
		if h then t:SetHeight(h) end
		return t
	end
	frame.edge = {
		line("TOPLEFT", "TOPRIGHT", nil, 1), line("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1),
		line("TOPLEFT", "BOTTOMLEFT", 1, nil), line("TOPRIGHT", "BOTTOMRIGHT", 1, nil),
	}
	function frame:SetEdgeColor(r, g, b)
		for _, t in ipairs(self.edge) do t:SetColorTexture(r, g, b, 1) end
	end
end

-- Silver 3D-look lettering: light text with a dark drop shadow
function L.Silver(fs, size)
	fs:SetFont(L.TITLE_FONT, size, "")
	fs:SetTextColor(L.SILVER[1], L.SILVER[2], L.SILVER[3], 1)
	fs:SetShadowOffset(1, -2)
	fs:SetShadowColor(0, 0, 0, 0.9)
end
