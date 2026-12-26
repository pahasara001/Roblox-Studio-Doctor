--!strict
-- ModuleScript entry point. Place Scanner beside this ModuleScript.
local Selection=game:GetService("Selection")
local Scanner=require(script.Parent:WaitForChild("Scanner"))
local toolbar=plugin:CreateToolbar("Studio Doctor")
local toggle=toolbar:CreateButton("ScanWorkspace","Scan Workspace for common issues","")
toggle.ClickableWhenViewportHidden=true
local info=DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,520,320,260)
local widget=plugin:CreateDockWidgetPluginGui("RobloxStudioDoctorWidget",info)
widget.Title="Roblox Studio Doctor"
local root=Instance.new("Frame"); root.Size=UDim2.fromScale(1,1); root.BackgroundColor3=Color3.fromRGB(22,24,31); root.Parent=widget
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.Parent=root
local scan=Instance.new("TextButton"); scan.Size=UDim2.new(1,-12,0,36); scan.Text="Scan Workspace"; scan.LayoutOrder=1; scan.Parent=root
local status=Instance.new("TextLabel"); status.Size=UDim2.new(1,-12,0,32); status.Text="Ready"; status.LayoutOrder=2; status.Parent=root
local list=Instance.new("ScrollingFrame"); list.Size=UDim2.new(1,-12,1,-84); list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.CanvasSize=UDim2.new(); list.LayoutOrder=3; list.Parent=root
local listLayout=Instance.new("UIListLayout"); listLayout.Padding=UDim.new(0,4); listLayout.Parent=list
local function runScan()
 status.Text="Scanning..."
 task.defer(function()
  local ok,findings=pcall(Scanner.scan,workspace)
  if not ok then status.Text="Scan failed: "..tostring(findings); return end
  for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
  status.Text=string.format("%d finding(s)",#findings)
  for i,finding in findings do
   local row=Instance.new("TextButton"); row.Size=UDim2.new(1,-8,0,58); row.TextWrapped=true
   row.Text=string.format("[%s] %s\n%s",finding.severity,finding.title,finding.path); row.LayoutOrder=i; row.Parent=list
   row.Activated:Connect(function() if finding.instance.Parent then Selection:Set({finding.instance}) end end)
  end
 end)
end
scan.Activated:Connect(runScan)
toggle.Click:Connect(function() widget.Enabled=not widget.Enabled; if widget.Enabled then runScan() end end)
plugin.Unloading:Connect(function() widget:Destroy() end)
