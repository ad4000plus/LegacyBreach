local MenuTable = {}
MenuTable.start = "Play"
MenuTable.Leave = "Leave"
MenuTable.OurGroup = "Wiki"
MenuTable.FAQ = "Information"
MenuTable.Settings = "Settings"

MenuTable.Current_Build = "1.1.4"

-- Загружаем кадры GIF (допустим, у нас 10 кадров с именами frame1.png ... frame10.png)
local gifFrames = {}
for i = 1, 30 do
    gifFrames[i] = Material("nextoren/LeOrb/" .. i .. ".png") -- путь относительно materials
end

local currentFrame = 1
local frameDelay = 0.1 -- время между кадрами в секундах (зависит от вашего GIF)

-- Таймер для смены кадров
timer.Create("GIFAnimation", frameDelay, 0, function()
    currentFrame = currentFrame + 1
    if currentFrame > #gifFrames then
        currentFrame = 1
    end
end)

local offset_height = 0


--INTRO_PANEL:Remove()


local dark_clr = Color(0,0,0,155)

local gray_clr = Color(27,27,27,255)

local gradient = Material("vgui/gradient-r")
local gradient2 = Material("vgui/gradient-l")
local gradients = Material("gui/center_gradient")
local grad1 = Material("vgui/gradient-u")
local grad2 = Material("vgui/gradient-d")
local backgroundlogo = Material("nextoren/menu")
local scp = Material("nextoren/gui/new_icons/notifications/breachiconfortips.png", "noclamp smooth")
local garland = Material("happy_new_year/happy_new_year.png", "noclamp smooth")
local donatelist = include("config/donatelist.lua")

local function drawmat(x,y,w,h,mat)

  surface.SetDrawColor(color_white)
  surface.SetMaterial(mat)
  surface.DrawTexturedRect(x,y,w,h)

end

local sin, cos, rad = math.sin, math.cos, math.rad
local rad0 = rad(0)
local function DrawCircle(x, y, radius, seg)
  local cir = {
    {x = x, y = y}
  }
  for i = 0, seg do
    local a = rad((i / seg) * -360)
    table.insert(cir, {x = x + sin(a) * radius, y = y + cos(a) * radius})
  end
  table.insert(cir, {x = x + sin(rad0) * radius, y = y + cos(rad0) * radius})
  surface.DrawPoly(cir)
end

concommand.Add("debug_reset_mainmenu", function()
  INTRO_PANEL:Remove()
  ShowMainMenu = false
end)

surface.CreateFont( "dev_desc", {
  font = "Univers LT Std 47 Cn Lt",
  size = 16,
  weight = 0,
  antialias = true,
  italic = false,
  extended = true,
  shadow = false,
  outline = false,
  
})

surface.CreateFont( "dev_name", {
  font = "Univers LT Std 47 Cn Lt",
  size = 21,
  weight = 0,
  antialias = true,
  extended = true,
  shadow = false,
  outline = false,
  
})

surface.CreateFont("MM_BigNameB", {
  font = "Hitmarker Normal",
  size = ScreenScale( 20 ),
	extended = true,
	--scanlines = 3,
  weight = 700
})

surface.CreateFont("MM_BigName", {
  font = "Hitmarker Normal",
  size = ScreenScale( 14 ),
	extended = true,
	--scanlines = 3,
  weight = 700
})

surface.CreateFont("MM_ESC", {
  font = "Hitmarker Normal",
  size = ScreenScale( 12 ),
	extended = true,
	--scanlines = 3,
  weight = 700
})


surface.CreateFont("MM_RoleName", {
  font = "Hitmarker Normal",
  size = ScreenScale( 10 ),
	extended = true,
	--scanlines = 3,
  weight = 700
})

surface.CreateFont("MM_SmallName", {
  font = "Hitmarker Normal",
  size = ScreenScale( 4 ),
	extended = true,
	--scanlines = 3,
  weight = 700
})

surface.CreateFont("MM_Level", {
  font = "Hitmarker Normal",
  size = ScreenScale( 8 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MM_Exp", {
  font = "Hitmarker Normal",
  size = ScreenScale( 5 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

local PATCHIE = include("config/changelogs.lua")

function draw.RotatedText( text, x, y, font, color, ang )
  render.PushFilterMag( TEXFILTER.ANISOTROPIC )
  render.PushFilterMin( TEXFILTER.ANISOTROPIC )

  local m = Matrix()
  m:Translate( Vector( x, y, 0 ) )
  m:Rotate( Angle( 0, ang, 0 ) )

  surface.SetFont( font )
  local w, h = surface.GetTextSize( text )

  m:Translate( -Vector( w / 2, h / 2, 0 ) )

  cam.PushModelMatrix( m )
    draw.DrawText( text, font, 0, 0, color )
  cam.PopModelMatrix()

  render.PopFilterMag()
  render.PopFilterMin()
end

function createdonationmenu()

  if IsValid(MAIN_MENU_DERMA_DONATE) then MAIN_MENU_DERMA_DONATE:Remove() end

  if IsValid(INTRO_PANEL.donate) then
    INTRO_PANEL.donate:AlphaTo(0, 1, 0, function() INTRO_PANEL.donate:Remove() INTRO_PANEL.donate = nil end)
    return
  end

  local creditspanel = vgui.Create("DScrollPanel", INTRO_PANEL)
  local sbar = creditspanel:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, w-3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, w-3, h/2)
  end
  INTRO_PANEL.donate = creditspanel
  INTRO_PANEL.donate:SetAlpha(0)
  INTRO_PANEL.donate:SetSize(400,400)
  INTRO_PANEL.donate:Center()
  INTRO_PANEL.donate:AlphaTo(255, 1)
  INTRO_PANEL.donate.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(INTRO_PANEL.donate)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, 3, h/2)
    surface.DrawTexturedRect(w-3, 0, 3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, 3, h/2)
    surface.DrawTexturedRect(w-3, h/2, 3, h/2)
    INTRO_PANEL.donate:MakePopup()
  end

  for i = 1, #donation_list do
    local data = donation_list[i]
    local label = vgui.Create("DLabel", creditspanel)
    label:Dock(TOP)
    label:SetSize(0,20)
    label:SetFont("ChatFont_new")
    label:SetText("  "..data.category)
  end

end



local button_lang = {
  play = "l:menu_play",

  resume = "l:menu_resume",

  disconnect = "l:menu_disconnect",

  credits = "l:menu_credits",

  kill = "l:suiside",

  settings = "l:menu_settings",

  guide = "l:menu_guide",

  discord = "l:discord",

  xmas = "l:xmas",

  donate = "l:menu_donate",

  ach = "l:scoreboard_achievements",

  wiki = "l:menu_wiki",

  rules = "l:menu_my_life_my_rules",
  
  roles = "l:menu_roles",
}

local function get_button_lang(str)

  --local mylang = langtouse

  --if !button_lang[str] then return "NOT FOUND" end

  --if button_lang[str][mylang] then return button_lang[str][mylang] end

  --if mylang == "ukraine" then return button_lang[str]["russian"] end

  return L(button_lang[str]) --["english"]

end

surface.CreateFont("MainMenuFont", {

  font = "Hitmarker Normal",
  size = 24,
  weight = 800,
  blursize = 0,
  scanlines = 0,
  antialias = true,
  underline = false,
  italic = false,
  strikeout = false,
  symbol = false,
  rotary = false,
  shadow = true,
  additive = false,
  outline = false

})
--Conduit ITC
surface.CreateFont("MainMenuFontmini", {

  font = "Hitmarker Normal",
  size = 26,
  weight = 800,
  blursize = 0,
  scanlines = 0,
  antialias = true,
  underline = false,
  italic = false,
  strikeout = false,
  symbol = false,
  rotary = false,
  shadow = true,
  additive = false,
  outline = false

})

BREACH = BREACH || {}

ShowMainMenu = ShowMainMenu || false
local clr1 = Color( 128, 128, 128 )
local whitealpha = Color( 255, 255, 255, 90 )
local clrblackalpha = Color( 0, 0, 0, 220 )

local Material_To_Check = {

  "nextoren_hud/overlay/frost_texture",
  "weapons/weapon_flashlight",
  "cultist/door_1",
  "models/balaclavas/balaclava",
  "models/cultist/heads/zombie_face",
  "models/all_scp_models/shared/arms_new",
  "nextoren/gui/special_abilities/special_fbi_commander.png",
  "models/breach_items/ammo_box/ammocrate_smg1"

}

local function CreateMainMenuQuery(text,str1,func1,str2,func2)

  if IsValid(INTRO_PANEL.credits) then INTRO_PANEL.credits:Remove() end
  if IsValid(MAIN_MENU_DERMA_QUERY) then MAIN_MENU_DERMA_QUERY:Remove() end
  if IsValid(COLOR_PANEL_SETTINGS) then COLOR_PANEL_SETTINGS:Remove() end
  MAIN_MENU_DERMA_QUERY = vgui.Create("DPanel", INTRO_PANEL)
  MAIN_MENU_DERMA_QUERY:SetSize(400,70)
  MAIN_MENU_DERMA_QUERY:SetAlpha(0)
  MAIN_MENU_DERMA_QUERY:AlphaTo(255,1)
  local x, y = gui.MousePos()
  x = x - 200
  y = y + 50
  --x = math.max(x, 170)
  --if y > ScrH() - 70 then
  --  y = ScrH() - 80
  --end
  MAIN_MENU_DERMA_QUERY:SetPos(x, y)
  MAIN_MENU_DERMA_QUERY.Paint = function(self,w,h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    --DrawBlurPanel(self)
    draw.DrawText(text, "MM_Level", w/2, 2, color_white, TEXT_ALIGN_CENTER)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(gradient)
    --surface.DrawTexturedRect(0,0,w/2,1)
    --surface.DrawTexturedRect(0,h-1,w/2,1)
    --surface.SetMaterial(gradient2)
    --surface.DrawTexturedRect(w/2,0,w/2,1)
    --surface.DrawTexturedRect(w/2,h-1,w/2,1)
    --surface.DrawOutlinedRect(0,0,w,h,1)
    MAIN_MENU_DERMA_QUERY:MakePopup()
  end
  local butt1 = vgui.Create("DButton", MAIN_MENU_DERMA_QUERY)
  if !str2 then
    butt1:SetSize(400, 30)
  else
    butt1:SetSize(200, 30)
  end
  butt1:SetPos(0,40)
  butt1:SetText("")
  butt1.DoClick = function()
    if func1 then func1() end
    MAIN_MENU_DERMA_QUERY:Remove()
  end
  butt1.Paint = function(self, w, h)
    draw.DrawText(str1, "MainMenuFontmini", w/2, 0, color_white, TEXT_ALIGN_CENTER)
  end

  if str2 then
    local butt2 = vgui.Create("DButton", MAIN_MENU_DERMA_QUERY)
    butt2:SetSize(200, 30)
    butt2:SetPos(200,40)
    butt2:SetText("")
    butt2.DoClick = function()
      if func2 then func2() end
      MAIN_MENU_DERMA_QUERY:Remove()
    end
    butt2.Paint = function(self, w, h)
      draw.DrawText(str2, "MainMenuFontmini", w/2, 0, color_white, TEXT_ALIGN_CENTER)
    end
  end

end

local function CreateMainMenuQueryWithHover(text,str1,hoverstr1,func1,str2,hoverstr2,func2)

  local butt1hovered = false
  local butt2hovered = false

  if IsValid(INTRO_PANEL.credits) then INTRO_PANEL.credits:Remove() end
  if IsValid(MAIN_MENU_DERMA_QUERY) then MAIN_MENU_DERMA_QUERY:Remove() end
  if IsValid(COLOR_PANEL_SETTINGS) then COLOR_PANEL_SETTINGS:Remove() end
  MAIN_MENU_DERMA_QUERY = vgui.Create("DPanel", INTRO_PANEL)
  MAIN_MENU_DERMA_QUERY:SetSize(400,70)
  MAIN_MENU_DERMA_QUERY:SetAlpha(0)
  MAIN_MENU_DERMA_QUERY:AlphaTo(255,1)
  local x, y = gui.MousePos()
  x = x - 200
  y = y + 50
  MAIN_MENU_DERMA_QUERY:SetPos(x, y)
  MAIN_MENU_DERMA_QUERY.Paint = function(self,w,h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    --DrawBlurPanel(self)
    draw.DrawText(text, "MM_Level", w/2, 2, color_white, TEXT_ALIGN_CENTER)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(gradient)
    --surface.DrawTexturedRect(0,0,w/2,1)
    --surface.DrawTexturedRect(0,h-1,w/2,1)
    --surface.SetMaterial(gradient2)
    --surface.DrawTexturedRect(w/2,0,w/2,1)
    --surface.DrawTexturedRect(w/2,h-1,w/2,1)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    --surface.DrawOutlinedRect(0,0,w,h,1)
    MAIN_MENU_DERMA_QUERY:MakePopup()
  end
  local butt1 = vgui.Create("DButton", MAIN_MENU_DERMA_QUERY)
  if !str2 then
    butt1:SetSize(400, 30)
  else
    butt1:SetSize(200, 30)
  end
  butt1:SetPos(0,40)
  butt1:SetText("")
  butt1.DoClick = function()
    if func1 then func1() end
    MAIN_MENU_DERMA_QUERY:Remove()
    butt1hovered = false
    butt2hovered = false
  end
  butt1.Paint = function(self, w, h)
    draw.DrawText(str1, "MainMenuFontmini", w/2, 0, color_white, TEXT_ALIGN_CENTER)

    if self:IsHovered() then
      butt1hovered = true
    else
      butt1hovered = false
    end
  end

  if str2 then
    local butt2 = vgui.Create("DButton", MAIN_MENU_DERMA_QUERY)
    butt2:SetSize(200, 30)
    butt2:SetPos(200,40)
    butt2:SetText("")
    butt2.DoClick = function()
      if func2 then func2() end
      MAIN_MENU_DERMA_QUERY:Remove()
      butt1hovered = false
      butt2hovered = false
    end
    butt2.Paint = function(self, w, h)
      draw.DrawText(str2, "MainMenuFontmini", w/2, 0, color_white, TEXT_ALIGN_CENTER)

      if self:IsHovered() then
        butt2hovered = true
      else
        butt2hovered = false
      end
    end
  end

  local hovertextlabel = vgui.Create("DLabel", INTRO_PANEL)
  hovertextlabel:SetSize(ScrW(), ScrH())
  hovertextlabel:SetPos(0, 0)
  hovertextlabel:SetText("")
  hovertextlabel.Paint = function(self, w, h)
    local cx, cy = input.GetCursorPos()
    if butt1hovered and string.len(hoverstr1) > 0 then
      --hovertextlabel:SetPos(cx, cy)
      draw.DrawText(hoverstr1, "BudgetLabel", cx + ScrH()*0.03, cy + ScrH()*0.04, color_white, TEXT_ALIGN_CENTER)
    end

    if butt2hovered and string.len(hoverstr2) > 0 then
      --hovertextlabel:SetPos(cx, cy)
      draw.DrawText(hoverstr2, "BudgetLabel", cx + ScrH()*0.03, cy + ScrH()*0.04, color_white, TEXT_ALIGN_CENTER)
    end
  end

end

function GM:DrawDeathNotice( x,  y ) end

local intro_clr = Color( 200, 200, 200 )

local function StartIntro()

  local intropanel = vgui.Create( "DPanel" )
  intropanel:SetPos( ScrW() * .75, ScrH() * .7 )
  intropanel:SetSize( math.min( ScrW() * .35, 500 ), 128 )
  intropanel:SetText( "" )
  intropanel.Paint = function( self, w, h ) end

  local NextSymbolTime = RealTime()
  local count = 0
  local alpha = 255

  local TextPanel = vgui.Create( "DLabel", intropanel )
  TextPanel:SetPos( 5, 0 )
  TextPanel:SetFont( "SubScoreboardHeader" )
  TextPanel:SetText( "" )

  local roundstring

  if ( gamestarted ) then

    roundstring = "l:startintro_round_will_begin " .. string.ToMinutesSeconds( cltime )
    --BREACH.Round.GameStarted = true

  else

    roundstring = "l:startintro_no_round"

  end

  local teststring = tostring( L"l:startintro_welcome_pt1 " .. LocalPlayer():GetName() .. "!\n " .. L(roundstring) .. L" l:startintro_welcome_pt2" )
  local stringtable = utf8.Explode( "", teststring, false )
  surface.SetFont( "SubScoreboardHeader" )
  local stringw, stringh = surface.GetTextSize( teststring )
  TextPanel:SetSize( stringw, stringh )

  TextPanel.Paint = function( self, w, h )

    draw.DrawText( tostring( os.date( "%X" ) ), "SubScoreboardHeader", 0, 0, intro_clr, TEXT_ALIGN_LEFT )

    if ( NextSymbolTime <= RealTime() && count != #stringtable ) then

      NextSymbolTime = NextSymbolTime + 0.08

      count = count + 1
      if ( stringtable[count] != " " ) then

        surface.PlaySound( "common/talk.wav" )

      end

      if ( count == #stringtable ) then

        NextSymbolTime = NextSymbolTime + 10

      end

      TextPanel:SetText( TextPanel:GetText() .. stringtable[count] )

    end

    if ( NextSymbolTime <= RealTime() && count == #stringtable ) then

      alpha = math.Approach( alpha, 0, FrameTime() * 45 )
      TextPanel:SetAlpha( alpha )

      if ( TextPanel:GetAlpha() == 0 ) then

        intropanel:Remove()

      end

    end

  end

end

function music_menu()
  surface.PlaySound( "nextoren/unity/scpu_menu_theme_v3.01.ogg" )
end
concommand.Add( "music_menu", music_menu )

function Fluctuate(c) --used for flashing colors
  return (math.cos(CurTime()*c)+1)/2
end

function Pulsate(c) --Использование флешей
  return (math.abs(math.sin(CurTime()*c)))
end

weareprecaching = weareprecaching or false
if FIRSTTIME_MENU == nil then FIRSTTIME_MENU = true end

local credits = {
  "----------------------------------------------------------",
  "| Cultist_kun - Creator of 1.0, inspired to make this server",
  "| Ghelid - Creator of 1.0, inspired to make this server",
  "----------------------------------------------------------",
  "| You - thanks for playing on the server!",
  "----------------------------------------------------------",
}

local credits2 = {
  "----------------------------------------------------------",
  "| Покупка доната происходит в нашем дискорде",
  "----------------------------------------------------------",
  "| Покупка не моментальна однако в случае долгого ожидания!",
  "| Возможны компенсации в ввиде увеличеного товара!",
  "----------------------------------------------------------",
}

function OpenXmasMenu()

  if IsValid(MAIN_MENU_DERMA_QUERY) then MAIN_MENU_DERMA_QUERY:Remove() end

  if IsValid(INTRO_PANEL.credits) then
    INTRO_PANEL.credits:AlphaTo(0, 1, 0, function() INTRO_PANEL.credits:Remove() INTRO_PANEL.credits = nil end)
    return
  end

  local creditspanel = vgui.Create("DScrollPanel", INTRO_PANEL)
  local sbar = creditspanel:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, w-3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, w-3, h/2)
  end
  INTRO_PANEL.credits = creditspanel
  INTRO_PANEL.credits:SetAlpha(0)
  INTRO_PANEL.credits:SetSize(550,800)
  INTRO_PANEL.credits:Center()
  INTRO_PANEL.credits:AlphaTo(255, 1)
  INTRO_PANEL.credits.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(INTRO_PANEL.credits)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, 3, h/2)
    surface.DrawTexturedRect(w-3, 0, 3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, 3, h/2)
    surface.DrawTexturedRect(w-3, h/2, 3, h/2)
    --INTRO_PANEL.credits:MakePopup()
    draw.DrawText("НОВОГОДНИЙ ИВЕНТ", "ImpactSmall", w/2, h/64, _, TEXT_ALIGN_CENTER)
    --draw.DrawText("Искатель конфет", "ImpactSmall", w/64, h/16, _, TEXT_ALIGN_LEFT)
    --draw.DrawText("По комплексу раскиданы конфеты ты должен их найти и собрать", "ImpactSmall2", w/64, h/10, _, TEXT_ALIGN_LEFT)
    --draw.DrawText(LocalPlayer():GetNWInt("event_xmas_candy").." / 75", "ImpactSmall", w/2, h/16, _, TEXT_ALIGN_LEFT)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(Material("nextoren/gui/event_xmas_candy.jpg"))
    --surface.DrawTexturedRect(w/8, h/8, 400, 200)

    --draw.DrawText("Спаситель нового года", "ImpactSmall", w/64, h/7, _, TEXT_ALIGN_LEFT)
    --draw.DrawText("Примите участиве в спец. раунде выживите и убейте зло!", "ImpactSmall2", w/64, h/6, _, TEXT_ALIGN_LEFT)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(Material("nextoren/gui/event_xmas_snowman.jpg"))
    --surface.DrawTexturedRect(w/8, h/2, 400, 200)
  end

  --for i = 1, #credits do
  --  local text = credits[i]
  local label = vgui.Create("DLabel", creditspanel)
  label:Dock(TOP)
  label:SetSize(0,300)
  label:SetFont("ChatFont_new")
  label:SetText("  ")
  label.Paint = function(self, w, h)
    draw.DrawText("Искатель конфет", "ImpactSmall", w/64, h/8, _, TEXT_ALIGN_LEFT)
    draw.DrawText("По комплексу раскиданы конфеты ты должен их найти и собрать", "ImpactSmall2", w/64, h/4.5, _, TEXT_ALIGN_LEFT)
    if tonumber(LocalPlayer():GetNWInt("event_xmas_candy")) >= 150 then
      draw.DrawText("✔ - "..LocalPlayer():GetNWInt("event_xmas_candy").." / 150", "ImpactSmall", w/1.05, h/8, Color(136,255,112), TEXT_ALIGN_RIGHT)
    else
      draw.DrawText(LocalPlayer():GetNWInt("event_xmas_candy").." / 150", "ImpactSmall", w/1.05, h/8, Color(253,122,122), TEXT_ALIGN_RIGHT)
    end
    surface.SetDrawColor(color_white)
    surface.SetMaterial(Material("nextoren/gui/event_xmas_candy.jpg"))
    surface.DrawTexturedRect(w/8, h/3.5, 400, 200)
  end

  local label = vgui.Create("DLabel", creditspanel)
  label:Dock(TOP)
  label:SetSize(0,300)
  label:SetFont("ChatFont_new")
  label:SetText("  ")
  label.Paint = function(self, w, h)
    draw.DrawText("Спаситель нового года", "ImpactSmall", w/64, h/8, _, TEXT_ALIGN_LEFT)
    draw.DrawText("Примите участиве в спец. раунде выживите и убейте зло!", "ImpactSmall2", w/64, h/4.5, _, TEXT_ALIGN_LEFT)
    if tonumber(LocalPlayer():GetNWInt("event_xmas_tvar")) >= 1 then
      draw.DrawText("✔ - "..LocalPlayer():GetNWInt("event_xmas_tvar").." / 1", "ImpactSmall", w/1.05, h/8, Color(136,255,112), TEXT_ALIGN_RIGHT)
    else
      draw.DrawText(LocalPlayer():GetNWInt("event_xmas_tvar").." / 1", "ImpactSmall", w/1.05, h/8, Color(253,122,122), TEXT_ALIGN_RIGHT)
    end
    surface.SetDrawColor(color_white)
    surface.SetMaterial(Material("nextoren/gui/event_xmas_snowman.jpg"))
    surface.DrawTexturedRect(w/8, h/3.5, 400, 200)
  end

  local label = vgui.Create("DLabel", creditspanel)
  label:Dock(TOP)
  label:SetSize(0,300)
  label:SetFont("ChatFont_new")
  label:SetText("  ")
  label.Paint = function(self, w, h)
    draw.DrawText("Новогодний марафон", "ImpactSmall", w/64, h/8, _, TEXT_ALIGN_LEFT)
    draw.DrawText("Соберите подарок под елкой 3 дня подряд", "ImpactSmall2", w/64, h/4.5, _, TEXT_ALIGN_LEFT)
    if tonumber(LocalPlayer():GetNWInt("event_xmas_gift")) >= 3 then
      draw.DrawText("✔ - "..LocalPlayer():GetNWInt("event_xmas_gift").." / 1", "ImpactSmall", w/1.05, h/8, Color(136,255,112), TEXT_ALIGN_RIGHT)
    else
      draw.DrawText(LocalPlayer():GetNWInt("event_xmas_gift").." / 3", "ImpactSmall", w/1.05, h/8, Color(253,122,122), TEXT_ALIGN_RIGHT)
    end
    surface.SetDrawColor(color_white)
    surface.SetMaterial(Material("nextoren/gui/event_xmas_gift.jpg"))
    surface.DrawTexturedRect(w/8, h/3.5, 400, 200)
  end

  local label2 = vgui.Create("DLabel", creditspanel)
  label2:Dock(TOP)
  label2:SetSize(0,200)
  label2:SetFont("ChatFont_new")
  label2:SetText("  ")
  label2.Paint = function(self, w, h)
    draw.DrawText("Награда за работу", "ImpactSmall", w/2, h/8, _, TEXT_ALIGN_CENTER)
    draw.DrawText("- 30 дней према", "ImpactSmall", w/64, h/4.5, Color(226,103,103), TEXT_ALIGN_LEFT)
    draw.DrawText("- Новогодние перчатки", "ImpactSmall", w/64, h/3.1, Color(226,103,103), TEXT_ALIGN_LEFT)
    --if tonumber(LocalPlayer():GetNWInt("event_xmas_gift")) >= 3 then
    --  draw.DrawText("✔ - "..LocalPlayer():GetNWInt("event_xmas_gift").." / 1", "ImpactSmall", w/1.05, h/8, Color(136,255,112), TEXT_ALIGN_RIGHT)
    --else
    --  draw.DrawText(LocalPlayer():GetNWInt("event_xmas_gift").." / 3", "ImpactSmall", w/1.05, h/8, Color(253,122,122), TEXT_ALIGN_RIGHT)
    --end
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(Material("nextoren/gui/event_xmas_gift.jpg"))
    --surface.DrawTexturedRect(w/8, h/3.5, 400, 200)
  end

  local finalbutton = vgui.Create("DButton", creditspanel)
  finalbutton:SetText("")
  finalbutton:SetSize(0, 100)
  finalbutton:Dock(TOP)
  --finalbutton:SetPos(100, 200)

  finalbutton.animPress = 0
  finalbutton.animHover = 0
  finalbutton.animHoverPress = 0

  local btnHover = false
  finalbutton.Paint = function(self, w, h)
  	local hoverPressScale = 1 - self.animHoverPress * 0.03
  	local pressScale = 1 - self.animPress * 0.05
  	local totalScale = hoverPressScale * pressScale
  
  	local scaledW = w * totalScale
  	local scaledH = h * totalScale
  	local offsetX = (w - scaledW) / 2
  	local offsetY = (h - scaledH) / 2
  
  	local colorLerp = self.animHover
  	local r = Lerp(colorLerp, 255, 255)
  	local g = Lerp(colorLerp, 255, 50)
  	local b = Lerp(colorLerp, 255, 50)

  	if timer.Exists("NewTG_SpanwTimer") then
  		r = Lerp(colorLerp, 255, 255)
  		g = Lerp(colorLerp, 255, 0)
  		b = Lerp(colorLerp, 255, 0)
  	end
  

  	draw.RoundedBox(6, offsetX, offsetY, scaledW, scaledH, Color(70, 70, 70, 200))
  
  	local textColor = Color(r, g, b, 255)
  	if timer.Exists("NewTG_SpanwTimer") then
  		draw.SimpleText(string.ToMinutesSeconds(timer.TimeLeft("NewTG_SpanwTimer")), "ImpactBig2", w * 0.5, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  	else
  		draw.SimpleText("Проверить", "ImpactBig2", w * 0.5, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  	end
  
  	surface.SetDrawColor(r, g, b, 50)
  	surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH, 2)
  end

  finalbutton.OnCursorEntered = function(self)
  	btnHover = true
  	self:LerpAnim("animHover", 1, 0.2)
  	self:LerpAnim("animHoverPress", 1, 0.15)
  end

  finalbutton.OnCursorExited = function(self)
  	btnHover = false
  	self:LerpAnim("animHover", 0, 0.2)
  	self:LerpAnim("animHoverPress", 0, 0.15)
  end

  function finalbutton:LerpAnim(animName, target, time)
  	if self[animName] == target then return end
  
  	local start = self[animName] or 0
  	local anim = self:NewAnimation(time, 0, -1, function()
  		self[animName] = target
  	end)
  
  	anim.Think = function(anim, panel, fraction)
  		self[animName] = Lerp(fraction, start, target)
  	end
  end

  function finalbutton:DoClickAnim()
  	self.animPress = 1
  	self:LerpAnim("animPress", 0, 0.3)
  end

  function finalbutton:DoClick()
  	self:DoClickAnim()

    if ( !FIRSTTIME_MENU ) then
      surface.PlaySound( "nextoren/gui/main_menu/confirm.wav" )
      INTRO_PANEL:SetVisible( false )
      if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
      if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
      if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
      if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
      gui.EnableScreenClicker( false )
      if mainmenumusic then
        mainmenumusic:Stop()
      end
      ShowMainMenu = false
    end

    net.Start("Breach:XMASCHECK")
    net.SendToServer()
  end

end

function OpenCreditsMenu()

  if IsValid(MAIN_MENU_DERMA_QUERY) then MAIN_MENU_DERMA_QUERY:Remove() end

  if IsValid(INTRO_PANEL.credits) then
    INTRO_PANEL.credits:AlphaTo(0, 1, 0, function() INTRO_PANEL.credits:Remove() INTRO_PANEL.credits = nil end)
    return
  end

  local creditspanel = vgui.Create("DScrollPanel", INTRO_PANEL)
  local sbar = creditspanel:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, w-3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, w-3, h/2)
  end
  INTRO_PANEL.credits = creditspanel
  INTRO_PANEL.credits:SetAlpha(0)
  INTRO_PANEL.credits:SetSize(400,400)
  INTRO_PANEL.credits:Center()
  INTRO_PANEL.credits:AlphaTo(255, 1)
  INTRO_PANEL.credits.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(INTRO_PANEL.credits)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, 3, h/2)
    surface.DrawTexturedRect(w-3, 0, 3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, 3, h/2)
    surface.DrawTexturedRect(w-3, h/2, 3, h/2)
    INTRO_PANEL.credits:MakePopup()
  end

  for i = 1, #credits do
    local text = credits[i]
    local label = vgui.Create("DLabel", creditspanel)
    label:Dock(TOP)
    label:SetSize(0,20)
    label:SetFont("ChatFont_new")
    label:SetText("  "..text)
  end

end

function OpenCreditsMenu2()

  if IsValid(MAIN_MENU_DERMA_QUERY) then MAIN_MENU_DERMA_QUERY:Remove() end

  if IsValid(INTRO_PANEL.credits) then
    INTRO_PANEL.credits:AlphaTo(0, 1, 0, function() INTRO_PANEL.credits:Remove() INTRO_PANEL.credits = nil end)
    return
  end

  local creditspanel = vgui.Create("DScrollPanel", INTRO_PANEL)
  local sbar = creditspanel:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, w-3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, w-3, h/2)
  end
  INTRO_PANEL.credits = creditspanel
  INTRO_PANEL.credits:SetAlpha(0)
  INTRO_PANEL.credits:SetSize(400,400)
  INTRO_PANEL.credits:Center()
  INTRO_PANEL.credits:AlphaTo(255, 1)
  INTRO_PANEL.credits.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(INTRO_PANEL.credits)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, 3, h/2)
    surface.DrawTexturedRect(w-3, 0, 3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, 3, h/2)
    surface.DrawTexturedRect(w-3, h/2, 3, h/2)
    INTRO_PANEL.credits:MakePopup()
  end

  for i = 1, #credits2 do
    local text = credits2[i]
    local label = vgui.Create("DLabel", creditspanel)
    label:Dock(TOP)
    label:SetSize(0,20)
    label:SetFont("ChatFont_new")
    label:SetText("  "..text)
  end

end

local function firsttimeshit(precache)
  RunConsoleCommand("stopsound")

  local __mainmenuspawn_dist = math.huge
  local __mainmenuspawn_found = BREACH.MainMenu_Spawns[1][2]

  for i, v in pairs(BREACH.MainMenu_Spawns) do
    local _d = LocalPlayer():GetPos():DistToSqr(v[1])
    if __mainmenuspawn_dist > _d then
      __mainmenuspawn_found = v[2]
      __mainmenuspawn_dist = _d
    end
  end

  LocalPlayer():SetEyeAngles(__mainmenuspawn_found)

  local whitescreen = vgui.Create("DPanel")

  whitescreen:SetSize(ScrW(), ScrH())
  whitescreen:AlphaTo(0, 2, 1, function()
    if IsValid(whitescreen) then whitescreen:Remove() end
  end)

  net.Start("Player_FullyLoadMenu", true)
  net.SendToServer()

  timer.Create("Player_FullyLoadMenu", 1, 0, function()
    if LocalPlayer():GetNWBool("Player_IsPlaying", false) then
      timer.Remove("Player_FullyLoadMenu")
      return
    end
    net.Start("Player_FullyLoadMenu")
    net.SendToServer()
  end)

  if precache then
    weareprecaching = true
  end

  timer.Simple(0.1, function()

    if precache then
      PrecachePlayerSounds()
      weareprecaching = false
    end

    FIRSTTIME_MENU = false
    surface.PlaySound( "nextoren/gui/main_menu/confirm.wav" )

    if ( mainmenumusic ) then

      mainmenumusic:Stop()

    end

    INTRO_PANEL:SetVisible( false )
    if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
    if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
    if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
    if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
    gui.EnableScreenClicker( false )
    --mainmenumusic:Stop()
    ShowMainMenu = false
    if mainmenumusic then
      mainmenumusic:Stop()
    end

    MenuTable.start = L"l:menu_resume"

    local ply = LocalPlayer()

    ply:CompleteAchievement("firsttime")

    surface.PlaySound( "nextoren/unity/scpu_objective_completed_v1.01.ogg" )


    ply:ConCommand( "r_decals 4096" )
    ply:ConCommand( "gmod_mcore_test 1" )

    ply:ConCommand( "cl_threaded_client_leaf_system 1" )
		ply:ConCommand( "mat_queue_mode -1" )
			
		ply:ConCommand( "cl_threaded_bone_setup 1" )
			
		ply:ConCommand( "gmod_mcore_test 1" )
			
		ply:ConCommand( "r_threaded_renderables 1" )
			
		ply:ConCommand( "r_threaded_particles 1" )
			
		ply:ConCommand( "r_queued_ropes 1" )
			
		ply:ConCommand( "studio_queue_mode 1" )

    ply:ConCommand("gmod_mcore_test", "1")
	  ply:ConCommand("mat_queue_mode", "2")
	  ply:ConCommand("cl_threaded_bone_setup", "1")
	  ply:ConCommand("cl_threaded_client_leaf_system", "1")
	  ply:ConCommand("r_threaded_client_shadow_manager", "1")
	  ply:ConCommand("r_threaded_particles", "1")
	  ply:ConCommand("r_threaded_renderables", "1")
	  ply:ConCommand("r_queued_ropes", "1")
	  ply:ConCommand("studio_queue_mode", "1")
	  ply:ConCommand("r_queued_props", "1")
	  ply:ConCommand("r_queued_ropes", "1")
	  ply:ConCommand("r_occludermincount", "1")

    --ApplyColorFX()

    StartIntro()

    ply:ConCommand( "lounge_chat_clear" )
  end)
end

function StartBreach( firsttime )

  local buttons = {
    {
      name = "play",
      notfirsttime_name = "play",
      func = function()

        if ( FIRSTTIME_MENU ) then
          CreateMainMenuQueryWithHover(L"l:menu_do_precache_or_nah",
            L"l:menu_yes", L"l:menu_precache_hover",
            function()
              firsttimeshit(true)
            end,

            L"l:menu_no", L"l:menu_no_precache_hover",
            function()
              firsttimeshit(false)
            end
            )

        else
          surface.PlaySound( "nextoren/gui/main_menu/confirm.wav" )
          INTRO_PANEL:SetVisible( false )
          if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
          if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
          if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
          if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
          gui.EnableScreenClicker( false )
          if mainmenumusic then
            mainmenumusic:Stop()
          end
          ShowMainMenu = false

        end
      end
    },
    {
      name = "settings",
      func = function()
        OpenConfigMenu()
        surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
      end,
    },
    --{
    --  name = "guide",
    --  func = function()
    --    --OpenConfigMenu()
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --    gui.OpenURL("https://www.youtube.com/watch?v=fk24jILzFaw&t=214s")
    --  end,
    --},
    --{
    --  name = "discord",
    --  func = function()
    --    --OpenConfigMenu()
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --    gui.OpenURL("https://discord.gg/4KmXXWcZFp")
    --  end,
    --},
    --{
    --  name = "xmas",
    --  func = function()
    --    --OpenConfigMenu()
    --    OpenXmasMenu()
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --    --gui.OpenURL("https://discord.gg/4KmXXWcZFp")
    --  end,
    --},
   --{
   --  name = "donate",
   --  func = function()
   --    --OpenDonateMenu()
   --    --OpenCreditsMenu2()
   --    OpenDonateMenu()
   --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
   --  end,
   --},

    {
      name = "roles",
      func = function()
        --OpenDonateMenu()
        --OpenCreditsMenu2()
        OpenClassMenu()
        surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
      end,
    },
    -- {
    --   name = "rules",
    --   func = function()
    --     INTRO_PANEL:OpenUrl("https://steamcommunity.com/groups/cnrxsend/discussions/0/4289188948009545620/")
    --     surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --   end,
    -- },
    --[[
    {
      name = "donate",
      func = function()
        surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
        createdonationmenu()
      end,
    },]]
    {
      name = "ach",
      func = function()
        surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
        net.Start("OpenAchievementMenuInMenu")
	      net.SendToServer()
        --createdonationmenu()
      end,
    },
    --{
    --  name = "credits",
    --  func = function()
    --    OpenCreditsMenu()
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --  end,
    --},
    --{
    --  name = "kill",
    --  func = function()
    --    --OpenCreditsMenu()
    --    if ( !FIRSTTIME_MENU ) then
    --    surface.PlaySound( "nextoren/gui/main_menu/confirm.wav" )
    --    INTRO_PANEL:SetVisible( false )
    --    if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
    --    if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
    --    if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
    --    if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
    --    gui.EnableScreenClicker( false )
    --    if mainmenumusic then
    --      mainmenumusic:Stop()
    --    end
    --    ShowMainMenu = false
    --    net.Start("Breach:Kill")
    --    net.SendToServer()
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --    end
    --  end,
    --},
    --{
    --  name = "disconnect",
    --  func = function()
    --    CreateMainMenuQuery(L"l:menu_sure", L"l:menu_yes", function()
    --      LocalPlayer():ConCommand("disconnect")
    --    end, L"l:menu_no",function() surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" ) end)
    --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
    --  end,
    --}
  }

  local scrw, scrh = ScrW(), ScrH()

  INTRO_PANEL = vgui.Create( "DPanel" );
  INTRO_PANEL:SetSize( scrw, scrh );
  INTRO_PANEL:SetPos( 0, 0 )
  INTRO_PANEL.OpenTime = RealTime()

  --local button = vgui.Create("DButton", INTRO_PANEL)
  --button:SetSize(110,25)
  --button:SetText("")
  --button:SetPos(0,15)
  --button:CenterHorizontal()
  --button.lerp = 0
  --local clr_butt = Color(255,255,255,115)
  --button.Paint = function(self, w, h)
--
  --    drawmat(0,0,w,1,gradients)
  --    drawmat(0,h-1,w,1,gradients)
--
  --    surface.SetDrawColor(color_white)
  --    surface.SetMaterial(grad2)
  --    surface.DrawTexturedRect(1, 0, 1, h/2)
  --    surface.SetMaterial(grad1)
  --    surface.DrawTexturedRect(1, h/2, 1, h/2)
--
  --    surface.SetDrawColor(color_white)
  --    surface.SetMaterial(grad2)
  --    surface.DrawTexturedRect(w-1, 0, 1, h/2)
  --    surface.SetMaterial(grad1)
  --    surface.DrawTexturedRect(w-1, h/2, 1, h/2)
--
  --    if self:IsHovered() then
  --      draw.RoundedBox(0,1,1,w-2,h-2,ColorAlpha(color_white, 100))
  --    end
--
  --    draw.DrawText(BREACH.TranslateString"l:menu_changelog", "ScoreboardContent", w/2, 6, nil, TEXT_ALIGN_CENTER)
--
  --end

  local PATCHIE_PANEL = vgui.Create("DScrollPanel", INTRO_PANEL)

  local sbar = PATCHIE_PANEL:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(6, 0, 6, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(6, h/2, 6, h/2)
  end

  function PATCHIE_PANEL:UpdatePatchie()

    self:Clear()

    local last

    for _, text in ipairs(PATCHIE) do
      if !text.type then
        --[[
        local str = vgui.Create("DLabel", PATCHIE_PANEL)
        str:Dock(TOP)
        str:SetSize(0,30)
        str:SetText("- "..text.str)
        str:SetTextColor(color_white)
        str:SetFont("ChatFont_new")]]

        local str = BREACH.AdminLogs.UI:CreateRichText(BREACH.AdminLogs.UI:ExplodeText("- "..text.str), 0, 0, PATCHIE_PANEL:GetWide()-15, 5, nil, "ChatFont_new", color_white)
       -- str:Dock(TOP)
        str:PositionLabels(true)

        local bg = vgui.Create("DPanel", PATCHIE_PANEL)
        bg:Dock(TOP)
        bg:SetSize(0,str:GetTall()+15)
        bg.Paint = function() end

        str:SetParent(bg)
        str:SetPos(10,15)

        last = bg
      elseif text.type == "title" then
        local titlepanel = vgui.Create("DPanel", PATCHIE_PANEL)
        titlepanel:Dock(TOP)
        titlepanel:SetSize(0,30)
        titlepanel.Paint = function(self, w, h)
          drawmat(0,h-1,w,1,gradients)
        end
        local title = vgui.Create("DLabel", titlepanel)
        title:SetText(text.str)
        title:SetFont("ScoreboardHeader")
        title:SizeToContentsX()
        title:SetPos(PATCHIE_PANEL:GetWide()/2-title:GetWide()/2, 3)
      end
    end

    last:SetTall(last:GetTall()+25)

  end

  --button.opened = false
  --button.DoClick = function(self)
  --  if !self.opened then
  --    PATCHIE_PANEL:UpdatePatchie()
  --    self.opened = !self.opened
  --    button:MoveTo(button:GetX(), PATCHIE_PANEL:GetTall() + 30, 1)
  --    PATCHIE_PANEL:MoveTo(PATCHIE_PANEL:GetX(), 15, 1)
  --  else
  --    self.opened = !self.opened
  --    button:MoveTo(button:GetX(), 15, 1)
  --    PATCHIE_PANEL:MoveTo(PATCHIE_PANEL:GetX(), -500, 1)
  --  end
  --end

  PATCHIE_PANEL:SetSize(500,500)
  PATCHIE_PANEL:SetPos(0,-500)
  PATCHIE_PANEL:CenterHorizontal()
  PATCHIE_PANEL.Paint = function(self, w, h)

      surface.SetDrawColor(color_white)
      surface.SetMaterial(grad2)
      surface.DrawTexturedRect(1, 0, 1, h/2)
      surface.SetMaterial(grad1)
      surface.DrawTexturedRect(1, h/2, 1, h/2)

      surface.SetDrawColor(color_white)
      surface.SetMaterial(grad2)
      surface.DrawTexturedRect(w-1, 0, 1, h/2)
      surface.SetMaterial(grad1)
      surface.DrawTexturedRect(w-1, h/2, 1, h/2)

  end



  function INTRO_PANEL:OpenUrl(url)

    if jit.arch == "x86" then
      gui.OpenURL(url)
    else

      if IsValid(INTRO_PANEL.HTML_PANEL) then
        INTRO_PANEL.HTML_PANEL:Remove()
        return
      end

      local HTML_PANEL = vgui.Create("DPanel", self)

      INTRO_PANEL.HTML_PANEL = HTML_PANEL
      
      HTML_PANEL:SetSize(450, scrh-100)
      HTML_PANEL:SetPos(scrw-500, 50)

      HTML_PANEL:SetAlpha(0)
      HTML_PANEL:AlphaTo(255,1)

       local html = vgui.Create("DHTML", HTML_PANEL)
      html:Dock(FILL)
      html:OpenURL(url)

      HTML_PANEL.Paint = function(self, w, h)
        if html:IsLoading() then
          draw.RoundedBox(0,0,0,w,h,dark_clr)
          DrawBlurPanel(self)
          surface.SetDrawColor(color_white)
          surface.SetMaterial(grad2)
          surface.DrawTexturedRect(0, 0, 3, h/2)
          surface.DrawTexturedRect(w-3, 0, 3, h/2)
          surface.SetMaterial(grad1)
          surface.DrawTexturedRect(0, h/2, 3, h/2)
          surface.DrawTexturedRect(w-3, h/2, 3, h/2)
          draw.DrawText("Loading...", "ScoreboardHeader", w/2, h/2, _, TEXT_ALIGN_CENTER)
       end
    end

    end

  end

INTRO_PANEL.ButtonsList = vgui.Create("DHorizontalScroller", INTRO_PANEL)
INTRO_PANEL.ButtonsList:SetSize(ScrW() / 2, ScrH() / 16)
INTRO_PANEL.ButtonsList:SetPos(ScrW() / 4.03, ScrH() / 64)

INTRO_PANEL.ButtonsList:SetPaintBackgroundEnabled(false)
INTRO_PANEL.ButtonsList:GetCanvas():SetPaintBackgroundEnabled(false)

local oldPerformLayout = INTRO_PANEL.ButtonsList.PerformLayout
INTRO_PANEL.ButtonsList.PerformLayout = function(self)
    if oldPerformLayout then oldPerformLayout(self) end
    self.pnlCanvas:SetSize(self.pnlCanvas:GetWide(), self:GetTall())
end

for _, but_data in pairs(buttons) do
    local button = vgui.Create("DButton", INTRO_PANEL.ButtonsList)
    button:SetSize(ScrW() / 8, ScrH() / 16)
    button:SetText("")
    
    button.hoverProgress = 0 
    button.hoverAnimSpeed = 8
    button.pressProgress = 0
    button.pressAnimSpeed = 15
    button.isPressed = false
    button.roundedCorners = 0
    
    button.baseWidth = ScrW() / 8
    button.baseHeight = ScrH() / 16
    button.currentWidth = button.baseWidth
    button.currentHeight = button.baseHeight
    button.currentY = 0
    
    button.easeInOutSine = function(t)
        return -(math.cos(math.pi * t) - 1) / 2
    end
    
    button.easeOutSine = function(t)
        return math.sin((t * math.pi) / 2)
    end
    
    button.easeInOutCubic = function(t)
        if t < 0.5 then
            return 4 * t * t * t
        else
            return 1 - math.pow(-2 * t + 2, 3) / 2
        end
    end
    
    button.Think = function(self)
        if self:IsHovered() then
            self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
        else
            self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
        end
        
        if self.isPressed then
            self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
        else
            self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
        end
        
        local hoverEased = self.easeOutSine(self.hoverProgress)
        local pressEased = self.easeInOutSine(self.pressProgress)
        
        local hoverScale = Lerp(hoverEased, 1.0, 0.92)
        local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
        
        local pressScale = Lerp(pressEased, 1.0, 0.88)
        local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
        
        local finalScale
        local finalOffsetY
        
        if self.pressProgress > 0 then
            finalScale = Lerp(pressEased, hoverScale, pressScale)
            finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
        else
            finalScale = hoverScale
            finalOffsetY = hoverOffsetY
        end
        
        self.currentWidth = self.baseWidth * finalScale
        self.currentHeight = self.baseHeight * finalScale
        self.currentY = finalOffsetY
    end
    
    button.Paint = function(self, w, h)
        local offsetX = (w - self.currentWidth) / 2
        local offsetY = self.currentY
        
        draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
            self.currentWidth, self.currentHeight, dark_clr)
        
        if self.hoverProgress > 0 then
            local inset = 2 * self.easeOutSine(self.hoverProgress)
            draw.RoundedBox(self.roundedCorners, 
                offsetX + inset, offsetY + inset, 
                self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
                Color(0, 0, 0, 30))
        end
        
        if self.pressProgress > 0 then
            local pressLerp = self.easeInOutSine(self.pressProgress)
            local inset = 4 * pressLerp
            draw.RoundedBox(self.roundedCorners, 
                offsetX + inset, offsetY + inset, 
                self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
                Color(0, 0, 0, 60 * pressLerp))
        end
        
        SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)
        
        if self.hoverProgress > 0 then
            local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
            SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
                Color(255, 255, 255, glowAlpha), ScrH() / 64)
        end
        
        local font = "MM_ESC"
        if langtouse == "russian" or langtouse == "ukraine" or langtouse == "custom" then
            font = "MM_ESC"
        end
        
        local text = get_button_lang(but_data.name)
        if but_data.notfirsttime_name and not FIRSTTIME_MENU then 
            text = get_button_lang(but_data.notfirsttime_name) 
        end
        if donatelist.discount > 0 and but_data.name == "donate" then 
            text = text .. BREACH.TranslateString("l:menu_discount %") .. donatelist.discount .. ")" 
        end
        
        local textOffsetY = 0
        if self.pressProgress > 0 then
            textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
        end
        
        local textY = h/2 + textOffsetY
        draw.DrawText(text, font, w/2, textY / 2, 
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    button.DoClick = function(self)
        self.isPressed = true
        
        sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
                station:SetVolume(0.3)
                station:Play()
            end
        end)
        
        timer.Simple(0.15, function()
            if IsValid(self) then
                self.isPressed = false
                but_data.func()
            end
        end)
    end
    
    button.OnCursorEntered = function(self)
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
                station:SetVolume(0.15)
                station:Play()
            end
        end)
    end
    
    INTRO_PANEL.ButtonsList:AddPanel(button)
end
  

  INTRO_PANEL.ButtonsList:SetAlpha(0)
  INTRO_PANEL.ButtonsList:AlphaTo(255, 0.5, 0.1)

  local clr_black = color_black
  local ico = Material("nextoren/forge_logo_cumtent.png", "noclamp smooth")

  local Backgrounds = {}

  local function updatebackgrounds()
    --if !GetConVar("breach_config_mge_mode"):GetBool() then
      Backgrounds = {
        "rxsend/mainmenu/ntf_sniper.png",
        "rxsend/mainmenu/goc_commander.png",
        "rxsend/mainmenu/is_agent.png",
        "rxsend/mainmenu/scp.png",
        "rxsend/mainmenu/scp_096.png",
        "rxsend/mainmenu/scp_294.png",
        "rxsend/mainmenu/scp_303.png",
        "rxsend/mainmenu/scp_106.png",
        "rxsend/mainmenu/scp_items.png",
        "rxsend/mainmenu/uiu_soldier.png",
        "rxsend/mainmenu/uiu_inflitrator.png",
        "rxsend/mainmenu/dz_portal.png",
        "rxsend/mainmenu/uiu_agents.png",
      }

      for i, v in pairs(Backgrounds) do
          Backgrounds[i] = Material(v, "noclamp smooth")
      end

      table.Shuffle(Backgrounds)
    --else
    --  Backgrounds = {}
    --  for i = 1, 8 do
    --    table.insert(Backgrounds, Material("rxsend/hard_pics/hard_pic_"..i..".png", "noclamp smooth"))
    --  end
    --end
  end
  updatebackgrounds()

  local lerp = 0

  local curbg = math.random(1, #Backgrounds)
  local nextbg = curbg + 1
  if nextbg > #Backgrounds then nextbg = 1 end

  local function CreateBackgroundImage(firsttime)
    if !IsValid(INTRO_PANEL) then return end
    if IsValid(INTRO_PANEL.bg_img) then
      INTRO_PANEL.bg_img:MoveTo(25, 0, 1.5, 0, -1)
      INTRO_PANEL.bg_img:AlphaTo(0, 1.5, 0, function(_, self)
        self:Remove()
      end)
    end
    INTRO_PANEL.bg_img = vgui.Create("DImage", INTRO_PANEL)
    INTRO_PANEL.bg_img:SetSize(scrw, scrh)
    INTRO_PANEL.bg_img:SetMaterial(Backgrounds[curbg])
    INTRO_PANEL.bg_img:SetZPos(-255)

    if !firsttime then
      INTRO_PANEL.bg_img:SetPos(15,0)
      INTRO_PANEL.bg_img:MoveTo(0, 0, 1.5, 1.5, 0.5)
      INTRO_PANEL.bg_img:SetAlpha(0)
      INTRO_PANEL.bg_img:AlphaTo(255,1.5, 1.5)      
    end

  end

  local avatar = vgui.Create("AvatarImage", INTRO_PANEL)
  avatar:SetPlayer(LocalPlayer(), 64)
  avatar:SetSize(ScrH() / 20,ScrH() / 20)
	avatar:SetPos(ScrW() / 1.052, ScrH() / 50)
	avatar:SetPaintedManually(true)
    --avatar:SetPaintedManually(true)
	local hsiz = ScrH() / 9



  INTRO_PANEL.OverrideDraw = vgui.Create("DImage", INTRO_PANEL)
  INTRO_PANEL.OverrideDraw:SetSize(scrw, scrh)
  INTRO_PANEL.OverrideDraw.Paint = function(self, w, h)
    if LocalPlayer():IsPremium() then
      draw.RoundedBox(0, ScrW() / 1.29, ScrH() / 64, ScrW() / 4.8, ScrH() / 16, Color(245,176,26,25))
    else
      draw.RoundedBox(0, ScrW() / 1.29, ScrH() / 64, ScrW() / 4.8, ScrH() / 16, dark_clr)
    end
    SigmaYgliDraw(ScrW() / 1.29, ScrH() / 64, ScrW() / 4.8, ScrH() / 16, Color(255,255,255), ScrH() / 64)

    surface.SetDrawColor(114, 114, 114)
    surface.DrawOutlinedRect(ScrW() / 1.28, ScrH() / 21, ScrW() / 6, ScrH() / 64, 1)
    if LocalPlayer():IsPremium() then
      draw.RoundedBox(0, ScrW() / 1.28, ScrH() / 21, ScrW() / 6, ScrH() / 64, Color(245,176,26,50))
      draw.DrawText("Премиум статус активен", "MM_Exp", ScrW() / 1.155, ScrH() / 16,Color(189,145,0),TEXT_ALIGN_CENTER)
    end
    SigmaYgliDraw(ScrW() / 1.28, ScrH() / 21, ScrW() / 6, ScrH() / 64, Color(255,255,255), ScrH() / 64)

    draw.RoundedBox(0, ScrW() / 1.2775, ScrH() / 20.3, ScrW() / 6.08 * (LocalPlayer():GetNEXP() / LocalPlayer():RequiredEXP()), ScrH() / 90, Color(255,255,255,250))

    draw.DrawText(LocalPlayer():GetNLevel() + 1, "MM_Level", ScrW() / 1.055, ScrH() / 40,Color(255,255,255),TEXT_ALIGN_RIGHT)
    draw.DrawText(LocalPlayer():GetNLevel(), "MM_Level", ScrW() / 1.28, ScrH() / 40,Color(255,255,255),TEXT_ALIGN_LEFT)
    draw.DrawText("[ "..LocalPlayer():GetNEXP().." / "..LocalPlayer():RequiredEXP().."]", "MM_Exp", ScrW() / 1.155, ScrH() / 30,Color(255,255,255),TEXT_ALIGN_CENTER)

      render.ClearStencil()
      render.SetStencilEnable(true)
      render.SetStencilWriteMask(1)
      render.SetStencilTestMask(1)
      render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
      render.SetStencilPassOperation(STENCILOPERATION_ZERO)
      render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
      render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
      render.SetStencilReferenceValue(1)
      draw.NoTexture()
      surface.SetDrawColor(color_black)
      DrawCircle(ScrW() / 1.037, ScrH() / 22 , ScrH() / 20 / 2,ScrH() / 20 / 2)
      render.SetStencilFailOperation(STENCILOPERATION_ZERO)
      render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
      render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
      render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
      render.SetStencilReferenceValue(1)
      avatar:PaintManual()
      render.SetStencilEnable(false)
      render.ClearStencil()


    draw.RoundedBox(0, ScrW() / 64, ScrH() / 64, ScrW() / 4.8, ScrH() / 16, dark_clr)
    SigmaYgliDraw(ScrW() / 64, ScrH() / 64, ScrW() / 4.8, ScrH() / 16, Color(255,255,255), ScrH() / 64)
    draw.RoundedBox(0, ScrW() / 19, ScrH() / 18, ScrW() / 6, ScrH() / 256, color_white)

    surface.SetDrawColor(color_white)
    surface.SetMaterial(ico)
    surface.DrawTexturedRect(ScrW() / 64,ScrH()/64,ScrH() / 16,ScrH() / 16)
--
    draw.DrawText("Legacy Breach", "MM_BigName", ScrW() / 19, ScrH() / 60)

    --surface.SetMaterial(gifFrames[currentFrame])
    --surface.DrawTexturedRect(ScrW() / 2, ScrH() / 2, 100, 100)
    --draw.DrawText("build "..MenuTable.Current_Build, "BudgetLabel", w-5, h-20, color_white, TEXT_ALIGN_RIGHT)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(gradients)
    --surface.DrawTexturedRect(100, 80+offset_height, 305, 3)

    
    draw.DrawText("Created by NextOren/RXSend | Redone Legacy", "MM_SmallName", ScrW() / 19, ScrH() / 16)

    if weareprecaching then
       draw.RoundedBox(0, scrw * 0.44, scrh * 0.487, scrw * 0.12, scrh * 0.03, Color(0, 0, 0))
      draw.SimpleText(L"l:precaching_resources", "MM_Level", scrw * 0.5, scrh * 0.5, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
  end



  INTRO_PANEL.Paint = function(self, w, h)
    if (FIRSTTIME_MENU) then
        draw.RoundedBox(0, 0, 0, w, h, clr_black)
    else
        DrawBlurPanel(self)
    end
    
    if (input.IsKeyDown(KEY_ESCAPE) && INTRO_PANEL.OpenTime < RealTime() - .2 && !FIRSTTIME_MENU) then
        ShowMainMenu = CurTime() + .1
        gui.HideGameUI()
        INTRO_PANEL:SetVisible(false)
        gui.EnableScreenClicker(false)
        if mainmenumusic then
            mainmenumusic:Stop()
        end
        if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
        if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
        if IsValid(INTRO_PANEL.HTML_PANEL) then INTRO_PANEL.HTML_PANEL:Remove() end
        if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
        if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
    end
end
	local gU = Material("vgui/gradient_up")
	local gD = Material("vgui/gradient_down")
	local gR = Material("vgui/gradient-r")
	local gL = Material("vgui/gradient-l")
    --local MenuNews = vgui.Create("DPanel", INTRO_PANEL)
		--MenuNews:SetSize(ScrW() / 3, ScrH() / 3)
		--MenuNews:SetPos(ScrW() / 1.55, ScrH() / 12)
		--MenuNews.Paint = function(self)
		--	--surface.SetDrawColor( Color(255,255,255) )
		--	--MenuNews:DrawOutlinedRect( 0, 0, MenuNews:GetWide(), MenuNews:GetTall())
    --end
    --local image = vgui.Create("DWebImage", MenuNews)
    --image:Dock(FILL)
    --image:SetImageURL("https://cdn.discordapp.com/attachments/1098129871198240790/1431254793506263101/image.png?ex=68fcbf66&is=68fb6de6&hm=cefa632af9d3b503b1eb90da848172a4e9274cb6d97f348e18e9cb5a74d9d7fb&")
	local MenuDesc = vgui.Create("DPanel", INTRO_PANEL)
	MenuDesc:SetSize(ScrW() / 4.8, ScrH() / 1.3)
	MenuDesc:SetPos(ScrW() / 1.29, ScrH() / 10)
	MenuDesc.Paint = function(self,w,h)
    draw.RoundedBox(0, 0, 0, w, h, dark_clr)
		surface.SetDrawColor( 255, 255, 255, 255 )
	  surface.SetMaterial( Material( "nextoren/gui/fonv_6.jpg" ) )
	  surface.DrawTexturedRect( 0, 0, MenuDesc:GetWide(), MenuDesc:GetTall() / 4 )
    surface.SetMaterial(gU)
		surface.SetDrawColor(0,0,0)
		surface.DrawTexturedRect(0, 0, MenuDesc:GetWide(), MenuDesc:GetTall() / 4)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
		draw.DrawText("Ребаланс и коректировки",     "MM_Level", ScrW() / 128, ScrH()/8, COLOR_WHITE)
    draw.DrawText("Крупное обновление",     "MM_Exp", ScrW() / 128, ScrH()/7, COLOR_WHITE)
		--draw.DrawText("Переработка и возвращение ЦРБ и АР",     "LuctusScoreFontSmall", ScrW() / 128, ScrH()/3.45, COLOR_WHITE)
		--draw.DrawText("Ребаланс вооружений резистов и подобного", "LuctusScoreFontSmall", ScrW() / 128, ScrH()/3.3, COLOR_WHITE)
  end
  local updatelist = {
  "# Серверные изменения",
  "",
  "- Оптимизация кода",
  "",
  "# Изменение GUI",
  "",
  "- Изменение Главного меню",
  "- Переработка HUD",
  "- Переработка F2 меню",
  "- Переработка меню закупа ТГ",
  "- Добавлена менюшка инвентаря с перчатками",
  "(Теперь их можно выбирать)",
  "- Добавлены настройки Облаков, Блума, Размытия в движении",
  "",
  "# Геймплейные изменения",
  "- Глобальное изменение инвентаря",
  "- Можно хранить несколько предметов и оружий одного типа",
  "- Добавлены хоткеи на клевещи клавиатуры",
  "- Теперь SCP разделены на Мажоров и миноров",
  "(Мало онлайна = 1 Минорный SCP)",
  "(Средний онлайна = 1 Мажорный SCP)",
  "(Большой онлайна = 1 Мажорный SCP и 2 Минора)",
  "",
  "- Переработка и возвращение ЦРБ",
  "- Ребаланс ТГ",
  "",
  "- Изменения карты",
  }
  local updatelistpanel = vgui.Create("DScrollPanel", MenuDesc)
  local sbar = updatelistpanel:GetVBar()
  function sbar:Paint(w, h)
  end
  function sbar.btnUp:Paint(w, h)
  end
  function sbar.btnDown:Paint(w, h)
  end
  function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(0, 0, w-3, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(0, h/2, w-3, h/2)
  end
  INTRO_PANEL.updatelist = updatelistpanel
  INTRO_PANEL.updatelist:SetAlpha(0)
  INTRO_PANEL.updatelist:SetSize(MenuDesc:GetWide(),MenuDesc:GetTall() / 1.2 )
  INTRO_PANEL.updatelist:SetPos(ScrW() / 2048,ScrH() / 5.8)
  INTRO_PANEL.updatelist:AlphaTo(255, 1)
  INTRO_PANEL.updatelist.Paint = function(self, w, h)
    --draw.RoundedBox(0,0,0,w,h,dark_clr)
    --DrawBlurPanel(INTRO_PANEL.updatelist)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(grad2)
    --surface.DrawTexturedRect(0, 0, 3, h/2)
    --surface.DrawTexturedRect(w-3, 0, 3, h/2)
    --surface.SetMaterial(grad1)
    --surface.DrawTexturedRect(0, h/2, 3, h/2)
    --surface.DrawTexturedRect(w-3, h/2, 3, h/2)
    --INTRO_PANEL.updatelist:MakePopup()
  end

  for i = 1, #updatelist do
    local text = updatelist[i]
    local label = vgui.Create("DLabel", updatelistpanel)
    label:Dock(TOP)
    label:SetSize(0,20)
    label:SetFont("MogM_5")
    label:SetText("  "..text)
  end

  
  local DermaButton = vgui.Create( "DButton", MenuDesc ) // Create the button and parent it to the frame
  DermaButton:SetText( " " )					// Set the text on the button
  DermaButton:Dock(FILL)
  DermaButton:SetSize( MenuDesc:GetWide(), MenuDesc:GetTall() )					// Set the size
  DermaButton.DoClick = function()				// A custom function run when clicked ( note the . instead of : )
      surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
      gui.OpenURL("https://discord.gg/4KmXXWcZFp")
  end
  DermaButton.Paint = function(self,w,h)
  end

  --local DiscordButton = vgui.Create( "DButton", INTRO_PANEL )
  --DiscordButton:SetText( " " )
  --DiscordButton:SetPos(ScrW() / 1.06, ScrH() / 1.1)
  --DiscordButton:SetSize( ScrH() / 16, ScrH() / 16 )
  --DiscordButton.DoClick = function()
  --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
  --    gui.OpenURL("https://discord.gg/4KmXXWcZFp")
  --end
  --DiscordButton.Paint = function(self,w,h)
  --  surface.SetDrawColor(Color(255,255,255))
  --  surface.SetMaterial(Material("nextoren/gui/discord.png"))
  --  surface.DrawTexturedRect(0, 0, w, h)
  --end

  --local SteamButton = vgui.Create( "DButton", INTRO_PANEL )
  --SteamButton:SetText( " " )
  --SteamButton:SetPos(ScrW() / 1.11, ScrH() / 1.1)
  --SteamButton:SetSize( ScrH() / 16, ScrH() / 16 )
  --SteamButton.DoClick = function()
  --    surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
  --    gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3548244677")
  --end
  --SteamButton.Paint = function(self,w,h)
  --  surface.SetDrawColor(Color(255,255,255))
  --  surface.SetMaterial(Material("nextoren/gui/steam.png"))
  --  surface.DrawTexturedRect(0, 0, w, h)
  --end

  local button = vgui.Create("DButton", INTRO_PANEL)
  button:SetSize(ScrW() / 16, ScrH() / 32)
  button:SetPos(ScrW() / 1.258, ScrH() / 1.13)
  button:SetText("")
  
  button.hoverProgress = 0 
  button.hoverAnimSpeed = 8
  button.pressProgress = 0
  button.pressAnimSpeed = 15
  button.isPressed = false
  button.roundedCorners = 0
  
  button.baseWidth = ScrW() / 16
  button.baseHeight = ScrH() / 32
  button.currentWidth = button.baseWidth
  button.currentHeight = button.baseHeight
  button.currentY = 0
  
  button.easeInOutSine = function(t)
      return -(math.cos(math.pi * t) - 1) / 2
  end
  
  button.easeOutSine = function(t)
      return math.sin((t * math.pi) / 2)
  end
  
  button.easeInOutCubic = function(t)
      if t < 0.5 then
          return 4 * t * t * t
      else
          return 1 - math.pow(-2 * t + 2, 3) / 2
      end
  end
  
  button.Think = function(self)
      if self:IsHovered() then
          self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
      else
          self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
      end
      
      if self.isPressed then
          self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
      else
          self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
      end
      
      local hoverEased = self.easeOutSine(self.hoverProgress)
      local pressEased = self.easeInOutSine(self.pressProgress)
      
      local hoverScale = Lerp(hoverEased, 1.0, 0.92)
      local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
      
      local pressScale = Lerp(pressEased, 1.0, 0.88)
      local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
      
      local finalScale
      local finalOffsetY
      
      if self.pressProgress > 0 then
          finalScale = Lerp(pressEased, hoverScale, pressScale)
          finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
      else
          finalScale = hoverScale
          finalOffsetY = hoverOffsetY
      end
      
      self.currentWidth = self.baseWidth * finalScale
      self.currentHeight = self.baseHeight * finalScale
      self.currentY = finalOffsetY
  end
  
  button.Paint = function(self, w, h)
      local offsetX = (w - self.currentWidth) / 2
      local offsetY = self.currentY
      
      draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
          self.currentWidth, self.currentHeight, dark_clr)
      
      if self.hoverProgress > 0 then
          local inset = 2 * self.easeOutSine(self.hoverProgress)
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 30))
      end
      
      if self.pressProgress > 0 then
          local pressLerp = self.easeInOutSine(self.pressProgress)
          local inset = 4 * pressLerp
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 60 * pressLerp))
      end
      
      SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

      surface.SetDrawColor(Color(255,255,255))
      surface.SetMaterial(Material("nextoren/gui/hands.png"))
      surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
      
      if self.hoverProgress > 0 then
          local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
          SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
              Color(255, 255, 255, glowAlpha), ScrH() / 64)
      end
      
      local font = "MM_Exp"
      
      text = "Перчатки"
      
      local textOffsetY = 0
      if self.pressProgress > 0 then
          textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
      end
      
      local textY = h/2 + textOffsetY
      draw.DrawText(text, font, w/1.1, textY / 2, 
          Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  
  button.DoClick = function(self)
      self.isPressed = true
      
      sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.3)
              station:Play()
          end
      end)
      
      timer.Simple(0.15, function()
          if IsValid(self) then
              self.isPressed = false
              OpenHandsListInMenu()
          end
      end)
  end
  
  button.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
          end
      end)
  end

  local button = vgui.Create("DButton", INTRO_PANEL)
  button:SetSize(ScrW() / 16, ScrH() / 32)
  button:SetPos(ScrW() / 1.165, ScrH() / 1.13)
  button:SetText("")
  
  button.hoverProgress = 0 
  button.hoverAnimSpeed = 8
  button.pressProgress = 0
  button.pressAnimSpeed = 15
  button.isPressed = false
  button.roundedCorners = 0
  
  button.baseWidth = ScrW() / 16
  button.baseHeight = ScrH() / 32
  button.currentWidth = button.baseWidth
  button.currentHeight = button.baseHeight
  button.currentY = 0
  
  button.easeInOutSine = function(t)
      return -(math.cos(math.pi * t) - 1) / 2
  end
  
  button.easeOutSine = function(t)
      return math.sin((t * math.pi) / 2)
  end
  
  button.easeInOutCubic = function(t)
      if t < 0.5 then
          return 4 * t * t * t
      else
          return 1 - math.pow(-2 * t + 2, 3) / 2
      end
  end
  
  button.Think = function(self)
      if self:IsHovered() then
          self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
      else
          self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
      end
      
      if self.isPressed then
          self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
      else
          self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
      end
      
      local hoverEased = self.easeOutSine(self.hoverProgress)
      local pressEased = self.easeInOutSine(self.pressProgress)
      
      local hoverScale = Lerp(hoverEased, 1.0, 0.92)
      local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
      
      local pressScale = Lerp(pressEased, 1.0, 0.88)
      local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
      
      local finalScale
      local finalOffsetY
      
      if self.pressProgress > 0 then
          finalScale = Lerp(pressEased, hoverScale, pressScale)
          finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
      else
          finalScale = hoverScale
          finalOffsetY = hoverOffsetY
      end
      
      self.currentWidth = self.baseWidth * finalScale
      self.currentHeight = self.baseHeight * finalScale
      self.currentY = finalOffsetY
  end
  
  button.Paint = function(self, w, h)
      local offsetX = (w - self.currentWidth) / 2
      local offsetY = self.currentY
      
      draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
          self.currentWidth, self.currentHeight, dark_clr)
      
      if self.hoverProgress > 0 then
          local inset = 2 * self.easeOutSine(self.hoverProgress)
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 30))
      end
      
      if self.pressProgress > 0 then
          local pressLerp = self.easeInOutSine(self.pressProgress)
          local inset = 4 * pressLerp
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 60 * pressLerp))
      end
      
      SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

      surface.SetDrawColor(Color(255,255,255))
      surface.SetMaterial(Material("nextoren/gui/dead.png"))
      surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
      
      if self.hoverProgress > 0 then
          local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
          SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
              Color(255, 255, 255, glowAlpha), ScrH() / 64)
      end
      
      local font = "MM_Exp"
      
      text = "Сдаться"
      
      local textOffsetY = 0
      if self.pressProgress > 0 then
          textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
      end
      
      local textY = h/2 + textOffsetY
      draw.DrawText(text, font, w/1.1, textY / 2, 
          Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  
  button.DoClick = function(self)
      self.isPressed = true
      
      sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.3)
              station:Play()
          end
      end)
      
      timer.Simple(0.15, function()
          if IsValid(self) then
              self.isPressed = false
              if ( !FIRSTTIME_MENU ) then
              surface.PlaySound( "nextoren/gui/main_menu/confirm.wav" )
              INTRO_PANEL:SetVisible( false )
              if COLOR_PANEL_SETTINGS then COLOR_PANEL_SETTINGS:Remove() end
              if INTRO_PANEL.settings_frame then INTRO_PANEL.settings_frame:Remove() end
              if INTRO_PANEL.credits then INTRO_PANEL.credits:Remove() end
              if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
              gui.EnableScreenClicker( false )
              if mainmenumusic then
                mainmenumusic:Stop()
              end
              ShowMainMenu = false
              net.Start("Breach:Kill")
              net.SendToServer()
              surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
              end
          end
      end)
  end
  
  button.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
          end
      end)
  end

  local button = vgui.Create("DButton", INTRO_PANEL)
  button:SetSize(ScrW() / 16, ScrH() / 32)
  button:SetPos(ScrW() / 1.085, ScrH() / 1.13)
  button:SetText("")
  
  button.hoverProgress = 0 
  button.hoverAnimSpeed = 8
  button.pressProgress = 0
  button.pressAnimSpeed = 15
  button.isPressed = false
  button.roundedCorners = 0
  
  button.baseWidth = ScrW() / 16
  button.baseHeight = ScrH() / 32
  button.currentWidth = button.baseWidth
  button.currentHeight = button.baseHeight
  button.currentY = 0
  
  button.easeInOutSine = function(t)
      return -(math.cos(math.pi * t) - 1) / 2
  end
  
  button.easeOutSine = function(t)
      return math.sin((t * math.pi) / 2)
  end
  
  button.easeInOutCubic = function(t)
      if t < 0.5 then
          return 4 * t * t * t
      else
          return 1 - math.pow(-2 * t + 2, 3) / 2
      end
  end
  
  button.Think = function(self)
      if self:IsHovered() then
          self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
      else
          self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
      end
      
      if self.isPressed then
          self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
      else
          self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
      end
      
      local hoverEased = self.easeOutSine(self.hoverProgress)
      local pressEased = self.easeInOutSine(self.pressProgress)
      
      local hoverScale = Lerp(hoverEased, 1.0, 0.92)
      local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
      
      local pressScale = Lerp(pressEased, 1.0, 0.88)
      local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
      
      local finalScale
      local finalOffsetY
      
      if self.pressProgress > 0 then
          finalScale = Lerp(pressEased, hoverScale, pressScale)
          finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
      else
          finalScale = hoverScale
          finalOffsetY = hoverOffsetY
      end
      
      self.currentWidth = self.baseWidth * finalScale
      self.currentHeight = self.baseHeight * finalScale
      self.currentY = finalOffsetY
  end
  
  button.Paint = function(self, w, h)
      local offsetX = (w - self.currentWidth) / 2
      local offsetY = self.currentY
      
      draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
          self.currentWidth, self.currentHeight, dark_clr)
      
      if self.hoverProgress > 0 then
          local inset = 2 * self.easeOutSine(self.hoverProgress)
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 30))
      end
      
      if self.pressProgress > 0 then
          local pressLerp = self.easeInOutSine(self.pressProgress)
          local inset = 4 * pressLerp
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 60 * pressLerp))
      end
      
      SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

      surface.SetDrawColor(Color(255,255,255))
      surface.SetMaterial(Material("nextoren/gui/discord.png"))
      surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
      
      if self.hoverProgress > 0 then
          local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
          SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
              Color(255, 255, 255, glowAlpha), ScrH() / 64)
      end
      
      local font = "MM_Exp"
      
      text = "Дискорд"
      
      local textOffsetY = 0
      if self.pressProgress > 0 then
          textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
      end
      
      local textY = h/2 + textOffsetY
      draw.DrawText(text, font, w/1.1, textY / 2, 
          Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  
  button.DoClick = function(self)
      self.isPressed = true
      
      sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.3)
              station:Play()
          end
      end)
      
      timer.Simple(0.15, function()
          if IsValid(self) then
              self.isPressed = false
              surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
              --gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3548244677")
              gui.OpenURL("https://discord.gg/4KmXXWcZFp")
          end
      end)
  end
  
  button.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
          end
      end)
  end

  local button = vgui.Create("DButton", INTRO_PANEL)
  button:SetSize(ScrW() / 16, ScrH() / 32)
  button:SetPos(ScrW() / 1.085, ScrH() / 1.09)
  button:SetText("")
  
  button.hoverProgress = 0 
  button.hoverAnimSpeed = 8
  button.pressProgress = 0
  button.pressAnimSpeed = 15
  button.isPressed = false
  button.roundedCorners = 0
  
  button.baseWidth = ScrW() / 16
  button.baseHeight = ScrH() / 32
  button.currentWidth = button.baseWidth
  button.currentHeight = button.baseHeight
  button.currentY = 0
  
  button.easeInOutSine = function(t)
      return -(math.cos(math.pi * t) - 1) / 2
  end
  
  button.easeOutSine = function(t)
      return math.sin((t * math.pi) / 2)
  end
  
  button.easeInOutCubic = function(t)
      if t < 0.5 then
          return 4 * t * t * t
      else
          return 1 - math.pow(-2 * t + 2, 3) / 2
      end
  end
  
  button.Think = function(self)
      if self:IsHovered() then
          self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
      else
          self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
      end
      
      if self.isPressed then
          self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
      else
          self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
      end
      
      local hoverEased = self.easeOutSine(self.hoverProgress)
      local pressEased = self.easeInOutSine(self.pressProgress)
      
      local hoverScale = Lerp(hoverEased, 1.0, 0.92)
      local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
      
      local pressScale = Lerp(pressEased, 1.0, 0.88)
      local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
      
      local finalScale
      local finalOffsetY
      
      if self.pressProgress > 0 then
          finalScale = Lerp(pressEased, hoverScale, pressScale)
          finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
      else
          finalScale = hoverScale
          finalOffsetY = hoverOffsetY
      end
      
      self.currentWidth = self.baseWidth * finalScale
      self.currentHeight = self.baseHeight * finalScale
      self.currentY = finalOffsetY
  end
  
  button.Paint = function(self, w, h)
      local offsetX = (w - self.currentWidth) / 2
      local offsetY = self.currentY
      
      draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
          self.currentWidth, self.currentHeight, dark_clr)
      
      if self.hoverProgress > 0 then
          local inset = 2 * self.easeOutSine(self.hoverProgress)
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 30))
      end
      
      if self.pressProgress > 0 then
          local pressLerp = self.easeInOutSine(self.pressProgress)
          local inset = 4 * pressLerp
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 60 * pressLerp))
      end
      
      SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

      surface.SetDrawColor(Color(255,255,255))
      surface.SetMaterial(Material("nextoren/gui/steam.png"))
      surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
      
      if self.hoverProgress > 0 then
          local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
          SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
              Color(255, 255, 255, glowAlpha), ScrH() / 64)
      end
      
      local font = "MM_Exp"
      
      text = "Контент"
      
      local textOffsetY = 0
      if self.pressProgress > 0 then
          textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
      end
      
      local textY = h/2 + textOffsetY
      draw.DrawText(text, font, w/1.1, textY / 2, 
          Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  
  button.DoClick = function(self)
      self.isPressed = true
      
      sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.3)
              station:Play()
          end
      end)
      
      timer.Simple(0.15, function()
          if IsValid(self) then
              self.isPressed = false
              surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
              --gui.OpenURL("https://discord.gg/4KmXXWcZFp")
              gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3548244677")
          end
      end)
  end
  
  button.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
          end
      end)
  end

  local button = vgui.Create("DButton", INTRO_PANEL)
  button:SetSize(ScrW() / 16, ScrH() / 32)
  button:SetPos(ScrW() / 1.085, ScrH() / 1.053)
  button:SetText("")
  
  button.hoverProgress = 0 
  button.hoverAnimSpeed = 8
  button.pressProgress = 0
  button.pressAnimSpeed = 15
  button.isPressed = false
  button.roundedCorners = 0
  
  button.baseWidth = ScrW() / 16
  button.baseHeight = ScrH() / 32
  button.currentWidth = button.baseWidth
  button.currentHeight = button.baseHeight
  button.currentY = 0
  
  button.easeInOutSine = function(t)
      return -(math.cos(math.pi * t) - 1) / 2
  end
  
  button.easeOutSine = function(t)
      return math.sin((t * math.pi) / 2)
  end
  
  button.easeInOutCubic = function(t)
      if t < 0.5 then
          return 4 * t * t * t
      else
          return 1 - math.pow(-2 * t + 2, 3) / 2
      end
  end
  
  button.Think = function(self)
      if self:IsHovered() then
          self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
      else
          self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
      end
      
      if self.isPressed then
          self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
      else
          self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
      end
      
      local hoverEased = self.easeOutSine(self.hoverProgress)
      local pressEased = self.easeInOutSine(self.pressProgress)
      
      local hoverScale = Lerp(hoverEased, 1.0, 0.92)
      local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
      
      local pressScale = Lerp(pressEased, 1.0, 0.88)
      local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
      
      local finalScale
      local finalOffsetY
      
      if self.pressProgress > 0 then
          finalScale = Lerp(pressEased, hoverScale, pressScale)
          finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
      else
          finalScale = hoverScale
          finalOffsetY = hoverOffsetY
      end
      
      self.currentWidth = self.baseWidth * finalScale
      self.currentHeight = self.baseHeight * finalScale
      self.currentY = finalOffsetY
  end
  
  button.Paint = function(self, w, h)
      local offsetX = (w - self.currentWidth) / 2
      local offsetY = self.currentY
      
      draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
          self.currentWidth, self.currentHeight, dark_clr)
      
      if self.hoverProgress > 0 then
          local inset = 2 * self.easeOutSine(self.hoverProgress)
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 30))
      end
      
      if self.pressProgress > 0 then
          local pressLerp = self.easeInOutSine(self.pressProgress)
          local inset = 4 * pressLerp
          draw.RoundedBox(self.roundedCorners, 
              offsetX + inset, offsetY + inset, 
              self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
              Color(0, 0, 0, 60 * pressLerp))
      end
      
      SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

      surface.SetDrawColor(Color(255,0,0))
      surface.SetMaterial(Material("nextoren/gui/out.png"))
      surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
      
      if self.hoverProgress > 0 then
          local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
          SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
              Color(255, 0, 0, glowAlpha), ScrH() / 64)
      end
      
      local font = "MM_Exp"
      
      text = "Выйти"
      
      local textOffsetY = 0
      if self.pressProgress > 0 then
          textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
      end
      
      local textY = h/2 + textOffsetY
      draw.DrawText(text, font, w/1.1, textY / 2, 
          Color(255, 0, 0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  end
  
  button.DoClick = function(self)
      self.isPressed = true
      
      sound.PlayFile("sound/nextoren/gui/main_menu/button_click.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.3)
              station:Play()
          end
      end)
      
      timer.Simple(0.15, function()
          if IsValid(self) then
              self.isPressed = false
              surface.PlaySound( "nextoren/gui/main_menu/main_menu_select_1.wav" )
              LocalPlayer():ConCommand("disconnect")
          end
      end)
  end
  
  button.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
          end
      end)
  end

  local Loading = vgui.Create("DPanel", INTRO_PANEL)
  Loading:SetSize(ScrW(),ScrH())
  Loading:Center()
  Loading.Paint = function(self,w,h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0))
      surface.SetDrawColor(color_white)
    surface.SetMaterial(ico)
    surface.DrawTexturedRect(ScrW() / 2.5,ScrH()/2.5,ScrH() / 4,ScrH() / 4)
--
    --draw.DrawText("Legacy Breach", "MM_BigName", ScrW() / 2.55,ScrH()/1.5)
    --DrawBlurPanel(self)
    --draw.DrawText(text, "MM_Level", w/2, 2, color_white, TEXT_ALIGN_CENTER)
    --surface.SetDrawColor(color_white)
    --surface.SetMaterial(gradient)
    --surface.DrawTexturedRect(0,0,w/2,1)
    --surface.DrawTexturedRect(0,h-1,w/2,1)
    --surface.SetMaterial(gradient2)
    --surface.DrawTexturedRect(w/2,0,w/2,1)
    --surface.DrawTexturedRect(w/2,h-1,w/2,1)
    --SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    --surface.DrawOutlinedRect(0,0,w,h,1)
    --MAIN_MENU_DERMA_QUERY:MakePopup()
  end
  timer.Simple(7, function()
    Loading:Remove()
  end)

end

---- меню перчей
local gU = Material("vgui/gradient_up")
function OpenHandsListInMenu()
	if IsValid(INTRO_PANEL.Hands) then INTRO_PANEL.Hands:Remove() return end
	INTRO_PANEL.Hands = vgui.Create("DPanel", INTRO_PANEL)
	INTRO_PANEL.Hands:SetSize(ScrW() / 3, ScrH() / 1.2)
	INTRO_PANEL.Hands:SetPos(ScrW() / 2.41, ScrH() / 10)
	INTRO_PANEL.Hands.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, dark_clr)
		DrawBlurPanel(self)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255), ScrH() / 64)
		return true
	end

	local HandsList = vgui.Create("DScrollPanel", INTRO_PANEL.Hands)
	HandsList.Paint = function(self, w, h) end
	HandsList:Dock(FILL)

	local handslist = {
		["prem"] = {
			id = "prem",
			name = "Премиальные мотоциклетные перчатки",
			desc = "Премиум статус дарует вам аренду этих перчаток, берегите их",
			model = "models/shakytest/prem",
		},
		["boykisser"] = {
			id = "boykisser",
			name = "Милейшие перчатки с бойкиссером",
			desc = "You like kissing boys, don't you?",
			model = "models/shakytest/boykisser",
			glow = true,
		},
		["mge"] = {
			id = "mge",
			name = "Крутейшие МГЕ перчатки",
			desc = "Ты реально МГЕ браток так держать",
			model = "models/shakytest/mge",
		},
		["donate1"] = {
			id = "donate1",
			name = "Перчатки с кривовырезанной аниме девкой",
			desc = "Это ужас какой то",
			model = "models/shakytest/donate_gloves_1",
		},
		["pyz"] = {
			id = "pyz",
			name = "Перчатки Пузырика",
			desc = "Мяу мяу больше ничего сказать не могу",
			model = "models/shakytest/pyzirik",
		},
		["fisher"] = {
			id = "fisher",
			name = "Перчатки Черта Фишера",
			desc = "У тебя скоро отожмут сервер",
			model = "models/shakytest/fisher",
		},
		["xmas"] = {
			id = "xmas",
			name = "Новогодние перчатки",
			desc = "Перчатки за спасения нового года",
			model = "models/shakytest/ny",
		},
		["antifurry"] = {
			id = "antifurry",
			name = "Анти-Фурри Перчатки",
			desc = "Ненавижу фурей готов прикончить каждого",
			model = "models/shakytest/antifurry",
		},
	}

	local myhandslist = {}

	if LEFACY_GLOVES_BOY[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["boykisser"])
		table.insert(myhandslist, copytable)
	end

	if LocalPlayer():IsPremium() then
		local copytable = table.Copy(handslist["prem"])
		table.insert(myhandslist, copytable)
	end

	if LEFACY_GLOVES_MGE[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["mge"])
		table.insert(myhandslist, copytable)
	end

	if LEFACY_GLOVES_d_1[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["donate1"])
		table.insert(myhandslist, copytable)
	end

	if LEFACY_GLOVES_pyz[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["pyz"])
		table.insert(myhandslist, copytable)
	end

	if LEFACY_GLOVES_fisher[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["fisher"])
		table.insert(myhandslist, copytable)
	end

	if tonumber(LocalPlayer():GetNWInt("gloves_xmas")) == 1 then
		local copytable = table.Copy(handslist["xmas"])
		table.insert(myhandslist, copytable)
	end

	if tonumber(LocalPlayer():GetNWInt("gloves_antifurry")) == 1 or LEFACY_GLOVES_ANTIFURRY[LocalPlayer():SteamID64()] then
		local copytable = table.Copy(handslist["antifurry"])
		table.insert(myhandslist, copytable)
	end

	local sbar = HandsList:GetVBar()
	function sbar:Paint(w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 0))
	end
	function sbar.btnGrip:Paint(w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255))
	end
	function sbar.btnUp:Paint(w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 10))
		DrawBlurPanel(self)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255, 255), ScrH() / 64)
	end
	function sbar.btnDown:Paint(w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 10))
		DrawBlurPanel(self)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255, 255), ScrH() / 64)
	end

	for i = 1, #myhandslist do
		local tabl = myhandslist[i]
		local panel = HandsList:Add("DPanel")
		panel:SetSize(ScrW() * 260 / 1920, ScrH() * 300 / 1080)
		panel:Dock(TOP)

		local CharPanel = vgui.Create("DModelPanel", panel)
		local char = CharPanel
		local ang = Angle(80, -50, 90)

		function char:LayoutEntity(ent)
			ent:SetAngles(ang)
			char:SetFOV(80)
			return
		end

		function char:RunAnimation(ent) end

		CharPanel:SetSize(ScrW() / 5, ScrW() / 5)
		CharPanel:SetPos(ScrW() / 27, -ScrH() / 36)

		char:SetModel("models/imperator/hands/primer_hands.mdl")
		char:SetDirectionalLight(BOX_TOP, Color(0, 0, 0))
		char:SetDirectionalLight(BOX_FRONT, Color(0, 0, 0))
		char:SetDirectionalLight(BOX_RIGHT, Color(160, 66, 66))
		char:SetDirectionalLight(BOX_LEFT, Color(0, 0, 0))
		char.Entity:SetSubMaterial(0, tabl.model)

		if table.IsEmpty(char.Entity:LookupBonemerges()) then
			char:SetDirectionalLight(BOX_TOP, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_FRONT, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_RIGHT, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_LEFT, Color(46, 28, 28))
		end

		CharPanel.PaintOver = function(self, w, h)
		end

		char:SetCamPos(Vector(0, 0, -10))

		panel.PaintOver = function(self, w, h)
			SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255), ScrH() / 64)
		end

		panel.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, dark_clr)
		end

		panel.PaintOver = function(self, w, h)
			surface.SetMaterial(gU)
			if GetConVar("breach_config_prem_gloves"):GetString() == tabl.id then
				surface.SetDrawColor(26, 36, 28)
			else
				surface.SetDrawColor(0, 0, 0)
			end
			surface.DrawTexturedRect(0, h / 2, w, h / 2)
			draw.DrawText(tabl.name, "MogM_10", w / 64, h / 1.25, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.DrawText(tabl.desc, "MogM_6", w / 64, h / 1.1, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if tabl.glow then
				draw.DrawText("Светятся", "MogM_6", w / 64, h / 1.34, Color(255, 179, 39), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		local btnSave = vgui.Create("DButton", panel)
		btnSave:SetSize(ScrW() * 130 / 1920, ScrH() * 30 / 1080)
		local x = panel:GetWide() * 1.5 - btnSave:GetWide() - ScrW() * 10 / 1920
		local y = panel:GetTall() * 0.692  -- 207.7/300
		btnSave:SetPos(x, y)
		btnSave:SetText("")

		btnSave.hoverProgress = 0
		btnSave.hoverAnimSpeed = 8
		btnSave.pressProgress = 0
		btnSave.pressAnimSpeed = 15
		btnSave.isPressed = false
		btnSave.roundedCorners = 0

		-- Базовые размеры теперь тоже масштабируются
		btnSave.baseWidth = btnSave:GetWide()
		btnSave.baseHeight = btnSave:GetTall()
		btnSave.currentWidth = btnSave.baseWidth
		btnSave.currentHeight = btnSave.baseHeight
		btnSave.currentY = 0

		btnSave.easeInOutSine = function(t)
			return -(math.cos(math.pi * t) - 1) / 2
		end

		btnSave.easeOutSine = function(t)
			return math.sin((t * math.pi) / 2)
		end

		btnSave.easeInOutCubic = function(t)
			if t < 0.5 then
				return 4 * t * t * t
			else
				return 1 - math.pow(-2 * t + 2, 3) / 2
			end
		end

		btnSave.Think = function(self)
			if self:IsHovered() then
				self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
			else
				self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
			end

			if self.isPressed then
				self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
			else
				self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
			end

			local hoverEased = self.easeOutSine(self.hoverProgress)
			local pressEased = self.easeInOutSine(self.pressProgress)

			local hoverScale = Lerp(hoverEased, 1.0, 0.92)
			local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)

			local pressScale = Lerp(pressEased, 1.0, 0.88)
			local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)

			local finalScale, finalOffsetY
			if self.pressProgress > 0 then
				finalScale = Lerp(pressEased, hoverScale, pressScale)
				finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
			else
				finalScale = hoverScale
				finalOffsetY = hoverOffsetY
			end

			self.currentWidth = self.baseWidth * finalScale
			self.currentHeight = self.baseHeight * finalScale
			self.currentY = finalOffsetY
		end

		btnSave.Paint = function(self, w, h)
			local offsetX = (w - self.currentWidth) / 2
			local offsetY = self.currentY

			draw.RoundedBox(self.roundedCorners, offsetX, offsetY,
				self.currentWidth, self.currentHeight, Color(0, 0, 0, 50))

			if self.hoverProgress > 0 then
				local inset = 2 * self.easeOutSine(self.hoverProgress)
				draw.RoundedBox(self.roundedCorners,
					offsetX + inset, offsetY + inset,
					self.currentWidth - inset * 2, self.currentHeight - inset * 2,
					Color(0, 0, 0, 30))
			end

			if self.pressProgress > 0 then
				local pressLerp = self.easeInOutSine(self.pressProgress)
				local inset = 4 * pressLerp
				draw.RoundedBox(self.roundedCorners,
					offsetX + inset, offsetY + inset,
					self.currentWidth - inset * 2, self.currentHeight - inset * 2,
					Color(0, 0, 0, 60 * pressLerp))
			end

			SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255, 255, 255), ScrH() / 64)

			if self.hoverProgress > 0 then
				local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
				SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2,
					Color(255, 255, 255, glowAlpha), ScrH() / 64)
			end

			local font = "MM_Exp"
			local text = "Использовать"
			local textOffsetY = 0
			if self.pressProgress > 0 then
				textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
			end

			local textX = offsetX + self.currentWidth * 0.5
			local textY = offsetY + self.currentHeight / 4 + textOffsetY
			if GetConVar("breach_config_prem_gloves"):GetString() == tabl.id then
				draw.DrawText("Снять", font, textX, textY, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.DrawText("Использовать", font, textX, textY, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		btnSave.DoClick = function(self)
			self.isPressed = true
			timer.Simple(0.15, function()
				if IsValid(self) then
					self.isPressed = false
					GetConVar("breach_config_prem_gloves"):SetString(tabl.id)
					if IsValid(frame) then frame:Close() end
				end
			end)
		end

		btnSave.DoRightClick = function(self)
			self.isPressed = true
			timer.Simple(0.15, function()
				if IsValid(self) then
					self.isPressed = false
					GetConVar("breach_config_prem_gloves"):SetString("Нэма")
					if IsValid(frame) then frame:Close() end
				end
			end)
		end

		btnSave.OnCursorEntered = function(self)
			sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
				if IsValid(station) then
					station:SetVolume(0.15)
					station:Play()
				end
			end)
		end
	end
end

--[[
do

  local client = LocalPlayer()

  if ( !( client.GetActive && client:GetActive() ) && !IsValid( INTRO_PANEL ) ) then

    timer.Create( "StartMainMenu", 0, 0, function()

      local client = LocalPlayer()

      if ( client && client:IsValid() ) then

        --StartBreach( true )
        timer.Remove( "StartMainMenu" )

      end

    end )

  end

end
--]]

function send_prefix_data()

  local data = util.JSONToTable(file.Read("breach_prefix_settings.txt", "DATA"))

  net.Start("SendPrefixData")
  net.WriteString(data.prefix)
  net.WriteBool(data.enabled)
  net.WriteString(data.color)
  net.WriteBool(data.rainbow)
  net.SendToServer()

end

hook.Add("InitPostEntity", "StartBreachIntro", function()
  StartBreach(true)
  if !file.Exists("breach_prefix_settings.txt", "DATA") then
    file.Write("breach_prefix_settings.txt", util.TableToJSON({
      enabled = false,
      prefix = "my prefix",
      color = "255,255,255",
      rainbow = false,
    }, true))
  end
  send_prefix_data()
end)

concommand.Add("send_prefix_data", send_prefix_data)

--breach config
CreateConVar("breach_config_cw_viewmodel_fov", 70, FCVAR_ARCHIVE, "Change CW 2.0 weapon viewmodel FOV", 50, 100)
CreateConVar("breach_config_cw_viewmodel_offset_z", 0, FCVAR_ARCHIVE, "Change CW 2.0 weapon viewmodel FOV", 0, 30)
CreateConVar("breach_config_announcer_volume", GetConVar("volume"):GetFloat() * 100, FCVAR_ARCHIVE, "Change announcer's volume", 0, 100)

CreateConVar("breach_config_language", GetConVar("cvar_br_language"):GetString() or "english", FCVAR_ARCHIVE, "Change gamemode language")
CreateConVar("breach_config_name_color", "255,255,255", FCVAR_ARCHIVE, "Change your nick color in chat. Example: 150,150,150. Premium or higher only")
CreateConVar("breach_config_mge_mode", 0, FCVAR_ARCHIVE, "MGE MODE", 0, 1)

CreateConVar("breach_config_hair_color", "255,255,255", FCVAR_ARCHIVE, "Change your nick color in chat. Example: 150,150,150. Premium or higher only")


CreateConVar("breach_config_overall_music_volume", 100, FCVAR_ARCHIVE, "Change music volume", 0, 200)

CreateConVar("breach_config_music_ambient_volume", 25, FCVAR_ARCHIVE, "Change music volume", 0, 100)
CreateConVar("breach_config_music_spawn_volume", 100, FCVAR_ARCHIVE, "Change music volume", 0, 100)
CreateConVar("breach_config_music_panic_volume", 100, FCVAR_ARCHIVE, "Change music volume", 0, 100)
CreateConVar("breach_config_music_misc_volume", 100, FCVAR_ARCHIVE, "Change music volume", 0, 100)


CreateConVar("breach_config_event_mode", 0, FCVAR_NONE, "Completely disables HUD. Can be buggy", 0, 1)
CreateConVar("breach_config_screenshot_mode", 0, FCVAR_NONE, "Completely disables HUD. Can be buggy", 0, 1)
CreateConVar("breach_config_blur", 1, FCVAR_NONE, "Blur or not", 0, 1)
CreateConVar("breach_config_snow", 0, FCVAR_NONE, "Snow or not", 0, 1)
CreateConVar("breach_config_screen_effects", 1, FCVAR_ARCHIVE, "Enables bloom and toytown", 0, 1)
CreateConVar("breach_config_filter_textures", 1, FCVAR_ARCHIVE, "Disabling this will decrease texture quality. Alias: mat_filtertextures", 0, 1)
CreateConVar("breach_config_filter_lightmaps", 1, FCVAR_ARCHIVE, "Disabling this will decrease lightmap(shadows) quality. Alias: mat_filterlightmaps", 0, 1)
CreateConVar("breach_config_display_premium_icon", 1, FCVAR_ARCHIVE, "Disabling display on scoreboard/chat/voice", 0, 1)
CreateConVar("breach_config_spawn_female_only", 0, FCVAR_ARCHIVE, "Spawn only as female characters", 0, 1)
CreateConVar("breach_config_prem_gloves", "Нэма", FCVAR_ARCHIVE, "Type of hands", 0, 1)
--CreateConVar("breach_config_xmas_gloves", 1, FCVAR_ARCHIVE, "Spawn only as female characters", 0, 1)
CreateConVar("breach_config_spawn_male_only", 0, FCVAR_ARCHIVE, "Spawn only as male characters", 0, 1)
CreateConVar("breach_config_no_role_description", 0, FCVAR_ARCHIVE, "Disables role description", 0, 1)
CreateConVar("breach_config_scp_red_screen", 1, FCVAR_ARCHIVE, "Enables the red screen for SCP", 0, 1)
CreateConVar("breach_config_spawn_support", 1, FCVAR_ARCHIVE, "Spawn as support", 0, 1)
CreateConVar("breach_config_hud_style", 0, FCVAR_ARCHIVE, "Changes your HUD style", 0, 1)
CreateConVar("breach_config_contrast", 0, FCVAR_ARCHIVE, "contrast screen", 0, 1)
--menu_screen_contrast
--CreateConVar("breach_config_holsters", 1, FCVAR_ARCHIVE, "Very resource intensive, not recommended", 0, 1)
CreateConVar("breach_config_filter_yellow", 0, FCVAR_ARCHIVE, "Patrolling the Site-19 makes you wish for a nuclear winter.", 0, 1)
CreateConVar("breach_config_filter_blue", 0, FCVAR_ARCHIVE, "Enables blue color filter", 0, 1)
CreateConVar("breach_config_filter_outside", 0, FCVAR_ARCHIVE, "Enables color filter outside", 0, 1)
CreateConVar("breach_config_filter_intensity", 0, FCVAR_ARCHIVE, "Changes intensity of color filter", 1, 10)
CreateConVar("breach_config_hide_title", 0, FCVAR_ARCHIVE, "Disable bottom title", 0, 1)
CreateConVar("breach_config_sexual_chemist", 1, FCVAR_ARCHIVE, "Sexy Chemist", 0, 1)
CreateConVar("breach_config_disable_voice_spec", 0, FCVAR_NONE, "You won't hear other spectators as a spectator", 0, 1)
CreateConVar("breach_config_disable_voice_alive", 0, FCVAR_NONE, "You won't hear alive people as a spectator", 0, 1)
CreateConVar("breach_config_useability", KEY_H, FCVAR_ARCHIVE, "number you will use ability with")
CreateConVar("breach_config_openinventory", KEY_Q, FCVAR_ARCHIVE, "number you will open inventory with")
CreateConVar("breach_config_leanright", KEY_3, FCVAR_ARCHIVE, "Leans to the right")
CreateConVar("breach_config_leanleft", KEY_1, FCVAR_ARCHIVE, "Leans to the left")
CreateConVar("breach_config_quickchat", KEY_C, FCVAR_ARCHIVE, "Quick chat menu")
CreateConVar("breach_config_draw_legs", 1, FCVAR_ARCHIVE, "Draw legs")
CreateConVar("breach_config_killfeed", 1, FCVAR_ARCHIVE, "Show killfeed")
CreateConVar("breach_config_scphudleft", 0, FCVAR_ARCHIVE, "SCP Ability style")

--announcer helper function
function GetAnnouncerVolume()
  return GetConVar("breach_config_announcer_volume"):GetInt() or 50
end

--filter shit
RunConsoleCommand("mat_filtertextures", GetConVar("breach_config_filter_textures"):GetInt())
RunConsoleCommand("mat_filterlightmaps", GetConVar("breach_config_filter_lightmaps"):GetInt())

cvars.AddChangeCallback("breach_config_filter_textures", function(cvar, old, new)
  RunConsoleCommand("mat_filtertextures", tonumber(new))
end)

cvars.AddChangeCallback("breach_config_filter_lightmaps", function(cvar, old, new)
  RunConsoleCommand("mat_filterlightmaps", tonumber(new))
end)

cvars.AddChangeCallback("breach_config_contrast", function(cvar, old, new)
  --ApplyColorFX()
end)

cvars.AddChangeCallback("breach_config_screenshot_mode", function(_,_, new)
  
end)

--language
RunConsoleCommand("breach_config_language", GetConVar("breach_config_language"):GetString())

cvars.AddChangeCallback("breach_config_language", function(cvar, old, new)
  RunConsoleCommand("cvar_br_language", new)
end)

BREACH.AllowedNameColorGroups = {
  ["superadmin"] = true,
  ["spectator"] = true,
  ["admin"] = true,
  ["premium"] = true,
}

--name color
function NameColorSend(cvar, old, new)
if LocalPlayer():IsPremium() then
  if !new:find(",") then return end
    local color_tbl = string.Explode(",", new)

    if isnumber(tonumber(color_tbl[1])) and isnumber(tonumber(color_tbl[2])) and isnumber(tonumber(color_tbl[3])) then
      color = Color(tonumber(color_tbl[1]), tonumber(color_tbl[2]), tonumber(color_tbl[3]))
      if IsColor(color) then
        color.a = 255 --xyecocs
        --don't even fucking try to exploit it or you will suck my dick or BAN
        net.Start("NameColor")
          net.WriteColor(color)
        net.SendToServer()
      end
    end
  end
end
cvars.AddChangeCallback("breach_config_name_color", NameColorSend)

function HairColorSend(cvar, old, new)
if LEGACY_HAIRCOLOR[LocalPlayer():SteamID64()] then
  if !new:find(",") then return end
    local color_tbl = string.Explode(",", new)

    if isnumber(tonumber(color_tbl[1])) and isnumber(tonumber(color_tbl[2])) and isnumber(tonumber(color_tbl[3])) then
      color = Color(tonumber(color_tbl[1]), tonumber(color_tbl[2]), tonumber(color_tbl[3]))
      if IsColor(color) then
        color.a = 255 --xyecocs
        --don't even fucking try to exploit it or you will suck my dick or BAN
        net.Start("HairColor")
          net.WriteColor(color)
        net.SendToServer()
      end
    end
  end
end
cvars.AddChangeCallback("breach_config_hair_color", HairColorSend)

local function ChangeServerValue(id, bool)

  net.Start("Change_player_settings")
  net.WriteUInt(id, 12)
  net.WriteBool(bool)
  net.SendToServer()

end

local function ChangeServerValueStr(id, str)

  net.Start("Change_player_settings_str")
  net.WriteUInt(id, 12)
  net.WriteString(str)
  net.SendToServer()

end

local function ChangeServerValueInt(id, int)

  net.Start("Change_player_settings_id")
  net.WriteUInt(id, 12)
  net.WriteUInt(int, 32)
  net.SendToServer()

end

cvars.AddChangeCallback("breach_config_disable_voice_spec", function(_, _, new)
  ChangeServerValue(5,tobool(new))
end)

cvars.AddChangeCallback("breach_config_sexual_chemist", function(_, _, new)
  ChangeServerValue(7,tobool(new))
end)

cvars.AddChangeCallback("breach_config_disable_voice_alive", function(_, _, new)
  ChangeServerValue(6,tobool(new))
end)

cvars.AddChangeCallback("breach_config_spawn_female_only", function(_, _, new)

  ChangeServerValue(2, tobool(new))

end)

cvars.AddChangeCallback("breach_config_prem_gloves", function(_, _, new)

  --ChangeServerValue(8, tostring(new))
  ChangeServerValueStr(8,tostring(new))

end)

cvars.AddChangeCallback("breach_config_xmas_gloves", function(_, _, new)

  ChangeServerValue(9, tobool(new))

end)

cvars.AddChangeCallback("breach_config_useability", function(_, _, new)

  LocalPlayer().AbilityKey = string.upper(input.GetKeyName(new))
  LocalPlayer().AbilityKeyCode = new
  ChangeServerValueInt(1, new)

end)

cvars.AddChangeCallback("breach_config_spawn_male_only", function(_, _, new)

  ChangeServerValue(3, tobool(new))

end)

cvars.AddChangeCallback("breach_config_spawn_support", function(_, _, new)

  ChangeServerValue(1, tobool(new))

end)

cvars.AddChangeCallback("breach_config_display_premium_icon", function(_, _, new)

  ChangeServerValue(4, tobool(new))

end)

hook.Add("InitPostEntity", "NameColorSend", function()
  timer.Simple(30, function()
    local tab = {
      spawnsupport = GetConVar("breach_config_spawn_support"):GetBool(),
      spawnmale = GetConVar("breach_config_spawn_male_only"):GetBool(),
      spawnfemale = GetConVar("breach_config_spawn_female_only"):GetBool(),
      displaypremiumicon = GetConVar("breach_config_display_premium_icon"):GetBool(),
      useability = GetConVar("breach_config_useability"):GetInt(),
      sexychemist = GetConVar("breach_config_sexual_chemist"):GetBool(),
      premgloves = GetConVar("breach_config_prem_gloves"):GetString(),
      --xmasgloves = GetConVar("breach_config_xmas_gloves"):GetBool(),
    }
    net.Start("Load_player_data")
    net.WriteTable(tab)
    net.SendToServer()
    NameColorSend("pidr", "pidr", GetConVar("breach_config_name_color"):GetString())
    HairColorSend("pidr", "pidr", GetConVar("breach_config_hair_color"):GetString())
  end)
end)

hook.Add("HUDShouldDraw", "Breach_Screenshot_Mode", function(name)
  if GetConVar("breach_config_screenshot_mode"):GetInt() == 0 then return end

  -- So we can change weapons
  --if ( name == "CHudWeaponSelection" ) then return true end
  --if ( name == "CHudChat" ) then return true end

  return false

end)

--cvars.AddChangeCallback("breach_config_optimize", function(cvar, old, new)
  --BREACHOptimize = GetConVar("breach_config_optimize"):GetBool()
--end)

--cvars.AddChangeCallback("breach_config_potato", function(cvar, old, new)
  --BREACHPotato = GetConVar("breach_config_potato"):GetBool()
--end)

local yellow = GetConVar("breach_config_filter_yellow")
local blue = GetConVar("breach_config_filter_blue")
local mult = GetConVar("breach_config_filter_intensity")
local noutisde = GetConVar("breach_config_filter_outside")
local colormodify_yellow = {
  ["$pp_colour_addr"] = 0,
  ["$pp_colour_addg"] = 0,
  ["$pp_colour_addb"] = 0,
  ["$pp_colour_brightness"] = 0,
  ["$pp_colour_contrast"] = 1,
  ["$pp_colour_colour"] = 1,
  ["$pp_colour_mulr"] = 0,
  ["$pp_colour_mulg"] = 0,
  ["$pp_colour_mulb"] = 0,
}

local colormodify_blue = {
  ["$pp_colour_addr"] = 0,
  ["$pp_colour_addg"] = 0,
  ["$pp_colour_addb"] = 0,
  ["$pp_colour_brightness"] = 0,
  ["$pp_colour_contrast"] = 1,
  ["$pp_colour_colour"] = 1,
  ["$pp_colour_mulr"] = 0,
  ["$pp_colour_mulg"] = 0,
  ["$pp_colour_mulb"] = 0,
}

local _DrawColorModify = DrawColorModify

local translate_translations = {
  ["english"] = "English",
  ["russian"] = "Русский",
  ["chinese"] = "中文",
  --["custom"] = "custom",
}

BREACH.Options = {
  {
    name = "l:menu_settings",
    settings = {
      {
        name = "SEXY CHEMIST",
        checkplayer = RXSEND_SEXY_CHEMISTS,
        cvar = "breach_config_sexual_chemist",
        type = "bool",
      },
      {
        name = "l:menu_weapon_fov",
        cvar = "breach_config_cw_viewmodel_fov",
        type = "slider",
        min = 50,
        max = 100,
      },
      {
        name = "l:menu_weapon_z_offset",
        cvar = "breach_config_cw_viewmodel_offset_z",
        type = "slider",
        min = 0,
        max = 30,
      },
      {
        name = "l:menu_no_role_desc",
        cvar = "breach_config_no_role_description",
        type = "bool",
      },
      {
        name = "l:menu_spawn_as_sup",
        cvar = "breach_config_spawn_support",
        type = "bool",
      },
      {
        name = "l:menu_useability",
        cvar = "breach_config_useability",
        type = "bind",
      },
      {
        name = "l:menu_inventory_key",
        cvar = "breach_config_openinventory",
        type = "bind",
      },
      {
        name = "l:menu_quickchat",
        cvar = "breach_config_quickchat",
        type = "bind",
      },
      {
        name = "l:menu_lang",
        cvar = "breach_config_language",
        type = "choice",
        value = {
          "english",
          "russian",
          "chinese",
          --"custom",
        },
      },
    },
  },
  {
    name = "l:menu_chat_voice",
    settings = {
      {
        name = "l:menu_gradient_voice",
        cvar = "br_gradient_voice_chat",
        type = "bool"
      },
      {
        name = "l:menu_voice_show_alive",
        cvar = "br_voicechat_showalive",
        type = "bool"
      },
      {
        name = "l:menu_disable_flashes",
        cvar = "lounge_chat_disable_flashes",
        type = "bool"
      },
      {
        name = "l:menu_disable_avatars",
        cvar = "lounge_chat_hide_avatars",
        type = "bool"
      },
      {
        name = "l:menu_roundavatars",
        cvar = "lounge_chat_roundavatars",
        type = "bool"
      },
      {
        name = "l:menu_clearemoji",
        cvar = "br_voicechat_showalive",
        type = "unique",
        createpanel = function(panel)

          local siz = 0

          local pa = LOUNGE_CHAT.ImageDownloadFolder .. "/"
          local fil = file.Find(pa .. "*.png", "DATA")
          for _, f in pairs (fil) do
            siz = siz + file.Size(pa .. f, "DATA")
          end

          local clear_dpanel = vgui.Create("DPanel", panel)
          clear_dpanel:Dock(TOP)
          clear_dpanel:SetSize(0,30)
          clear_dpanel.Paint = function() end
          local clear_panel = vgui.Create("DButton", clear_dpanel)
          clear_panel:Dock(FILL)
          clear_panel:DockMargin(3,3,3,3)
          clear_panel:SetText("")
          clear_panel.Text = "l:menu_clear_downloaded_images ("..string.NiceSize(siz)..")"
          local col = Color(255,255,255,100)
          clear_panel.Paint = function(self, w, h)
            if self:IsHovered() then
              draw.RoundedBox(0,0,0,w,h,col)
            end
            drawmat(5,0,w-10,1,gradients)
            drawmat(5,h-1,w-10,1,gradients)

            draw.DrawText(L(self.Text), "ScoreboardContent", w/2,4, nil, TEXT_ALIGN_CENTER)
          end

          clear_panel.DoClick = function(self)
            local pa = LOUNGE_CHAT.ImageDownloadFolder .. "/"
            local fil = file.Find(pa .. "*.png", "DATA")
            for _, f in pairs (fil) do
              file.Delete(pa .. f)
            end
            self.Text = "l:menu_clear_downloaded_images ("..string.NiceSize(0)..")"
          end

        end
      },
    },
  },
  {
    name = "l:menu_audio",
    settings = {
      {
        name = "l:menu_mute_spec",
        cvar = "breach_config_disable_voice_spec",
        type = "bool",
      },
      {
        name = "l:menu_mute_spec_if_alive",
        cvar = "breach_config_disable_voice_alive",
        type = "bool",
      },
      {
        name = "l:menu_announcer_volume",
        cvar = "breach_config_announcer_volume",
        type = "slider",
        min = 0,
        max = 100,
      },
    },
  },
  {
    name = "l:menu_music_title",
    settings = {
      {
        name = "l:menu_overall_music_volume",
        cvar = "breach_config_overall_music_volume",
        type = "slider",
        min = 0,
        max = 200,
      },
      {
        name = "l:menu_spawn_music_volume",
        cvar = "breach_config_music_spawn_volume",
        type = "slider",
        min = 0,
        max = 100,
      },
      {
        name = "l:menu_panic_music_volume",
        cvar = "breach_config_music_panic_volume",
        type = "slider",
        min = 0,
        max = 100,
      },
      {
        name = "l:menu_ambience_music_volume",
        cvar = "breach_config_music_ambient_volume",
        type = "slider",
        min = 0,
        max = 100,
      },
      {
        name = "l:menu_misc_music_volume",
        cvar = "breach_config_music_misc_volume",
        type = "slider",
        min = 0,
        max = 100,
      },
    },
  },
  {
    name = "l:menu_visual_settings",
    settings = {
      
      {
        name = "l:menu_drawlegs",
        cvar = "breach_config_draw_legs",
        type = "bool"
      },
      {
        name = "l:menu_killfeed",
        cvar = "breach_config_killfeed",
        type = "bool"
      },
      {
        name = "l:menu_hide_title",
        cvar = "breach_config_hide_title",
        type = "bool"
      },
      {
        name = "l:menu_scp_red_vision",
        cvar = "breach_config_scp_red_screen",
        type = "bool"
      },
      {
        name = "l:menu_screenshot_mode",
        cvar = "breach_config_screenshot_mode",
        type = "bool",
      },
      {
        name = "l:menu_screen_effects",
        cvar = "breach_config_screen_effects",
        type = "bool",
      },
      {
        name = "l:menu_filter_textures",
        cvar = "breach_config_filter_textures",
        type = "bool",
      },
      {
        name = "l:menu_filter_lightmaps",
        cvar = "breach_config_filter_lightmaps",
        type = "bool",
      },
      --{
      --  name = "l:menu_screen_contrast",
      --  cvar = "breach_config_contrast",
      --  type = "bool",
      --},
      {
        name = "l:menu_snow",
        cvar = "breach_config_snow",
        type = "bool",
      },
      {
        name = "l:menu_blur",
        cvar = "breach_config_blur",
        type = "bool",
      },
      --menu_screen_contrast
    }
  },
  --{
  --  name = "l:menu_special_settings",
  --  prefix = true,
  --  settings = {
  --    {
  --      name = "l:menu_chat_prefix",
  --      cvar = "breach_config_name_color",
  --      type = "prefix",
  --    },
  --  }
  --},
  {
    name = "l:menu_premium_settings",
    premium = true,
    settings = {
      {
        name = "l:menu_nick_grb_color",
        cvar = "breach_config_name_color",
        type = "color",
        premium = true,
      },
      {
        name = "l:menu_display_premium_icon",
        cvar = "breach_config_display_premium_icon",
        type = "bool",
        premium = true,
      },
      {
        name = "l:menu_spawn_male_only",
        cvar = "breach_config_spawn_male_only",
        type = "bool",
        premium = true,
      },
      {
        name = "l:menu_spawn_female_only",
        cvar = "breach_config_spawn_female_only",
        type = "bool",
        premium = true,
      },
      --{
      --  name = "l:menu_gloves_use",
      --  cvar = "breach_config_prem_gloves",
      --  type = "bool",
      --  premium = true,
      --},
    }
  },
  {
    name = "l:other",
    settings = {
      {
        name = "l:haircolor",
        cvar = "breach_config_hair_color",
        type = "color",
        hair = true,
      },
      --{
      --  name = "l:menu_gloves_use_xmas",
      --  cvar = "breach_config_xmas_gloves",
      --  type = "bool",
      --  xmasgloves = true,
      --},
    }
  },
  --{
  --  name = "Ивентерам",
  --  settings = {
  --    {
  --      name = "Включить ивент меню",
  --      cvar = "breach_config_event_mode",
  --      type = "bool"
  --    },
  --  }
  --}
  --[[
  [10] = {
    name = "HUD Style",
    cvar = "breach_config_hud_style",
    type = "bool",
  },]]
}

local TEXTENTRY_FRAME --[[
  [10] = {
    name = "HUD Style",
    cvar = "breach_config_hud_style",
    type = "bool",
  },]]
local function niceSum(i, iFallback)
    return math.Truncate(tonumber(i) or iFallback, 2)
end

function Deposit2(iRealSum)
    iRealSum = tonumber(iRealSum)
    local scrw, scrh = ScrW(), ScrH()
    if IsValid(INTRO_PANEL.settings_frame) then
        INTRO_PANEL.settings_frame:AlphaTo(0, 1, 0, function()
            INTRO_PANEL.settings_frame:Remove()
            INTRO_PANEL.settings_frame = nil
            Deposit2()
        end)
        return
    end

    local settings_frame = vgui.Create("EditablePanel", INTRO_PANEL)
    INTRO_PANEL.settings_frame = settings_frame
    settings_frame:SetSize(scrw * 0.3, scrh * 0.3)
    settings_frame:Center()
    settings_frame:SetAlpha(0)
    settings_frame:SetKeyboardInputEnabled(true)
    settings_frame:SetMouseInputEnabled(true)
    settings_frame:AlphaTo(255, 1)
    settings_frame:MoveToFront()
    local padding = 20
    local inner_width = settings_frame:GetWide() - padding * 2
    settings_frame.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, dark_clr)
        DrawBlurPanel(self)
        surface.SetDrawColor(color_white)
        surface.SetMaterial(grad2)
        surface.DrawTexturedRect(0, 0, 3, h / 2)
        surface.DrawTexturedRect(w - 3, 0, 3, h / 2)
        surface.SetMaterial(grad1)
        surface.DrawTexturedRect(0, h / 2, 3, h / 2)
        surface.DrawTexturedRect(w - 3, h / 2, 3, h / 2)
        settings_frame:MakePopup()
    end

    hook.Run("IGS.OnDepositWinOpen", iRealSum)
    local realSum = math.max(IGS.GetMinCharge(), niceSum(iRealSum, 0))
    local dlabel = vgui.Create("DLabel", settings_frame)
    dlabel:SetSize(inner_width, 25)
    dlabel:SetPos(padding, padding)
    dlabel:SetText("Введи сумму на которую хочешь пополнить")
    dlabel:SetFont("donate_text")
    dlabel:SetTextColor(color_white)
    dlabel:SetContentAlignment(5)
    local real_m = vgui.Create("DTextEntry", settings_frame)
    real_m:SetPos(padding, padding + 30)
    real_m:SetSize(inner_width, 32)
    real_m:SetNumeric(true)
    real_m:SetTextColor(color_white)
    real_m:SetValue(realSum)
    real_m:RequestFocus()
    real_m.Paint = function(self2, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(35, 35, 35, 255))
        self2:DrawTextEntryText(self2:GetTextColor(), self2:GetHighlightColor(), self2:GetCursorColor())
        if self2:GetText() == "" and not self2:HasFocus() then draw.SimpleText(self2:GetPlaceholderText() or "", "donate_text", 5, h / 2, ColorAlpha(color_white, 50), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end

    real_m.PaintOver = nil
    local purchase = vgui.Create("DButton", settings_frame)
    purchase:SetSize(inner_width, 40)
    purchase:SetPos(padding, padding + 75)
    purchase:SetText("Пополнить счет")
    purchase:SetFont("donate_text")
    purchase:SetTextColor(color_white)
    purchase.Paint = function(self2, w, h)
        local clr = self2:IsHovered() and Color(60, 60, 60) or Color(45, 45, 45)
        draw.RoundedBox(4, 0, 0, w, h, clr)
    end

    purchase.DoClick = function()
        local want_money = niceSum(real_m:GetValue())
        if not want_money then return end
        if want_money < realSum then return end
        IGS.GetPaymentURL(want_money, function(url)
            IGS.OpenURL(url)
            if not IsValid(m) then return end
        end)
    end

    real_m.Think = function()
        local sum = tonumber(real_m:GetValue())
        if sum then
            purchase:SetText("Пополнить счет на " .. niceSum(sum, 0) .. " руб")
            purchase:SetEnabled(sum > 0)
        else
            purchase:SetText("Пополнить счет")
            purchase:SetEnabled(false)
        end
    end
end



surface.CreateFont( "donate_text", {
  font = "Univers LT Std 47 Cn Lt",
  size = 22,
  weight = 0,
  antialias = true,
  extended = true,
  shadow = false,
  outline = false,
  
})




function OpenClassMenu()
  local scrw, scrh = ScrW(), ScrH()
  
  local function AnimateButtonPress(btn)
      if not IsValid(btn) then return end
      
      local origX, origY = btn:GetPos()
      local origW, origH = btn:GetSize()
      
      btn:SetPos(origX, origY + scrh * 0.00185) -- 2/1080
      btn:SetSize(origW, origH - scrh * 0.00185) -- 2/1080
      
      timer.Simple(0.1, function()
          if IsValid(btn) then
              btn:SetPos(origX, origY)
              btn:SetSize(origW, origH)
          end
      end)
  end

  if IsValid(INTRO_PANEL.class_frame) then
    INTRO_PANEL.class_frame:Remove()
    INTRO_PANEL.class_frame = nil
    return
  end

  if LocalPlayer():GTeam() != TEAM_SPEC then
    RXSENDWarning(BREACH.TranslateString("l:f2_only_for_specs"))
    return
  end

  local blur = Material("pp/blurscreen")
  local function DrawBlurPanel( panel, amount, heavyness )
    local x, y = panel:LocalToScreen( 0, 0 )
    local scrW, scrH = ScrW(), ScrH()
    if GetConVar("breach_config_blur"):GetInt() == 1 then
      surface.SetDrawColor( 255, 255, 255 )
      surface.SetMaterial(blur)

      for i = 1, ( heavyness || 3 ) do
        blur:SetFloat( "$blur", ( i / 3 ) * ( amount || 6 ) )
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect( x * -1, y * -1, scrW, scrH )
      end
    else
      draw.RoundedBox(0, x * -1, y * -1, scrW, scrH, Color(0,0,0,100))
    end
  end

  local small_box_adjust = {
    ["SCP-096"] = {
      ang = Angle(0, 45, 0),
      pos = Vector(30, 30, -20),
      seq = "Wall Stand Boy",
    },
    ["SCP-682"] = {
      ang = Angle(0,75,0),
      pos = Vector(15,-25,-6),
      seq = "0_Stand_0",
    },
    ["SCP-082"] = {
      ang = Angle(0,75,0),
      pos = Vector(39,39,-32),
      seq = "idle_knife",
    },
    ["SCP-2012"] = {
      ang = Angle(0,0,0),
      pos = Vector(0,0,3),
    },
    ["SCP-811"] = {
      ang = Angle(0,0,0),
      pos = Vector(0,0,2),
    },
    ["SCP-973"] = {
      ang = Angle(0,0,0),
      pos = Vector(0,0,2),
    },
    ["SCP-638"] = {
      ang = Angle(0,0,0),
      pos = Vector(0,0,0),
    },
    ["SCP-999"] = {
      ang = Angle(0,95,0),
      pos = Vector(33,5,11),
    },
    ["SCP-062-FR"] = {
      ang = Angle(0,75,-5),
      pos = Vector(40,30,-20),
    },
    ["SCP-939"] = {
      ang = Angle(0,0,0),
      pos = Vector(5,37,-2),
    },
  }

  local function adjust_position(pn, model, rolename)
    pn._ang = Angle(0, 45, 0)
    pn._pos = Vector(0, -2, 0)

    if model == "models/cultist/scp/scp_939.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-33, -33, 0)
      pn.customseq = "idle_knife"
    elseif model == "models/cultist/scp/scp_999_new.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-33, -33, 0)
      pn.customseq = "idle_knife"
    elseif model == "models/cultist/scp/scp_062fr_new.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-15, -15, 0)
      pn.customseq = "stand_idle_2"
    elseif model == "models/rainval_breach/1000shells/charachers/scp/082.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-24, -24, -6)
      pn.customseq = "idle_knife"
      pn.Entity:SetPlaybackRate(0.4)
    elseif model == "models/cultist/scp/scp_811.mdl" then
      pn.customseq = "811_Walk_01"
      pn.Entity:SetPlaybackRate(0.4)
    elseif model == "models/cultist/scp/scp_049.mdl" then
      pn.customseq = "0_049_idle"
    elseif model == "models/cultist/scp/scp_106.mdl" then
      pn.customseq = "0_106_Idle_new"
    elseif model == "models/rainval_breach/1000shells/charachers/scp/096.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-5, -5, 0)
      pn.customseq = "Wall Stand Boy"
    elseif model == "models/cultist/scp/scp638/scp_638.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(-5, -5, 0)
      pn.customseq = "idle_standing"
    elseif model == "models/cultist/scp/scp_682.mdl" then
      pn._ang = Angle(0, 35, 0)
      pn._pos = Vector(-65, -55, -10)
      pn.customseq = "0_Stand_0"
    elseif model == "models/cultist/humans/class_d/shaky/class_d_bor_new.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(0, -2, 0)
      pn.customseq = nil
      pn.Entity:SetPlaybackRate(0.4)
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(7,5,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-9,0,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_ForeArm"), Angle(9,0,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_ForeArm"), Angle(-5,0,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_Thigh"), Angle(5,0,0))
    elseif model == "models/cultist/humans/class_d/shaky/class_d_fat_new.mdl" then
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(0, -2, 0)
      pn.customseq = nil
      pn.Entity:SetPlaybackRate(0.4)
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(7,0,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-6,0,0))
      pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_Thigh"), Angle(5,0,0))
    else
      pn._ang = Angle(0, 45, 0)
      pn._pos = Vector(0, -2, 0)
      pn.customseq = nil
      pn.Entity:SetPlaybackRate(0.4)

      if pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm") then
        pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_Hand"), Angle(0,17,0))
        pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_Thigh"), Angle(5,0,0))

        if model:find("class_d") or model:find("head_site") or model:find("sci") or model:find("secur") then
          pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(3,0,0))
          if model:find("head_site") then
            pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(2,0,0))
            pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_Hand"), Angle(0,17,0))
          else
            pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-1,0,0))
          end
        else
          pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(3,0,0))
          pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-3,0,0))
        end

        if rolename == "GOC Juggernaut" then
          pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(8,0,0))
          pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-6,0,0))
        end

        pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_Spine4"), Angle(0,10,0))
        pn.Entity:ManipulateBoneAngles(pn.Entity:LookupBone("ValveBiped.Bip01_Spine1"), Angle(0,-10,0))
      end
    end
  end

  local main_container = vgui.Create("DPanel", INTRO_PANEL)
  INTRO_PANEL.class_frame = main_container
  main_container:SetSize(scrw * 0.735, scrh * 0.87)
  main_container:SetPos(scrw * 0.0156, scrh * 0.1)
  
  main_container.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(self)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), scrh * 0.0156)
  end

  local factions_panel = vgui.Create("DScrollPanel", main_container)
  factions_panel:SetSize(scrw * 0.1927, main_container:GetTall() - scrh * 0.0185)
  factions_panel:SetPos(scrw * 0.0052, scrh * 0.00926)
  
  factions_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  local sbar_fac = factions_panel:GetVBar()
  function sbar_fac:Paint(w, h) end
  function sbar_fac.btnUp:Paint(w, h) end
  function sbar_fac.btnDown:Paint(w, h) end
  function sbar_fac.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(scrw * 0.00313, 0, scrw * 0.00313, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(scrw * 0.00313, h/2, scrw * 0.00313, h/2)
  end

  local content_panel = vgui.Create("DPanel", main_container)
  content_panel:SetSize(main_container:GetWide() - scrw * 0.1198, main_container:GetTall() - scrh * 0.0185)
  content_panel:SetPos(scrw * 0.1979, scrh * 0.00926)
  
  content_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  local current_faction_index = 1
  local current_classes_panel = nil
  local selected_class = nil
  local preview_model = nil
  local faction_switched = false

  -- Таблица фракций
  local faction_table = {
    [1] = { name = clang.ClassD, icon = "nextoren/gui/roles_icon/class_d.png", roles = BREACH_ROLES.CLASSD, Desc = "l:f2_classd" },
    [2] = { name = clang.SECURITY, icon = "nextoren/gui/roles_icon/sb.png", roles = BREACH_ROLES.SECURITY, Desc = "l:f2_security" },
    [3] = { name = clang.SCI, icon = "nextoren/gui/roles_icon/sci.png", roles = BREACH_ROLES.SCI, Desc = "l:f2_sci" },
    [4] = { name = clang.SCI_SPECIAL, icon = "nextoren/gui/roles_icon/sci_special.png", roles = BREACH_ROLES.SPECIAL, Desc = "l:f2_sci" },
    [5] = { name = clang.MTF, icon = "nextoren/gui/roles_icon/mtf.png", roles = BREACH_ROLES.MTF, Desc = "l:f2_mtf" },
    [6] = { name = clang.QRT, icon = "nextoren/gui/roles_icon/obr.png", roles = BREACH_ROLES.OBR, Desc = "l:f2_qrt" },
    [7] = { name = clang.NTF, icon = "nextoren/gui/roles_icon/ntf.png", roles = BREACH_ROLES.NTF, Desc = "l:f2_ntf" },
    [8] = { name = clang.ALPHA1, icon = "nextoren/gui/roles_icon/a1.png", roles = BREACH_ROLES.ALPHA1, Desc = "l:f2_a1" },
    [9] = { name = clang.OSN, icon = "nextoren/gui/roles_icon/osn.png", roles = BREACH_ROLES.OSN, Desc = "l:f2_osn" },
    [10] = { name = clang.Chaos, icon = "nextoren/gui/roles_icon/chaos.png", roles = BREACH_ROLES.CHAOS, Desc = "l:f2_chaos" },
    [11] = { name = clang.Goc, icon = "nextoren/gui/roles_icon/goc.png", roles = BREACH_ROLES.GOC, Desc = "l:f2_goc" },
    [12] = { name = clang.GRU, icon = "nextoren/gui/roles_icon/gru.png", roles = BREACH_ROLES.GRU, Desc = "l:f2_gru" },
    [13] = { name = clang.Cult, icon = "nextoren/gui/roles_icon/scarlet.png", roles = BREACH_ROLES.COTSK, Desc = "l:f2_cult" },
    [14] = { name = clang.UIU, icon = "nextoren/gui/roles_icon/fbi.png", roles = BREACH_ROLES.FBI, Desc = "l:f2_uiu" },
    [15] = { name = clang.UIU, icon = "nextoren/gui/roles_icon/fbi_agent.png", roles = BREACH_ROLES.FBI_AGENTS, Desc = "l:f2_uiu_agent" },
    [16] = { name = clang.DZ, icon = "nextoren/gui/roles_icon/dz.png", class_d = "Враг", roles = BREACH_ROLES.DZ, Desc = "l:f2_dz" },
    [17] = { name = clang.CBG, icon = "nextoren/gui/roles_icon/crb.png", roles = BREACH_ROLES.CBG, Desc = "l:f2_crb" },
    [18] = { name = clang.AR, icon = "nextoren/gui/roles_icon/ar.png", class_d = "Враг", roles = BREACH_ROLES.AR, Desc = "l:f2_ar" },
    [19] = { name = "SCP", icon = "nextoren/gui/roles_icon/scp.png", roles = BREACH_ROLES.SCP, Desc = "l:f2_scp" },
  }

  local preview_panel = vgui.Create("DPanel", content_panel)
  preview_panel:SetSize(content_panel:GetWide() / 2, content_panel:GetTall() - scrh * 0.2315)
  preview_panel:SetPos(scrw * 0.0104, scrh * 0.00926)
  
  preview_panel.Paint = function(self, w, h)
  end

  preview_model = vgui.Create("DModelPanel", preview_panel)
  preview_model:Dock(FILL)
  preview_model:SetFOV(50)
  preview_model._ang = Angle(0, 45, 0)
  preview_model._pos = Vector(0, -2, 0)
  preview_model.Pressed = false
  preview_model.lerp = 0

  function preview_model:DragMousePress()
    self.PressX, self.PressY = input.GetCursorPos()
    self.Pressed = true
  end

  function preview_model:DragMouseRelease() 
    self.Pressed = false 
  end

  function preview_model:LayoutEntity(Entity)
    if self.Pressed then
      local mx, my = input.GetCursorPos()
      self._ang = self._ang - Angle(0, ((self.PressX or mx) - mx) / 2, 0)
      self.PressX, self.PressY = mx, my
    end
    
    if self.customseq then
      local seq = Entity:LookupSequence(self.customseq)
      if seq then
        Entity:SetSequence(seq)
        self:RunAnimation()
      end
    else
        Entity:SetSequence(Entity:LookupSequence("0_973_idle"))
        --self:RunAnimation()
    --0_973_idle
    end
    
    Entity:SetAngles(self._ang)
    Entity:SetPos(self._pos)
  end

  preview_model._Paint = preview_model.Paint
  preview_model.Paint = function(self, w, h)
    if self:GetModel() and self.Entity then
      local _lerp = (1 - self.lerp)
      self.lerp = math.Approach(self.lerp, 1, FrameTime() * 2)
      
      self._Paint(self, w, h)
    else
      self.lerp = 0
    end
  end

  local info_panel = vgui.Create("DScrollPanel", content_panel)
  info_panel:SetSize(content_panel:GetWide() / 2.5 - scrw * 0.0104, content_panel:GetTall() - scrh * 0.139)
  info_panel:SetPos(content_panel:GetWide() / 2 + scrw * 0.0104, scrh * 0.00926)
  
  info_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,30))
  end

  local sbar_info = info_panel:GetVBar()
  function sbar_info:Paint(w, h) end
  function sbar_info.btnUp:Paint(w, h) end
  function sbar_info.btnDown:Paint(w, h) end
  function sbar_info.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(scrw * 0.00313, 0, scrw * 0.00313, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(scrw * 0.00313, h/2, scrw * 0.00313, h/2)
  end

  local function CreateClassesPanel(faction_data, faction_index)
    if IsValid(current_classes_panel) then
      current_classes_panel:Remove()
    end
    local select_btn
    selected_class = nil
    if IsValid(select_btn) then
      select_btn:SetEnabled(false)
    end

    local classes_panel = vgui.Create("DScrollPanel", content_panel)
    current_classes_panel = classes_panel
    classes_panel:SetSize(content_panel:GetWide() - scrw * 0.0885, scrh * 0.2778)
    classes_panel:SetPos(scrw * 0.0104, content_panel:GetTall() - scrh * 0.222)
    
    classes_panel.Paint = function(self, w, h)
      draw.RoundedBox(0,0,0,w,h,Color(0,0,0,30))
    end

    local sbar_classes = classes_panel:GetVBar()
    function sbar_classes:Paint(w, h) end
    function sbar_classes.btnUp:Paint(w, h) end
    function sbar_classes.btnDown:Paint(w, h) end
    function sbar_classes.btnGrip:Paint(w, h)
      surface.SetDrawColor(color_white)
      surface.SetMaterial(grad2)
      surface.DrawTexturedRect(scrw * 0.00313, 0, scrw * 0.00313, h/2)
      surface.SetMaterial(grad1)
      surface.DrawTexturedRect(scrw * 0.00313, h/2, scrw * 0.00313, h/2)
    end

    local header = vgui.Create("DPanel", classes_panel)
    header:Dock(TOP)
    header:SetTall(scrh * 0.0278)
    header:DockMargin(0,0,0,scrh * 0.00463)
    
    header.Paint = function(self, w, h)
      draw.DrawText(L(faction_data.name), "MM_Exp", w/2, scrh * 0.00463, color_white, TEXT_ALIGN_CENTER)
      surface.SetDrawColor(color_white)
      surface.DrawLine(scrw * 0.0104, h - scrh * 0.00185, w - scrw * 0.0104, h - scrh * 0.00185)
    end

    if not faction_data.roles then 
      local no_roles = vgui.Create("DPanel", classes_panel)
      no_roles:Dock(TOP)
      no_roles:SetTall(scrh * 0.0463)
      no_roles:DockMargin(0,scrh * 0.0185,0,0)
      no_roles.Paint = function(self, w, h)
        draw.DrawText(L("l:f2_no_roles"), "MM_Exp", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
      return 
    end

    local x_offset = scrw * 0.0104
    local y_offset = scrh * 0.037
    local x_offset2 = 0
    local column = 0
    local row = 0
    local max_columns = 11

    local eye_offset = Vector( 2, 0, 2 )
    local pos_offset = Vector( -13, 0, 0 )

    for category_name, category in pairs(faction_data.roles) do
      for _, cls in ipairs(category.roles) do
        local isblack = math.random(1,3) == 1

        if cls.name == "CI Spy" then
          local values = BREACH.ChaosSpy_CanBe or {}
          local val = values[math.random(1, #values)]
          local tab

          for i, v in pairs(BREACH_ROLES.SECURITY.security.roles) do
            if v.name == val then
              tab = v
            end
          end

          if tab then
            cls.weapons = tab.weapons
            cls.headgear = tab.headgear
            cls.head = tab.head
            cls.walkspeed = tab.walkspeed
            cls.runspeed = tab.runspeed
            cls.jumppower = tab.jumppower
            cls.keycard = tab.keycard
            cls.usehead = tab.usehead
            cls.randomizehead = tab.randomizehead
            cls.randomizeface = tab.randomizeface
            cls.ammo = tab.ammo
            for i = 0, 20 do
              cls["bodygroup"..i] = tab["bodygroup"..i]
            end
          end
        end

        if cls["white"] then isblack = false end
        if cls["level"] > 500 then continue end
        if cls.model == 'models/imperator/humans/crb/rb.mdl' then continue end
        
        local headtext = PickFaceSkin(isblack)
        local HeadModel = istable(cls["head"]) and table.Random(cls["head"]) or cls["head"]

        if cls["usehead"] then
          if cls["randomizehead"] then
            HeadModel = PickHeadModel()
          else
            HeadModel = "models/cultist/heads/male/male_head_1.mdl"
          end
        end
        
        local HairModel = nil
        if math.random(1, 5) > 1 then
          if isblack and cls["blackhairm"] then
            HairModel = cls["blackhairm"][math.random(1, #cls["blackhairm"])]
          elseif cls["hairm"] then
            HairModel = cls["hairm"][math.random(1, #cls["hairm"])]
          end
        end

        if column >= max_columns then
          column = 0
          row = row + 1
          y_offset = y_offset + scrh * 0.0833
          classes_panel:SetTall(math.max(scrh * 0.0926, scrh * 0.037 + y_offset + scrh * 0.0833))
        end
        
        local pos_x, pos_y
        
        if row == 0 then
          pos_x = scrw * 0.00833 + scrw * 0.0469 * column
          pos_y = scrw * 0.00833 + y_offset
        elseif row == 1 then
          pos_x = scrw * 0.00833 + scrw * 0.0469 * column
          pos_y = scrw * 0.00833 + scrw * 0.0417 * 0 + y_offset
        else
          pos_x = scrw * 0.00833 + scrw * 0.0469 * column
          pos_y = scrw * 0.00833 + scrw * 0.0417 * 2.2 + y_offset
        end
        
        local role_panel = vgui.Create("DPanel", classes_panel)
        role_panel:SetText("")
        role_panel:SetPos(pos_x, pos_y)
        role_panel:SetSize(scrw * 0.0417, scrh * 0.074)
        role_panel.class_data = cls
        
        role_panel.Paint = function(self, w, h)
          if cls["team"] == TEAM_SCP then
            if cls["major"] then
              draw.RoundedBox(0, 0, 0, w, h, Color(255, 58, 58))
            else
              draw.RoundedBox(0, 0, 0, w, h, Color(241, 170, 88))
            end
          else
          draw.RoundedBox(0, 0, 0, w, h, Color(50, 50, 50))
          end
          
          if selected_class == cls then
            surface.SetDrawColor(255,255,255,100)
            surface.DrawRect(0,0,w,h)
            SigmaYgliDraw(0, 0, w, h, Color(255,255,255), scrh * 0.00391)
          end
        end

        local player_level = LocalPlayer():GetNLevel()
        local role_level = cls["level"] or 0

        local face_model = vgui.Create("DModelPanel", role_panel)
        face_model:SetModel(cls["model"] or "models/player/Group01/male_01.mdl")
        face_model:SetSize(scrw * 0.0417, scrh * 0.074)
        face_model.LayoutEntity = function(self, ent) 
        end

        local h_color, s, v = gteams.GetColor(cls["team"]):ToHSV()
        local tcolor = HSVToColor(h_color, s, 1)
        local tcolor2 = HSVToColor(h_color, s, 0.4)
        local col = HSVToColor(h_color, 0.3, 1)

        local colors_shading = {
          [BOX_TOP] = Color(50, 50, 50),
          [BOX_BOTTOM] = Color(50, 50, 50),
          [BOX_BACK] = Color(50, 50, 50),
          [BOX_FRONT] = col,
          [BOX_RIGHT] = tcolor,
          [BOX_LEFT] = tcolor2,
        }

        for i, v in pairs(colors_shading) do
          face_model:SetDirectionalLight(i, v)
        end
        
        local faceinfentity = face_model.Entity
        
        local idle_seq
        
        local head = faceinfentity:LookupBone("ValveBiped.Bip01_Head1")

        if small_box_adjust[cls["name"]] then
          if small_box_adjust[cls["name"]].seq then
            idle_seq = faceinfentity:LookupSequence(small_box_adjust[cls["name"]].seq)
          end
          faceinfentity:SetPos(faceinfentity:GetPos() + small_box_adjust[cls["name"]].pos)
          faceinfentity:SetAngles(faceinfentity:GetAngles() + small_box_adjust[cls["name"]].ang)
        end

        if cls["name"] == "SCP-638" then
          faceinfentity:ManipulateBoneAngles(9, Angle(15,0,80))
        end

        if idle_seq then
          faceinfentity:ResetSequence(idle_seq)
        end
        
        if head then
          if cls["name"] == SCP106 then continue end
          
          local eyepos = faceinfentity:GetBonePosition(head)
          eyepos:Add(eye_offset)
          
          face_model:SetLookAt(eyepos)
          face_model:SetFOV(40)
          face_model.Entity:SetAngles(Angle(-5, math.Rand(25, 35), 0))
          face_model.Entity:SetPos(Vector(-5, math.Rand(2.5, 3), math.Rand(-0.25, 0.25)))

          face_model.Entity:ManipulateBoneAngles(head, Angle(math.Rand(-2, -7), 5, math.Rand(-20, -10)))
          
          if cls["name"] == role.UIU_Clocker then
            face_model.Entity:ManipulateBoneAngles(head, Angle(math.Rand(-2, -7), -7, math.Rand(10, 15)))
          end

          if cls["team"] != TEAM_SCP then
            local l1 = 10
            local l2 = -10
            if math.random(0,1) == 1 then
              l1 = l2
              l2 = 10
            end
            face_model.Entity:ManipulateBoneAngles(faceinfentity:LookupBone("ValveBiped.Bip01_L_Clavicle"), Angle(math.Rand(-10,10), math.Rand(0, l1), 0))
            face_model.Entity:ManipulateBoneAngles(faceinfentity:LookupBone("ValveBiped.Bip01_R_Clavicle"), Angle(math.Rand(-10,10), math.Rand(0, l2), 0))
          end

          face_model:SetCamPos(eyepos - pos_offset)
          faceinfentity:SetEyeTarget(eyepos - pos_offset)
          
          if cls["skin"] then
            faceinfentity:SetSkin(cls["skin"])
          end

          if isblack and faceinfentity:GetModel():find("class_d") then 
            faceinfentity:SetSkin(1) 
          end

          for i = 0, 20 do
            if cls["bodygroup"..i] then
              faceinfentity:SetBodygroup(i, cls["bodygroup"..i])
            end
          end

          if cls.random_accessories then
            for i = 0, 15 do
              if cls.random_accessories["bodygroup"..i] then
                faceinfentity:SetBodygroup(i, math.random(cls.random_accessories["bodygroup"..i][1], cls.random_accessories["bodygroup"..i][2]))
              end
            end
          end

          if faceinfentity:GetModel():find("class_d") and !faceinfentity:GetModel():find("cleaner") and LocalPlayer():IsPremium() then
            faceinfentity:SetBodygroup(0, math.random(0,4))
          end

          if cls["head"] != nil or cls["usehead"] then
            if HeadModel:find("male_head") or HeadModel:find("balaclava") then
              face_model:BoneMerged(HeadModel, headtext)
            else
              face_model:BoneMerged(HeadModel)
            end
          end

          if HairModel then
            face_model:BoneMerged(HairModel)
          end
        
          if cls["headgear"] != nil then
            face_model:BoneMerged(cls["headgear"])
          end
        
          if cls["hackerhat"] != nil then
            face_model:BoneMerged(cls["hackerhat"])
          end
        
          if cls["headgearrandom"] != nil then
            face_model:BoneMerged(cls["headgearrandom"])
          end
        
          if player_level < role_level then
            if faceinfentity.BoneMergedEnts then
              for _, v in pairs(faceinfentity.BoneMergedEnts) do
                if IsValid(v) then
                  v:SetMaterial("lights/white001")
                  v:SetColor(color_black)
                end
              end
            end
            faceinfentity:SetMaterial("lights/white001")
            faceinfentity:SetColor(color_black)
          end
        end
        
        local select_button = vgui.Create("DButton", face_model)
        if cls["team"] != TEAM_SCP and player_level >= role_level then
          local anim_savepos = faceinfentity:GetPos()
          local anim_saveang = faceinfentity:GetAngles()
          local aimang = Angle(-5, 5, 0)
          local aimpos = Vector(-5, 0.3, 1)
          local anim_origbones = {}

          for i = 0, faceinfentity:GetBoneCount() - 1 do
            local ang = faceinfentity:GetManipulateBoneAngles(i)
            if ang != angle_zero then
              anim_origbones[i] = ang
            end
          end

          select_button.PaintOver = function(self, w, h)
            if self:IsHovered() then
              faceinfentity:SetAngles(LerpAngle(math.min(0.5, FrameTime()*20), faceinfentity:GetAngles(), aimang))
              faceinfentity:SetPos(LerpVector(math.min(0.5, FrameTime()*13), faceinfentity:GetPos(), aimpos))
              for i, v in pairs(anim_origbones) do
                faceinfentity:ManipulateBoneAngles(i, LerpAngle(math.min(0.5, FrameTime()*10), faceinfentity:GetManipulateBoneAngles(i), angle_zero))
              end
            else
              faceinfentity:SetAngles(LerpAngle(math.min(0.5, FrameTime()*15), faceinfentity:GetAngles(), anim_saveang))
              faceinfentity:SetPos(LerpVector(math.min(0.5, FrameTime()*8), faceinfentity:GetPos(), anim_savepos))
              for i, v in pairs(anim_origbones) do
                faceinfentity:ManipulateBoneAngles(i, LerpAngle(math.min(0.5, FrameTime()*8), faceinfentity:GetManipulateBoneAngles(i), v))
              end
            end
          end
        end
        
        select_button:SetText("")
        select_button:SetSize(scrw * 0.0417, scrh * 0.074)
        
        select_button.Paint = function(self, w, h)
          if self:IsHovered() then
            surface.SetDrawColor(255, 255, 255)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            self:SetCursor("hand")
          else
            surface.SetDrawColor(222, 222, 222)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
          end
          
          if player_level < role_level then
            draw.RoundedBox(0, 0, 0, w, h, Color(100, 100, 100, 200))
            draw.DrawText(role_level, "MM_RoleName", w/2, h/2.5, Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
          end
        end

        select_button.DoClick = function()
          if cls["level"] > LocalPlayer():GetNLevel() then return end
          
          selected_class = cls
          
          preview_model:SetModel(cls["model"])
          adjust_position(preview_model, cls["model"], cls["name"])
          preview_model.lerp = 0
          
          local colors_shading = {
            [BOX_TOP] = Color(65, 65, 65),
            [BOX_BOTTOM] = Color(65, 65, 65),
            [BOX_BACK] = Color(65, 65, 65),
            [BOX_FRONT] = Color(65, 65, 65),
            [BOX_RIGHT] = Color(gteams.GetColor(cls["team"]).r * 0.1,gteams.GetColor(cls["team"]).g * 0.1,gteams.GetColor(cls["team"]).b * 0.1),
            [BOX_LEFT] = Color(65, 65, 65),
          }
          for k,v in pairs(colors_shading) do
            preview_model:SetDirectionalLight(k, v)
          end
          preview_model:SetAmbientLight( Color(0,0,0) )
          
          local ent = preview_model.Entity
          if IsValid(ent) then
            if cls["skin"] then
              ent:SetSkin(cls["skin"])
            end
            
            for i = 0, 20 do
              if cls["bodygroup"..i] then
                ent:SetBodygroup(i, cls["bodygroup"..i])
              end
            end
            
            if cls["head"] != nil or cls["usehead"] then
              if HeadModel:find("male_head") or HeadModel:find("balaclava") then
                preview_model:BoneMerged(HeadModel, headtext)
              else
                preview_model:BoneMerged(HeadModel)
              end
            end

            if HairModel then
              preview_model:BoneMerged(HairModel)
            end
        
            if cls["headgear"] != nil then
              preview_model:BoneMerged(cls["headgear"])
            end
        
            if cls["hackerhat"] != nil then
              preview_model:BoneMerged(cls["hackerhat"])
            end
        
            if cls["headgearrandom"] != nil then
              preview_model:BoneMerged(cls["headgearrandom"])
            end
          end
          
          info_panel:Clear()
          
          local info_content = vgui.Create("DPanel", info_panel)
          info_content:Dock(TOP)
          info_content:SetTall(scrh * 0.370)
          
          info_content.Paint = function(self, w, h)
            if cls["team"] == TEAM_SCP then
              draw.DrawText(cls["name"], "MM_RoleName", scrw * 0.0052, scrh * 0.00926, color_white,TEXT_ALIGN_LEFT)
            else
              draw.DrawText(GetLangRole(cls.name), "MM_RoleName", scrw * 0.0052, scrh * 0.00926, color_white,TEXT_ALIGN_LEFT)
              draw.DrawText(L("l:scoreboard_level") .. ": " .. cls.level, "MM_Level", scrw * 0.0052, scrh * 0.037, color_white)
            end
            
            if cls.tasks then
              draw.DrawText(L("l:f2_objectives") .. "", "MM_Level", scrw * 0.0052, scrh * 0.1204, color_white)
              
              local tasks = L(cls.tasks)
              local y = scrh * 0.139
              surface.SetFont("MM_Level")
              local lines = {}
              local line = ""
              
              for word in tasks:gmatch("%S+") do
                local testLine = line .. (line == "" and "" or " ") .. word
                local tw = surface.GetTextSize(testLine)
                if tw > w - scrw * 0.0104 then
                  table.insert(lines, line)
                  line = word
                else
                  line = testLine
                end
              end
              table.insert(lines, line)
              
              for i, textLine in ipairs(lines) do
                draw.DrawText(textLine, "MM_Level", scrw * 0.0052, y + (i-1)*scrh * 0.0185, color_white)
              end
            end
          end
          
          if IsValid(select_btn) then
            select_btn:SetEnabled(cls.level <= LocalPlayer():GetNLevel())
          end
        end
        
        column = column + 1
        if column >= max_columns then
          column = 0
          row = row + 1
          y_offset = y_offset + scrh * 0.0833
          classes_panel:SetTall(math.max(scrh * 0.0926, y_offset + scrh * 0.0926))
        end
      end
    end
  end

  local faction_buttons = {}

  for i, faction_data in ipairs(faction_table) do
    local fac_button = vgui.Create("DButton", factions_panel)
    fac_button:Dock(TOP)
    fac_button:SetTall(scrh * 0.0463)
    fac_button:DockMargin(scrw * 0.0026, scrw * 0.0026, scrw * 0.0026, 0)
    fac_button:SetText("")
    
    fac_button.hoverScale = 1.0
    fac_button.targetScale = 1.0
    fac_button.animSpeed = 8
    fac_button.isHovered = false
    fac_button.clickScale = 1.0
    fac_button.clickAnimating = false
    fac_button.clickStartTime = 0
    fac_button.shakeOffset = 0
    fac_button.shakeIntensity = 0
    fac_button.shakeTime = 0
    fac_button.pulseAlpha = 0
    fac_button.pulseDir = 1
    fac_button.pulseSpeed = 3
    
    fac_button.Paint = function(self, w, h)
      local is_active = current_faction_index == i
      
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() and not is_active then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      local bg_color = is_active and Color(255,140,0,50) or Color(34,34,34,50)
      
      draw.RoundedBox(0, offsetX, offsetY, scaledW, scaledH, bg_color)
      SigmaYgliDraw(offsetX, offsetY, scaledW, scaledH, Color(255,255,255), scrh * 0.0156)
      
      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + scrw * 0.00104, offsetY + scrh * 0.00185, scaledW, scaledH)
      end
      
      -- Иконка фракции
      local icon_mat = Material(faction_data.icon, "smooth")
      surface.SetDrawColor(255,255,255)
      surface.SetMaterial(icon_mat)
      surface.DrawTexturedRect(offsetX + scrw * 0.0026, offsetY + scrw * 0.0026, scrw * 0.0208, scrw * 0.0208)
      
      draw.DrawText(faction_data.name, "ScoreboardContent", offsetX + scrw * 0.0286, offsetY + scrh * 0.0139, 
                    color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    fac_button.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      current_faction_index = i
      selected_class = nil
      preview_model:SetModel("")
      info_panel:Clear()
      CreateClassesPanel(faction_data, i)
      
      for idx, btn in pairs(faction_buttons) do
        if IsValid(btn) then
          btn:InvalidateLayout()
        end
      end
    end
    
    fac_button.OnCursorEntered = function(self)
      if current_faction_index ~= i then
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
          end
        end)
      end
    end
    
    faction_buttons[i] = fac_button
    
    if i == 1 then
      current_faction_index = i
      CreateClassesPanel(faction_data, i)
    end
  end
end


function OpenDonateMenu()
  local scrw, scrh = ScrW(), ScrH()
  
  local function AnimateButtonPress(btn)
      if not IsValid(btn) then return end
      
      local origX, origY = btn:GetPos()
      local origW, origH = btn:GetSize()
      
      btn:SetPos(origX, origY + scrh * 0.00185) -- 2/1080
      btn:SetSize(origW, origH - scrh * 0.00185) -- 2/1080
      
      timer.Simple(0.1, function()
          if IsValid(btn) then
              btn:SetPos(origX, origY)
              btn:SetSize(origW, origH)
          end
      end)
  end

  if IsValid(INTRO_PANEL.settings_frame) then
    INTRO_PANEL.settings_frame:Remove()
    INTRO_PANEL.settings_frame = nil
    return
  end

  local tbl_italia_brainrot = {
      "рублей", "рублей", "рублей", "рублей", "рублей", 
      "рублей", "рублей", "рублей", "рублей", "рублей",
      "бр-бр патапимов", "тралалело тралалей", 
      "примогемов", "тенге", "тубриков", "анонимусов"
  }
  
  local curency = table.Random(tbl_italia_brainrot)
  local doante_now = GetGlobalInt("DonateCount")

  local main_container = vgui.Create("DPanel", INTRO_PANEL)
  INTRO_PANEL.settings_frame = main_container
  main_container:SetSize(scrw * 0.735, scrh * 0.87) -- 1411x939
  main_container:SetPos(scrw * 0.0156, scrh * 0.1) -- 30/108
  
  main_container.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(self)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), scrh * 0.0156) -- 16.875/1080
    
    draw.DrawText(L("l:menu_balance") .. ": " .. LocalPlayer():IGSFunds() .. " " .. L("l:menu_rub"), 
                 "MM_Exp", w - scrw * 0.0052, scrh * 0.00926, color_white, TEXT_ALIGN_RIGHT) -- 10/1920, 10/1080
  end

  local categories_panel = vgui.Create("DScrollPanel", main_container)
  categories_panel:SetSize(scrw * 0.104, main_container:GetTall() - scrh * 0.0185) -- 200/1920, 20/1080
  categories_panel:SetPos(scrw * 0.0052, scrh * 0.00926) -- 10/1920, 10/1080
  
  categories_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  local sbar_cat = categories_panel:GetVBar()
  function sbar_cat:Paint(w, h) end
  function sbar_cat.btnUp:Paint(w, h) end
  function sbar_cat.btnDown:Paint(w, h) end
  function sbar_cat.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(scrw * 0.00313, 0, scrw * 0.00313, h/2) -- 6/1920
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(scrw * 0.00313, h/2, scrw * 0.00313, h/2) -- 6/1920
  end

  local content_panel = vgui.Create("DPanel", main_container)
  content_panel:SetSize(main_container:GetWide() - scrw * 0.12, main_container:GetTall() - scrh * 0.0185) -- 230/1920, 20/1080
  content_panel:SetPos(scrw * 0.115, scrh * 0.00926) -- 220/1920, 10/1080
  
  content_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  --local deposit_btn = vgui.Create("DButton", main_container)
  --deposit_btn:SetSize(scrw * 0.0625, scrh * 0.0156) -- 120/1920, 16.875/1080
  --deposit_btn:SetPos(main_container:GetWide() * 0.8, main_container:GetTall() * 0.0078) -- /1.25 = 0.8, /128 = 0.0078
  --deposit_btn:SetText("")
  --
  --deposit_btn.hoverScale = 1.0
  --deposit_btn.targetScale = 1.0
  --deposit_btn.animSpeed = 8
  --deposit_btn.isHovered = false
  --deposit_btn.clickScale = 1.0
  --deposit_btn.clickAnimating = false
  --deposit_btn.clickStartTime = 0
  --deposit_btn.shakeOffset = 0
  --deposit_btn.shakeIntensity = 0
  --deposit_btn.shakeTime = 0
  --deposit_btn.pulseAlpha = 0
  --deposit_btn.pulseDir = 1
  --deposit_btn.pulseSpeed = 3
  --
  --deposit_btn.Paint = function(self, w, h)
  --  if self:IsHovered() then
  --    self.targetScale = 1.05
  --    if not self.isHovered then
  --      self.shakeIntensity = 2
  --      self.shakeTime = CurTime()
  --      self.isHovered = true
  --    end
  --  else
  --    self.targetScale = 1.0
  --    self.isHovered = false
  --  end
  --  
  --  self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
  --  
  --  if self.shakeIntensity > 0 then
  --    local elapsed = CurTime() - self.shakeTime
  --    if elapsed < 0.3 then
  --      local decay = (0.3 - elapsed) / 0.3
  --      self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
  --    else
  --      self.shakeOffset = 0
  --      self.shakeIntensity = 0
  --    end
  --  end
  --  
  --  if self:IsHovered() then
  --    self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
  --    if self.pulseAlpha >= 1 then
  --      self.pulseAlpha = 1
  --      self.pulseDir = -1
  --    elseif self.pulseAlpha <= 0 then
  --      self.pulseAlpha = 0
  --      self.pulseDir = 1
  --    end
  --  else
  --    self.pulseAlpha = 0
  --  end
  --  
  --  if self.clickAnimating then
  --    local elapsed = CurTime() - self.clickStartTime
  --    if elapsed < 0.1 then
  --      self.clickScale = 0.92
  --    elseif elapsed < 0.2 then
  --      self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
  --    else
  --      self.clickAnimating = false
  --      self.clickScale = 1.0
  --    end
  --  end
  --  
  --  local totalScale = self.hoverScale * self.clickScale
  --  local centerX = w / 2
  --  local centerY = h / 2
  --  local scaledW = w * totalScale
  --  local scaledH = h * totalScale
  --  local offsetX = (w - scaledW) / 2 + self.shakeOffset
  --  local offsetY = (h - scaledH) / 2
  --  
  --  SigmaYgliDraw(0, 0, w, h, Color(255,255,255), scrh * 0.0156) -- 16.875/1080
--
  --  if not self.clickAnimating and self.pulseAlpha > 0 then
  --    local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
  --    surface.SetDrawColor(pulseColor)
  --    surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
  --    
  --    for i = 1, 2 do
  --      local glowAlpha = self.pulseAlpha * 20
  --      surface.SetDrawColor(255, 255, 255, glowAlpha)
  --      surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
  --    end
  --  end
--
  --  if self:IsHovered() then
  --    surface.SetDrawColor(0, 0, 0, 40)
  --    surface.DrawRect(offsetX + scrw * 0.00104, offsetY + scrh * 0.00185, scaledW, scaledH) -- 2/1920, 2/1080
  --  end
--
  --  draw.DrawText(L("l:menu_deposit"), "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5 - scrh * 0.0037, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) -- 4/1080
  --end

  --deposit_btn.DoClick = function(self)
  --  self.shakeIntensity = 4
  --  self.shakeTime = CurTime()
  --  self.clickAnimating = true
  --  self.clickStartTime = CurTime()
  --  self.pulseAlpha = 0
  --  
  --  AnimateButtonPress(self)
  --  Deposit2()
  --end
  --
  --deposit_btn.OnCursorEntered = function(self)
  --  sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
  --    if IsValid(station) then
  --      station:SetVolume(0.15)
  --      station:Play()
  --    end
  --  end)
  --end

  local current_category_index = 1
  local current_items_panel = nil
  local selected_item = nil
  local curlevel = 1

  local function CreateItemsPanel(category_data, category_index)
    if IsValid(current_items_panel) then
      current_items_panel:Remove()
    end

    local items_panel = vgui.Create("DScrollPanel", content_panel)
    current_items_panel = items_panel
    items_panel:SetSize(content_panel:GetWide(), content_panel:GetTall() - scrh * 0.074) -- 80/1080
    items_panel:SetPos(0, 0)

    local sbar = items_panel:GetVBar()
    function sbar:Paint(w, h) end
    function sbar.btnUp:Paint(w, h) end
    function sbar.btnDown:Paint(w, h) end
    function sbar.btnGrip:Paint(w, h)
      surface.SetDrawColor(color_white)
      surface.SetMaterial(grad2)
      surface.DrawTexturedRect(scrw * 0.00313, 0, scrw * 0.00313, h/2) -- 6/1920
      surface.SetMaterial(grad1)
      surface.DrawTexturedRect(scrw * 0.00313, h/2, scrw * 0.00313, h/2) -- 6/1920
    end

    local header = vgui.Create("DPanel", items_panel)
    header:Dock(TOP)
    header:SetTall(scrh * 0.0278) -- 30/1080
    header:DockMargin(0,0,0,scrh * 0.00926) -- 10/1080
    
    header.Paint = function(self, w, h)
      draw.DrawText(L(category_data.name), "MM_Exp", w/2, scrh * 0.00463, color_white, TEXT_ALIGN_CENTER) -- 5/1080
      surface.SetDrawColor(color_white)
      surface.DrawLine(scrw * 0.0104, h - scrh * 0.00185, w - scrw * 0.0104, h - scrh * 0.00185) -- 20/1920, 2/1080
    end

    for _, item in pairs(category_data.items) do
      local panel = vgui.Create("DPanel", items_panel)
      panel:Dock(TOP)
      panel:SetTall(scrh * 0.074) -- 80/1080
      panel:DockMargin(0,0,0,scrh * 0.00926) -- 10/1080
      panel.item = item
      
      panel.Paint = function(self, w, h)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,30))
        
        if selected_item == self then
          surface.SetDrawColor(255,255,255,50)
          surface.DrawRect(0,0,w,h)
          SigmaYgliDraw(0, 0, w, h, Color(255,255,255), scrh * 0.0078) -- 8.4375/1080
        end
        
        if self.item.icon then
          surface.SetDrawColor(255,255,255)
          surface.SetMaterial(self.item.icon)
          surface.DrawTexturedRect(scrw * 0.0052, scrh * 0.00926, scrw * 0.03125, scrh * 0.0556) -- 10/1920, 10/1080, 60/1920, 60/1080
        end
        
        local name = L(self.item.name)
        draw.DrawText(name, "MM_Exp", scrw * 0.0417, scrh * 0.00926, color_white) -- 80/1920, 10/1080
        
        local predesc = self.item.predesc or ""
        draw.DrawText(predesc, "ScoreboardContent", scrw * 0.0417, scrh * 0.0324, Color(255,140,0)) -- 80/1920, 35/1080
        
        if self.item.ispremcock or self.item.islevelcock then
          draw.DrawText(L("l:donate_click_for_info"), "ScoreboardContent", scrw * 0.0417, scrh * 0.0463, Color(200,200,200)) -- 80/1920, 50/1080
        end
      end
      
      local select_btn = vgui.Create("DButton", panel)
      select_btn:Dock(FILL)
      select_btn:SetText("")
      select_btn.Paint = function() end
      
      select_btn.DoClick = function()
        selected_item = panel
        
        if IsValid(level_slider) then level_slider:Remove() end
        if IsValid(level_display) then level_display:Remove() end
        
        if panel.item.islevelcock then
          local function UpdateLevelPrice()
            local price = CalculateRequiredMoneyForLevel(LocalPlayer():GetNLevel(), curlevel)
            if IsValid(level_display) then
              level_display:SetText(L("l:donate_howmanylevels") .. ": " .. curlevel .. " | " .. 
                                   L("l:donate_willcostyou") .. ": " .. price .. "₽")
            end
          end
          
          level_slider = vgui.Create("DNumSlider", content_panel)
          level_slider:SetPos(scrw * 0.0104, content_panel:GetTall() - scrh * 0.139) -- 20/1920, 150/1080
          level_slider:SetSize(content_panel:GetWide() - scrw * 0.0208, scrh * 0.037) -- 40/1920, 40/1080
          level_slider:SetText(L("l:donate_levels_count"))
          level_slider:SetMin(1)
          level_slider:SetMax(100)
          level_slider:SetValue(curlevel)
          level_slider:SetDecimals(0)
          
          level_slider.OnValueChanged = function(self, value)
            curlevel = math.Round(value)
            UpdateLevelPrice()
          end
          
          level_display = vgui.Create("DLabel", content_panel)
          level_display:SetPos(scrw * 0.0104, content_panel:GetTall() - scrh * 0.0926) -- 20/1920, 100/1080
          level_display:SetSize(content_panel:GetWide() - scrw * 0.0208, scrh * 0.0278) -- 40/1920, 30/1080
          level_display:SetFont("ScoreboardContent")
          UpdateLevelPrice()
          
        elseif panel.item.ispremcock then
          local function UpdatePremPrice()
            local price = CalculateRequiredMoneyForLevel2(LocalPlayer():GetNLevel(), curlevel)
            if IsValid(level_display) then
              level_display:SetText(L("l:donate_howmanylevels2") .. ": " .. curlevel .. " | " .. 
                                   L("l:donate_willcostyou2") .. ": " .. price .. "₽")
            end
          end
          
          level_slider = vgui.Create("DNumSlider", content_panel)
          level_slider:SetPos(scrw * 0.0104, content_panel:GetTall() - scrh * 0.139) -- 20/1920, 150/1080
          level_slider:SetSize(content_panel:GetWide() - scrw * 0.0208, scrh * 0.037) -- 40/1920, 40/1080
          level_slider:SetText(L("l:donate_prem_days"))
          level_slider:SetMin(1)
          level_slider:SetMax(365)
          level_slider:SetValue(curlevel)
          level_slider:SetDecimals(0)
          
          level_slider.OnValueChanged = function(self, value)
            curlevel = math.Round(value)
            UpdatePremPrice()
          end
          
          level_display = vgui.Create("DLabel", content_panel)
          level_display:SetPos(scrw * 0.0104, content_panel:GetTall() - scrh * 0.0926) -- 20/1920, 100/1080
          level_display:SetSize(content_panel:GetWide() - scrw * 0.0208, scrh * 0.0278) -- 40/1920, 30/1080
          level_display:SetFont("ScoreboardContent")
          UpdatePremPrice()
        end
      end
    end

    return items_panel
  end

  local purchase_btn = vgui.Create("DButton", content_panel)
  purchase_btn:SetSize(scrw * 0.0781, scrh * 0.037) -- 150/1920, 40/1080
  purchase_btn:SetPos(content_panel:GetWide() - scrw * 0.0885, content_panel:GetTall() - scrh * 0.0463) -- 170/1920, 50/1080
  purchase_btn:SetText("")
  purchase_btn:SetEnabled(false)
  
  purchase_btn.hoverScale = 1.0
  purchase_btn.targetScale = 1.0
  purchase_btn.animSpeed = 8
  purchase_btn.isHovered = false
  purchase_btn.clickScale = 1.0
  purchase_btn.clickAnimating = false
  purchase_btn.clickStartTime = 0
  purchase_btn.shakeOffset = 0
  purchase_btn.shakeIntensity = 0
  purchase_btn.shakeTime = 0
  purchase_btn.pulseAlpha = 0
  purchase_btn.pulseDir = 1
  purchase_btn.pulseSpeed = 3
  
  purchase_btn.Paint = function(self, w, h)
    local enabled = self:IsEnabled()
    
    if enabled and self:IsHovered() then
      self.targetScale = 1.05
      if not self.isHovered then
        self.shakeIntensity = 2
        self.shakeTime = CurTime()
        self.isHovered = true
      end
    else
      self.targetScale = 1.0
      self.isHovered = false
    end
    
    self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
    
    if self.shakeIntensity > 0 then
      local elapsed = CurTime() - self.shakeTime
      if elapsed < 0.3 then
        local decay = (0.3 - elapsed) / 0.3
        self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
      else
        self.shakeOffset = 0
        self.shakeIntensity = 0
      end
    end
    
    if enabled and self:IsHovered() then
      self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
      if self.pulseAlpha >= 1 then
        self.pulseAlpha = 1
        self.pulseDir = -1
      elseif self.pulseAlpha <= 0 then
        self.pulseAlpha = 0
        self.pulseDir = 1
      end
    else
      self.pulseAlpha = 0
    end
    
    if self.clickAnimating then
      local elapsed = CurTime() - self.clickStartTime
      if elapsed < 0.1 then
        self.clickScale = 0.92
      elseif elapsed < 0.2 then
        self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
      else
        self.clickAnimating = false
        self.clickScale = 1.0
      end
    end
    
    local totalScale = self.hoverScale * self.clickScale
    local scaledW = w * totalScale
    local scaledH = h * totalScale
    local offsetX = (w - scaledW) / 2 + self.shakeOffset
    local offsetY = (h - scaledH) / 2
    
    local bgColor = enabled and Color(255,140,0,100) or Color(100,100,100,50)
    draw.RoundedBox(0, offsetX, offsetY, scaledW, scaledH, bgColor)
    
    if enabled then
      SigmaYgliDraw(offsetX, offsetY, scaledW, scaledH, Color(255,255,255), scrh * 0.0078) -- 8.4375/1080
      
      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + scrw * 0.00104, offsetY + scrh * 0.00185, scaledW, scaledH) -- 2/1920, 2/1080
      end
    end

    local textColor = enabled and color_white or Color(150,150,150)
    draw.DrawText("Купить", "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5 - scrh * 0.0037, 
                  textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) -- 4/1080
  end

  purchase_btn.DoClick = function(self)
    if not selected_item then return end
    
    self.shakeIntensity = 4
    self.shakeTime = CurTime()
    self.clickAnimating = true
    self.clickStartTime = CurTime()
    self.pulseAlpha = 0
    
    AnimateButtonPress(self)
    
    local item = selected_item.item
    if item.islevelcock then
      net.Start("fastbuymehouse")
      net.WriteUInt(curlevel, 8)
      net.SendToServer()
    elseif item.ispremcock then
      if curlevel > 0 then
        net.Start("fastbuymehouse1")
        net.WriteUInt(curlevel, 8)
        net.SendToServer()
      end
    elseif item.uid ~= nil then
      IGS.Purchase(item.uid)
    end
    
    if IsValid(INTRO_PANEL.settings_frame) then
      INTRO_PANEL.settings_frame:AlphaTo(0, 0.5, 0, function()
        INTRO_PANEL.settings_frame:Remove()
        INTRO_PANEL.settings_frame = nil
      end)
    end
  end
  
  purchase_btn.OnCursorEntered = function(self)
    if self:IsEnabled() then
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
  end

  local category_buttons = {}
  local default_category_index = nil

  for i, category_data in ipairs(donatelist.categories) do
    local cat_button = vgui.Create("DButton", categories_panel)
    cat_button:Dock(TOP)
    cat_button:SetTall(scrh * 0.037) -- 40/1080
    cat_button:DockMargin(scrw * 0.0026, scrw * 0.0026, scrw * 0.0026, 0) -- 5/1920
    cat_button:SetText("")
    
    cat_button.hoverScale = 1.0
    cat_button.targetScale = 1.0
    cat_button.animSpeed = 8
    cat_button.isHovered = false
    cat_button.clickScale = 1.0
    cat_button.clickAnimating = false
    cat_button.clickStartTime = 0
    cat_button.shakeOffset = 0
    cat_button.shakeIntensity = 0
    cat_button.shakeTime = 0
    cat_button.pulseAlpha = 0
    cat_button.pulseDir = 1
    cat_button.pulseSpeed = 3
    
    cat_button.Paint = function(self, w, h)
      local is_active = current_category_index == i
      
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() and not is_active then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      local bg_color = is_active and Color(255,140,0,50) or Color(34,34,34,50)
      
      draw.RoundedBox(0, offsetX, offsetY, scaledW, scaledH, bg_color)
      SigmaYgliDraw(offsetX, offsetY, scaledW, scaledH, Color(255,255,255), scrh * 0.0156) -- 16.875/1080
      
      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + scrw * 0.00104, offsetY + scrh * 0.00185, scaledW, scaledH) -- 2/1920, 2/1080
      end
      
      draw.DrawText(L(category_data.name), "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5 - scrh * 0.0037, 
                    color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) -- 4/1080
    end
    
    cat_button.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      current_category_index = i
      selected_item = nil
      purchase_btn:SetEnabled(false)
      CreateItemsPanel(category_data, i)
      
      for idx, btn in pairs(category_buttons) do
        if IsValid(btn) then
          btn:InvalidateLayout()
        end
      end
    end
    
    cat_button.OnCursorEntered = function(self)
      if current_category_index ~= i then
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
          end
        end)
      end
    end
    
    category_buttons[i] = cat_button
    
    if i == 1 then
      default_category_index = i
    end
  end

  if default_category_index then
    current_category_index = default_category_index
    CreateItemsPanel(donatelist.categories[default_category_index], default_category_index)
  end
end

function OpenConfigMenu()
  local scrw, scrh = ScrW(), ScrH()
  
  local function AnimateButtonPress(btn)
      if not IsValid(btn) then return end
      
      local origX, origY = btn:GetPos()
      local origW, origH = btn:GetSize()
      
      btn:SetPos(origX, origY + 2)
      btn:SetSize(origW, origH - 2)
      
      timer.Simple(0.1, function()
          if IsValid(btn) then
              btn:SetPos(origX, origY)
              btn:SetSize(origW, origH)
          end
      end)
  end

  if IsValid(INTRO_PANEL.settings_frame) then
    INTRO_PANEL.settings_frame:Remove()
    INTRO_PANEL.settings_frame = nil
    return
  end

  local main_container = vgui.Create("DPanel", INTRO_PANEL)
  INTRO_PANEL.settings_frame = main_container
  main_container:SetSize(scrw / 1.36, scrh/1.15)
  main_container:SetPos(scrw/64, scrh/10)
  
  main_container.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(self)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
  end

  local categories_panel = vgui.Create("DScrollPanel", main_container)
  categories_panel:SetSize(200, main_container:GetTall() - 10)
  categories_panel:SetPos(5, 5)
  
  categories_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  local sbar_cat = categories_panel:GetVBar()
  function sbar_cat:Paint(w, h) end
  function sbar_cat.btnUp:Paint(w, h) end
  function sbar_cat.btnDown:Paint(w, h) end
  function sbar_cat.btnGrip:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(grad2)
    surface.DrawTexturedRect(6, 0, 6, h/2)
    surface.SetMaterial(grad1)
    surface.DrawTexturedRect(6, h/2, 6, h/2)
  end

  local content_panel = vgui.Create("DPanel", main_container)
  content_panel:SetSize(main_container:GetWide() - 215, main_container:GetTall() - 10)
  content_panel:SetPos(210, 5)
  
  content_panel.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,50))
  end

  local current_category_index = 1 
  local current_settings_panel = nil

    local function choicepanel(choices, convar)
    if IsValid(choices_panel_settings) then choices_panel_settings:Remove() end
    choices_panel_settings = vgui.Create("DScrollPanel", INTRO_PANEL)
    local x, y = gui.MousePos()
    --x = math.min(x, INTRO_PANEL.settings_frame:GetX())

    choices_panel_settings:SetSize(80,200)
    choices_panel_settings:SetPos(x - 50, y + 50)

    for _, value in pairs(choices) do
      local apply = vgui.Create("DButton", choices_panel_settings)
      apply:Dock(TOP)
      apply:SetSize(80, 30)
      apply:SetText("")
      
      apply.hoverScale = 1.0
      apply.targetScale = 1.0
      apply.animSpeed = 8
      apply.isHovered = false
      apply.clickScale = 1.0
      apply.clickAnimating = false
      apply.clickStartTime = 0
      apply.shakeOffset = 0
      apply.shakeIntensity = 0
      apply.shakeTime = 0
      apply.pulseAlpha = 0
      apply.pulseDir = 1
      apply.pulseSpeed = 3
      
      apply.Paint = function(self, w, h)
        if self:IsHovered() then
          self.targetScale = 1.05
          if not self.isHovered then
            self.shakeIntensity = 2
            self.shakeTime = CurTime()
            self.isHovered = true
          end
        else
          self.targetScale = 1.0
          self.isHovered = false
        end
        
        self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
        
        if self.shakeIntensity > 0 then
          local elapsed = CurTime() - self.shakeTime
          if elapsed < 0.3 then
            local decay = (0.3 - elapsed) / 0.3
            self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
          else
            self.shakeOffset = 0
            self.shakeIntensity = 0
          end
        end
        
        if self:IsHovered() then
          self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
          if self.pulseAlpha >= 1 then
            self.pulseAlpha = 1
            self.pulseDir = -1
          elseif self.pulseAlpha <= 0 then
            self.pulseAlpha = 0
            self.pulseDir = 1
          end
        else
          self.pulseAlpha = 0
        end
        
        if self.clickAnimating then
          local elapsed = CurTime() - self.clickStartTime
          if elapsed < 0.1 then
            self.clickScale = 0.92
          elseif elapsed < 0.2 then
            self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
          else
            self.clickAnimating = false
            self.clickScale = 1.0
          end
        end
        
        local totalScale = self.hoverScale * self.clickScale
        local centerX = w / 2
        local centerY = h / 2
        local scaledW = w * totalScale
        local scaledH = h * totalScale
        local offsetX = (w - scaledW) / 2 + self.shakeOffset
        local offsetY = (h - scaledH) / 2
        
        --drawmat(offsetX, offsetY, scaledW, 1, gradients)
        --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)

        if not self.clickAnimating and self.pulseAlpha > 0 then
          local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
          surface.SetDrawColor(pulseColor)
          surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
          
          for i = 1, 2 do
            local glowAlpha = self.pulseAlpha * 20
            surface.SetDrawColor(255, 255, 255, glowAlpha)
            surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
          end
        end

        if self:IsHovered() then
          surface.SetDrawColor(0, 0, 0, 40)
          surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
        end

        local text = translate_translations[value] or value
        draw.DrawText(text, "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end

      apply.Think = function(self)
      end

      apply.DoClick = function(self)
        self.shakeIntensity = 4
        self.shakeTime = CurTime()
        self.clickAnimating = true
        self.clickStartTime = CurTime()
        self.pulseAlpha = 0
        
        AnimateButtonPress(self)
        GetConVar(convar):SetString(value)
        if IsValid(choices_panel_settings) then
          choices_panel_settings:Remove()
        end
      end
      
      apply.OnCursorEntered = function(self)
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
          end
        end)
      end
      
      apply.OnCursorExited = function(self)
        self.pulseAlpha = 0
        self.shakeIntensity = 0
      end
    end
  end

  local function create_prefix_panel(data)
    if IsValid(COLOR_PANEL_SETTINGS) then 
        COLOR_PANEL_SETTINGS:Remove()
        return
    end

    COLOR_PANEL_SETTINGS = vgui.Create("DFrame", INTRO_PANEL)
    COLOR_PANEL_SETTINGS:SetSize(300,400)
    COLOR_PANEL_SETTINGS:Center()
    COLOR_PANEL_SETTINGS:ShowCloseButton(false)
    COLOR_PANEL_SETTINGS:MakePopup()

    EDITABLEBAPENL = vgui.Create("DTextEntry", COLOR_PANEL_SETTINGS)
    EDITABLEBAPENL:SetPos(10, 325)
    EDITABLEBAPENL:SetSize(280, 20)
    EDITABLEBAPENL:SetFont("ChatFont_new")
    EDITABLEBAPENL:SetText(data.prefix)

    local visible_panel = vgui.Create("DPanel", COLOR_PANEL_SETTINGS)
    visible_panel:SetPos(10, 300)
    visible_panel:SetSize(100,25)
    visible_panel.Paint = function() draw.DrawText("Enabled", "ChatFont_new", 30, 4) end
    local visible = vgui.Create("DCheckBox", visible_panel)
    visible:SetSize(25,25)
    visible:SetValue(data.enabled)

    visible.OnChange = function(self, val) data.enabled = val end

    local rainbow_panel = vgui.Create("DPanel", COLOR_PANEL_SETTINGS)
    rainbow_panel:SetPos(110, 300)
    rainbow_panel:SetSize(100,25)
    rainbow_panel.Paint = function() draw.DrawText("Rainbow", "ChatFont_new", 30, 4) end
    local rainbow = vgui.Create("DCheckBox", rainbow_panel)
    rainbow:SetSize(25,25)
    rainbow:SetValue(data.rainbow)

    rainbow.OnChange = function(self, val) data.rainbow = val end

    EDITABLEBAPENL.OnTextChanged = function(self)
      local val = self:GetText()
      if utf8.len(val) > 20 then
        self:SetText(utf8.sub(val, 0, 20))
      end
    end

    local colt = string.Explode(",", data.color)
    local color = Color(tonumber(colt[1]),tonumber(colt[2]),tonumber(colt[3]))

    local col = vgui.Create("DColorCombo", COLOR_PANEL_SETTINGS)
    col:SetSize(300,250)
    col:SetColor(color)

    COLOR_PANEL_SETTINGS.Paint = function(self, w, h)
      local mycol = col:GetColor()
      draw.DrawText("RGB: "..mycol.r..","..mycol.g..","..mycol.b, "BudgetLabel", w,3, mycol, TEXT_ALIGN_RIGHT)
    end

    local apply = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    apply:SetSize(80, 30)
    apply:SetPos(50,350)
    apply:SetText("")
    
    apply.hoverScale = 1.0
    apply.targetScale = 1.0
    apply.animSpeed = 8
    apply.isHovered = false
    apply.clickScale = 1.0
    apply.clickAnimating = false
    apply.clickStartTime = 0
    apply.shakeOffset = 0
    apply.shakeIntensity = 0
    apply.shakeTime = 0
    apply.pulseAlpha = 0
    apply.pulseDir = 1
    apply.pulseSpeed = 3
    
    apply.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      drawmat(offsetX, offsetY, scaledW, 1, gradients)
      drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end

      draw.DrawText("APPLY", "ScoreboardContent", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    apply.Think = function(self)
    end

    apply.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      
      local color = col:GetColor()
      data.color = tostring(color.r)..","..tostring(color.g)..","..tostring(color.b)
      data.prefix = EDITABLEBAPENL:GetText()
      file.Write("breach_prefix_settings.txt", util.TableToJSON(data, true))
      send_prefix_data()
      if IsValid(pub_text_panel) and IsValid(pub_text_panel.prefix) then
        pub_text_panel.prefix:SizeToContents() 
      end
      
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    apply.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    apply.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end

    local cancel = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    cancel:SetSize(80, 30)
    cancel:SetPos(300-80-50,350)
    cancel:SetText("")
    
    cancel.hoverScale = 1.0
    cancel.targetScale = 1.0
    cancel.animSpeed = 8
    cancel.isHovered = false
    cancel.clickScale = 1.0
    cancel.clickAnimating = false
    cancel.clickStartTime = 0
    cancel.shakeOffset = 0
    cancel.shakeIntensity = 0
    cancel.shakeTime = 0
    cancel.pulseAlpha = 0
    cancel.pulseDir = 1
    cancel.pulseSpeed = 3
    
    cancel.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      drawmat(offsetX, offsetY, scaledW, 1, gradients)
      drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end

      draw.DrawText("CANCEL", "ScoreboardContent", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    cancel.Think = function(self)
    end

    cancel.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    cancel.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    cancel.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end
  end

  local function create_color_panel(color)
    if IsValid(COLOR_PANEL_SETTINGS) then 
        COLOR_PANEL_SETTINGS:Remove()
        return
    end

    COLOR_PANEL_SETTINGS = vgui.Create("DPanel", INTRO_PANEL)
    COLOR_PANEL_SETTINGS:SetSize(300,300)
    COLOR_PANEL_SETTINGS:Center()

    local convar = GetConVar("breach_config_name_color")

    local col = vgui.Create("DColorCombo", COLOR_PANEL_SETTINGS)
    col:SetSize(300,250)
    col:SetColor(color)

    COLOR_PANEL_SETTINGS.Paint = function(self, w, h)
      local mycol = col:GetColor()
      draw.RoundedBox(0,5,h-45,40,40,mycol)
      draw.DrawText("RGB: "..mycol.r..","..mycol.g..","..mycol.b, "MM_Exp", w,3, mycol, TEXT_ALIGN_RIGHT)
    end

    local apply = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    apply:SetSize(80, 30)
    apply:SetPos(90,260)
    apply:SetText("")
    
    apply.hoverScale = 1.0
    apply.targetScale = 1.0
    apply.animSpeed = 8
    apply.isHovered = false
    apply.clickScale = 1.0
    apply.clickAnimating = false
    apply.clickStartTime = 0
    apply.shakeOffset = 0
    apply.shakeIntensity = 0
    apply.shakeTime = 0
    apply.pulseAlpha = 0
    apply.pulseDir = 1
    apply.pulseSpeed = 3
    
    apply.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      --drawmat(offsetX, offsetY, scaledW, 1, gradients)
      --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end
      SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
      draw.DrawText("APPLY", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    apply.Think = function(self)
    end

    apply.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      local col = col:GetColor()
      convar:SetString(tostring(col.r)..","..tostring(col.g)..","..tostring(col.b))
      
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    apply.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    apply.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end

    local cancel = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    cancel:SetSize(80, 30)
    cancel:SetPos(180,260)
    cancel:SetText("")
    
    cancel.hoverScale = 1.0
    cancel.targetScale = 1.0
    cancel.animSpeed = 8
    cancel.isHovered = false
    cancel.clickScale = 1.0
    cancel.clickAnimating = false
    cancel.clickStartTime = 0
    cancel.shakeOffset = 0
    cancel.shakeIntensity = 0
    cancel.shakeTime = 0
    cancel.pulseAlpha = 0
    cancel.pulseDir = 1
    cancel.pulseSpeed = 3
    
    cancel.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      --drawmat(offsetX, offsetY, scaledW, 1, gradients)
      --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end
      SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
      draw.DrawText("CANCEL", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    cancel.Think = function(self)
    end

    cancel.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    cancel.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    cancel.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end
  end

  local function hair_color_panel(color)
    if IsValid(COLOR_PANEL_SETTINGS) then 
        COLOR_PANEL_SETTINGS:Remove()
        return
    end

    COLOR_PANEL_SETTINGS = vgui.Create("DPanel", INTRO_PANEL)
    COLOR_PANEL_SETTINGS:SetSize(300,300)
    COLOR_PANEL_SETTINGS:Center()

    local convar = GetConVar("breach_config_hair_color")

    local col = vgui.Create("DColorCombo", COLOR_PANEL_SETTINGS)
    col:SetSize(300,250)
    col:SetColor(color)

    COLOR_PANEL_SETTINGS.Paint = function(self, w, h)
      local mycol = col:GetColor()
      draw.RoundedBox(0,5,h-45,40,40,mycol)
      draw.DrawText("RGB: "..mycol.r..","..mycol.g..","..mycol.b, "MM_Exp", w,3, mycol, TEXT_ALIGN_RIGHT)
    end

    local apply = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    apply:SetSize(80, 30)
    apply:SetPos(90,260)
    apply:SetText("")
    
    apply.hoverScale = 1.0
    apply.targetScale = 1.0
    apply.animSpeed = 8
    apply.isHovered = false
    apply.clickScale = 1.0
    apply.clickAnimating = false
    apply.clickStartTime = 0
    apply.shakeOffset = 0
    apply.shakeIntensity = 0
    apply.shakeTime = 0
    apply.pulseAlpha = 0
    apply.pulseDir = 1
    apply.pulseSpeed = 3
    
    apply.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      --drawmat(offsetX, offsetY, scaledW, 1, gradients)
      --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end

      draw.DrawText("APPLY", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    end

    apply.Think = function(self)
    end

    apply.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      local col = col:GetColor()
      convar:SetString(tostring(col.r)..","..tostring(col.g)..","..tostring(col.b))
      
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    apply.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    apply.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end

    local cancel = vgui.Create("DButton", COLOR_PANEL_SETTINGS)
    cancel:SetSize(80, 30)
    cancel:SetPos(180,260)
    cancel:SetText("")
    
    cancel.hoverScale = 1.0
    cancel.targetScale = 1.0
    cancel.animSpeed = 8
    cancel.isHovered = false
    cancel.clickScale = 1.0
    cancel.clickAnimating = false
    cancel.clickStartTime = 0
    cancel.shakeOffset = 0
    cancel.shakeIntensity = 0
    cancel.shakeTime = 0
    cancel.pulseAlpha = 0
    cancel.pulseDir = 1
    cancel.pulseSpeed = 3
    
    cancel.Paint = function(self, w, h)
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      --drawmat(offsetX, offsetY, scaledW, 1, gradients)
      --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end
      SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
      draw.DrawText("CANCEL", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    cancel.Think = function(self)
    end

    cancel.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      AnimateButtonPress(self)
      if IsValid(COLOR_PANEL_SETTINGS) then
        COLOR_PANEL_SETTINGS:Remove()
      end
    end
    
    cancel.OnCursorEntered = function(self)
      sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
          station:SetVolume(0.15)
          station:Play()
        end
      end)
    end
    
    cancel.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end
  end

  local function CreateSettingsPanel(category_data, category_index)
    if IsValid(current_settings_panel) then
      current_settings_panel:Remove()
    end

    local settings_panel = vgui.Create("DScrollPanel", content_panel)
    current_settings_panel = settings_panel
    settings_panel:SetSize(content_panel:GetWide(), content_panel:GetTall())
    settings_panel:SetPos(0, 0)

    local sbar = settings_panel:GetVBar()
    function sbar:Paint(w, h) end
    function sbar.btnUp:Paint(w, h) end
    function sbar.btnDown:Paint(w, h) end
    function sbar.btnGrip:Paint(w, h)
      surface.SetDrawColor(color_white)
      surface.SetMaterial(grad2)
      surface.DrawTexturedRect(6, 0, 6, h/2)
      surface.SetMaterial(grad1)
      surface.DrawTexturedRect(6, h/2, 6, h/2)
    end

    local header = vgui.Create("DPanel", settings_panel)
    header:Dock(TOP)
    header:SetTall(30)
    header:DockMargin(0,0,0,10)
    
    local clr_text = color_white
    if category_data.premium then
      clr_text = Color(255,215,0)
    end
    
    header.Paint = function(self, w, h)
      draw.DrawText(L(category_data.name), "MM_Exp", w/2, 5, clr_text, TEXT_ALIGN_CENTER)
      surface.SetDrawColor(color_white)
      surface.DrawLine(20, h-2, w-20, h-2)
    end

    for _, data in pairs(category_data.settings) do
      if data.premium and !LocalPlayer():IsPremium() then continue end
      if data.checkplayer and !data.checkplayer[LocalPlayer():SteamID64()] and !LocalPlayer():IsSuperAdmin() then continue end
      if data.hair and !LEGACY_HAIRCOLOR[LocalPlayer():SteamID64()] then continue end
      if data.xmasgloves and LocalPlayer():GetNWInt("gloves_xmas") == 0 then continue end
      local convar = GetConVar(data.cvar)

      if data.type == "unique" then
        data.createpanel(settings_panel)
      elseif data.type == "bind" then
        local panel = vgui.Create("DPanel",settings_panel)
        local swap = vgui.Create("DBinder", panel)
        panel:Dock(TOP)
        panel:SetSize(0,40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
          draw.DrawText(L(data.name), "MM_Exp", 140, 5)
          if swap.editmode then
            draw.DrawText(BREACH.TranslateString"l:menu_cancel", "MM_Exp", 140, 20)
          end
        end

        swap:SetSize(120, 30)
        swap:SetPos(10,5)
        swap:SetText("")
        
        swap.hoverScale = 1.0
        swap.targetScale = 1.0
        swap.animSpeed = 8
        swap.isHovered = false
        swap.clickScale = 1.0
        swap.clickAnimating = false
        swap.clickStartTime = 0
        swap.shakeOffset = 0
        swap.shakeIntensity = 0
        swap.shakeTime = 0
        swap.pulseAlpha = 0
        swap.pulseDir = 1
        swap.pulseSpeed = 3
        
        swap.Paint = function(self, w, h)
          if self:IsHovered() then
            self.targetScale = 1.05
            if not self.isHovered then
              self.shakeIntensity = 2
              self.shakeTime = CurTime()
              self.isHovered = true
            end
          else
            self.targetScale = 1.0
            self.isHovered = false
          end
          
          self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
          
          if self.shakeIntensity > 0 then
            local elapsed = CurTime() - self.shakeTime
            if elapsed < 0.3 then
              local decay = (0.3 - elapsed) / 0.3
              self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
            else
              self.shakeOffset = 0
              self.shakeIntensity = 0
            end
          end
          
          if self:IsHovered() then
            self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
            if self.pulseAlpha >= 1 then
              self.pulseAlpha = 1
              self.pulseDir = -1
            elseif self.pulseAlpha <= 0 then
              self.pulseAlpha = 0
              self.pulseDir = 1
            end
          else
            self.pulseAlpha = 0
          end
          
          if self.clickAnimating then
            local elapsed = CurTime() - self.clickStartTime
            if elapsed < 0.1 then
              self.clickScale = 0.92
            elseif elapsed < 0.2 then
              self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
            else
              self.clickAnimating = false
              self.clickScale = 1.0
            end
          end
          
          local totalScale = self.hoverScale * self.clickScale
          local centerX = w / 2
          local centerY = h / 2
          local scaledW = w * totalScale
          local scaledH = h * totalScale
          local offsetX = (w - scaledW) / 2 + self.shakeOffset
          local offsetY = (h - scaledH) / 2
          
          --drawmat(offsetX, offsetY, scaledW, 1, gradients)
          --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

          --surface.SetDrawColor(color_white)
          --surface.SetMaterial(grad2)
          --surface.DrawTexturedRect(offsetX+1, offsetY, 1, scaledH/2)
          --surface.SetMaterial(grad1)
          --surface.DrawTexturedRect(offsetX+1, offsetY+scaledH/2, 1, scaledH/2)
  --
          --surface.SetDrawColor(color_white)
          --surface.SetMaterial(grad2)
          --surface.DrawTexturedRect(offsetX+scaledW-1, offsetY, 1, scaledH/2)
          --surface.SetMaterial(grad1)
          --surface.DrawTexturedRect(offsetX+scaledW-1, offsetY+scaledH/2, 1, scaledH/2)
          SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
          if not self.clickAnimating and self.pulseAlpha > 0 then
            local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
            surface.SetDrawColor(pulseColor)
            surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
            
            for i = 1, 2 do
              local glowAlpha = self.pulseAlpha * 20
              surface.SetDrawColor(255, 255, 255, glowAlpha)
              surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
            end
          end

          if self:IsHovered() then
            surface.SetDrawColor(0, 0, 0, 40)
            surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
          end

          if self.editmode then
            draw.DrawText(BREACH.TranslateString"l:menu_press_any_key", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
          else
            draw.DrawText(input.GetKeyName(convar:GetInt()):upper(), "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
          end
        end

        swap.DoClick = function(self)
          self.shakeIntensity = 4
          self.shakeTime = CurTime()
          self.clickAnimating = true
          self.clickStartTime = CurTime()
          self.pulseAlpha = 0
          
          AnimateButtonPress(self)
          swap.editmode = true
          input.StartKeyTrapping()
          swap.Trapping = true
        end

        swap.OnChange = function(self, new)
          swap.editmode = false
          swap:SetText("")
          if new != KEY_END and isstring(input.GetKeyName(new)) then
            convar:SetInt(new)
          end
        end
        
        swap.OnCursorEntered = function(self)
          sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
            end
          end)
        end
        
        swap.OnCursorExited = function(self)
          self.pulseAlpha = 0
          self.shakeIntensity = 0
        end
      elseif data.type == "slider" then
        local panel = vgui.Create("DPanel",settings_panel)
        panel.lerp = (convar:GetInt()-data.min)/(data.max - data.min)
        panel:Dock(TOP)
        panel:SetTall(40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
          draw.DrawText(L(data.name), "ScoreboardContent", w/2, 2, nil, TEXT_ALIGN_CENTER)
          draw.DrawText(tostring(math.floor(convar:GetInt())), "ScoreboardContent", 35, 2, nil, TEXT_ALIGN_CENTER)

          local value = (convar:GetInt()-data.min)/(data.max - data.min)
          draw.RoundedBox(0, 20, h-17, w-40, 10, gray_clr)
          draw.RoundedBox(0, 20, h-17, (w-40)*value, 10, color_white)
          surface.SetDrawColor(color_white)
          surface.DrawOutlinedRect(18, h-19, w-36, 14, 1)
        end

        local button = vgui.Create("DButton",panel)
        button:SetSize(panel:GetWide() * 24, panel:GetTall())
        button:SetText("")
        button.Paint = function() end
        button.Activated = false

        button.OnMousePressed = function(self)
          self.savex, self.savey = gui.MousePos()
          self:SetCursor("blank")
          self.CurValue = convar:GetInt()
          self.Activated = true
        end

        button.OnMouseReleased = function(self)
          self:SetCursor("hand")
          self.Activated = false
        end

        button.Think = function(self)
          if !self:IsHovered() and self.Activated and !input.IsMouseDown(MOUSE_LEFT) then self:OnMouseReleased() end
          if self.Activated then
            self.CurValue = self.CurValue - (self.savex - gui.MousePos())*0.05
            if math.floor(convar:GetInt()) != math.floor(math.Clamp(self.CurValue, data.min, data.max)) and (!button.sndcd or button.sndcd <= SysTime()) then
              button.sndcd = SysTime() + 0.05
              sound.PlayFile( "sound/nextoren/gui/main_menu/numslider_change_1.wav", "noplay", function( station, errCode, errStr )
                if ( IsValid( station ) ) then
                  station:Play()
                else
                  print( "Error playing sound!", errCode, errStr )
                end
              end )
            end
            convar:SetInt(math.Clamp(self.CurValue, data.min, data.max))
            gui.SetMousePos(self.savex, self.savey)
          end
        end
      elseif data.type == "choice" then
        local panel = vgui.Create("DPanel",settings_panel)
        panel:Dock(TOP)
        panel:SetTall(40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
          draw.DrawText(L(data.name), "MM_Exp", 100, 5)
          local translation = translate_translations[convar:GetString()] or "unknown"
          draw.DrawText(BREACH.TranslateString"l:menu_current_lang "..translation, "MM_Exp", 100, 20)
        end

        local swap = vgui.Create("DButton", panel)
        swap:SetSize(80, 30)
        swap:SetPos(10,5)
        swap:SetText("")
        
        swap.hoverScale = 1.0
        swap.targetScale = 1.0
        swap.animSpeed = 8
        swap.isHovered = false
        swap.clickScale = 1.0
        swap.clickAnimating = false
        swap.clickStartTime = 0
        swap.shakeOffset = 0
        swap.shakeIntensity = 0
        swap.shakeTime = 0
        swap.pulseAlpha = 0
        swap.pulseDir = 1
        swap.pulseSpeed = 3
        
        swap.Paint = function(self, w, h)
          if self:IsHovered() then
            self.targetScale = 1.05
            if not self.isHovered then
              self.shakeIntensity = 2
              self.shakeTime = CurTime()
              self.isHovered = true
            end
          else
            self.targetScale = 1.0
            self.isHovered = false
          end
          
          self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
          
          if self.shakeIntensity > 0 then
            local elapsed = CurTime() - self.shakeTime
            if elapsed < 0.3 then
              local decay = (0.3 - elapsed) / 0.3
              self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
            else
              self.shakeOffset = 0
              self.shakeIntensity = 0
            end
          end
          
          if self:IsHovered() then
            self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
            if self.pulseAlpha >= 1 then
              self.pulseAlpha = 1
              self.pulseDir = -1
            elseif self.pulseAlpha <= 0 then
              self.pulseAlpha = 0
              self.pulseDir = 1
            end
          else
            self.pulseAlpha = 0
          end
          
          if self.clickAnimating then
            local elapsed = CurTime() - self.clickStartTime
            if elapsed < 0.1 then
              self.clickScale = 0.92
            elseif elapsed < 0.2 then
              self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
            else
              self.clickAnimating = false
              self.clickScale = 1.0
            end
          end
          
          local totalScale = self.hoverScale * self.clickScale
          local centerX = w / 2
          local centerY = h / 2
          local scaledW = w * totalScale
          local scaledH = h * totalScale
          local offsetX = (w - scaledW) / 2 + self.shakeOffset
          local offsetY = (h - scaledH) / 2
          
          drawmat(offsetX, offsetY, scaledW, 1, gradients)
          drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

          if not self.clickAnimating and self.pulseAlpha > 0 then
            local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
            surface.SetDrawColor(pulseColor)
            surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
            
            for i = 1, 2 do
              local glowAlpha = self.pulseAlpha * 20
              surface.SetDrawColor(255, 255, 255, glowAlpha)
              surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
            end
          end

          if self:IsHovered() then
            surface.SetDrawColor(0, 0, 0, 40)
            surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
          end

          draw.DrawText(BREACH.TranslateString"l:menu_swap", "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        swap.Think = function(self)
        end

        swap.DoClick = function(self)
          self.shakeIntensity = 4
          self.shakeTime = CurTime()
          self.clickAnimating = true
          self.clickStartTime = CurTime()
          self.pulseAlpha = 0
          
          AnimateButtonPress(self)
          choicepanel(data.value, data.cvar)
        end
        
        swap.OnCursorEntered = function(self)
          sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
            end
          end)
        end
        
        swap.OnCursorExited = function(self)
          self.pulseAlpha = 0
          self.shakeIntensity = 0
        end
      elseif data.type == "prefix" then
        local panel = vgui.Create("DPanel",settings_panel)
        panel:Dock(TOP)
        panel:SetTall(40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
        end

        local text_panel = vgui.Create("DPanel", panel)
        text_panel:SetSize(200, 20)
        text_panel:SetPos(100,7)
        text_panel.Paint = function() end
        local prefix = vgui.Create("DLabel", text_panel)
        prefix:SetText("["..LocalPlayer():GetNWString("prefix_title", "").."]")
        prefix:SetFont("ChatFont_new")
        prefix:SizeToContents()
        prefix:Dock(LEFT)
        prefix.m_iHue = 0
        prefix.m_iRate = 72
        text_panel.prefix = prefix
        pub_text_panel = text_panel
        local name = vgui.Create("DLabel", text_panel)
        name:SetText(" "..LocalPlayer():Name())
        name:SetFont("ChatFont_new")
        name:SetColor(color_white)
        name:SizeToContents()
        name:Dock(LEFT)
        text_panel.name = name

        panel.Think = function(self)
          local data = util.JSONToTable(file.Read("breach_prefix_settings.txt", "DATA"))
          local coltab = string.Explode(",", data.color)
          local color = Color(tonumber(coltab[1]), tonumber(coltab[2]), tonumber(coltab[3]))

          if !data.rainbow then
            prefix:SetTextColor(color)
          else
            prefix.m_iHue = (prefix.m_iHue + FrameTime() * math.min(720, prefix.m_iRate)) % 360
            prefix:SetTextColor(HSVToColor(prefix.m_iHue, 1, 1))
          end
          prefix:SetText("["..data.prefix.."]")
        end

        local edit = vgui.Create("DButton", panel)
        edit:SetSize(80, 30)
        edit:SetPos(10,5)
        edit:SetText("")
        
        edit.hoverScale = 1.0
        edit.targetScale = 1.0
        edit.animSpeed = 8
        edit.isHovered = false
        edit.clickScale = 1.0
        edit.clickAnimating = false
        edit.clickStartTime = 0
        edit.shakeOffset = 0
        edit.shakeIntensity = 0
        edit.shakeTime = 0
        edit.pulseAlpha = 0
        edit.pulseDir = 1
        edit.pulseSpeed = 3
        
        edit.Paint = function(self, w, h)
          if self:IsHovered() then
            self.targetScale = 1.05
            if not self.isHovered then
              self.shakeIntensity = 2
              self.shakeTime = CurTime()
              self.isHovered = true
            end
          else
            self.targetScale = 1.0
            self.isHovered = false
          end
          
          self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
          
          if self.shakeIntensity > 0 then
            local elapsed = CurTime() - self.shakeTime
            if elapsed < 0.3 then
              local decay = (0.3 - elapsed) / 0.3
              self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
            else
              self.shakeOffset = 0
              self.shakeIntensity = 0
            end
          end
          
          if self:IsHovered() then
            self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
            if self.pulseAlpha >= 1 then
              self.pulseAlpha = 1
              self.pulseDir = -1
            elseif self.pulseAlpha <= 0 then
              self.pulseAlpha = 0
              self.pulseDir = 1
            end
          else
            self.pulseAlpha = 0
          end
          
          if self.clickAnimating then
            local elapsed = CurTime() - self.clickStartTime
            if elapsed < 0.1 then
              self.clickScale = 0.92
            elseif elapsed < 0.2 then
              self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
            else
              self.clickAnimating = false
              self.clickScale = 1.0
            end
          end
          
          local totalScale = self.hoverScale * self.clickScale
          local centerX = w / 2
          local centerY = h / 2
          local scaledW = w * totalScale
          local scaledH = h * totalScale
          local offsetX = (w - scaledW) / 2 + self.shakeOffset
          local offsetY = (h - scaledH) / 2
          
          drawmat(offsetX, offsetY, scaledW, 1, gradients)
          drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)

          if not self.clickAnimating and self.pulseAlpha > 0 then
            local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
            surface.SetDrawColor(pulseColor)
            surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
            
            for i = 1, 2 do
              local glowAlpha = self.pulseAlpha * 20
              surface.SetDrawColor(255, 255, 255, glowAlpha)
              surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
            end
          end

          if self:IsHovered() then
            surface.SetDrawColor(0, 0, 0, 40)
            surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
          end

          draw.DrawText("EDIT", "MM_Exp", w/2 + self.shakeOffset, scaledH/2-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        edit.Think = function(self)
        end

        edit.DoClick = function(self)
          self.shakeIntensity = 4
          self.shakeTime = CurTime()
          self.clickAnimating = true
          self.clickStartTime = CurTime()
          self.pulseAlpha = 0
          
          AnimateButtonPress(self)
          create_prefix_panel(util.JSONToTable(file.Read("breach_prefix_settings.txt", "DATA")))
        end
        
        edit.OnCursorEntered = function(self)
          sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
            end
          end)
        end
        
        edit.OnCursorExited = function(self)
          self.pulseAlpha = 0
          self.shakeIntensity = 0
        end
      elseif data.type == "color" then
        local panel = vgui.Create("DPanel",settings_panel)
        panel:Dock(TOP)
        panel:SetTall(40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
          draw.DrawText(L(data.name), "MM_Exp", w / 11, h / 3)
          local currentcolor = convar:GetString()
          local tab = string.Split(currentcolor, ",")
          local color = Color(tonumber(tab[1]),tonumber(tab[2]),tonumber(tab[3]))
          self.curcolor = color
          draw.RoundedBox(0,225,5,30,30,color)
        end

        local edit = vgui.Create("DButton", panel)
        edit:SetSize(80, 30)
        edit:SetPos(10,5)
        edit:SetText("")
        
        edit.hoverScale = 1.0
        edit.targetScale = 1.0
        edit.animSpeed = 8
        edit.isHovered = false
        edit.clickScale = 1.0
        edit.clickAnimating = false
        edit.clickStartTime = 0
        edit.shakeOffset = 0
        edit.shakeIntensity = 0
        edit.shakeTime = 0
        edit.pulseAlpha = 0
        edit.pulseDir = 1
        edit.pulseSpeed = 3
        
        edit.Paint = function(self, w, h)
          if self:IsHovered() then
            self.targetScale = 1.05
            if not self.isHovered then
              self.shakeIntensity = 2
              self.shakeTime = CurTime()
              self.isHovered = true
            end
          else
            self.targetScale = 1.0
            self.isHovered = false
          end
          
          self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
          
          if self.shakeIntensity > 0 then
            local elapsed = CurTime() - self.shakeTime
            if elapsed < 0.3 then
              local decay = (0.3 - elapsed) / 0.3
              self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
            else
              self.shakeOffset = 0
              self.shakeIntensity = 0
            end
          end
          
          if self:IsHovered() then
            self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
            if self.pulseAlpha >= 1 then
              self.pulseAlpha = 1
              self.pulseDir = -1
            elseif self.pulseAlpha <= 0 then
              self.pulseAlpha = 0
              self.pulseDir = 1
            end
          else
            self.pulseAlpha = 0
          end
          
          if self.clickAnimating then
            local elapsed = CurTime() - self.clickStartTime
            if elapsed < 0.1 then
              self.clickScale = 0.92
            elseif elapsed < 0.2 then
              self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
            else
              self.clickAnimating = false
              self.clickScale = 1.0
            end
          end
          
          local totalScale = self.hoverScale * self.clickScale
          local centerX = w / 2
          local centerY = h / 2
          local scaledW = w * totalScale
          local scaledH = h * totalScale
          local offsetX = (w - scaledW) / 2 + self.shakeOffset
          local offsetY = (h - scaledH) / 2
          
          --drawmat(offsetX, offsetY, scaledW, 1, gradients)
          --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)
          SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
          if not self.clickAnimating and self.pulseAlpha > 0 then
            local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
            surface.SetDrawColor(pulseColor)
            surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
            
            for i = 1, 2 do
              local glowAlpha = self.pulseAlpha * 20
              surface.SetDrawColor(255, 255, 255, glowAlpha)
              surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
            end
          end

          if self:IsHovered() then
            surface.SetDrawColor(0, 0, 0, 40)
            surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
          end

          draw.DrawText("EDIT", "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5-4, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        edit.Think = function(self)
        end

        edit.DoClick = function(self)
          self.shakeIntensity = 4
          self.shakeTime = CurTime()
          self.clickAnimating = true
          self.clickStartTime = CurTime()
          self.pulseAlpha = 0
          
          AnimateButtonPress(self)
          if data.name == "l:haircolor" then
            hair_color_panel(panel.curcolor)
          else
            create_color_panel(panel.curcolor)
          end
        end
        
        edit.OnCursorEntered = function(self)
          sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
            end
          end)
        end
        
        edit.OnCursorExited = function(self)
          self.pulseAlpha = 0
          self.shakeIntensity = 0
        end
      elseif data.type == "bool" then
        local panel = vgui.Create("DPanel",settings_panel)
        panel:Dock(TOP)
        panel:SetTall(40)
        panel:DockMargin(0,0,0,5)
        
        panel.Paint = function(self, w, h)
          draw.DrawText(L(data.name), "MM_Exp", 50, 5)
        end
        
        local but = vgui.Create("DButton",panel)
        but:SetSize(30,30)
        but:SetPos(10,5)
        but:SetText("")
        
        but.hoverScale = 1.0
        but.targetScale = 1.0
        but.animSpeed = 8
        but.isHovered = false
        but.clickScale = 1.0
        but.clickAnimating = false
        but.clickStartTime = 0
        but.shakeOffset = 0
        but.shakeIntensity = 0
        but.shakeTime = 0
        but.pulseAlpha = 0
        but.pulseDir = 1
        but.pulseSpeed = 3
        but.lerp = 0
        
        but.Paint = function(self, w, h)
          if self:IsHovered() then
            self.targetScale = 1.1
            if not self.isHovered then
              self.shakeIntensity = 2
              self.shakeTime = CurTime()
              self.isHovered = true
            end
          else
            self.targetScale = 1.0
            self.isHovered = false
          end
          
          self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
          
          if self.shakeIntensity > 0 then
            local elapsed = CurTime() - self.shakeTime
            if elapsed < 0.3 then
              local decay = (0.3 - elapsed) / 0.3
              self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
            else
              self.shakeOffset = 0
              self.shakeIntensity = 0
            end
          end
          
          if self:IsHovered() then
            self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
            if self.pulseAlpha >= 1 then
              self.pulseAlpha = 1
              self.pulseDir = -1
            elseif self.pulseAlpha <= 0 then
              self.pulseAlpha = 0
              self.pulseDir = 1
            end
          else
            self.pulseAlpha = 0
          end
          
          if self.clickAnimating then
            local elapsed = CurTime() - self.clickStartTime
            if elapsed < 0.1 then
              self.clickScale = 0.85
            elseif elapsed < 0.2 then
              self.clickScale = Lerp((elapsed - 0.1) * 10, 0.85, 1.0)
            else
              self.clickAnimating = false
              self.clickScale = 1.0
            end
          end
          
          local totalScale = self.hoverScale * self.clickScale
          local centerX = w / 2
          local centerY = h / 2
          local scaledW = w * totalScale
          local scaledH = h * totalScale
          local offsetX = (w - scaledW) / 2 + self.shakeOffset
          local offsetY = (h - scaledH) / 2
          
          surface.SetDrawColor(color_white)
          surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH, 1)
          
          if not self.clickAnimating and self.pulseAlpha > 0 then
            local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
            surface.SetDrawColor(pulseColor)
            surface.DrawOutlinedRect(offsetX-1, offsetY-1, scaledW+2, scaledH+2, 1)
          end

          if convar:GetBool() then
            self.lerp = math.Approach(self.lerp, 1, FrameTime()*8)
          else
            self.lerp = math.Approach(self.lerp, 0, FrameTime()*8)
          end
          draw.RoundedBox(0, offsetX+2, offsetY+2, scaledW-4, scaledH-4, ColorAlpha(color_white, self.lerp*255))
        end

        but.Think = function(self)
        end

        but.DoClick = function(self)
          self.shakeIntensity = 4
          self.shakeTime = CurTime()
          self.clickAnimating = true
          self.clickStartTime = CurTime()
          self.pulseAlpha = 0
          
          AnimateButtonPress(self)
          convar:SetBool(!convar:GetBool())
        end
        
        but.OnCursorEntered = function(self)
          sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
              station:SetVolume(0.15)
              station:Play()
            end
          end)
        end
        
        but.OnCursorExited = function(self)
          self.pulseAlpha = 0
          self.shakeIntensity = 0
        end
      end
    end

    return settings_panel
  end



  local category_buttons = {}
  local default_category_index = nil

  for i, category_data in ipairs(BREACH.Options) do
    if category_data.premium and !LocalPlayer():IsPremium() then continue end
    if category_data.prefix and !LocalPlayer():GetNWBool("have_prefix") then continue end

    local cat_button = vgui.Create("DButton", categories_panel)
    cat_button:Dock(TOP)
    cat_button:SetTall(40)
    cat_button:DockMargin(5,5,5,0)
    cat_button:SetText("")
    
    cat_button.hoverScale = 1.0
    cat_button.targetScale = 1.0
    cat_button.animSpeed = 8
    cat_button.isHovered = false
    cat_button.clickScale = 1.0
    cat_button.clickAnimating = false
    cat_button.clickStartTime = 0
    cat_button.shakeOffset = 0
    cat_button.shakeIntensity = 0
    cat_button.shakeTime = 0
    cat_button.pulseAlpha = 0
    cat_button.pulseDir = 1
    cat_button.pulseSpeed = 3
    
    cat_button.Paint = function(self, w, h)
      local is_active = current_category_index == i
      
      if self:IsHovered() then
        self.targetScale = 1.05
        if not self.isHovered then
          self.shakeIntensity = 2
          self.shakeTime = CurTime()
          self.isHovered = true
        end
      else
        self.targetScale = 1.0
        self.isHovered = false
      end
      
      self.hoverScale = Lerp(FrameTime() * self.animSpeed, self.hoverScale, self.targetScale)
      
      if self.shakeIntensity > 0 then
        local elapsed = CurTime() - self.shakeTime
        if elapsed < 0.3 then
          local decay = (0.3 - elapsed) / 0.3
          self.shakeOffset = math.sin(elapsed * 50) * self.shakeIntensity * decay
        else
          self.shakeOffset = 0
          self.shakeIntensity = 0
        end
      end
      
      if self:IsHovered() and not is_active then
        self.pulseAlpha = self.pulseAlpha + FrameTime() * self.pulseSpeed * self.pulseDir
        if self.pulseAlpha >= 1 then
          self.pulseAlpha = 1
          self.pulseDir = -1
        elseif self.pulseAlpha <= 0 then
          self.pulseAlpha = 0
          self.pulseDir = 1
        end
      else
        self.pulseAlpha = 0
      end
      
      if self.clickAnimating then
        local elapsed = CurTime() - self.clickStartTime
        if elapsed < 0.1 then
          self.clickScale = 0.92
        elseif elapsed < 0.2 then
          self.clickScale = Lerp((elapsed - 0.1) * 10, 0.92, 1.0)
        else
          self.clickAnimating = false
          self.clickScale = 1.0
        end
      end
      
      local totalScale = self.hoverScale * self.clickScale
      local centerX = w / 2
      local centerY = h / 2
      local scaledW = w * totalScale
      local scaledH = h * totalScale
      local offsetX = (w - scaledW) / 2 + self.shakeOffset
      local offsetY = (h - scaledH) / 2
      
      local bg_color = is_active and Color(255,255,255,30) or Color(34,34,34,50)
      
      draw.RoundedBox(0, offsetX, offsetY, scaledW, scaledH, bg_color)
      SigmaYgliDraw(offsetX, offsetY, scaledW, scaledH, Color(255,255,255), ScrH() / 64)
      --drawmat(offsetX, offsetY, scaledW, 1, gradients)
      --drawmat(offsetX, offsetY+scaledH-1, scaledW, 1, gradients)
      
      if not self.clickAnimating and self.pulseAlpha > 0 then
        local pulseColor = Color(255, 255, 255, 30 + self.pulseAlpha * 70)
        surface.SetDrawColor(pulseColor)
        surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH)
        
        for i = 1, 2 do
          local glowAlpha = self.pulseAlpha * 20
          surface.SetDrawColor(255, 255, 255, glowAlpha)
          surface.DrawOutlinedRect(offsetX - i, offsetY - i, scaledW + i*2, scaledH + i*2)
        end
      end

      if self:IsHovered() then
        surface.SetDrawColor(0, 0, 0, 40)
        surface.DrawRect(offsetX + 2, offsetY + 2, scaledW, scaledH)
      end
      
      local text_color = color_white
      if category_data.premium then
        text_color = Color(255,215,0)
      end
      
      draw.DrawText(L(category_data.name), "MM_Exp", w/2 + self.shakeOffset, scaledH/2.5 - 4, text_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    cat_button.Think = function(self)
    end
    
    cat_button.DoClick = function(self)
      self.shakeIntensity = 4
      self.shakeTime = CurTime()
      self.clickAnimating = true
      self.clickStartTime = CurTime()
      self.pulseAlpha = 0
      
      current_category_index = i
      CreateSettingsPanel(category_data, i)
      
      for idx, btn in pairs(category_buttons) do
        if IsValid(btn) then
          btn:InvalidateLayout()
        end
      end
    end
    
    cat_button.OnCursorEntered = function(self)
      if current_category_index ~= i then
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
          if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
          end
        end)
      end
    end
    
    cat_button.OnCursorExited = function(self)
      self.pulseAlpha = 0
      self.shakeIntensity = 0
    end
    
    category_buttons[i] = cat_button
    
    if category_data.name == "l:menu_settings" then
      default_category_index = i
    end
  end

  if default_category_index then
    current_category_index = default_category_index
    CreateSettingsPanel(BREACH.Options[default_category_index], default_category_index)
  elseif next(category_buttons) then
    for i, cat_button in ipairs(category_buttons) do
      if IsValid(cat_button) then
        current_category_index = i
        CreateSettingsPanel(BREACH.Options[i], i)
        break
      end
    end
  end
end

local bgmat = Material("nextoren_hud/inventory/menublack.png")
local bgmat2 = Material("nextoren_hud/inventory/texture_blanc.png")
local gradient = Material("vgui/gradient-l")
function OpenAchievementListInMenu(tab, completedtab)
	if IsValid(INTRO_PANEL.BreachAchievements) then INTRO_PANEL.BreachAchievements:Remove() return end
	INTRO_PANEL.BreachAchievements = vgui.Create("DPanel", INTRO_PANEL)
  INTRO_PANEL.BreachAchievements:SetSize(ScrW() / 1.36, ScrH()/1.15)
  INTRO_PANEL.BreachAchievements:SetPos(ScrW()/64, ScrH()/10)
	INTRO_PANEL.BreachAchievements.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,dark_clr)
    DrawBlurPanel(self)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
		return true
	end
	local AchievementList = vgui.Create( "DScrollPanel", INTRO_PANEL.BreachAchievements )
	AchievementList.Paint = function(self, w, h)

	end
	AchievementList:Dock( FILL )

	local achievementlist = tab

	for i = 1, #FUNNYACHIEVEMENTS do
		local tabl = FUNNYACHIEVEMENTS[i]
		if !table.HasValue(tabl.owners, ply:SteamID()) and !table.HasValue(tabl.owners, ply:SteamID64()) and !table.HasValue(tabl.ownersusergroup, ply:GetUserGroup()) and !tabl.customcheck then continue end
		if ( isfunction(tabl.customcheck) and !tabl.customcheck(ply) ) then continue end
		local iscompleted = true
		local panel = AchievementList:Add("DPanel")
		panel:SetSize(260, 50)
		panel:Dock(TOP)
		local image = Material(tabl.image)
		local gradientcol = Color(0,125,125)
		panel.Paint = function(self, w, h)

      draw.RoundedBox(0,0,0,w,h,dark_clr)
      SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)

			surface.SetFont("MogM_8")
			local x, y = surface.GetTextSize("\""..tabl.achievements_name.."\"")

			surface.SetMaterial(image)
			surface.SetDrawColor(0,255,255,255)
			surface.DrawTexturedRect(2,2,46,46)

			draw.DrawText("\""..tabl.achievements_name.."\"", "MogM_8", 55, 5, color_white)
			draw.DrawText(tabl.desc, "MogM_4", 55, 22, color_black)

			return true

		end
	end

  local sbar = AchievementList:GetVBar()
	function sbar:Paint(w, h)
		draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,0) )
	end
	function sbar.btnGrip:Paint(w, h)
		draw.RoundedBox( 0, 0, 0, w, h, Color(255,255,255) )
	end
	function sbar.btnUp:Paint(w, h)
		draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,10) )
		DrawBlurPanel(self)
		SigmaYgliDraw(0, 0, w, h, Color(255,255,255, 255), ScrH() / 64)
	end
	function sbar.btnDown:Paint(w, h)
		draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,10) )
		DrawBlurPanel(self)
		SigmaYgliDraw(0, 0, w, h, Color(255,255,255, 255), ScrH() / 64)
	end

	for i = 1, #achievementlist do
		local tabl = achievementlist[i]
		local iscompleted = false
		local cnt = 0
		for i, v in pairs(completedtab) do
			if v.achivid == tabl.name then
				cnt = tonumber(v.count) || 0
				if !tabl.countable then
					iscompleted = true
				else
					if tabl.countnum <= tonumber(v.count) then
						iscompleted = true
					end
				end
				break
			end
		end
		if tabl.secret and !iscompleted then continue end
		local panel = AchievementList:Add("DPanel")
		panel:SetSize(260, 50)
		panel:Dock(TOP)
		local image = Material(tabl.image)
		local gradientcol = Color(70,70,70)
		if !iscompleted then gradientcol = Color(90,0,0) end
		local addon = ""
		if tabl.countable then
			addon = tostring(cnt).."/"..tabl.countnum
		end
    panel.PaintOver = function(self, w, h)
      if tabl.mega then
        SigmaYgliDraw(0, 0, w, h, Color(164,90,214), ScrH() / 64)
      elseif tabl.secret then
        SigmaYgliDraw(0, 0, w, h, Color(255,187,0), ScrH() / 64)
      else
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
      end
    end
		panel.Paint = function(self, w, h)
      draw.RoundedBox(0,0,0,w,h,dark_clr)
			surface.SetFont("MogM_7")
			local x, y = surface.GetTextSize("\""..tabl.achievements_name.."\"")
      local text_clr = color_white
			surface.SetMaterial(image)
			if iscompleted then
        if tabl.mega then
          surface.SetDrawColor(164,90,214)
        elseif tabl.secret then
				  surface.SetDrawColor(206,162,42,255)
        else
          surface.SetDrawColor(255,255,255,255)
        end
			else
				surface.SetDrawColor(255,0,0,255)
        text_clr = Color(255,0,0,255)
			end
			surface.DrawTexturedRect(2,2,46,46)
			local additionaltext = ""
			draw.DrawText("\""..tabl.achievements_name.."\"", "MogM_7", 55, 5, text_clr)
			draw.DrawText(addon, "MogM_7", 55 + x + 5, 5, text_clr)
			draw.DrawText(tabl.desc, "MogM_4", 55, 22, text_clr)

			return true

		end
	end



end

net.Receive("OpenAchievementMenuInMenu", function()
	local readtable = net.ReadTable()
	local completedtable = net.ReadTable()
	OpenAchievementListInMenu(readtable, completedtable)
end)

function GM:PreRender()

  local ply = LocalPlayer()

  if IsValid(INTRO_PANEL) && !gui.IsGameUIVisible() then INTRO_PANEL:MakePopup() end

  if ( input.IsKeyDown( KEY_ESCAPE ) && gui.IsGameUIVisible()  ) then
    if ( isnumber( ShowMainMenu ) ) then

      gui.HideGameUI()
        if ( ShowMainMenu < CurTime() ) then

          ShowMainMenu = false

        end

        return
    end

    if ( !ShowMainMenu ) then

      gui.HideGameUI()

      if ( INTRO_PANEL && INTRO_PANEL:IsValid() ) then

        INTRO_PANEL.OpenTime = RealTime()
        INTRO_PANEL:SetVisible( true )
        ShowMainMenu = true
        if !(BREACH.Music and BREACH.Music and BREACH.Music.MusicPatch and BREACH.Music.MusicPatch:IsValid() ) then
          mainmenumusic = CreateSound( ply, "nextoren/unity/scpu_menu_theme_v3.01.ogg" )
      mainmenumusic:Play()
    end

      else

        StartBreach(false) -- syka
        ShowMainMenu = true
        if !(BREACH.Music and BREACH.Music and BREACH.Music.MusicPatch and BREACH.Music.MusicPatch:IsValid() ) then
          mainmenumusic = CreateSound( ply, "nextoren/unity/scpu_menu_theme_v3.01.ogg" )
      mainmenumusic:Play()
    end

      end

    end

  end

end