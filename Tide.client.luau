-- Tide | standalone local interface. No remote dependencies.
local player = game:GetService("Players").LocalPlayer
local host = player:WaitForChild("PlayerGui")
local previous = host:FindFirstChild("SpectralTide_1")
if previous then previous:Destroy() end

local rgb, rect, offset = Color3.fromRGB, UDim2.new, UDim2.fromOffset
local ink, card, edge = rgb(10,18,31), rgb(21,34,52), rgb(42,61,83)
local white, dim = rgb(242,248,255), rgb(166,188,212)
local themes = {
    {"Lagoon", rgb(83,235,201)},
    {"Iris", rgb(182,161,255)},
    {"Sunset", rgb(255,172,111)},
}
local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0,radius)})
    return obj
end
local function frame(parent, name, pos, size, color, radius)
    return round(make("Frame",parent,{
        Name=name, Position=pos, Size=size, BackgroundColor3=color, BorderSizePixel=0,
    }),radius)
end
local function text(parent, name, title, pos, size, fontSize, color, button)
    local t = make(button and "TextButton" or "TextLabel",parent,{
        Name=name, Text=title, Position=pos, Size=size, TextSize=fontSize,
        TextColor3=color, Font=Enum.Font.GothamBold, BorderSizePixel=0,
        BackgroundTransparency=button and 0 or 1, BackgroundColor3=card,
        TextXAlignment=button and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd,
    })
    if button then round(t,12) end
    return t
end
local gui = make("ScreenGui",host,{
    Name="SpectralTide_1", ResetOnSpawn=false, DisplayOrder=15,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,
})
local root = make("Frame",gui,{
    Name="SafeArea", Size=rect(1,0,1,0), BackgroundTransparency=1,
})
local panel = frame(root,"Panel",rect(.5,0,.5,0),rect(1,-20,1,-16),ink,22)
panel.AnchorPoint = Vector2.new(.5,.5)
make("UISizeConstraint",panel,{MaxSize=Vector2.new(408,344)})
make("UIStroke",panel,{Color=edge,Thickness=1})
local logo = frame(panel,"Mark",offset(16,14),offset(40,40),white,13)
for i=0,2 do
    local stripe=frame(logo,"Wave",offset(9+i*7,15-i*3),offset(4,11+i*3),ink,2)
    stripe.Rotation=24
end
text(panel,"Title","TIDE",offset(68,11),rect(1,-175,0,25),20,white)
text(panel,"Subtitle","BLOX FRUITS",offset(68,35),rect(1,-175,0,17),10,dim)
local fold=text(panel,"Minimize","−",rect(1,-104,0,12),offset(44,44),23,white,true)
local close=text(panel,"Close","×",rect(1,-54,0,12),offset(44,44),22,dim,true)
local dock=text(root,"Reopen","TIDE",rect(0,12,.46,0),offset(62,46),14,ink,true)
dock.AnchorPoint=Vector2.new(0,.5)
dock.Visible=false

local body=make("ScrollingFrame",panel,{
    Name="Settings",Position=offset(14,68),Size=rect(1,-28,1,-80),
    BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=offset(0,262),
    ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=2,ScrollBarImageColor3=edge,
    ElasticBehavior=Enum.ElasticBehavior.Never,
})
local banner=frame(body,"Crew",offset(0,0),rect(1,-4,0,98),card,16)
local gradient=make("UIGradient",banner,{Rotation=12})
banner.BackgroundColor3=white
local name=text(banner,"DisplayName",player.DisplayName,offset(16,12),rect(1,-32,0,26),19,white)
local caption=text(banner,"Caption","HEALTH",offset(16,43),offset(72,20),11,dim)
local hp=text(banner,"Health","Waiting",offset(92,43),rect(1,-108,0,20),13,white)
hp.TextXAlignment=Enum.TextXAlignment.Right
local track=frame(banner,"Track",offset(16,72),rect(1,-32,0,8),ink,5)
local bar=frame(track,"Value",offset(0,0),rect(0,0,1,0),white,5)

text(body,"Accent","ACCENT",offset(2,109),offset(90,22),11,dim)
local choices={}
local function apply(index)
    local tint=themes[index][2]
    logo.BackgroundColor3=tint
    dock.BackgroundColor3=tint
    bar.BackgroundColor3=tint
    caption.TextColor3=tint
    gradient.Color=ColorSequence.new(card:Lerp(tint,.16),card)
    for i,b in ipairs(choices) do
        b.BackgroundColor3=i==index and tint or card
        b.TextColor3=i==index and ink or themes[i][2]
    end
end
for i,theme in ipairs(themes) do
    local b=text(body,theme[1],theme[1],rect((i-1)/3,0,0,136),rect(1/3,-6,0,46),13,white,true)
    choices[i]=b
    b.Activated:Connect(function() apply(i) end)
end
apply(1)
text(body,"Position","MINIMIZED BUTTON",offset(2,191),rect(1,0,0,20),11,dim)
local left=text(body,"Left","Left",offset(0,216),rect(.5,-6,0,46),14,white,true)
local right=text(body,"Right","Right",rect(.5,0,0,216),rect(.5,-6,0,46),14,white,true)
local function align(onRight)
    dock.AnchorPoint=Vector2.new(onRight and 1 or 0,.5)
    dock.Position=rect(onRight and 1 or 0,onRight and -12 or 12,.46,0)
    left.BackgroundColor3=onRight and card or edge
    right.BackgroundColor3=onRight and edge or card
    left.TextColor3=onRight and dim or white
    right.TextColor3=onRight and white or dim
end
left.Activated:Connect(function() align(false) end)
right.Activated:Connect(function() align(true) end)
align(false)

-- Only subscribe while visible. Reopening samples the current character.
local listeners={}
local function unsubscribe()
    for _,connection in ipairs(listeners) do connection:Disconnect() end
    table.clear(listeners)
end
local function watch(signal,callback)
    table.insert(listeners,signal:Connect(callback))
end
local function bind(character)
    unsubscribe()
    watch(player.CharacterAdded,bind)
    watch(player.CharacterRemoving,function(old)
        if old==character then bind(nil) end
    end)
    local human=character and character:FindFirstChildOfClass("Humanoid")
    if character then
        watch(character.ChildAdded,function(child)
            if child:IsA("Humanoid") then bind(character) end
        end)
        watch(character.ChildRemoved,function(child)
            if child==human then bind(character) end
        end)
    end
    local function update()
        local max=human and human.MaxHealth or 0
        local value=human and human.Health or 0
        local valid=max>0 and max<math.huge and value==value and math.abs(value)<math.huge
        local ratio=valid and math.clamp(value/max,0,1) or 0
        bar.Size=rect(ratio,0,1,0)
        hp.Text=valid and string.format("%.0f / %.0f",value,max) or "Unavailable"
    end
    if human then
        watch(human.HealthChanged,update)
        watch(human:GetPropertyChangedSignal("MaxHealth"),update)
    end
    update()
end
fold.Activated:Connect(function()
    unsubscribe()
    panel.Visible=false
    dock.Visible=true
end)
dock.Activated:Connect(function()
    panel.Visible=true
    dock.Visible=false
    bind(player.Character)
end)
local function dispose()
    unsubscribe()
    gui:Destroy()
end
close.Activated:Connect(dispose)
gui.Destroying:Connect(unsubscribe)
if script and script:IsA("LocalScript") then script.Destroying:Connect(dispose) end
bind(player.Character)
