-- FamDarling 0.3 | independent UE4SS table reaction
local H = require("UEHelpers")
local dir = "ue4ss/Mods/FamDarling/frames/"
local fam = "/Game/Bacchus/Gameplay/Character/Fam/"
local line = "BATTLE_B-CHOICE_PHASE000_020"
local voice = "/Game/Bacchus/Audio/Voice/" .. line
local enabled, nextId, running, cache = true, 1, nil, {}
local function log(msg) print("[FamDarling] "..tostring(msg).."\n") end
local function valid(o) return type(o)=="userdata" and o:IsValid() end
local function name(o) return valid(o) and o:GetFullName() or "-" end
local function lib(n) return StaticFindObject("/Script/Engine.Default__"..n) end
local function maybe(fn,...)
    local ok,v=pcall(fn,...)
    if ok then return v end
end
local function now(s) return s.gs:GetRealTimeSeconds(s.world) end
-- Component fields differ across the table, bar and transient movie objects.
local function visible(c)
    if not valid(c) or c.bHiddenInGame then return false end
    local flag=maybe(function() return c.bVisible end)
    if type(flag)=="boolean" then return flag end
    if type(flag)=="number" then return flag~=0 end
    local v=maybe(function() return c:IsVisible() end)
    return v~=false
end
local function findPlanes()
    local duel,bar
    for _,c in ipairs(FindAllOf("StaticMeshComponent") or {}) do
        if valid(c) then
            local k=c:GetFName():ToString()
            if (k=="PlaneMovie" or k=="Plane") and visible(c) then
                local o=c:GetOwner()
                if valid(o) and not o.bHidden then
                    if k=="PlaneMovie" and name(o):find("BP_BT0000") then duel=c end
                    if k=="Plane" and name(o):find("SearchMode_Fam.*LookPlayerCamera") then bar=c end
                end
            end
        end
    end
    return duel,bar
end
local function media(i)
    local n="MP_MainGame_Fam_0"..i
    return StaticFindObject(fam..n.."."..n)
end
local function source(mp)
    if not valid(mp) then return "" end
    local u=mp:GetUrl()
    if type(u)~="string" then u=u:ToString() end
    return u:upper()
end
local function channel(m)
    local n=m:K2_GetScalarParameterValue(FName("UseTexture01"))
    return n and n>0.5 and 1 or 0
end
local function waitPose(u)
    return u:find("STANDBY",1,true) or u:find("FAM_IDLE",1,true)
        or u:find("FAM_SUGGEST_",1,true)
end
local menus={"WB_GameMenu_C","WB_Setting_C","WB_MainGame_FamTrickHelpDialog_C","WB_MainGame_DrinkResult_C"}
local dialoguePanels={"WB_CommonDialogue_ForSearch_C","WB_CommonDialogue_C","WB_SharedDialogue_C","WB_MainGame_DialogueText_C"}
local function panelShown(classes,rootOnly)
    for _,class in ipairs(classes) do
        for _,panel in ipairs(maybe(FindAllOf,class) or {}) do
            if valid(panel) and maybe(function()
                return panel:IsVisible() and (not rootOnly or panel:IsInViewport())
            end) then return true end
        end
    end
    return false
end
local function hasSpeech()
    for _,a in ipairs(maybe(FindAllOf,"AudioComponent") or {}) do
        if valid(a) and maybe(function()
            return a:IsPlaying() and name(a.Sound):find("/Audio/Voice/",1,true)
        end) then return true end
    end
    return false
end
local function performable(u,story)
    u=u:match("[^/]+$") or u
    if waitPose(u) then return true end
    if u:find("DRINK") or u:find("PUKE") or u:find("CHEERS") or u:find("TRICK_") or
       u:find("RESULT") or u:find("FAM_WIN") or u:find("CUTIN") then return false end
    return u:find("T_EVENT_") or u:find("FAM_YES_") or u:find("FAM_BOW_") or (story and u~="")
end
local function check(s)
    if not valid(s.world) or not valid(s.owner) or not valid(s.mid) or not visible(s.p) then return false,"unloaded/hidden" end
    if s.owner.bHidden or s.gs:IsGamePaused(s.world) then return false,"paused/hidden" end
    if name(s.p:GetMaterial(0))~=s.material then return false,"new material" end
    if s.bar then return true end
    for _,k in ipairs({"PaperFlipbook_Front","PaperFlipbook_Back"}) do
        local fb=s.owner[k]
        if visible(fb) and maybe(function() return fb:IsPlaying() and valid(fb:GetFlipbook()) end) then
            return false,"special animation"
        end
    end
    local ch=channel(s.mid)
    local mp=s.players[ch]
    local u=source(mp)
    if s.test then
        if s.previewURL~=u then return false,"new movie" end
    elseif not performable(u,s.story) then
        if not (u=="" and s.lastURL and (s.start or s.story)) then return false,"movie "..u:sub(-60) end
    end
    if u~="" then s.lastURL=u end
    return true,nil,ch
end
local function mouse(s)
    local ui=StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary")
    local z=ui:GetViewportSize(s.world)
    local m=ui:GetMousePositionOnViewport(s.world)
    local scale=ui:GetViewportScale(s.world)
    if z.X<=0 or z.Y<=0 or scale<=0 then return end
    return m.X*scale,m.Y*scale,z.X,z.Y
end
local function projected(s,w,h)
    local pc=H.GetPlayerController()
    local p=s.p
    local center=p:K2_GetComponentLocation()
    local scale=p:K2_GetComponentScale()
    local lo,hi={},{}
    p:GetLocalBounds(lo,hi)
    local function project(v)
        local out={}
        if not pc:ProjectWorldLocationToScreen(v,out,false) then error("behind camera") end
        return out.X,out.Y
    end
    local x,y=project(center)
    local width,height=0,0
    for axis,vec in pairs({X=p:GetForwardVector(),Y=p:GetRightVector(),Z=p:GetUpVector()}) do
        local size=(hi[axis]-lo[axis])*scale[axis]/2
        if math.abs(size)>0.001 then
            local xx,yy=project({X=center.X+vec.X*size,Y=center.Y+vec.Y*size,Z=center.Z+vec.Z*size})
            width=width+2*math.abs(xx-x)
            height=height+2*math.abs(yy-y)
        end
    end
    if s.bar and height>h*0.2 and width>w*0.05 and width/height<1.15 then return {x,y,width,height} end
    if height>0.22*h and height<1.7*h and width>0.19*w and width<1.85*w and width/height>1.2 and width/height<2.3 then
        return {x,y,width,height}
    end
end
local function hit(s)
    local x,y,w,h=mouse(s)
    if not x then return false,"no pointer" end
    local t=maybe(projected,s,w,h)
    local u,v
    if t then
        u,v=math.abs(x-t[1])/t[3],0.5+(y-t[2])/t[4]
    else
        u,v=math.abs(x-w/2)/math.min(w,h*16/9),(y/h-0.025)/0.66
    end
    if s.bar then
        if not t then return x>w*.34 and x<w*.66 and y>h*.08 and y<h*.64,"bar screen" end
        return u<.42 and v>.01 and v<.65 and y<h*.68,string.format("bar %.2f/%.2f",u,v)
    end
    local radius=(v<0.17 and 0.13) or (v<0.30 and 0.17) or (v<0.55 and 0.22) or 0.18
    return v>=0.065 and v<=0.82 and u<=radius and y<h*0.68,
        string.format("%s x%.2f y%.2f uv %.3f/%.3f limit %.2f",t and "mesh" or "screen",x/w,y/h,u,v,radius)
end
local function texture(s,id)
    local root=s.bar and "ue4ss/Mods/FamDarling/story03/" or dir
    local pathKey=root..id
    if not valid(cache[pathKey]) then
        local path=lib("BlueprintPathsLibrary"):ConvertRelativePathToFull(root..id..".png",""):ToString()
        cache[pathKey]=lib("KismetRenderingLibrary"):ImportFileAsTexture2D(s.world,path)
    end
    if not valid(cache[pathKey]) then error("missing frame "..id) end
    return cache[pathKey]
end
local function soundAsset()
    local snd=StaticFindObject(voice.."."..line)
    if not valid(snd) then snd=maybe(LoadAsset,voice.."."..line) end
    if not valid(snd) then snd=StaticFindObject(voice.."."..line) end
    if not valid(snd) then snd=maybe(LoadAsset,voice) end
    if not valid(snd) then snd=StaticFindObject(voice.."."..line) end
    if valid(snd) and name(snd):find("SoundWave") then return snd end
end
local function speak(s,snd)
    if not valid(snd) then log("voice not loaded: "..line); return end
    s.audio=s.gs:SpawnSound2D(s.world,snd,s.speaking and 0.55 or 1.0,1.0,0.0,CreateInvalidObject(),false,true)
    if not valid(s.audio) then log("no audio component"); return end
    s.audioStart=now(s)
    log("Darling: "..line)
end
local function stop(s)
    if valid(s.audio) then s.audio:Stop() end
    s.audio=nil
end
local function restoreSlot(s)
    if s.last and valid(s.mid) and valid(s.original) then
        local curr=s.mid:K2_GetTextureParameterValue(s.param)
        if name(curr)==s.last then s.mid:SetTextureParameterValue(s.param,s.original) end
    end
    s.frame=nil
    s.last=nil
end
local function release(reason)
    local s=running
    if not s then return end
    running=nil
    pcall(stop,s)
    local ok,why=pcall(restoreSlot,s)
    if not ok then log("restore: "..tostring(why)) end
    if s.base and valid(s.base) and valid(s.p) and name(s.p:GetMaterial(0))==s.material then
        s.p:SetMaterial(0,s.base)
    end
    log("end: "..reason)
end
local function bind(s,ch)
    if s.param then restoreSlot(s) end
    s.ch=ch
    s.param=FName(s.bar and "Texture" or "Texture0"..ch)
    s.original=s.mid:K2_GetTextureParameterValue(s.param)
    local expected=s.bar and "T_FAM_STAND" or "MT_MAINGAME_FAM_"
    return name(s.original):upper():find(expected,1,true)
end
local function show(s,id)
    if s.frame==id then return end
    local tex=texture(s,id)
    s.last=name(tex)
    s.mid:SetTextureParameterValue(s.param,tex)
    if name(s.mid:K2_GetTextureParameterValue(s.param))~=s.last then error("texture did not bind") end
    s.frame=id
end
local ends={120,290,420,500,630,790,920,1000}
local function frame(s,ms)
    if s.id==1 then return "a"..(math.floor(ms/80)%3+1) end
    for i,t in ipairs(ends) do if ms<t then return "b"..i end end
    return "b8"
end
local function tick()
    local s=running
    if not s then return end
    local ok,why,ch=check(s)
    if not ok then release(why);return end
    local t=now(s)
    if t-s.checkTime>=.2 then
        if panelShown(menus,true) then release("menu");return end
        s.checkTime=t
    end
    if not s.bar and ch~=s.ch then
        if not bind(s,ch) then release("new texture");return end
    end
    if name(s.mid:K2_GetTextureParameterValue(s.param))~=(s.last or name(s.original)) then release("game changed texture");return end
    if not s.start then
        local snd=maybe(soundAsset)
        show(s,frame(s,0))
        s.start=now(s)
        local voiced,err=pcall(speak,s,snd)
        if not voiced then pcall(stop,s);log("audio: "..tostring(err)) end
        nextId=3-s.id
        log(s.input.." play "..s.id.." "..(s.bar and "bar" or "table")..(s.story and " dialogue" or ""))
        return
    end
    if s.audioStart and t-s.audioStart>=.88 then stop(s);s.audioStart=nil end
    local ms=(t-s.start)*1000
    if ms<0 or ms>=(s.id==1 and 960 or 1000) then release("complete");return end
    show(s,frame(s,ms))
end
local function trigger(input)
    local test=input=="F9"
    if not enabled and not test then return end
    local duel,bar=findPlanes()
    if not duel and not bar then if test then log("no visible Fam plane") end;return end
    local s={world=H.GetWorld(),gs=lib("GameplayStatics"),id=nextId,test=test,input=input}
    if not valid(s.world) or not valid(s.gs) or s.gs:IsGamePaused(s.world) or panelShown(menus,true) then return end
    s.players={[0]=media(0),[1]=media(1)}
    local u0,u1=source(s.players[0]),source(s.players[1])
    s.speaking=hasSpeech()
    s.story=s.speaking or panelShown(dialoguePanels,false)
    s.bar=bar~=nil and (not duel or (u0=="" and u1==""))
    if s.bar and not (s.story or test or input=="middle") then return end
    s.p=s.bar and bar or duel
    if not s.p then return end
    s.owner=s.p:GetOwner()
    if not test then
        local inside,msg=hit(s)
        log(input..(inside and " hit " or " miss ")..msg)
        if not inside then return end
    end
    local m=s.p:GetMaterial(0)
    if not valid(m) then log("no material");return end
    if not s.bar and u0=="" and u1=="" then log("no movie or dialogue plane");return end
    if m:GetClass():GetFName():ToString()~="MaterialInstanceDynamic" then
        if not s.bar and not name(m):find("MI_Fam_Movie",1,true) then log("unexpected material");return end
        s.base=m
        m=s.p:CreateDynamicMaterialInstance(0,m,FName("FamDarlingPreview"))
        if not valid(m) then log("material not ready");return end
    end
    s.mid=m;s.material=name(m)
    running=s
    local ch=s.bar and 0 or channel(m)
    s.previewURL=source(s.players[ch])
    if not bind(s,ch) then release("other texture "..name(s.original));return end
    s.checkTime=now(s)
    tick()
end
-- Only pass plain input values between callbacks. UObject access stays on the
-- game thread and a click renders its first frame in the same update.
local request,toggle,lastToggle
local function pump()
    local input=request
    request=nil
    if toggle then
        toggle=false
        local t=maybe(function() return lib("GameplayStatics"):GetRealTimeSeconds(H.GetWorld()) end)
        if not t or not lastToggle or t<lastToggle or t-lastToggle>.55 then
            lastToggle=t
            enabled=not enabled
            release("toggle")
            cache={}
            log(enabled and "clicks enabled" or "clicks disabled; F9 preview still available")
            return
        end
    end
    if running then
        tick()
        if running then
            return
        end
    end
    if input then trigger(input) end
end
local function update()
    if request or running or toggle then
        local ok,err=pcall(pump)
        if not ok then pcall(release,"error");log("update: "..tostring(err)) end
    end
    return false
end
RegisterKeyBind(Key.LEFT_MOUSE_BUTTON,function() if enabled then request=request or "left" end end)
RegisterKeyBind(Key.MIDDLE_MOUSE_BUTTON,function() if enabled then request=request or "middle" end end)
RegisterKeyBind(Key.F9,function() request="F9" end)
RegisterKeyBind(Key.F10,function() toggle=true end)
local ok=pcall(LoopInGameThreadAfterFrames,1,update)
if not ok then
    log("using timed game thread loop")
    LoopInGameThreadWithDelay(16,update)
end
log("0.3 ready | left/middle click Fam | F9 preview | F10 toggle clicks")

