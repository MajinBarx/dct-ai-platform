-- Stock rack service is recreated on some maps and reused on others.
return function(hud,current,run,toggle,members,assign,bridge)
  local function valid(o) return o and o:IsValid() end
  local target,menu,boxes,opened,localHud
  local function forget()
    target,menu,boxes,opened,localHud=nil,nil,nil,nil,nil
  end
  DCT.on("map_loaded",forget)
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
  local function mount(w)
    local tree=w.WidgetTree
    local font=StaticFindObject("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
    local function make(name)
      return StaticConstructObject(StaticFindObject("/Script/UMG."..name),tree)
    end
    local rows={}
    local function button(selector,group)
      if not valid(selector) then return end
      local parent=selector:GetParent()
      if not valid(parent) then return end
      local box,text=make("Border"),make("TextBlock")
      if valid(font) then
        text.Font.FontObject=font
        text.Font.TypefaceFontName=FName("SemiBold")
      end
      text.Font.Size=13
      text:SetVisibility(3)
      box:SetContent(text)
      box:SetPadding({Left=12,Top=6,Right=12,Bottom=6})
      box:SetBrushColor({R=.01,G=.06,B=.13,A=1})
      box:SetVisibility(1)
      parent:AddChild(box)
      if parent:GetChildIndex(box)>=0 then
        rows[#rows+1]={box=box,text=text,group=group}
      end
    end
    button(w.ModeSelector,false)
    button(w.GroupSelector,true)
    return rows
  end
  local function service()
    if not valid(localHud) then localHud=hud() end
    local h=localHud
    if valid(h) and h:IsRackServiceOpen() and valid(h.RackServiceWidget) then return h.RackServiceWidget end
  end
  local function update()
    local w=service()
    if not w then
      if opened then target,opened=nil,nil end
      return
    end
    if not bridge.active() then return end
    opened=true
    if not valid(menu) or menu:GetAddress()~=w:GetAddress() then
      boxes=mount(w)
      menu=w
    end
    local show=current(target)
    for _,b in ipairs(boxes) do
      if valid(b.box) and valid(b.text) then
        if not show then b.box:SetVisibility(1)
        else
          local label=b.group and ("AI Platform   /   Group "..tostring(target.RackGroup))
            or (assign.read(target) and "Release from AI Platform" or "AI Platform")
          if b.caption~=label then b.text:SetText(FText(label)); b.caption=label end
          if b.box:GetVisibility()~=0 then b.box:SetVisibility(0) end
        end
      end
    end
  end
  local warned=false
  DCT.every(500,function()
    local ok,err=pcall(update)
    if not ok and not warned then
      DCT.warn("Rack shortcuts unavailable. Use Company > Systems > AI Platform. %s",tostring(err))
      warned=true
    end
  end)
  DCT.key("LEFT_MOUSE_BUTTON",function()
    if not opened or not boxes or not current(target) or not service() then return end
    for _,b in ipairs(boxes) do
      if valid(b.box) and b.box:IsHovered() then
        local ok,result=run(function()
          if b.group then
            assert(type(target.RackGroup)=="number","No rack group")
            return toggle(members(target.RackGroup))
          end
          return toggle({target})
        end)
        if valid(b.text) then
          b.text:SetText(FText(ok and result or "Busy. Check AI Platform."))
          b.caption=nil
        end
        return
      end
    end
  end)
end
