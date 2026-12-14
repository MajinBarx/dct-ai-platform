-- The Company > Systems > AI Platform page in the layout of the game's Compute page: tiles on top,
-- then one card for racks and one for groups. company_panel.lua owns the timer, the mouse and the page.
local PAGE=10
local ICON={rack=0xE875,label=0xE892,speed=0xE9E4,public=0xE80B,unused=0xE1A1,model=0xEA4A,
  previous=0xE5CB,next=0xE5CC}
local GROUPS={}
for i,c in ipairs({{.105,.262,1},{.745,.105,.393},{.024,.552,.467},{1,.552,.047},{.209,.651,.077},{1,.156,.077}}) do
  GROUPS[i]={R=c[1],G=c[2],B=c[3],A=1}
end
local DOT={Projects="Lab",["Project first"]="Lab",Mining="Mining",Cloud="Success",["AI Platform"]="AccentBright",
  ["No output"]="Warning",Paused="Warning"}
local CENTER=2
local CLEAR={R=0,G=0,B=0,A=0}

return function(ui)
  local new,style=ui.new,ui.style
  local controls,M={},{}
  local function pad(l,t,r,b) return {Left=l,Top=t or l,Right=r or l,Bottom=b or t or l} end
  -- Engine calls only when something changed.
  local function set(part,value)
    if part.value~=value then part.value=value; part.widget:SetText(FText(value)) end
  end
  local function tone(part,color)
    if part.color~=color then part.color=color; ui.tint(part.widget,color) end
  end
  local function show(part,on,shown)
    if part.shown~=on then part.shown=on; part.widget:SetVisibility(on and (shown or 4) or 1) end
  end
  local function label(size,color,face) return {widget=ui.text("",size,color,face),color=color} end
  local function icon(code,size,color)
    local w=ui.icon(code,size,color)
    return {widget=w,color=color}
  end
  local function sized(child,width,height)
    local b=new("SizeBox")
    if width then b:SetWidthOverride(width) end
    if height then b:SetHeightOverride(height) end
    b:SetContent(child)
    return b
  end
  local function add(line,child,left,fill)
    local slot=line:AddChildToHorizontalBox(child)
    slot:SetPadding(pad(left or 0,0,0,0))
    slot:SetVerticalAlignment(CENTER)
    if fill then slot:SetSize({SizeRule=1,Value=fill}) end
    return slot
  end
  local function middle(b)
    b:SetHorizontalAlignment(CENTER)
    b:SetVerticalAlignment(CENTER)
    return b
  end
  local function badge(code,size,color)
    local fill={R=color.R*.14,G=color.G*.14,B=color.B*.14,A=1}
    local b=middle(ui.box(fill,color,style.SmallCornerRadius,0,pad(0)))
    b:SetContent(ui.icon(code,size*.4,color))
    return sized(b,size,size)
  end
  local function button(width,code)
    local text=code and icon(code,15,style.Text) or label(11.5,style.Text,"SemiBold")
    local f=ui.frame(text.widget,style.SmallCornerRadius,pad(0),true)
    local c={widget=sized(f.outer,width,34),text=text,frame=f}
    function c.set(value,kind,fn)
      if not code then set(text,value) end
      c.kind,c.fn=kind,fn
      f.outer:SetVisibility(fn and 0 or 3)
      c.paint()
    end
    function c.paint()
      local hover=c.fn and f.outer:IsHovered() or false
      local state=c.kind..(hover and "+" or "")
      if c.state==state then return end
      c.state=state
      if c.kind=="Off" then f.paint(CLEAR,CLEAR); tone(text,style.TextMuted); return end
      local look=ui.button(c.kind)
      f.paint(hover and look.hover or look.fill,look.outline)
      tone(text,look.text)
    end
    controls[#controls+1]=c
    return c
  end
  local page=ui.page
  local function tile(code,caption,color,bar,selector)
    local body,value,unit=new("VerticalBox"),label(selector and 14 or 21,style.Text,"Bold"),label(12,style.TextSubtle)
    body:AddChildToVerticalBox(ui.text(caption,12,style.TextSubtle))
    local line=new("HorizontalBox")
    add(line,value.widget)
    if not selector then add(line,unit.widget,6) end
    body:AddChildToVerticalBox(line)
    if selector then body:AddChildToVerticalBox(unit.widget) end
    local t={value=value,unit=unit}
    if bar then
      local track,full,rest=new("HorizontalBox"),ui.box(color,color,2,0,pad(0)),ui.box(style.TrackFill,color,2,0,pad(0))
      local a,b=track:AddChildToHorizontalBox(full),track:AddChildToHorizontalBox(rest)
      body:AddChildToVerticalBox(sized(track,nil,4)):SetPadding(pad(0,8,0,0))
      function t.bar(part)
        part=math.max(0,math.min(1,part))
        if t.part==part then return end
        t.part=part
        a:SetSize({SizeRule=1,Value=part})
        b:SetSize({SizeRule=1,Value=1-part})
      end
      t.bar(0)
    end
    local content=new("HorizontalBox")
    add(content,badge(code,48,color))
    add(content,body,12,1)
    if selector then
      t.previous,t.next=button(34,ICON.previous),button(34,ICON.next)
      add(content,t.previous.widget,8)
      add(content,t.next.widget,6)
    end
    local card=ui.panel("Card",style.CornerRadius,pad(16,0))
    card:SetVerticalAlignment(CENTER)
    card:SetContent(content)
    return sized(card,nil,108),t
  end
  local tiles,top={},new("HorizontalBox")
  for i,d in ipairs({
    {"output",ICON.speed,"From racks",style.LabText},
    {"used",ICON.public,"Used",style.Success,true},
    {"unused",ICON.unused,"Unused",style.AccentBright},
    {"model",ICON.model,"Model",style.LabText,false,true},
  }) do
    local w,t=tile(d[2],d[3],d[4],d[5],d[6])
    tiles[d[1]]=t
    add(top,w,i>1 and 16 or 0,1)
  end
  page:AddChildToVerticalBox(top):SetPadding(pad(32,16,32,0))

  local function card(code,title)
    local c={rows={}}
    local box,body,head=ui.panel("Card",style.CornerRadius,pad(20)),new("VerticalBox"),new("HorizontalBox")
    add(head,badge(code,40,style.AccentBright))
    add(head,ui.text(title,16.5,style.Text,"Bold"),12,1)
    c.head=head
    body:AddChildToVerticalBox(sized(head,nil,40))
    c.note=label(12,style.TextSubtle)
    c.note.widget:SetAutoWrapText(true)
    body:AddChildToVerticalBox(c.note.widget):SetPadding(pad(0,12,0,0))
    c.list=new("ScrollBox")
    local slot=body:AddChildToVerticalBox(c.list)
    slot:SetPadding(pad(0,16,0,0))
    slot:SetSize({SizeRule=1,Value=1})
    box:SetContent(body)
    c.widget=box
    return c
  end
  local racks,groups=card(ICON.rack,"Racks"),card(ICON.label,"Rack groups")
  local previous,position,nextPage=button(34,ICON.previous),label(12,style.TextSubtle),button(34,ICON.next)
  add(racks.head,previous.widget,8); add(racks.head,position.widget,8); add(racks.head,nextPage.widget,8)
  local action=button(116)
  add(racks.head,action.widget,16)
  local body=new("HorizontalBox")
  -- Centred slots would cut the cards to their content.
  for i,c in ipairs({racks,groups}) do
    local slot=body:AddChildToHorizontalBox(c.widget)
    slot:SetPadding(pad(i>1 and 16 or 0,0,0,0))
    slot:SetSize({SizeRule=1,Value=i==1 and 1.75 or 1})
  end
  local slot=page:AddChildToVerticalBox(body)
  slot:SetPadding(pad(32,24,32,24))
  slot:SetSize({SizeRule=1,Value=1})

  local function row(c)
    local line=new("HorizontalBox")
    local r={icon=icon(c==racks and ICON.rack or ICON.label,15,style.AccentBright),name=label(14,style.Text,"SemiBold"),
      rate=label(13,style.TextSubtle),button=button(104)}
    add(line,sized(r.icon.widget,22))
    add(line,r.name.widget,12,1.5)
    if c==racks then
      r.tag,r.group=icon(ICON.label,13,style.TextMuted),label(13,style.TextSubtle)
      add(line,sized(r.tag.widget,18))
      add(line,r.group.widget,6,.8)
    end
    add(line,r.rate.widget,8,.8)
    if c==racks then
      r.dot=ui.box(style.TextMuted,style.TextMuted,4,0,pad(0))
      r.mode=label(13,style.Text)
      add(line,sized(r.dot,8,8))
      add(line,r.mode.widget,8,.9)
    end
    add(line,r.button.widget,12)
    local inset=ui.panel("Inset",style.SmallCornerRadius,pad(14,0,8,0))
    inset:SetVerticalAlignment(CENTER)
    inset:SetContent(line)
    r.widget=ui.box(CLEAR,CLEAR,0,0,pad(0,0,8,8))
    r.widget:SetContent(sized(inset,nil,48))
    c.list:AddChild(r.widget)
    return r
  end
  local function fill(c,r,d)
    set(r.name,d.name); set(r.rate,d.rate)
    local id=type(d.group)=="number" and d.group or 0
    local color=id>0 and GROUPS[(id-1)%#GROUPS+1] or style.TextMuted
    if c==racks then
      tone(r.tag,color); set(r.group,d.letter)
      set(r.mode,d.mode)
      local dot=style[DOT[d.mode] or "TextMuted"]
      if r.dotColor~=dot then r.dotColor=dot; r.dot:SetBrushColor(dot) end
      local off=not d.fn
      if r.off~=off then r.off=off; r.widget:SetRenderOpacity(off and .55 or 1) end
    else tone(r.icon,color) end
    r.button.set(d.action,not d.fn and "Off" or d.action=="Assign" and "Primary" or "Secondary",d.fn)
  end
  local number,view,work=1,nil,nil
  local function layout()
    local pages=math.max(1,math.ceil(#(view and view.racks or {})/PAGE))
    number=math.max(1,math.min(number,pages))
    local more=pages>1
    show({widget=previous.widget},more); show({widget=nextPage.widget},more)
    if more then
      previous.set(nil,number>1 and "Secondary" or "Off",number>1 and function() number=number-1; layout(); return true end or nil)
      nextPage.set(nil,number<pages and "Secondary" or "Off",number<pages and function() number=number+1; layout(); return true end or nil)
    end
    set(position,more and number.." / "..pages or "")
    work={{racks,view and view.racks or {},(number-1)*PAGE,1},{groups,view and view.groups or {},0,1}}
  end
  local function note(c,value,color)
    show(c.note,value~=nil,3)
    if value then set(c.note,value); tone(c.note,color or style.TextSubtle) end
  end
  -- view: a complete page, or nil while it loads. failure: why there is no new one.
  function M.show(data,failure)
    data=data and (data.view or {fault="No page data."})
    view=data
    local t=data and data.tiles or {}
    for name,tile in pairs(tiles) do
      local d=t[name] or {}
      set(tile.value,d.value or "-"); set(tile.unit,d.unit or "")
      if tile.bar then tile.bar(d.part or 0) end
      for _,side in ipairs({"previous","next"}) do
        if tile[side] then tile[side].set(nil,d[side] and "Secondary" or "Off",d[side]) end
      end
    end
    note(racks,failure and "The page could not be read." or not data and "Loading..." or data.fault or data.note,
      (failure or data and data.fault) and style.Danger)
    note(groups,data and data.groupNote)
    local retry=failure and function() return "retry" end
    local release=data and data.release
    show({widget=action.widget},(retry or release)~=nil)
    action.set(retry and "Retry" or "Release all","Secondary",retry or release)
    layout()
  end
  -- New rows cost the most, so only one per tick.
  function M.tick()
    M.blink=not M.blink
    if M.blink then
      for _,c in ipairs(controls) do if c.fn then c.paint() end end
    end
    for _,w in ipairs(work or {}) do
      local c,data,offset=w[1],w[2],w[3]
      while w[4]<=PAGE do
        local i=w[4]
        w[4]=i+1
        local d,r=data[offset+i],c.rows[i]
        local created=d and not r
        if created then r=row(c); c.rows[i]=r end
        if d then fill(c,r,d) elseif r then r.button.fn=nil end
        if r then show(r,d~=nil) end
        if created then return end
      end
    end
    work=nil
  end
  -- true: handled here, "retry": read again, "done": something in the game changed.
  function M.click()
    for _,c in ipairs(controls) do
      if c.fn and c.frame.outer:IsHovered() then return c.fn() or "done" end
    end
  end
  M.root=body
  return M
end
