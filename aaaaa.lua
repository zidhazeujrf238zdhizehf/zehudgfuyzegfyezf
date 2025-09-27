--[[ @edulcorant been here.. ]]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
if not Player then
    Player = Players:WaitForChild(Players.LocalPlayer.Name)
end

local MAX_VELOCITY = 2000           
local ROTATION_VELOCITY = Vector3.new(50000, 50000, 50000)
local TELEPORT_FREQUENCY = 0.05     
local MIN_DISTANCE = 0.5            
local MAX_DISTANCE = 5              
local RETURN_DELAY = 0.3            
local TOGGLE_KEY = "f"              

local TargetName = nil
local FlingActive = false
local LastPosition = nil
local OriginalPosition = nil
local VoidYLimit = -100             
local SuggestionVisible = false     
local CurrentSuggestions = {}      

local Colors = {
    Background = Color3.fromRGB(30, 30, 30),
    BackgroundTransparent = Color3.fromRGB(30, 30, 30),
    Header = Color3.fromRGB(25, 25, 25),
    Button = Color3.fromRGB(45, 45, 45),
    ButtonHover = Color3.fromRGB(55, 55, 55),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(180, 180, 180),
    Accent = Color3.fromRGB(0, 170, 255),
    Red = Color3.fromRGB(255, 75, 75),
    Yellow = Color3.fromRGB(255, 189, 0),
    Green = Color3.fromRGB(0, 202, 78),
    ToggleGreen = Color3.fromRGB(214, 188, 208), 
    DisabledGray = Color3.fromRGB(120, 120, 120) 
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AsphaltFlingGUI"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function CreateStylizedBackground(parent)
    local BackgroundContainer = Instance.new("Frame")
    BackgroundContainer.Name = "BackgroundStyle"
    BackgroundContainer.Size = UDim2.new(1, 0, 1, 0)
    BackgroundContainer.BackgroundTransparency = 1
    BackgroundContainer.ZIndex = 0
    BackgroundContainer.Parent = parent
    
    local Background = Instance.new("Frame")
    Background.Name = "GradientBackground"
    Background.Size = UDim2.new(1, 0, 1, 0)
    Background.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Background.BorderSizePixel = 0
    Background.ZIndex = 0
    Background.Parent = BackgroundContainer
    
    local UIGradient = Instance.new("UIGradient")
    UIGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 45, 45)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 35, 35)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
    })
    UIGradient.Rotation = 45
    UIGradient.Parent = Background
    
    for i = 1, 8 do
        local HLine = Instance.new("Frame")
        HLine.Name = "HLine_" .. i
        HLine.Size = UDim2.new(1, 0, 0, 1)
        HLine.Position = UDim2.new(0, 0, i/8, 0)
        HLine.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        HLine.BackgroundTransparency = 0.7
        HLine.BorderSizePixel = 0
        HLine.ZIndex = 1
        HLine.Parent = BackgroundContainer
    end
    
    for i = 1, 8 do
        local VLine = Instance.new("Frame")
        VLine.Name = "VLine_" .. i
        VLine.Size = UDim2.new(0, 1, 1, 0)
        VLine.Position = UDim2.new(i/8, 0, 0, 0)
        VLine.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        VLine.BackgroundTransparency = 0.7
        VLine.BorderSizePixel = 0
        VLine.ZIndex = 1
        VLine.Parent = BackgroundContainer
    end
    
    for i = 1, 15 do
        local Dot = Instance.new("Frame")
        Dot.Name = "Dot_" .. i
        Dot.Size = UDim2.new(0, 2, 0, 2)
        Dot.Position = UDim2.new(math.random(), 0, math.random(), 0)
        Dot.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        Dot.BackgroundTransparency = 0.5
        Dot.BorderSizePixel = 0
        Dot.ZIndex = 1
        
        local DotCorner = Instance.new("UICorner")
        DotCorner.CornerRadius = UDim.new(1, 0)
        DotCorner.Parent = Dot
        
        Dot.Parent = BackgroundContainer
    end
    
    spawn(function()
        local rotOffset = 0
        while BackgroundContainer.Parent do
            rotOffset = (rotOffset + 0.5) % 360
            UIGradient.Rotation = 45 + math.sin(math.rad(rotOffset)) * 10
            wait(0.05)
        end
    end)
    
    return BackgroundContainer
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 180)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -90)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local BackgroundStyle = CreateStylizedBackground(MainFrame)

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UICorner.Parent = MainFrame

local Shadow = Instance.new("ImageLabel")
Shadow.Name = "Shadow"
Shadow.Size = UDim2.new(1, 20, 1, 20)
Shadow.Position = UDim2.new(0, -10, 0, -10)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://5554236805"
Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
Shadow.ImageTransparency = 0.6
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
Shadow.ZIndex = 0
Shadow.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 35)
Header.BackgroundColor3 = Colors.Header
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 6)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Name = "HeaderFix"
HeaderFix.Size = UDim2.new(1, 0, 0, 10)
HeaderFix.Position = UDim2.new(0, 0, 1, -10)
HeaderFix.BackgroundColor3 = Colors.Header
HeaderFix.BorderSizePixel = 0
HeaderFix.ZIndex = 2
HeaderFix.Parent = Header

local Logo = Instance.new("ImageLabel")
Logo.Name = "Logo"
Logo.Size = UDim2.new(0, 22, 0, 22)
Logo.Position = UDim2.new(0, 10, 0.5, -11)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxthumb://type=Asset&id=136358236941842&w=150&h=150"
Logo.Parent = Header

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(0, 100, 1, 0)
Title.Position = UDim2.new(0, 40, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Colors.Text
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Text = "Asphalt"
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local VersionBubble = Instance.new("Frame")
VersionBubble.Name = "VersionBubble"
VersionBubble.Size = UDim2.new(0, 25, 0, 18)
VersionBubble.Position = UDim2.new(0, 105, 0.5, -9)
VersionBubble.BackgroundColor3 = Color3.fromRGB(214, 188, 208) 
VersionBubble.BorderSizePixel = 0
VersionBubble.Parent = Header

local VersionCorner = Instance.new("UICorner")
VersionCorner.CornerRadius = UDim.new(1, 0)
VersionCorner.Parent = VersionBubble

local VersionText = Instance.new("TextLabel")
VersionText.Name = "VersionText"
VersionText.Size = UDim2.new(1, 0, 1, 0)
VersionText.BackgroundTransparency = 1
VersionText.TextColor3 = Color3.fromRGB(40, 40, 40) 
VersionText.TextSize = 12
VersionText.Font = Enum.Font.GothamBold
VersionText.Text = "v2"
VersionText.Parent = VersionBubble

local CloseButton = Instance.new("ImageButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 16, 0, 16)
CloseButton.Position = UDim2.new(1, -26, 0.5, -8)
CloseButton.BackgroundTransparency = 1
CloseButton.Image = "rbxthumb://type=Asset&id=89655215930240&w=150&h=150" 
CloseButton.Parent = Header

local MaximizeButton = Instance.new("ImageButton")
MaximizeButton.Name = "MaximizeButton"
MaximizeButton.Size = UDim2.new(0, 16, 0, 16)
MaximizeButton.Position = UDim2.new(1, -50, 0.5, -8)
MaximizeButton.BackgroundTransparency = 1
MaximizeButton.Image = "rbxthumb://type=Asset&id=94751833744631&w=150&h=150"
MaximizeButton.Parent = Header

local MinimizeButton = Instance.new("ImageButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Size = UDim2.new(0, 16, 0, 16)
MinimizeButton.Position = UDim2.new(1, -74, 0.5, -8)
MinimizeButton.BackgroundTransparency = 1
MinimizeButton.Image = "rbxthumb://type=Asset&id=107868944942111&w=150&h=150"
MinimizeButton.Parent = Header

local Dragging = false
local DragStart = nil
local StartPos = nil

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = input.Position
        StartPos = MainFrame.Position
    end
end)

Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - DragStart
        MainFrame.Position = UDim2.new(
            StartPos.X.Scale,
            StartPos.X.Offset + delta.X,
            StartPos.Y.Scale,
            StartPos.Y.Offset + delta.Y
        )
    end
end)

local Container = Instance.new("Frame")
Container.Name = "Container"
Container.Size = UDim2.new(1, -20, 1, -45)
Container.Position = UDim2.new(0, 10, 0, 40)
Container.BackgroundTransparency = 1
Container.Parent = MainFrame

local function GetHeadshotUrl(userId)
    return "https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=420&height=420&format=png"
end

local UsernameBox = Instance.new("TextBox")
UsernameBox.Name = "UsernameBox"
UsernameBox.Size = UDim2.new(1, -42, 0, 35) 
UsernameBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
UsernameBox.TextColor3 = Colors.Text
UsernameBox.PlaceholderText = "Target"
UsernameBox.Text = ""
UsernameBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
UsernameBox.Font = Enum.Font.Gotham
UsernameBox.TextSize = 14
UsernameBox.ClearTextOnFocus = true
UsernameBox.Parent = Container

local UsernameCorner = Instance.new("UICorner")
UsernameCorner.CornerRadius = UDim.new(0, 4)
UsernameCorner.Parent = UsernameBox

local ConfirmButton = Instance.new("ImageButton")
ConfirmButton.Name = "ConfirmButton"
ConfirmButton.Size = UDim2.new(0, 35, 0, 35)
ConfirmButton.Position = UDim2.new(1, -35, 0, 0)
ConfirmButton.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
ConfirmButton.Image = "rbxassetid://84315034830524"
ConfirmButton.ImageTransparency = 0
ConfirmButton.BackgroundTransparency = 0
ConfirmButton.Parent = Container

local ConfirmCorner = Instance.new("UICorner")
ConfirmCorner.CornerRadius = UDim.new(0, 4)
ConfirmCorner.Parent = ConfirmButton

local ProfileFrame = Instance.new("Frame")
ProfileFrame.Name = "ProfileFrame"
ProfileFrame.Size = UDim2.new(1, 0, 0, 60)
ProfileFrame.Position = UDim2.new(0, 0, 0, 45)
ProfileFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ProfileFrame.BorderSizePixel = 0
ProfileFrame.Visible = true
ProfileFrame.Parent = Container

local ProfileCorner = Instance.new("UICorner")
ProfileCorner.CornerRadius = UDim.new(0, 4)
ProfileCorner.Parent = ProfileFrame

local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.Size = UDim2.new(0, 50, 0, 50)
Avatar.Position = UDim2.new(0, 5, 0, 5)
Avatar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Avatar.Parent = ProfileFrame

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar

local DisplayNameLabel = Instance.new("TextLabel")
DisplayNameLabel.Name = "DisplayName"
DisplayNameLabel.Size = UDim2.new(1, -65, 0, 20)
DisplayNameLabel.Position = UDim2.new(0, 60, 0, 5)
DisplayNameLabel.BackgroundTransparency = 1
DisplayNameLabel.TextColor3 = Colors.Text
DisplayNameLabel.TextSize = 14
DisplayNameLabel.Font = Enum.Font.GothamBold
DisplayNameLabel.Text = ""
DisplayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLabel.Parent = ProfileFrame

local UsernameLabel = Instance.new("TextLabel")
UsernameLabel.Name = "Username"
UsernameLabel.Size = UDim2.new(1, -65, 0, 20)
UsernameLabel.Position = UDim2.new(0, 60, 0, 22)
UsernameLabel.BackgroundTransparency = 1
UsernameLabel.TextColor3 = Colors.TextDim
UsernameLabel.TextSize = 12
UsernameLabel.Font = Enum.Font.Gotham
UsernameLabel.Text = ""
UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
UsernameLabel.Parent = ProfileFrame

local UserIDLabel = Instance.new("TextLabel")
UserIDLabel.Name = "UserID"
UserIDLabel.Size = UDim2.new(1, -65, 0, 20)
UserIDLabel.Position = UDim2.new(0, 60, 0, 38)
UserIDLabel.BackgroundTransparency = 1
UserIDLabel.TextColor3 = Colors.TextDim
UserIDLabel.TextSize = 11
UserIDLabel.Font = Enum.Font.Gotham
UserIDLabel.Text = ""
UserIDLabel.TextXAlignment = Enum.TextXAlignment.Left
UserIDLabel.Parent = ProfileFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0, 110)
StatusLabel.BackgroundTransparency = 1
StatusLabel.TextColor3 = Colors.Red
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 14
StatusLabel.Text = "● Status: Désactivé"
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = Container

local SuggestionFrame = Instance.new("Frame")
SuggestionFrame.Name = "SuggestionFrame"
SuggestionFrame.Size = UDim2.new(1, -42, 0, 0)
SuggestionFrame.Position = UDim2.new(0, 0, 0, 35) 
SuggestionFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SuggestionFrame.BorderSizePixel = 0
SuggestionFrame.Visible = false
SuggestionFrame.ZIndex = 10
SuggestionFrame.ClipsDescendants = true
SuggestionFrame.Parent = Container

local SuggestionCorner = Instance.new("UICorner")
SuggestionCorner.CornerRadius = UDim.new(0, 4)
SuggestionCorner.Parent = SuggestionFrame

local function UpdateStatus()
    if FlingActive then
        StatusLabel.TextColor3 = Colors.ToggleGreen 
        StatusLabel.Text = "● Status: Activé"
    else
        StatusLabel.TextColor3 = Colors.Red
        StatusLabel.Text = "● Status: Désactivé"
    end
end

local function UpdateTarget()
    if Target then
        ProfileFrame.Visible = true
        Avatar.Image = GetHeadshotUrl(Target.UserId)
        DisplayNameLabel.Text = Target.DisplayName
        UsernameLabel.Text = "@" .. Target.Name
        UserIDLabel.Text = "ID: " .. Target.UserId
    else
        if Player and Player.Parent then
            ProfileFrame.Visible = true
            Avatar.Image = GetHeadshotUrl(Player.UserId)
            DisplayNameLabel.Text = Player.DisplayName
            UsernameLabel.Text = "@" .. Player.Name
            UserIDLabel.Text = "ID: " .. Player.UserId
        end
    end
end

local function SmoothReturn()
    if not OriginalPosition or not Player or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then
        return
    end
    
    if not FlingActive or not Target then
        return
    end
    
    local HRP = Player.Character.HumanoidRootPart
    local currentPos = HRP.CFrame
    local distance = (currentPos.Position - OriginalPosition.Position).Magnitude
    local duration = math.clamp(distance / 50, 0.5, 2)
    
    local tweenInfo = TweenInfo.new(
        duration,
        Enum.EasingStyle.Sine,
        Enum.EasingDirection.Out
    )
    
    local tween = TweenService:Create(HRP, tweenInfo, {CFrame = OriginalPosition})
    tween:Play()
    
    tween.Completed:Connect(function()
        HRP.Velocity = Vector3.new(0, 0, 0)
        HRP.RotVelocity = Vector3.new(0, 0, 0)
    end)
end

local function ToggleFling()
    FlingActive = not FlingActive
    UpdateStatus()
    
    if FlingActive and not Target then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Erreur",
            Text = "Veuillez d'abord définir une cible",
            Duration = 3
        })
        FlingActive = false
        UpdateStatus()
    else
        if FlingActive then
            if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                OriginalPosition = Player.Character.HumanoidRootPart.CFrame
                LastPosition = OriginalPosition
            end
        else
            SmoothReturn()
        end
    end
end

local function SetTarget(targetPlayer)
    if not targetPlayer then
        local username = UsernameBox.Text
        if username == "" then
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Erreur",
                Text = "Veuillez entrer un pseudo valide",
                Duration = 3
            })
            return
        end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player.Name:lower() == username:lower() or player.DisplayName:lower() == username:lower() then
                targetPlayer = player
                break
            end
        end
    end
    
    if targetPlayer then
        Target = targetPlayer
        TargetName = targetPlayer.Name
        UpdateTarget()
        
        local headshotUrl = GetHeadshotUrl(Target.UserId)
        
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Cible définie",
            Text = "Cible: " .. Target.Name,
            Icon = headshotUrl,
            Duration = 3
        })
    else
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Erreur",
            Text = "Joueur non trouvé: " .. UsernameBox.Text,
            Duration = 3
        })
    end
end

local function UpdateSuggestions(text)
    for _, child in pairs(SuggestionFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    if text == "" then
        SuggestionFrame.Visible = false
        SuggestionVisible = false
        SuggestionFrame.Size = UDim2.new(1, -42, 0, 0)
        return
    end
    
    local matches = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= Player then 
            local name = player.Name:lower()
            local displayName = player.DisplayName:lower()
            local searchText = text:lower()
            
            if (name:find(searchText, 1, true) or displayName:find(searchText, 1, true)) then
                table.insert(matches, player)
            end
        end
    end
    
    if #matches == 0 then
        SuggestionFrame.Visible = false
        SuggestionVisible = false
        SuggestionFrame.Size = UDim2.new(1, -42, 0, 0)
        return
    end
    
    local count = math.min(#matches, 5)
    CurrentSuggestions = matches
    
    SuggestionFrame.Size = UDim2.new(1, -42, 0, count * 50)
    SuggestionFrame.Visible = true
    SuggestionVisible = true
    
    for i = 1, count do
        local player = matches[i]
        
        local SuggestionButton = Instance.new("TextButton")
        SuggestionButton.Name = "Suggestion_" .. player.Name
        SuggestionButton.Size = UDim2.new(1, 0, 0, 50)
        SuggestionButton.Position = UDim2.new(0, 0, 0, (i-1) * 50)
        SuggestionButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        SuggestionButton.BackgroundTransparency = 0
        SuggestionButton.Text = ""
        SuggestionButton.AutoButtonColor = false
        SuggestionButton.BorderSizePixel = 0
        SuggestionButton.ZIndex = 11
        
        local Avatar = Instance.new("ImageLabel")
        Avatar.Name = "Avatar"
        Avatar.Size = UDim2.new(0, 40, 0, 40)
        Avatar.Position = UDim2.new(0, 5, 0, 5)
        Avatar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        Avatar.Image = GetHeadshotUrl(player.UserId)
        Avatar.ZIndex = 12
        Avatar.Parent = SuggestionButton
        
        local AvatarCorner = Instance.new("UICorner")
        AvatarCorner.CornerRadius = UDim.new(1, 0)
        AvatarCorner.Parent = Avatar
        
        local DisplayNameLabel = Instance.new("TextLabel")
        DisplayNameLabel.Name = "DisplayName"
        DisplayNameLabel.Size = UDim2.new(1, -55, 0, 20)
        DisplayNameLabel.Position = UDim2.new(0, 50, 0, 5)
        DisplayNameLabel.BackgroundTransparency = 1
        DisplayNameLabel.TextColor3 = Colors.Text
        DisplayNameLabel.TextSize = 14
        DisplayNameLabel.Font = Enum.Font.GothamBold
        DisplayNameLabel.Text = player.DisplayName
        DisplayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
        DisplayNameLabel.ZIndex = 12
        DisplayNameLabel.Parent = SuggestionButton
        
        local UsernameLabel = Instance.new("TextLabel")
        UsernameLabel.Name = "Username"
        UsernameLabel.Size = UDim2.new(1, -55, 0, 20)
        UsernameLabel.Position = UDim2.new(0, 50, 0, 25)
        UsernameLabel.BackgroundTransparency = 1
        UsernameLabel.TextColor3 = Colors.TextDim
        UsernameLabel.TextSize = 12
        UsernameLabel.Font = Enum.Font.Gotham
        UsernameLabel.Text = "@" .. player.Name
        UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
        UsernameLabel.ZIndex = 12
        UsernameLabel.Parent = SuggestionButton
        
        SuggestionButton.MouseEnter:Connect(function()
            SuggestionButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        end)
        
        SuggestionButton.MouseLeave:Connect(function()
            SuggestionButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        end)
        
        SuggestionButton.MouseButton1Click:Connect(function()
            UsernameBox.Text = player.Name
            SuggestionFrame.Visible = false
            SuggestionVisible = false
            SuggestionFrame.Size = UDim2.new(1, -42, 0, 0)
            
            SetTarget(player)
        end)
        
        SuggestionButton.Parent = SuggestionFrame
    end
end

local function EnableProtections()
    RunService:BindToRenderStep("NoClip", Enum.RenderPriority.Character.Value, function()
        if Player and Player.Parent and Player.Character and FlingActive then
            for _, part in pairs(Player.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
    
    if Player then
        Player.CharacterAdded:Connect(function(character)
            if character and character:FindFirstChildOfClass("Humanoid") then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local originalSetStateEnabled = humanoid.SetStateEnabled
                humanoid.SetStateEnabled = function(self, state, enabled)
                    if state == Enum.HumanoidStateType.FallingDown then
                        return
                    end
                    return originalSetStateEnabled(self, state, enabled)
                end
            end
        end)
    end
end

local function DetectMacro()
    if not Target or not Target.Character or not Target.Character:FindFirstChild("HumanoidRootPart") then
        return false
    end
    
    local velocity = Target.Character.HumanoidRootPart.Velocity
    return velocity.Magnitude > 50
end

local function SafeFling()
    if not Player or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    if not Target or not Target.Character or not Target.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local HRP = Player.Character.HumanoidRootPart
    local TargetHRP = Target.Character.HumanoidRootPart
    local TargetPos = TargetHRP.Position
    
    if HRP.Position.Y < VoidYLimit then
        if LastPosition then
            HRP.CFrame = LastPosition
            return 
        end
    end
    
    if (HRP.Position - TargetPos).Magnitude < MAX_DISTANCE * 2 and HRP.Position.Y > VoidYLimit then
        LastPosition = HRP.CFrame
    end
    
    local isMacro = DetectMacro()
    local teleportOffset = MIN_DISTANCE
    
    if isMacro then
        teleportOffset = MIN_DISTANCE * 0.5
    end
    
    local angle = math.random() * math.pi * 2
    local offset = Vector3.new(
        math.cos(angle) * teleportOffset,
        (math.random() * 2 - 1) * teleportOffset, 
        math.sin(angle) * teleportOffset
    )
    
    HRP.CFrame = CFrame.new(TargetPos + offset)
    
    local direction = (TargetPos - (TargetPos + offset)).Unit
    local velMagnitude = isMacro and MAX_VELOCITY or MAX_VELOCITY * 0.7
    
    HRP.Velocity = direction * velMagnitude
    HRP.RotVelocity = ROTATION_VELOCITY
    
    task.wait(TELEPORT_FREQUENCY)
end

Players.PlayerAdded:Connect(function(player)
    if TargetName and player.Name == TargetName then
        wait(2)
        Target = player
        UpdateTarget() 
        
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Cible reconnectée",
            Text = player.Name .. " re target",
            Icon = GetHeadshotUrl(player.UserId),
            Duration = 5
        })
        
        if FlingActive then
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Auto-Fling",
                Text = "Targetting " .. player.Name,
                Duration = 3
            })
        end
    end
end)

UpdateTarget()

local function handleSnipeCommands()
    spawn(function()
        while true do
            wait(1)
            
            if _G.TargetUsername and _G.EnableAutoFling then
                local targetPlayer = nil
                
                for _, player in pairs(Players:GetPlayers()) do
                    if player.Name == _G.TargetUsername then
                        targetPlayer = player
                        break
                    end
                end
                
                if targetPlayer then
                    Target = targetPlayer
                    TargetName = targetPlayer.Name
                    UpdateTarget()
                    
                    if not FlingActive then
                        FlingActive = true
                        UpdateStatus()
                        
                        if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                            OriginalPosition = Player.Character.HumanoidRootPart.CFrame
                            LastPosition = OriginalPosition
                        end
                    end
                end
                
                _G.TargetUsername = nil
                _G.EnableAutoFling = false
            end
        end
    end)
end

handleSnipeCommands()

UsernameBox.Changed:Connect(function(property)
    if property == "Text" then
        UpdateSuggestions(UsernameBox.Text)
    end
end)

UsernameBox.Focused:Connect(function()
    UpdateSuggestions(UsernameBox.Text)
end)

UsernameBox.FocusLost:Connect(function(enterPressed)
    task.delay(0.1, function()
        SuggestionFrame.Visible = false
        SuggestionVisible = false
    end)
    
    if enterPressed then
        SetTarget()
    end
end)

ConfirmButton.MouseButton1Click:Connect(SetTarget)

ConfirmButton.MouseEnter:Connect(function()
    ConfirmButton.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
end)

ConfirmButton.MouseLeave:Connect(function()
    ConfirmButton.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    FlingActive = false
    
    if Player and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and OriginalPosition then
        Player.Character.HumanoidRootPart.CFrame = OriginalPosition
    end
    
    RunService:UnbindFromRenderStep("NoClip")
end)

MinimizeButton.MouseButton1Click:Connect(function()
    if Container.Visible then
        Container.Visible = false
        MainFrame.Size = UDim2.new(0, 300, 0, 35) 
    else
        Container.Visible = true
        MainFrame.Size = UDim2.new(0, 300, 0, 180) 
    end
end)

MaximizeButton.MouseButton1Click:Connect(function()
    if MainFrame.Size.X.Offset == 300 then
        MainFrame.Size = UDim2.new(0, 400, 0, 230)
        MainFrame.Position = UDim2.new(0.5, -200, 0.5, -115)
    else
        MainFrame.Size = UDim2.new(0, 300, 0, 180)
        MainFrame.Position = UDim2.new(0.5, -150, 0.5, -90)
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode[string.upper(TOGGLE_KEY)] then
        ToggleFling()
    end
end)

RunService.Heartbeat:Connect(function()
    if FlingActive and Target then
        SafeFling()
    end
end)

RunService.RenderStepped:Connect(function()
    if Target and not Players:FindFirstChild(Target.Name) then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Notification",
            Text = "La cible a quitté le serveur",
            Duration = 3
        })
        Target = nil
        UpdateTarget()
        UpdateStatus()
        
        if TargetName then
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "En attente",
                Text = "En attente du retour de " .. TargetName,
                Duration = 3
            })
        end
    end
end)

EnableProtections()

game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "",
    Text = "Teapot was here..",
    Icon = "rbxthumb://type=Asset&id=136358236941842&w=150&h=150", 
    Duration = 5
})

print("Asphalt Fling")
