local surface = surface
local draw = draw
local math = math
local string = string
local vgui = vgui

RanksIcons = {}
RanksIcons[ "owner" ] = "icon16/key.png"
RanksIcons[ "founder" ] = "icon16/key.png"
RanksIcons[ "admin" ] = "icon16/shield.png"

GROUP_COUNT = 3

local PANEL = {}

SB_ROW_HEIGHT = ScrH() * 20 / 1080

local function ScaleX(x) return ScrW() * x / 1920 end
local function ScaleY(y) return ScrH() * y / 1080 end

function ScoreGroup( p )
  if ( !IsValid( p ) ) then return -999 end
  local teamn = p:GTeam()
  return teamn
end

function PaintVBar( vbar )
  local ScrollBar = vbar
  local bg_color = Color( 40, 40, 40 )
  local fg_color = Color( 30, 30, 30 )
  local t_color = Color( 150, 150, 150 )

  ScrollBar.Paint = function( self, w, h )
    draw.RoundedBox( 0, 0, 0, w, h, fg_color )
  end

  ScrollBar.btnUp.Paint = function( self, w, h )
    draw.RoundedBox( 0, 0, 0, w, h, bg_color )
    draw.DrawText( "▴", "char_title20", w / 2 - 1, h / 2 - ScaleY(10), t_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
  end

  ScrollBar.btnDown.Paint = function( self, w, h )
    draw.RoundedBox( 0, 0, 0, w, h, bg_color )
    draw.DrawText( "▾", "char_title20", w / 2 - 2, h / 2 - ScaleY(12), t_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
  end

  ScrollBar.btnGrip.Paint = function( self, w, h )
    draw.RoundedBox( 0, 0, 0, w, h, bg_color)
  end
end

function PANEL:Init()
  self.hostdesc = vgui.Create( "DLabel", self )
  self.hostdesc:SetText( "" )
  self.hostdesc:SetContentAlignment( 5 )

  self.hostname = vgui.Create( "DLabel", self )
  self.hostname:SetText( "Test ScoreBoard Head" )
  self.hostname:SetContentAlignment( 5 )

  self.version = vgui.Create( "DLabel", self )
  self.version:SetText( "" )
  self.version:SetContentAlignment( 9 )

  self.ply_frame = vgui.Create( "BrPlayerFrame", self )

  self.ply_groups = {}

  for k, v in ipairs( gteams.Teams ) do
    local GroupColor = v.color
    GroupColor = Color( GroupColor.r, GroupColor.g, GroupColor.b, 50 )
    local GroupPos = k
    local t = vgui.Create( "BrScoreGroup", self.ply_frame:GetCanvas() )
    self.ply_groups[ GroupPos ] = t
  end

  self.cols = {}
  self:AddColumn( BREACH.TranslateString("l:scoreboard_ping") )
  self:AddColumn( BREACH.TranslateString("l:scoreboard_karma") )
  self:AddColumn( BREACH.TranslateString("l:scoreboard_level") )
  self:AddColumn( BREACH.TranslateString("l:scoreboard_achievements") )

  hook.Call( "BrScoreboardColumns", nil, self )

  self:UpdateScoreboard()
  self:StartUpdateTimer()
end

function PANEL:AddColumn( label, func, width )
  self.cols = self.cols || {}
  local lbl = vgui.Create( "DLabel", self )
  lbl:SetText( label )
  lbl.IsHeading = true
  lbl.Width = width || ScaleX(100)
  table.insert( self.cols, lbl )
  return lbl
end

function PANEL:StartUpdateTimer()
  if ( !timer.Exists( "BrScoreboardUpdate" ) ) then
    timer.Create( "BrScoreboardUpdate", .1, 0, function()
      local pnl = GAMEMODE:GetScoreboardPanel()
      if ( IsValid( pnl ) ) then
        pnl:UpdateScoreboard()
      end
    end )
  end
end

local colors = {
  bg = Color( 30, 30, 30, 235 ),
  bar = Color( 220, 0, 0, 50 )
}

function PANEL:Paint()
  draw.RoundedBox( 0, 0, ScaleY(72), self:GetWide(), self:GetTall() - ScaleY(72), Color(0,0,0,100) )
  SigmaYgliDraw(0, ScaleY(72), self:GetWide(), self:GetTall() - ScaleY(72), Color(255,255,255), ScrH() / 64)
end

function PANEL:PerformLayout()
  if !LocalPlayer():IsAdmin() then
    if !(LocalPlayer():GTeam() == TEAM_SPEC or LocalPlayer():GTeam() == TEAM_ARENA) then return end
  end

  local gy = 0

  for i, v in pairs( gteams.Teams ) do
    local group = self.ply_groups[ i ]
    if ( ValidPanel( group ) ) then
      if ( group:HasRows() ) then
        group:SetVisible( true )
        group:SetPos( 0, gy )
        group:SetSize( self.ply_frame:GetWide(), group:GetTall() )
        group:InvalidateLayout()
        gy = gy + group:GetTall() + ScaleY(5)
      else
        group:SetVisible( false )
      end
    else
      if ( gteams.Teams[ i ] ) then
        local GroupPos = i
        local GroupColor = gteams.Teams[ i ].Color
        GroupColor = Color( GroupColor.r, GroupColor.g, GroupColor.b, 50 )
        local t = vgui.Create( "BrScoreGroup", self.ply_frame:GetCanvas() )
        t:SetGroupInfo( gteams.Teams[ i ].name, GroupColor, GroupPos, "None" )
        self.ply_groups[ GroupPos ] = t
        if ( ValidPanel( t ) ) then
          if ( t:HasRows() ) then
            t:SetVisible( true )
            t:SetPos( 0, gy )
            t:SetSize( self.pry_frame:GetWide(), t:GetTall() )
            t:InvalidateLayout()
            gy = gy + t:GetTall() + ScaleY(5)
          else
            t:SetVisible( false )
          end
        end
      end
    end
  end

  self.ply_frame:GetCanvas():SetSize( self.ply_frame:GetCanvas():GetWide(), gy )

  local h = ScaleY(72) + ScaleY(110) + self.ply_frame:GetCanvas():GetTall()
  local screenheight = ScrH()
  local scrolling = h > screenheight * .95
  self.ply_frame:SetScroll( scrolling )
  h = math.Clamp( h, ScaleY(110) + ScaleY(72), screenheight * .95 )

  local w = math.max( ScrW() * .6, ScaleX(640) )
  self:SetSize( w, h )
  self:SetPos( ( ScrW() - w ) / 2, math.min( ScaleY(72), ( screenheight  - h ) / 4 ) )

  self.ply_frame:SetPos( ScaleX(8), ScaleY(72) + ScaleY(109) ) 
  self.ply_frame:SetSize( self:GetWide() - ScaleX(16), self:GetTall() - ScaleY(109) - ScaleY(72) - ScaleY(5) )

  self.hostdesc:SizeToContents()
  self.hostdesc:SetPos( w / 2 - self.hostdesc:GetWide() / 2, ScaleY(72) + ScaleY(5) )

  local hw = w - ScaleX(180) - ScaleX(8)
  self.hostname:SetSize( hw, ScaleY(40) )
  self.hostname:SetPos( w / 2 - self.hostname:GetWide() / 2, ScaleY(72) + ScaleY(27) )

  self.version:SetPos( w - self.version:GetWide() - ScaleX(5), ScaleY(72) + ScaleY(17) )
  self.version:SizeToContents()

  surface.SetFont( "MogM_5" )
  local hname = "Legacy Breach"
  local tw, _ = surface.GetTextSize( hname )
  while ( tw > hw ) do
    hname = string.sub( hname, 1, -6 ) .. "..."
    tw, th = surface.GetTextSize( hname )
  end
  self.hostname:SetText( hname .. " < "..BREACH.TranslateString("l:scoreboard_rounds_left")..": "..GetGlobalInt("RoundUntilRestart", 1).." > " )
  self.hostdesc:SetText( "Stable Server" )

  local cy = ScaleY(72) + ScaleY(90)
  local cx = w + ScaleX(16) - ( scrolling && ScaleX(16) || 0 )
  self.cols = self.cols || {}

  for i, v in ipairs( self.cols ) do
    v:SizeToContents()
    cx = cx - v.Width
    v:SetPos( cx - v:GetWide() / 2, cy )
    if i == 1 then
      v:SetPos( cx + v:GetWide() / 1.2, cy )
    elseif i == 2 then
      v:SetPos( cx + v:GetWide() / 1.2, cy )
    elseif i == 3 then
      v:SetPos( cx - ScrW() / 13.5, cy )
    elseif i == 4 then
      v:SetPos( cx + ScrW() / 26, cy )
    end
  end
end

local hostdesc_clr = Color( 255, 0, 0, 180 )

function PANEL:ApplySchemeSettings()
  self.hostdesc:SetFont( "ScoreboardContent" )
  self.hostname:SetFont( "MogM_12" )
  self.version:SetFont( "Cyb_Inv_Label" )

  self.hostdesc:SetTextColor( Color(0,0,0,0) )
  self.hostname:SetTextColor( COLOR_BLACK )
  self.version:SetTextColor( COLOR_GREY )

  for _, v in ipairs( self.cols ) do
    v:SetFont( "MogM_5" )
    v:SetTextColor( COLOR_WHITE )
  end
end

function PANEL:UpdateScoreboard( force )
  if ( !force && !self:IsVisible() ) then return end

  for k, v in ipairs( gteams.Teams ) do
    local GroupPos = k - 1
    local GroupColor = v.Color
    GroupColor = Color(v.color.r, v.color.g, v.color.b, 50)

    if ( !self.ply_groups[ GroupPos ] ) then
      local t = vgui.Create( "BrScoreGroup", self.ply_frame:GetCanvas() )
      t:SetGroupInfo( BREACH.TranslateNonPrefixedString(v.name), GroupColor, GroupPos )
      self.ply_groups[ GroupPos ] = t
    else
      self.ply_groups[ GroupPos ]:SetGroupInfo( BREACH.TranslateNonPrefixedString(v.name), GroupColor, GroupPos )
    end
  end

  for _, p in ipairs( player.GetAll() ) do
    if ( p && p:IsValid() ) then
      --if p:IsBot() then continue end
      --if p:SteamID64() == "76561198966614836" then continue end
      local group = ScoreGroup( p )
      if ( self.ply_groups[ group ] && !self.ply_groups[ group ]:HasPlayerRow( p ) ) then
        self.ply_groups[ group ]:AddPlayerRow( p )
      end
    end
  end

  for _, group in pairs( self.ply_groups ) do
    if ( ValidPanel( group ) ) then
      group:SetVisible( group:HasRows() )
      group:UpdatePlayerData()
    end
  end

  self:PerformLayout()
end
vgui.Register( "BrScoreboard", PANEL, "Panel" )

local PANEL = {}

function PANEL:Init()
  self.pnlCanvas = vgui.Create( "Panel", self )
  self.YOffset = 0
  self.scroll = vgui.Create( "DVScrollBar", self )
  PaintVBar( self.scroll )
end

function PANEL:GetCanvas() return self.pnlCanvas end

function PANEL:OnMouseWheeled( dlta )
  self.scroll:AddScroll( dlta * -2 )
  self:InvalidateLayout()
end

function PANEL:SetScroll( st )
  self.scroll:SetEnabled( st )
end

function PANEL:PerformLayout()
  self.pnlCanvas:SetVisible( self:IsVisible() )
  self.scroll:SetPos( self:GetWide() - ScaleX(16), 0 )
  self.scroll:SetSize( ScaleX(16), self:GetTall() )
  local was_on = self.scroll.Enabled
  self.scroll:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
  self.scroll:SetEnabled( was_on )
  self.YOffset = self.scroll:GetOffset()
  self.pnlCanvas:SetPos( 0, self.YOffset )
  self.pnlCanvas:SetSize( self:GetWide() - ( self.scroll.Enabled && ScaleX(16) || 0 ), self.pnlCanvas:GetTall() )
end
vgui.Register( "BrPlayerFrame", PANEL, "Panel" )

local table = table
local surface = surface
local draw = draw
local math = math
local team = team

GM = GM || GAMEMODE

local namecolor = {
  admin = Color( 220, 180, 0, 255 )
}

sboard_panel = sboard_panel || nil

local function ScoreboardRemove()
  if ( sboard_panel ) then
    sboard_panel:Remove()
    sboard_panel = nil
  end
end

function GM:ScoreboardCreate()
  ScoreboardRemove()
  sboard_panel = vgui.Create( "BrScoreboard" )
end

function GM:ScoreboardShow()
  if !LocalPlayer():IsSuperAdmin() then
    if !(LocalPlayer():GTeam() == TEAM_SPEC or LocalPlayer():GTeam() == TEAM_ARENA) then return end
  end
  self.ShowScoreboard = true
  ScoreboardRemove()
  if ( !IsValid( sboard_panel ) ) then
    self:ScoreboardCreate()
  end
  gui.EnableScreenClicker( true )
  sboard_panel:SetVisible( true )
  sboard_panel:UpdateScoreboard( true )
  sboard_panel:StartUpdateTimer()
end

function GM:ScoreboardHide()
  self.ShowScoreboard = false
  gui.EnableScreenClicker( false )
  if ( sboard_panel && sboard_panel:IsValid() ) then
    sboard_panel:SetVisible( false )
  end
end

function GM:GetScoreboardPanel()
  return sboard_panel
end

function GM:HUDDrawScoreBoard() end

function GM:BRScoreboardColorForPlayer( ply )
  if ( !IsValid( ply ) ) then return namecolor.default end
  return namecolor.default
end

local PANEL = {}

function PANEL:Init()
  self.info = nil
  self.open = false
  self.cols = {}
  self:AddColumn( "Ping", function( ply ) return "" end )
  self:AddColumn( "Level", function( ply ) return ply.GetNLevel && ply:GetNLevel() || 0 end )
  self:AddColumn( "Ach", function( ply ) return (ply:GetAchievementsNum() || 0) .. " / 31" end )
  self:AddColumn( "Karma", function( ply ) return tonumber(ply:GetNWInt("karma")) end, ScaleX(50) )

  hook.Call( "BrScoreboardColumns", nil, self )

  for _, c in ipairs( self.cols ) do
    c:SetMouseInputEnabled( false )
  end

  self.tag = vgui.Create( "DLabel", self )
  self.tag:SetText( "" )
  self.tag:SetMouseInputEnabled( false )

  self.rank = vgui.Create( "DImage", self )
  self.rank:SetSize( ScaleX(16), ScaleY(16) )

  self.avatar = vgui.Create( "AvatarImage", self )
  self.avatar:SetSize( SB_ROW_HEIGHT, SB_ROW_HEIGHT )
  self.avatar:SetMouseInputEnabled( false )

  self.title = vgui.Create( "DLabel", self )
  self.title:SetMouseInputEnabled( false )

  self.nick = vgui.Create( "DLabel", self )
  self.nick:SetMouseInputEnabled( false )

  self.voice = vgui.Create( "DImageButton", self )
  self.voice:SetSize( ScaleX(16), ScaleY(16) )

  self:SetCursor( "hand" )
end

function PANEL:AddColumn( label, func, width )
  self.cols = self.cols || {}
  local lbl = vgui.Create( "DLabel", self )
  lbl.GetPlayerText = func
  lbl.IsHeading = false
  lbl.Width = width || ScaleX(50)
  table.insert( self.cols, lbl )
  return lbl
end

local namecolor = {
  default = COLOR_WHITE,
  admin = Color( 220, 180, 0, 225 ),
  dev = Color( 100, 240, 105, 255 )
}

local function ColorForPlayer( ply )
  if ( ply && ply:IsValid() ) then
    if ply:GetFriendStatus() == "friend" then return Color(100,255,100) end
    local c = hook.Call( "BRScoreboardColorForPlayer", GM, ply )
    if ( c && istable( c ) && c.r && c.b && c.g && c.a ) then
      return c
    end
  end
  return namecolor.default
end

local function ColorForPlayerTitle( ply )
  return namecolor.default
end

local blackalpha = Color( 0, 0, 0, 150 )
local clrgreen = Color( 0, 255, 0, 255 )
local clrgray = Color( 155, 155, 155, 255 )
local clrred = Color( 255, 0, 0, 255 )
local clryellow = Color( 255, 255, 0, 255 )
local whitealpha = Color( 255, 255, 255, 150 )

BREACH.FLAGS = BREACH.FLAGS || {}

function PrecacheAllFlags()
  local materials = file.Find("materials/flags16/*", "GAME")
  for _, v in pairs(materials) do
    local name = string.upper(string.StripExtension(v))
    BREACH.FLAGS[name] = "flags16/"..v
  end
end

hook.Add("InitPostEntity", "precache_flags", function()
  PrecacheAllFlags()
end)

function PANEL:Paint()
  if ( !IsValid( self.Player ) ) then return end
  local ply = self.Player
  surface.SetDrawColor( blackalpha )
  surface.DrawRect( 0, 0, self:GetWide(), SB_ROW_HEIGHT )

  if ( ply == LocalPlayer() ) then
    surface.SetDrawColor( 200, 200, 200, math.Clamp( math.sin( RealTime() * 2 ) * 50, 0, 100 ) )
    surface.DrawRect( 0, 0, self:GetWide(), SB_ROW_HEIGHT )
  end

  local pingx, pingy = self:GetWide() - ScaleX(60), ScaleY(5)

  if ( ply && ply:IsValid() ) then
    local ping = ply:Ping()
    if ( ping < 100 ) then
      draw.RoundedBox( 0, pingx, pingy + ScaleY(8), ScaleX(4), ScaleY(4), clrgreen )
      draw.RoundedBox( 0, pingx + ScaleX(5), pingy + ScaleY(4), ScaleX(4), ScaleY(8), clrgreen )
      draw.RoundedBox( 0, pingx + ScaleX(10), pingy, ScaleX(4), ScaleY(12), clrgreen )
    elseif ( ping < 225 ) then
      draw.RoundedBox( 0, pingx, pingy + ScaleY(8), ScaleX(4), ScaleY(4), clryellow )
      draw.RoundedBox( 0, pingx + ScaleX(5), pingy + ScaleY(4), ScaleX(4), ScaleY(8), clryellow )
      draw.RoundedBox( 0, pingx + ScaleX(10), pingy, ScaleX(4), ScaleY(12), clrgray )
    else
      draw.RoundedBox( 0, pingx, pingy + ScaleY(8), ScaleX(4), ScaleY(4), clrred )
      draw.RoundedBox( 0, pingx + ScaleX(5), pingy + ScaleY(4), ScaleX(4), ScaleY(8), clrgray )
      draw.RoundedBox( 0, pingx + ScaleX(10), pingy, ScaleX(4), ScaleY(12), clrgray )
    end
    draw.DrawText( ping, "MogM_5", pingx + ScaleX(17), pingy - ScaleY(2), whitealpha, TEXT_ALIGN_LEFT )
  end
  return true
end

function PANEL:SetPlayer( ply )
  self.Player = ply
  self.avatar:SetPlayer( ply )
  if ( !self.info ) then
    --self.info = vgui.Create( "BrScorePlayerInfoTags", self )
    --self.info:SetPlayer( ply )
    self:InvalidateLayout()
  else
    self.info:SetPlayer( ply )
    self:InvalidateLayout()
  end

  self.voice.DoClick = function()
    if ( ply && ply:IsValid() && ply != LocalPlayer() ) then
      ply:SetMuted( !ply:IsMuted() )
    end
  end

  self:UpdatePlayerData()
end

function PANEL:GetPlayer() return self.Player end

function PANEL:UpdatePlayerData()
  if ( !IsValid( self.Player ) ) then return end
  local ply = self.Player

  for i = 1, #self.cols do
    self.cols[ i ]:SetText( self.cols[ i ].GetPlayerText( ply, self.cols[ i ] ) )
  end

  self.title:SetText( "" )

  if ( ply:GTeam() == TEAM_SPEC ) then
    self.nick:SetText( ply:Nick() )
  else
    local surv_name = ply:GetNamesurvivor()
    if ( surv_name != "none" ) then
      self.nick:SetText( ply:Nick() .. " (" .. surv_name .. ")" )
    else
      self.nick:SetText( ply:Nick() )
    end
  end

  self.rank:SetImage(BREACH.FLAGS[ply:GetNWString("country")] or "icon16/cross.png")
  if ( ply:IsAdmin() and ply:GetUserGroup() != "superadmin") then
    self.rank:SetImage( "nextoren_hud/scoreboard/shield.png" )
    if ply:GetUserGroup() == "event" then
      self.rank:SetImage( "icon16/flag_purple.png" )
    end
  elseif RXSEND_YOUTUBERS[ply:SteamID64()] then
    self.rank:SetImage( "icon16/user_red.png" )
  elseif ply:GetUserGroup() == "donator" then
    self.rank:SetImage( "icon16/ruby.png" )
  elseif ( ply:GetUserGroup() == "premium" and ply:GetNWBool("display_premium_icon", true) ) then
    self.rank:SetImage( "icon16/medal_gold_1.png" )
  end

  if ply:GetUserGroup() == "headadmin" then
    self.rank:SetImage( "icon16/shield_add.png" )
  elseif ply:GetUserGroup() == "cm" then
    self.rank:SetImage( "icon16/user_gray.png" )
  end

  if ply:GetUserGroup() == "superadmin" then
    self.rank:SetImage( "flags16/ua.png" )
  end

  if ply:SteamID64() == "76561198413522673" then
    self.rank:SetImage("flags16/tj.png")
  end

  if ply:SteamID64() == "76561198175293279" then
    self.rank:SetImage("flags16/ch.png")
  end

  if ply:SteamID64() == "76561198376629308" then
    self.rank:SetImage( "icon16/script_edit.png" )
  end

  if ply:SteamID64() == "76561199504347288" then
    self.rank:SetImage(BREACH.FLAGS[ply:GetNWString("country")] or "icon16/cross.png")
  end

  self.nick:SizeToContents()
  self.nick:SetTextColor( ColorForPlayer( ply ) )

  self.tag:SetText( GetLangRole( ply:GetRoleName() ) )

  self:LayoutColumns()

  if ( self.info ) then
    self.info:UpdatePlayerData()
  end

  if ( self.Player != LocalPlayer() ) then
    local muted = self.Player:IsMuted()
    self.voice:SetImage( muted && "icon16/sound_mute.png" || "icon16/sound.png" )
  else
    self.voice:Hide()
  end
end

function PANEL:ApplySchemeSettings()
  for _, v in ipairs( self.cols ) do
    v:SetFont( "MogM_5" )
    v:SetTextColor( COLOR_WHITE )
  end

  self.nick:SetFont( "MogM_5" )
  self.nick:SetTextColor( ColorForPlayer( self.Player ) )

  self.title:SetFont( "Cyb_Inv_Bar" )
  self.title:SetTextColor( ColorForPlayerTitle( self.Player ) )

  self.tag:SetFont( "MogM_5" )

  local pl_team = ( self.Player && self.Player:IsValid() ) && self.Player:GTeam() || TEAM_SPEC

  if ( pl_team == TEAM_USA || pl_team == TEAM_QRT || pl_team == TEAM_NAZI ) then
    self.tag:SetTextColor( ColorAlpha( color_white, 190 ) )
  else
    self.tag:SetTextColor( gteams.GetColor( pl_team ) )
  end
end

function PANEL:LayoutColumns()
  local startX = SB_ROW_HEIGHT - ScaleX(50) + self:GetWide() / 1.7
  local spacing = ScaleX(100)

  for i, v in ipairs(self.cols) do
    v:SizeToContents()
    v:SetPos( startX, ( SB_ROW_HEIGHT - v:GetTall() ) / 1.1 )
    if i == 1 then
      v:SetPos( ScrW() / 2, ( SB_ROW_HEIGHT - v:GetTall() ) / 1.1 )
    end
    if i == 2 then
      v:SetPos( ScrW() / 2.6, ( SB_ROW_HEIGHT - v:GetTall() ) / 1.1 )
    end
    if i == 3 then
      v:SetPos( ScrW() / 2.25, ( SB_ROW_HEIGHT - v:GetTall() ) / 1.1 )
    end
    if i == 4 then
      v:SetPos( ScrW() / 1.93, ( SB_ROW_HEIGHT - v:GetTall() ) / 1.1 )
    end
    startX = startX + v:GetWide() + spacing
  end

  self.tag:SizeToContents()
  self.tag:SetPos( ( self:GetWide() - self.tag:GetWide() ) / 2, ( SB_ROW_HEIGHT - self.tag:GetTall() ) / 2 )
end

function PANEL:PerformLayout()
  self.avatar:SetPos( ScaleX(24), 0 )
  self.avatar:SetSize( SB_ROW_HEIGHT, SB_ROW_HEIGHT )

  self.rank:SetPos( ScaleX(4), ScaleY(4) )

  if ( !sboard_panel ) then return end

  local fw = sboard_panel.ply_frame:GetWide()
  self:SetWide( sboard_panel.ply_frame.scroll.Enabled && fw - ScaleX(16) || fw )

  if ( !self.open ) then
    self:SetSize( self:GetWide(), SB_ROW_HEIGHT )
    if ( self.info ) then
      self.info:SetVisible( false )
    end
  elseif ( self.info ) then
    self:SetSize( self:GetWide(), ScaleY(100) + SB_ROW_HEIGHT )
    self.info:SetVisible( true )
    self.info:SetPos( ScaleX(5), SB_ROW_HEIGHT + ScaleY(5) )
    self.info:SetSize( self:GetWide(), ScaleY(100) )
    self.info:PerformLayout()
    self:SetSize( self:GetWide(), SB_ROW_HEIGHT + self.info:GetTall() )
  end

  self.nick:SetPos( SB_ROW_HEIGHT + ScaleX(30), ( SB_ROW_HEIGHT - self.nick:GetTall() ) / 2 )

  self:LayoutColumns()

  self.voice:SetVisible( !self.open )
  self.voice:SetSize( ScaleX(16), ScaleY(16) )
  self.voice:DockMargin( ScaleX(4), ScaleY(4), ScaleX(4), ScaleY(4) )
  self.voice:Dock( RIGHT )
end

function PANEL:DoClick( x, y ) end

function PANEL:SetOpen( o )
  if ( self.open ) then
    surface.PlaySound( "ui/buttonclickrelease.wav" )
  else
    surface.PlaySound( "ui/buttonclick.wav" )
  end
  self.open = o
  if ( self.info ) then
    self.info:UpdateData()
  end
  self:PerformLayout()
  self:GetParent():PerformLayout()
  sboard_panel:PerformLayout()
end

function PANEL:DoRightClick()
  local menu = DermaMenu( self )
  menu.Player = self:GetPlayer()

  local close = hook.Call( "BrScoreboardMenu", nil, menu )
  if ( close ) then
    menu:Remove()
  end

  if RXSEND_YOUTUBERS[menu.Player:SteamID64()] then
    menu:AddOption( "YouTube Channel", function()
      gui.OpenURL(RXSEND_YOUTUBERS[menu.Player:SteamID64()])
      surface.PlaySound("buttons/button9.wav")
    end):SetIcon("icon16/user_red.png")
  end

  menu:AddSpacer()

  local CopyMenu = menu:AddSubMenu( "Copy" )
  CopyMenu:AddOption( menu.Player:Nick( true ), function()
    SetClipboardText( menu.Player:Nick( true ) )
    surface.PlaySound( "buttons/button9.wav" )
  end ):SetIcon( "icon16/page_copy.png" )
  CopyMenu:AddOption( "SteamID", function()
    SetClipboardText( menu.Player:SteamID() )
    surface.PlaySound( "buttons/button9.wav" )
  end):SetIcon( "icon16/page_copy.png" )
  CopyMenu:AddOption( "SteamID64", function()
    SetClipboardText( menu.Player:SteamID64() )
    surface.PlaySound( "buttons/button9.wav" )
  end ):SetIcon( "icon16/page_copy.png" )

  if !menu.Player:IsBot() then
    menu:AddOption( "Open Achievements", function()
      OpenAchievementTab(menu.Player)
      surface.PlaySound( "buttons/button9.wav" )
    end ):SetIcon( "icon16/chart_bar.png" )
  end

  menu:AddOption( "Open Steam Community URL", function()
    gui.OpenURL( "http://steamcommunity.com/profiles/"..menu.Player:SteamID64() )
    surface.PlaySound( "buttons/button9.wav" )
  end ):SetIcon( "icon16/world_link.png" )

  menu:AddSpacer()
  menu:Open()

  menu.Paint = function( self, w, h )
    if ( !GAMEMODE.ShowScoreboard ) then
      self:Remove()
    end
    draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_black, 225 ) )
  end
end

vgui.Register( "BrScoreboardPlayerRow", PANEL, "Button" )

local function CompareScore( pa, pb )
  if ( !ValidPanel( pa ) ) then return false end
  if ( !ValidPanel( pb ) ) then return true end
  local a = pa:GetPlayer()
  local b = pb:GetPlayer()
  if ( !IsValid( a ) ) then return false end
  if ( !IsValid( b ) ) then return true end
  if ( a:Frags() == b:Frags() ) then return a:Deaths() < b:Deaths() end
  return a:Frags() > b:Frags()
end

local PANEL = { }

function PANEL:Init()
  local name = "Unnamed"
  self.color = COLOR_WHITE
  self.rows = {}
  self.rowcount = 0
  self.rows_sorted = {}
  self.group = "spec"
end

function PANEL:SetGroupInfo( name, color, group, groupowner )
  self.name = name
  self.color = color
  self.group = group
end

local bgcolor = Color( 20, 20, 20, 150 )
local clrgray = Color( 198, 198, 198, 210 )

function PANEL:Paint()
  local mnoj = 0.4
  draw.RoundedBox( 2, 0, 0, self:GetWide(), self:GetTall(), Color(self.color.r * mnoj, self.color.g * mnoj, self.color.b * mnoj, self.color.a) )
  surface.SetFont( "MogM_5" )
  local txt
  if ( self.name == BREACH.TranslateString("l:spectators") ) then
    txt = self.name.. " ( "..BREACH.TranslateString("l:players")..": " .. self.rowcount .. " )"
  else
    txt = self.name.. " ( "..BREACH.TranslateString("l:alive")..": " .. self.rowcount .. " )"
  end
  local w, h = surface.GetTextSize( txt )
  draw.SimpleTextOutlined( txt, "MogM_5", self:GetWide() / 2, ScaleY(18) - h / 2, clrgray, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.4, color_black )
end

function PANEL:AddPlayerRow( ply )
  if ( !self.rows[ ply ] ) then
    local row = vgui.Create( "BrScoreboardPlayerRow", self )
    row:SetPlayer( ply )
    self.rows[ ply ] = row
    self.rowcount = table.Count( self.rows )
    self:PerformLayout()
  end
end

function PANEL:HasPlayerRow( ply )
  return self.rows[ ply ] != nil
end

function PANEL:HasRows()
  return self.rowcount > 0
end

function PANEL:UpdateSortCache()
  self.rows_sorted = {}
  for _, v in pairs( self.rows ) do
    table.insert( self.rows_sorted, v )
  end
  table.sort( self.rows_sorted, CompareScore )
end

function PANEL:UpdatePlayerData()
  local to_remove = {}
  for k, v in pairs( self.rows ) do
    if ( ValidPanel( v ) && IsValid( v:GetPlayer() ) && ScoreGroup( v:GetPlayer(), self.custgroup ) == self.group ) then
      v:UpdatePlayerData()
    else
      table.insert( to_remove, k )
    end
  end
  if ( #to_remove == 0 ) then return end
  for _, ply in pairs( to_remove ) do
    local pnl = self.rows[ ply ]
    if ( ValidPanel( pnl ) ) then
      pnl:Remove()
    end
    self.rows[ ply ] = nil
  end
  self.rowcount = table.Count( self.rows )
  self:UpdateSortCache()
  self:InvalidateLayout()
end

function PANEL:PerformLayout()
  if ( self.rowcount < 1 ) then
    self:SetVisible( false )
    return
  end
  self:SetSize( self:GetWide(), ScaleY(30) + self.rowcount + self.rowcount * SB_ROW_HEIGHT )
  self:UpdateSortCache()
  local y = ScaleY(24)
  for _, v in ipairs( self.rows_sorted ) do
    v:SetPos( 0, y )
    v:SetSize( v:GetWide(), v:GetTall() )
    y = y + v:GetTall() + ScaleY(1)
  end
  self:SetSize( self:GetWide(), ScaleY(30) + ( y - ScaleY(24) ) )
end

vgui.Register( "BrScoreGroup", PANEL, "Panel" )