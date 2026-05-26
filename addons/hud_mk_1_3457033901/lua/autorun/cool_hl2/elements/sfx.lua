if SERVER then return end

local HUDRT, HUDRTMat, HUDRTMat1, HUDRTMat2, HUDRTMat3
local scrW, scrH = ScrW(), ScrH()
local render_finished = true

local function RefreshRT()
	local textureFlags = 0
	textureFlags = textureFlags + 16
	textureFlags = textureFlags + 256
	textureFlags = textureFlags + 512
	textureFlags = textureFlags + 32768
	HUDRT = GetRenderTargetEx('cool-hud-hudrt-' .. scrW .. '-' .. scrH, scrW, scrH, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_ONLY, textureFlags, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGBA8888)

	--Regular RTMat
	HUDRTMat = CreateMaterial('cool-hud-hudrt', 'UnlitGeneric', {
		['$basetexture'] = 'models/debug/debugwhite',
		['$translucent'] = '1',
		['$halflambert'] = '1',
		['$color'] = '1 1 1',
		['$color2'] = '1 1 1',
		['$alpha'] = '1',
		['$nolod'] = '1',
		['$additive'] = '0',
	})

	HUDRTMat:SetFloat('$alpha', '1')

	HUDRTMat1 = CreateMaterial('cool-hud-hudrt1', 'UnlitGeneric', {
		['$basetexture'] = 'models/debug/debugwhite',
		['$translucent'] = '1',
		['$halflambert'] = '1',
		['$color'] = '1 0 1',
		['$alpha'] = '0.75',
		['$nolod'] = '1',
		['$additive'] = '1',
	})

	HUDRTMat2 = CreateMaterial('cool-hud-hudrt2', 'UnlitGeneric', {
		['$basetexture'] = 'models/debug/debugwhite',
		['$translucent'] = '1',
		['$halflambert'] = '1',
		['$color'] = '0 1 0',
		['$alpha'] = '0.75',
		['$nolod'] = '1',
		['$additive'] = '0',
	})

	HUDRTMat:SetTexture('$basetexture', HUDRT)
	HUDRTMat1:SetTexture('$basetexture', HUDRT)
	HUDRTMat2:SetTexture('$basetexture', HUDRT)
	HUDRTMat1:SetVector('$color', Color(255, 0, 0):ToVector())
	HUDRTMat2:SetVector('$color', Color(0, 255, 255):ToVector())
end

timer.Simple(0,function()
	RefreshRT()
end)

local glitchEffects = {}
function Cool_HL2.GenerateGlitch(duration,rate,strength)
	local w,h = scrW,scrH
	local minCut = h/75
	local maxCut = h/25

	for i = 1, rate do
		local offset1 = math.random(-strength,strength)
		local offset2 = math.random(-strength,strength)
		glitchEffects[i] = glitchEffects[i] || {}
		glitchEffects[i].duration = RealTime() + duration/rate*i
		glitchEffects[i].iterations = {}

		local totalHeight = -10
		while totalHeight < h do
			local data = {}
			data['aberration'] = math.random(2,8)
			data['width'] = w
			data['height'] = math.floor(math.random(minCut,maxCut))
			data['x'] = math.random(offset1,offset1 + offset2)
			data['y'] = math.floor(totalHeight)
			data['u1'] = 0
			data['u2'] = 1
			data['v1'] = totalHeight/scrH
			data['v2'] = (totalHeight + data['height'])/scrH
	
			table.insert(glitchEffects[i].iterations,data)
			totalHeight = totalHeight + data.height
	
			if totalHeight >= h then break end
		end
	end
end

function Cool_HL2.PreDrawHUDFX(self)
	if not Cool_HL2.cvar_sfx:GetBool() || not HUDRT then return end

    if not render_finished then
        Cool_HL2.PopFX(self)
    end

    render_finished = false

    render.PushRenderTarget(HUDRT)
    render.OverrideColorWriteEnable(true, true)
    render.OverrideAlphaWriteEnable(true, true)

    render.Clear(0, 0, 0, 0, true, true)

    cam.Start2D()

    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)

    surface.DisableClipping(true)

    if Cool_HL2.cvar_scanline:GetBool() then
        render.SetStencilEnable(true)
        render.ClearStencil()

        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_REPLACE)
        render.SetStencilZFailOperation(STENCIL_KEEP)

        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
    end
end

function Cool_HL2.PostDrawHUDFX(self)
	if not Cool_HL2.cvar_sfx:GetBool() || not HUDRT then return end

    if Cool_HL2.cvar_scanline:GetBool() then
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilFailOperation(STENCIL_KEEP)

        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
        surface.SetDrawColor(0, 0, 0, 175)

        for i = 1, ScrH(), 2 do
            surface.DrawLine(0, i, scrW, i)
        end

        render.OverrideBlend(false)
        render.SetStencilEnable(false)
    end

    Cool_HL2.PopFX(self)

	local glitch = glitchEffects[1]
	while glitch and glitch.duration < RealTime() do
		table.remove(glitchEffects,1)
		glitch = glitchEffects[1]
	end

	if not LocalPlayer():Alive() && not glitch then
		Cool_HL2.GenerateGlitch(0.5,2,20)
	end

	local w, h = scrW, scrH

	surface.SetDrawColor(255, 255, 255)
    HUDRTMat:SetFloat('$alpha', 0.75)

	if not glitch then	
		HUDRTMat:SetVector('$color', Color(255, 255, 255):ToVector())
		if Cool_HL2.cvar_abbration:GetBool() then
			surface.SetMaterial(HUDRTMat2)
			surface.DrawTexturedRectUV(0, 0, ScrW(), ScrH(), 0.0005, 0, 1.0005, 1)
	
			surface.SetMaterial(HUDRTMat1)
			surface.DrawTexturedRectUV(0, 0, ScrW(), ScrH(), -0.0005, 0, 0.9995, 1)
		end
	
		surface.SetMaterial(HUDRTMat)
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	else
		HUDRTMat:SetVector('$color', Color(255, 100, 125):ToVector())
		for i, iteration in ipairs(glitch.iterations) do
			surface.SetMaterial(HUDRTMat2)
			surface.DrawTexturedRectUV(iteration['x'] + iteration['aberration'], iteration['y'], iteration['width'], iteration['height'], iteration['u1'], iteration['v1'], iteration['u2'], iteration['v2'])

			surface.SetMaterial(HUDRTMat1)
			surface.DrawTexturedRectUV(iteration['x'] - iteration['aberration'], iteration['y'], iteration['width'], iteration['height'], iteration['u1'], iteration['v1'], iteration['u2'], iteration['v2'])

			surface.SetMaterial(HUDRTMat)
			surface.DrawTexturedRectUV(iteration['x'], iteration['y'], iteration['width'], iteration['height'], iteration['u1'], iteration['v1'], iteration['u2'], iteration['v2'])
		end
	end
end

function Cool_HL2.PopFX(self)
    render_finished = true

    render.PopFilterMag()
    render.PopFilterMin()

    surface.DisableClipping(false)

    cam.End2D()

    render.OverrideAlphaWriteEnable(false)
    render.OverrideColorWriteEnable(false)

    render.PopRenderTarget()
end

