-- The mode selector in the rack menu, and the capacity on the platform page of Agent Ops.
-- The group selector on the Compute page is the game's own, see production.cpp.
return function(hud,current,run,modes,bridge)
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
  local function platformPage(page)
    -- Some console pages are wrapped in a scroll box or a size box.
    local queue={page}
    for i=1,64 do
      local w=queue[i]
      if not w then break end
      if valid(w) then
        if valid(w.CapacitySlider) and valid(w.PlatformCard) then return w end
        for j=0,math.min(63,(try(function() return w:GetChildrenCount() end) or 0)-1) do
          queue[#queue+1]=w:GetChildAt(j)
        end
      end
    end
  end
  local function place(anchor,line)
    local host=anchor:GetParent()
    assert(valid(host),"Missing mode layout")
    local function is(name) return host:IsA(StaticFindObject("/Script/UMG."..name)) end
    local slot=anchor.Slot
    if is("ContentWidget") then
      host:SetContent(line)
      return host
    end
    if is("CanvasPanel") then
      local s=host:AddChildToCanvas(line)
      s:SetLayout(slot.LayoutData)
      s:SetAutoSize(slot.bAutoSize)
      s:SetZOrder(slot.ZOrder)
    elseif is("GridPanel") then
      -- Share the cell. Only one of the two is visible at a time.
      local s=host:AddChildToGrid(line,slot.Row,slot.Column)
      local p=slot.Padding
      s:SetRowSpan(slot.RowSpan)
      s:SetColumnSpan(slot.ColumnSpan)
      s:SetLayer(slot.Layer)
      s:SetPadding({Left=p.Left,Right=p.Right,Top=p.Top,Bottom=p.Bottom})
      s:SetHorizontalAlignment(slot.HorizontalAlignment)
      s:SetVerticalAlignment(slot.VerticalAlignment)
    elseif is("Overlay") or is("VerticalBox") or is("HorizontalBox") then
      local function layout(w)
        local t=w.Slot
        if not valid(t) then return {} end
        local p=t.Padding
        return {pad={Left=p.Left,Right=p.Right,Top=p.Top,Bottom=p.Bottom},
          size=try(function() return {SizeRule=t.Size.SizeRule,Value=t.Size.Value} end),
          h=t.HorizontalAlignment,v=t.VerticalAlignment}
      end
      local function add(w,l)
        local t=host:AddChild(w)
        if valid(t) and l.pad then
          t:SetPadding(l.pad)
          if l.size then t:SetSize(l.size) end
          t:SetHorizontalAlignment(l.h)
          t:SetVerticalAlignment(l.v)
        end
      end
      local after={}
      if not is("Overlay") then
        for i=host:GetChildIndex(anchor)+1,host:GetChildrenCount()-1 do
          local child=host:GetChildAt(i)
          if valid(child) then table.insert(after,{child,layout(child)}) end
        end
      end
      add(line,layout(anchor))
      for _,item in ipairs(after) do host:RemoveChild(item[1]); add(item[1],item[2]) end
    else
      error("Unsupported mode layout: "..host:GetFullName())
    end
  end
  local function show(v,on)
    if v.faded then
      -- The racks set the capacity, so there is nothing to drag. The game keeps showing the
      -- value; its share of production would leave out the platform racks.
      for _,w in ipairs(v.faded) do if valid(w) then w:SetRenderOpacity(on and 0 or 1) end end
      local state=on and 3 or v.original
      if valid(v.slider) and v.slider:GetVisibility()~=state then v.slider:SetVisibility(state) end
      return
    end
    local visible=on and 0 or 1
    if valid(v.content) then
      local w=on and v.line or v.anchor
      if valid(w) and not same(v.content:GetContent(),w) then v.content:SetContent(w) end
    elseif valid(v.anchor) then
      local state=on and 1 or v.original
      if v.anchor:GetVisibility()~=state then v.anchor:SetVisibility(state) end
    end
    if valid(v.line) and v.line:GetVisibility()~=visible then v.line:SetVisibility(visible) end
  end
  local function mount(page,owner,kind)
    local view={page=page,owner=owner,mode=kind,buttons={}}
    if kind=="ops" then
      local w=platformPage(page)
      if not w then return view end
      local slider=w.CapacitySlider
      view.slider,view.original=slider,slider:GetVisibility()
      view.faded={slider.TrackSize,slider.MinIconBox,slider.MaxIconBox,w.CapacityShare}
      DCT.log("Capacity on the platform page follows the racks")
      return view
    end
    local host=page.ModeSelector
    if not valid(host) then return view end
    local font=StaticFindObject("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
    local function new(name)
      return StaticConstructObject(StaticFindObject("/Script/UMG."..name),owner.WidgetTree)
    end
    local line=new("HorizontalBox")
    view.line=line
    local function button(row,weight)
      local box,text=new("Border"),new("TextBlock")
      if valid(font) then text.Font.FontObject=font; text.Font.TypefaceFontName=FName("SemiBold") end
      text.Font.Size=11
      try(function() text:SetJustification(2) end)
      text:SetVisibility(3)
      text:SetAutoWrapText(true)
      box:SetContent(text)
      box:SetPadding({Left=3,Top=8,Right=3,Bottom=8})
      local slot=row:AddChildToHorizontalBox(box)
      slot:SetSize({SizeRule=1,Value=weight})
      slot:SetPadding({Left=0,Right=2,Top=0,Bottom=0})
      local b={box=box,text=text}
      table.insert(view.buttons,b)
      return b
    end
    for i=1,4 do button(line,i==4 and 1.35 or 1) end
    view.anchor,view.original=host,host:GetVisibility()
    line:SetVisibility(1)
    view.content=place(host,line)
    DCT.log("Mounted AI Platform controls in rack")
    return view
  end
  local function paint(b,label,selected,fn)
    if not valid(b.box) or not valid(b.text) then return end
    b.fn=fn
    if label~=b.label then b.text:SetText(FText(label)); b.label=label end
    local style=selected and 2 or fn and b.box:IsHovered() and 1 or 0
    if style~=b.style then
      b.box:SetBrushColor({R=.005,G=style==0 and .021 or style==2 and .065 or .04,B=style==0 and .058 or style==2 and .18 or .105,A=1})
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
    if not bridge.active() then
      if cache[key] then show(cache[key],false) end
      return
    end
    local v=cache[key]
    if not v or not same(v.page,page) or not same(v.owner,owner) then
      -- Remember a failed attempt too, or every refresh would build new widgets.
      cache[key]={page=page,owner=owner,buttons={}}
      v=mount(page,owner,kind)
      cache[key]=v
    end
    if v.faded then show(v,true) end
    if not valid(v.line) then return end
    active=v
    show(v,true)
    local rack=target
    local selected=modes.selected({rack})
    local changed=not same(v.rack,rack)
    v.rack=rack
    for i,b in ipairs(v.buttons) do
      local value=i-1
      if changed or not b.fn then
        b.fn=function()
          assert(same(target,rack),"Rack changed")
          return modes.choose(rack,value)
        end
      end
      paint(b,i==4 and selected==4 and "Switching..." or modes.names[i],selected==value or i==4 and selected==4,b.fn)
    end
  end
  local function refresh()
    local ok,err=pcall(update)
    if not ok and active then pcall(show,active,false); active=nil end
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
        local ok,result=run(b.fn)
        refresh()
        if not ok and valid(b.text) then b.text:SetText(FText(result)); b.label=nil end
        return
      end
    end
  end)
end
