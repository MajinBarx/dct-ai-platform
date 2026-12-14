-- Mount only in layout panels. A selector's immediate parent may be an overlay.
return function(hud,current,run,toggle,members,assign,bridge,groups,platform)
  local function try(fn)
    local ok,v=pcall(fn)
    if ok then return v end
  end
  local function valid(o) return o and try(function() return o:IsValid() end)==true end
  local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
  local target,localHud,cache,active,warnings=nil,nil,{},nil,{}
  DCT.on("map_loaded",function() target,localHud,cache,active=nil,nil,{},nil end)
  local function capture(_,param)
    local r=param:get()
    if valid(r) then target=r end
  end
  for _,path in ipairs({
    "/Script/AITycoon.DCTPlayerController:ClientOpenRackService",
    "/Script/AITycoon.DCTPlayerController:OpenRackService",
    "/Script/AITycoon.DCTHUD:OpenRackService"
  }) do
    if valid(StaticFindObject(path)) then pcall(DCT.hook,path,capture) end
  end
  local function visible(w)
    return valid(w) and try(function() return w:IsVisible() end)
      and try(function() return w:IsInViewport() end)~=false
  end
  local function context()
    if not valid(localHud) then localHud=hud() end
    if not valid(localHud) then return end
    local service=localHud.RackServiceWidget
    if valid(service) and current(target) and try(function() return service:IsVisible() end) then return service,service,"rack" end
    local console=localHud.AgentConsoleWidget
    if visible(console) and valid(console.Pages) then
      local page=console.Pages:GetActiveWidget()
      if valid(page) then return page,console,"ops" end
    end
  end
  local function parent(anchor)
    local vertical=StaticFindObject("/Script/UMG.VerticalBox")
    for i=1,10 do
      if not valid(anchor) then return end
      anchor=anchor:GetParent()
      if valid(anchor) and anchor:IsA(vertical) then return anchor end
    end
  end
  local function locate(page,kind)
    if kind=="rack" then return parent(page.ModeSelector) or parent(page.WorkSection),"rack" end
    -- Some console pages are wrapped in a scroll box or a size box.
    local queue={page}
    for i=1,64 do
      local w=queue[i]
      if not w then break end
      if valid(w) then
        if valid(w.GroupBox) then return parent(w.GroupBox) or parent(w.ModeBar),"compute" end
        if valid(w.CapacitySection) and valid(w.PlatformCard) then return parent(w.CapacitySection),"platform" end
        if valid(w.PlatformFacts) then return parent(w.PlatformFacts),"platform" end
        for j=0,math.min(63,(try(function() return w:GetChildrenCount() end) or 0)-1) do
          queue[#queue+1]=w:GetChildAt(j)
        end
      end
    end
  end
  local function mount(page,owner,kind)
    local host,mode=locate(page,kind)
    local view={page=page,owner=owner,mode=mode,buttons={}}
    if not valid(host) then
      if mode then DCT.warn("No vertical layout for %s controls",mode) end
      return view
    end
    local font=StaticFindObject("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
    local function new(name)
      return StaticConstructObject(StaticFindObject("/Script/UMG."..name),owner.WidgetTree)
    end
    local line=new("HorizontalBox")
    view.line=line
    local function button(weight)
      local box,text=new("Border"),new("TextBlock")
      if valid(font) then text.Font.FontObject=font; text.Font.TypefaceFontName=FName("SemiBold") end
      text.Font.Size=13
      text:SetVisibility(3)
      text:SetAutoWrapText(true)
      box:SetContent(text)
      box:SetPadding({Left=10,Top=6,Right=10,Bottom=6})
      local slot=line:AddChildToHorizontalBox(box)
      slot:SetSize({SizeRule=1,Value=weight})
      slot:SetPadding({Left=0,Right=5,Top=0,Bottom=0})
      table.insert(view.buttons,{box=box,text=text})
    end
    button(1)
    button(1)
    if mode=="platform" then button(1) end
    host:AddChildToVerticalBox(line):SetPadding({Left=0,Right=0,Top=6,Bottom=4})
    DCT.log("Mounted AI Platform controls in %s",mode)
    return view
  end
  local function paint(b,label,selected,fn)
    if not valid(b.box) or not valid(b.text) then return end
    b.fn=fn
    if label~=b.label then b.text:SetText(FText(label)); b.label=label end
    local style=selected and 2 or fn and 1 or 0
    if style~=b.style then
      b.box:SetBrushColor({R=.005,G=style==0 and .021 or .055,B=style==0 and .058 or .15,A=1})
      local ink=selected and {R=1,G=.56,B=.035,A=1} or {R=.7,G=.83,B=1,A=1}
      b.text:SetColorAndOpacity({SpecifiedColor=ink,ColorUseRule=0})
      b.style=style
    end
  end
  local function update()
    local page,owner,kind=context()
    active=nil
    if kind~="rack" then target=nil end
    if not page then return end
    local key=page:GetAddress()
    local v=cache[key]
    if not v or not same(v.page,page) or not same(v.owner,owner) then
      v=mount(page,owner,kind)
      cache[key]=v
    end
    if not valid(v.line) then return end
    local enabled=bridge.active()
    local visibility=enabled and 0 or 1
    if v.line:GetVisibility()~=visibility then v.line:SetVisibility(visibility) end
    if not enabled then return end
    active=v
    local now=os.time()
    if v.nextUpdate and now<v.nextUpdate and same(v.rack or page,target or page) then return end
    v.nextUpdate,v.rack=now+2,target
    local b=v.buttons
    if v.mode=="platform" then
      local model,share,stats=platform()
      paint(b[1],"Model    "..model,false,function() return platform("model") end)
      paint(b[2],"AI "..share.."%    /    Company "..(100-share).."%",false,function() return platform("share") end)
      paint(b[3],stats,false)
      return
    end
    local id
    if v.mode=="rack" then
      local rack=target
      local pct=assign.read(rack)
      id=rack.RackGroup
      local can=pct or assign.available(rack) and assign.eligible(rack)
      paint(b[1],pct and ("AI Platform   "..pct.."%   /   Release") or can and "Assign to AI Platform" or "AI Platform unavailable",
        pct~=nil,can and function() assert(same(target,rack),"Rack changed"); return toggle({rack}) end)
    else
      local ids=groups()
      local index=1
      for i,n in ipairs(ids) do if n==v.id then index=i end end
      id=ids[index]
      paint(b[1],id and (assign.group(id).."    /    Next group") or "No rack groups",false,
        id and function() v.id=ids[index%#ids+1] end)
    end
    if not id or id==0 then paint(b[2],"Select a group first",false); return end
    local list=members(id)
    local count=0
    for _,r in ipairs(list) do if assign.read(r) then count=count+1 end end
    local label=assign.group(id)..(count>0 and "   /   Release AI" or "   /   AI Platform")
    paint(b[2],label,count>0,#list>0 and function() return toggle(members(id)) end)
  end
  local function refresh()
    local ok,err=pcall(update)
    if not ok and not warnings[tostring(err)] then
      warnings[tostring(err)]=true
      DCT.warn("AI Platform controls: %s",tostring(err))
    end
  end
  DCT.every(500,refresh)
  DCT.key("LEFT_MOUSE_BUTTON",function()
    if not active or not same(active.page,context()) then return end
    for _,b in ipairs(active.buttons) do
      if b.fn and valid(b.box) and b.box:IsHovered() then
        active.nextUpdate=nil
        local ok,result=run(b.fn)
        refresh()
        if not ok and valid(b.text) then b.text:SetText(FText(result)); b.label=nil end
        return
      end
    end
  end)
end
