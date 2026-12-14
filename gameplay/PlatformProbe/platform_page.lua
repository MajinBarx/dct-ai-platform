-- The platform page of Agent Ops. Its racks set the capacity, so there is nothing to drag:
-- the slider's track goes, its value stays. The mode selectors of racks and groups are the
-- game's own, see production.cpp.
return function(hud,bridge)
  local HIDDEN,HIT_TEST_INVISIBLE=2,3
  local function try(fn)
    local ok,v=pcall(fn)
    if ok then return v end
  end
  local function valid(o) return o and try(function() return o:IsValid() end)==true end
  local localHud,cache,warnings=nil,{},{}
  DCT.on("map_loaded",function() localHud,cache=nil,{} end)
  local function shownPage()
    if not valid(localHud) then localHud=hud() end
    if not valid(localHud) then return end
    local console=localHud.AgentConsoleWidget
    if valid(console) and try(function() return console:IsVisible() end)
      and try(function() return console:IsInViewport() end)~=false and valid(console.Pages) then
      local page=console.Pages:GetActiveWidget()
      return valid(page) and page or nil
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
  local function look(page)
    local view={page=page,parts={}}
    local w=platformPage(page)
    if not w then return view end
    local slider=w.CapacitySlider
    local function part(widget,state)
      if not valid(widget) then return end
      local original=widget:GetVisibility()
      -- Parts the game does not show stay as they are.
      if original~=1 and original~=HIDDEN then table.insert(view.parts,{w=widget,on=state,off=original}) end
    end
    part(slider,HIT_TEST_INVISIBLE)
    for _,name in ipairs({"TrackSize","Bar","ThumbSize","TickLayer","MinIconBox","MaxIconBox"}) do part(slider[name],HIDDEN) end
    -- "% of production" leaves out the platform racks.
    part(w.CapacityShare,HIDDEN)
    DCT.log("Capacity on the platform page follows the racks")
    return view
  end
  local function update()
    local page=shownPage()
    if not page then return end
    local key=page:GetAddress()
    local view=cache[key]
    local on=bridge.active()
    if not view or not valid(view.page) then
      if not on then return end
      view=look(page)
      cache[key]=view
    end
    for _,p in ipairs(view.parts) do
      local state=on and p.on or p.off
      if valid(p.w) and p.w:GetVisibility()~=state then p.w:SetVisibility(state) end
    end
  end
  DCT.every(500,function()
    local ok,err=pcall(update)
    if not ok and not warnings[tostring(err)] then
      warnings[tostring(err)]=true
      DCT.warn("AI Platform page: %s",tostring(err))
    end
  end)
end
