--!strict
-- TestEZ-style tests. Run inside Roblox Studio with TestEZ.
return function()
 local Scanner=require(script.Parent.Parent.src.Scanner)
 describe("Scanner",function()
  local folder: Folder
  beforeEach(function() folder=Instance.new("Folder"); folder.Name="DoctorTestRoot"; folder.Parent=workspace end)
  afterEach(function() folder:Destroy() end)
  it("reports invisible colliders",function()
   local p=Instance.new("Part"); p.Transparency=1; p.CanCollide=true; p.Anchored=true; p.Parent=folder
   local found=false; for _,f in Scanner.scan(folder) do if f.code=="INVISIBLE_COLLIDER" and f.instance==p then found=true end end; expect(found).to.equal(true)
  end)
  it("reports unanchored parts",function()
   local p=Instance.new("Part"); p.Anchored=false; p.Parent=folder
   local found=false; for _,f in Scanner.scan(folder) do if f.code=="UNANCHORED_PART" and f.instance==p then found=true end end; expect(found).to.equal(true)
  end)
  it("reports oversized parts",function()
   local p=Instance.new("Part"); p.Size=Vector3.new(600,1,1); p.Anchored=true; p.Parent=folder
   local found=false; for _,f in Scanner.scan(folder) do if f.code=="OVERSIZED_PART" and f.instance==p then found=true end end; expect(found).to.equal(true)
  end)
  it("reports duplicate sibling names once per group",function()
   for _=1,2 do local p=Instance.new("Part"); p.Name="Repeated"; p.Anchored=true; p.Parent=folder end
   local count=0; for _,f in Scanner.scan(folder) do if f.code=="DUPLICATE_SIBLING_NAME" then count+=1 end end; expect(count).to.equal(1)
  end)
  it("generates a Markdown report",function() local report=Scanner.toMarkdown({}); expect(string.find(report,"# Roblox Studio Doctor Report",1,true)~=nil).to.equal(true) end)
 end)
end
