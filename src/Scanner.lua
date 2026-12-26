--!strict
-- Read-only Workspace diagnostics.
local Scanner = {}
export type Severity = "Warning" | "Info"
export type Finding = { code: string, severity: Severity, title: string, detail: string, path: string, instance: Instance }
local LARGE_PART_THRESHOLD = 512
local function getPath(instance: Instance): string
 local segments = {}; local current: Instance? = instance
 while current and current ~= game do table.insert(segments, 1, current.Name); current = current.Parent end
 return table.concat(segments, ".")
end
local function isUnderCharacter(instance: Instance): boolean
 local current = instance.Parent
 while current and current ~= workspace do
  if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then return true end
  current = current.Parent
 end
 return false
end
local function addFinding(findings: {Finding}, instance: Instance, code: string, severity: Severity, title: string, detail: string)
 table.insert(findings, {code=code,severity=severity,title=title,detail=detail,path=getPath(instance),instance=instance})
end
function Scanner.scan(root: Instance?): {Finding}
 local scanRoot = root or workspace; local findings: {Finding} = {}; local descendants = scanRoot:GetDescendants()
 for _, instance in descendants do
  if instance:IsA("BasePart") then
   if instance.Transparency >= 1 and instance.CanCollide then addFinding(findings,instance,"INVISIBLE_COLLIDER","Warning","Invisible collidable part","Fully transparent but collidable; verify this is an intentional hitbox or boundary.") end
   if not instance.Anchored and not isUnderCharacter(instance) then addFinding(findings,instance,"UNANCHORED_PART","Warning","Unanchored part","Unanchored and outside a character model; it may fall or create physics work.") end
   local size=instance.Size; local largest=math.max(size.X,size.Y,size.Z)
   if largest >= LARGE_PART_THRESHOLD then addFinding(findings,instance,"OVERSIZED_PART","Info","Oversized part",string.format("Largest dimension is %.0f studs; review collision and whether it can be divided.",largest)) end
  end
 end
 local function inspect(parent: Instance)
  local counts: {[string]:number}={}; local first: {[string]:Instance}={}
  for _, child in parent:GetChildren() do counts[child.Name]=(counts[child.Name] or 0)+1; first[child.Name]=first[child.Name] or child end
  for name,count in counts do if count>1 then local representative=first[name]; if representative then addFinding(findings,representative,"DUPLICATE_SIBLING_NAME","Info","Duplicate sibling name",string.format("%d direct children of %s are named %q.",count,getPath(parent),name)) end end end
 end
 inspect(scanRoot); for _, instance in descendants do inspect(instance) end
 table.sort(findings,function(a,b) if a.severity~=b.severity then return a.severity=="Warning" end; if a.code~=b.code then return a.code<b.code end; return a.path<b.path end)
 return findings
end
function Scanner.toMarkdown(findings: {Finding}): string
 local lines={"# Roblox Studio Doctor Report","",string.format("Generated: %s",DateTime.now():FormatUniversalTime("YYYY-MM-DD HH:mm:ss","en-us")),string.format("Findings: %d",#findings),""}
 if #findings==0 then table.insert(lines,"No findings from the current checks.") else
  for index,finding in findings do table.insert(lines,string.format("%d. **[%s] %s** (`%s`)",index,finding.severity,finding.title,finding.code)); table.insert(lines,string.format("   - Path: `%s`",finding.path)); table.insert(lines,"   - "..finding.detail) end
 end
 table.insert(lines,""); table.insert(lines,"> Heuristic diagnostics only. Review every object before making changes."); return table.concat(lines,"\n")
end
return Scanner
