--!strict
-- Self-contained installable MVP plugin. Read-only Workspace scanner.
local Selection=game:GetService("Selection")
local function pathOf(inst:Instance):string local p={}; local cur:Instance?=inst; while cur and cur~=game do table.insert(p,1,cur.Name); cur=cur.Parent end; return table.concat(p,".") end
local function underCharacter(inst:Instance):boolean local cur=inst.Parent; while cur and cur~=workspace do if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then return true end; cur=cur.Parent end; return false end
local function scan(root:Instance)
 local found={}; local function add(inst,kind,severity,title) table.insert(found,{instance=inst,code=kind,severity=severity,title=title,path=pathOf(inst)}) end
 local descendants=root:GetDescendants()
 for _,inst in descendants do if inst:IsA("BasePart") then
  if inst.Transparency>=1 and inst.CanCollide then add(inst,"INVISIBLE_COLLIDER","Warning","Invisible collidable part") end
  if not inst.Anchored and not underCharacter(inst) then add(inst,"UNANCHORED_PART","Warning","Unanchored part") end
  local s=inst.Size; if math.max(s.X,s.Y,s.Z)>=512 then add(inst,"OVERSIZED_PART","Info","Oversized part") end
 end end
 local function siblings(parent) local counts={}; local first={}; for _,child in parent:GetChildren() do counts[child.Name]=(counts[child.Name] or 0)+1; first[child.Name]=first[child.Name] or child end; for name,count in counts do if count>1 then add(first[name],"DUPLICATE_SIBLING_NAME","Info","Duplicate sibling name") end end end
 siblings(root); for _,inst in descendants do siblings(inst) end
 table.sort(found,function(a,b) if a.severity~=b.severity then return a.severity=="Warning" end; return a.path<b.path end); return found
end
local toolbar=plugin:CreateToolbar("Studio Doctor")
local button=toolbar:CreateButton("ScanWorkspace","Scan Workspace for common issues","")
button.ClickableWhenViewportHidden=true
local info=DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,520,320,260)
local widget=plugin:CreateDockWidgetPluginGui("RobloxStudioDoctorWidget",info); widget.Title="Roblox Studio Doctor"
local root=Instance.new("Frame"); root.Size=UDim2.fromScale(1,1); root.BackgroundColor3=Color3.fromRGB(24,26,34); root.Parent=widget
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,6); layout.Parent=root
local scanButton=Instance.new("TextButton"); scanButton.Size=UDim2.new(1,-12,0,36); scanButton.Text="Scan Workspace"; scanButton.LayoutOrder=1; scanButton.Parent=root
local status=Instance.new("TextLabel"); status.Size=UDim2.new(1,-12,0,30); status.Text="Ready"; status.LayoutOrder=2; status.Parent=root
local results=Instance.new("ScrollingFrame"); results.Size=UDim2.new(1,-12,1,-80); results.AutomaticCanvasSize=Enum.AutomaticSize.Y; results.CanvasSize=UDim2.new(); results.LayoutOrder=3; results.Parent=root
local resultLayout=Instance.new("UIListLayout"); resultLayout.Padding=UDim.new(0,4); resultLayout.Parent=results
local function runScan() status.Text="Scanning..."; task.defer(function() local ok,items=pcall(scan,workspace); if not ok then status.Text="Scan failed: "..tostring(items); return end; for _,child in results:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end; status.Text=tostring(#items).." finding(s)"; for i,item in items do local row=Instance.new("TextButton"); row.Size=UDim2.new(1,-8,0,58); row.TextWrapped=true; row.Text=string.format("[%s] %s\n%s",item.severity,item.title,item.path); row.LayoutOrder=i; row.Parent=results; row.Activated:Connect(function() if item.instance.Parent then Selection:Set({item.instance}) end end) end end) end
scanButton.Activated:Connect(runScan); button.Click:Connect(function() widget.Enabled=not widget.Enabled; if widget.Enabled then runScan() end end)
plugin.Unloading:Connect(function() widget:Destroy() end)
