--!strict
--!optimize 2
--#header<ExplorerIcons.Read>
--[====[
	local packed=buffer.readu8(data,offset)
	local nameLength=bit32.band(packed,127)
	local imageLength=buffer.readu8(data,offset+1)
	local hasTint=packed>=128
	local name=buffer.readstring(data,offset+2,nameLength)
	local image=buffer.readstring(data,offset+2+nameLength,imageLength)
	local tintOffset=offset+2+nameLength+imageLength
	local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
	local recordEnd=tintOffset+(if hasTint then 3 else 0)
]====]

--#header<ExplorerIcons.Identity>
--[====[
	local identity=image.."|"..(if tint then ToHex(tint) else "")
]====]

--#header<ExplorerIcons.Appearance>
--[====[
	local packed=buffer.readu8(data,offset)
	local nameLength=bit32.band(packed,127)
	local imageLength=buffer.readu8(data,offset+1)
	local hasTint=packed>=128
	local image=buffer.readstring(data,offset+2+nameLength,imageLength)
	local tintOffset=offset+2+nameLength+imageLength
	local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
]====]

--#header<ExplorerIcons.Color>
--[====[
	local color:Color3?=nil
	local text=string.match(colorText,"^%s*(.-)%s*$") or ""
	local hex=string.match(text,"^#?(%x%x%x%x%x%x)$")
	if hex then
		color=Color3.fromHex(hex)
	else
		local r,g,b=string.match(text,"^#?(%x)(%x)(%x)$")
		if r then
			color=Color3.fromHex(r..r..(g::string)..(g::string)..(b::string)..(b::string))
		else
			local rs,gs,bs=string.match(text,"^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
			if rs then color=Color3.fromRGB(math.min(tonumber(rs)::number,255),math.min(tonumber(gs::string)::number,255),math.min(tonumber(bs::string)::number,255)) end
		end
	end
]====]

--#header<ExplorerIcons.Validate>
--[====[
	--Validate the whole input before changing the live buffer.
	local valid=buffer.len(incoming)>=8
	local count=0
	if valid then
		valid=buffer.readu32(incoming,0)==0x424C4945
		count=buffer.readu32(incoming,4)
		valid=valid and count<=(buffer.len(incoming)-8)//4
	end
	local cursor=8
	if valid then
		for _=1,count do
			if cursor+2>buffer.len(incoming) then valid=false; break end
			local packed=buffer.readu8(incoming,cursor)
			local nameLength=bit32.band(packed,127)
			local imageLength=buffer.readu8(incoming,cursor+1)
			local tintBytes=if packed>=128 then 3 else 0
			local finish=cursor+2+nameLength+imageLength+tintBytes
			if finish>buffer.len(incoming) or nameLength==0 or (imageLength==0 and tintBytes==0) then valid=false; break end
			local name=buffer.readstring(incoming,cursor+2,nameLength)
			if not utf8.len(name) then valid=false; break end
			if imageLength>0 then
				local image=buffer.readstring(incoming,cursor+2+nameLength,imageLength)
				if not utf8.len(image) or not (string.match(image,"^rbxassetid://%d+$") or string.match(image,"^rbxasset://[%w_/%-%.]+$") or string.match(image,"^rbxthumb://type=Asset&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarHeadShot&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=Avatar&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarBust&id=%d+&w=150&h=150$")) then valid=false; break end
			end
			cursor=finish
		end
		valid=valid and cursor==buffer.len(incoming)
	end
]====]

--#header<ExplorerIcons.Write>
--[====[
	buffer.writeu8(output,cursor,#name+(if tint then 128 else 0))
	buffer.writeu8(output,cursor+1,#image)
	buffer.writestring(output,cursor+2,name)
	buffer.writestring(output,cursor+2+#name,image)
	cursor+=2+#name+#image
	if tint then
		buffer.writeu8(output,cursor,math.round(tint.R*255))
		buffer.writeu8(output,cursor+1,math.round(tint.G*255))
		buffer.writeu8(output,cursor+2,math.round(tint.B*255))
		cursor+=3
	end
]====]

--#header<ExplorerIcons.TintPreview>
--[====[
	if tintEnabled then
		preview.Image=folderIcon
		preview.ImageRectOffset=Vector2.zero
		preview.ImageRectSize=Vector2.zero
		preview.ImageColor3=formTint
	else preview.Image="" end
]====]

--#header<ExplorerIcons.TintForm>
--[====[
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
		preview.Image=folderIcon
		preview.ImageRectOffset=Vector2.zero
		preview.ImageRectSize=Vector2.zero
		preview.ImageColor3=formTint
	else preview.Image="" end
	 end
]====]

--#header<ExplorerIcons.ResetForm>
--[====[
	editing=0
	editBar.Visible=false
	title.Text="Save a preset"
	nameBox.Text=""
	idBox.Text=""
	tintEnabled=false
	saveButton.Text="Save"
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
		preview.Image=folderIcon
		preview.ImageRectOffset=Vector2.zero
		preview.ImageRectSize=Vector2.zero
		preview.ImageColor3=formTint
	else preview.Image="" end
	 end
	
	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end
	
]====]

--#header<ExplorerIcons.ThemeColors>
--[====[
	MainBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainBackground)
	ButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button)
	ButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText)
	SelectedButton=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button,Enum.StudioStyleGuideModifier.Selected)
	SelectedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText,Enum.StudioStyleGuideModifier.Selected)
	MainText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainText)
	BrightText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.BrightText)
	DimmedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DimmedText)
	SubText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.SubText)
	InputBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBackground)
	BorderColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Border)
	ScrollBarColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ScrollBar)
	MainButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainButton)
	MainButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DialogMainButtonText)
	InputBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBorder)
	ButtonBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonBorder)
]====]

--#header<ExplorerIcons.FilterTheme>
--[====[
	for index,button in filterButtons do
		local selected=index==filterMode
		button.BackgroundColor3=if selected then MainButtonColor else ButtonColor
		button.TextColor3=if selected then MainButtonText else ButtonText
	end
]====]

--#header<ExplorerIcons.ImportMode>
--[====[
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText
]====]

--#header<ExplorerIcons.Theme>
--[====[
	root.BackgroundColor3=MainBackground
	for _,label in labels do label.TextColor3=MainText end
	for _,button in buttons do button.BackgroundColor3=ButtonColor; button.TextColor3=ButtonText end
	for index,box in boxes do
		box.BackgroundColor3=InputBackground
		box.TextColor3=MainText
		box.PlaceholderColor3=DimmedText
		inputStrokes[index].Color=if box:IsFocused() then MainButtonColor else InputBorder
	end
	saveButton.BackgroundColor3=MainButtonColor
	saveButton.TextColor3=MainButtonText
	editBar.BackgroundColor3=MainButtonColor
	editAccent.BackgroundColor3=MainButtonColor
	previewHolder.BackgroundColor3=InputBackground
	previewStroke.Color=InputBorder
	swatchStroke.Color=InputBorder
	checkBox.BackgroundColor3=InputBackground
	checkMark.BackgroundColor3=MainButtonColor
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	divider.BackgroundColor3=BorderColor
	hint.TextColor3=SubText
	status.TextColor3=SubText
	countLabel.TextColor3=DimmedText
	emptyLabel.TextColor3=DimmedText
	transferHint.TextColor3=SubText
	transferStatus.TextColor3=SubText
	scroller.ScrollBarImageColor3=ScrollBarColor
	exportList.ScrollBarImageColor3=ScrollBarColor
	root.ScrollBarImageColor3=ScrollBarColor
	svCursor.BackgroundColor3=BrightText
	cursorStroke.Color=BorderColor
	hueCursor.BackgroundColor3=BrightText
	oldSwatch.TextColor3=ButtonText
	binaryButton.BackgroundColor3=MainButtonColor
	binaryButton.TextColor3=MainButtonText
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText
	
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	for index,row in exportRows do
		row.BackgroundColor3=if exportSelected[index] then SelectedButton else ButtonColor
		exportNames[index].TextColor3=if exportSelected[index] then SelectedText else ButtonText
	end
	for index,button in filterButtons do
		local selected=index==filterMode
		button.BackgroundColor3=if selected then MainButtonColor else ButtonColor
		button.TextColor3=if selected then MainButtonText else ButtonText
	end
	
	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end
	
	for index,tile in tiles do
		tile.BackgroundColor3=ButtonColor
		tileNames[index].TextColor3=MainText
		tileDetails[index].TextColor3=SubText
		tileEdits[index].TextColor3=DimmedText
		tileRemoves[index].TextColor3=if tileRemoves[index].BackgroundTransparency==0 then MainButtonText else DimmedText
		tileHolders[index].BackgroundColor3=MainBackground
	end
]====]

--#header<ExplorerIcons.ExportLayout>
--[====[
	exportList.Visible=not exportAll
	exportList.Size=UDim2.new(1,-16,1,-278)
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
]====]

--#header<ExplorerIcons.ExportBuffer>
--[====[
	local exportBuffer=library
	if not exportAll then
		local length=8
		local count=0
		for index,selected in exportSelected do
			if selected then
				length+=(offsets[index+1] or buffer.len(library))-offsets[index]
				count+=1
			end
		end
		exportBuffer=buffer.create(length)
		buffer.writeu32(exportBuffer,0,0x424C4945)
		buffer.writeu32(exportBuffer,4,count)
		local cursor=8
		for index,selected in exportSelected do
			if selected then
				local start=offsets[index]
				local length=(offsets[index+1] or buffer.len(library))-start
				buffer.copy(exportBuffer,cursor,library,start,length)
				cursor+=length
			end
		end
	end
]====]

--#header<ExplorerIcons.Search>
--[====[
	local query=string.lower(string.match(searchBox.Text,"^%s*(.-)%s*$") or "")
	local bare=string.gsub(query,"^#","")
	local shown=0
	for index,tile in tiles do
		local matches=query=="" or string.find(searchNames[index],query,1,true)~=nil
			or string.find(searchImages[index],bare,1,true)~=nil or string.find(searchTints[index],bare,1,true)~=nil
		tile.Visible=matches
		if matches then shown+=1 end
	end
	countLabel.Text=if query=="" then `{#tiles} saved presets` else `{shown} of {#tiles} shown`
	emptyLabel.Text=if #tiles==0 then "No saved presets yet.\nAdd an image ID and/or a folder tint above, then press Save." else `No presets match "{searchBox.Text}".`
	emptyLabel.Visible=shown==0
]====]

--#header<ExplorerIcons.PickerRefresh>
--[====[
	local color=Color3.fromHSV(pickerH,pickerS,pickerV)
	svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
	svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
	hueCursor.Position=UDim2.fromScale(pickerH,0.5)
	newSwatch.BackgroundColor3=color
	pickerHex.Text="#"..ToHex(color)
	redBox.Text=tostring(math.round(color.R*255))
	greenBox.Text=tostring(math.round(color.G*255))
	blueBox.Text=tostring(math.round(color.B*255))
]====]

--#header<ExplorerIcons.StopDrag>
--[====[
	dragTarget=0
	if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
	if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
]====]

--#header<ExplorerIcons.Apply>
--[====[
	local applyImage=""
	local applyTint:Color3?=nil
	if record>0 then
		local data=library
		local offset=offsets[record]
		local packed=buffer.readu8(data,offset)
	local nameLength=bit32.band(packed,127)
	local imageLength=buffer.readu8(data,offset+1)
	local hasTint=packed>=128
	local image=buffer.readstring(data,offset+2+nameLength,imageLength)
	local tintOffset=offset+2+nameLength+imageLength
	local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
	
		applyImage=image
		applyTint=tint
	else
		applyImage=""
		applyTint=nil
	end
	local doImage=record==0 or applyImage~=""
	local doTint=record==0 or applyTint~=nil
	if applyImage~="" then
		local imageURI=applyImage
		local thumbnailId:string?=nil
		local usedThumbnail=false
	local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
	if imageId then
		local failed=false
		local assets:{any}={imageURI}
		local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
			if status~=Enum.AssetFetchStatus.Success then failed=true end
		end)
		if not loaded or failed then
			imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
			usedThumbnail=true
		end
	end
	
		if not alive then return end
		applyImage=imageURI
	end
	local content=if applyImage~="" then Content.fromUri(applyImage) else Content.none
	local recording=TryBeginRecording(History,"Explorer Icon Library")
	if not recording then status.Text="Could not start an undo recording."; return end
	local changed,failed=0,0
	for _,target in GetSelection(Selection) do
		if target.Parent==game then continue end
		local folder=IsA(target,"Folder")
		if (folder and filterMode~=2) or (IsA(target,"Model") and filterMode~=3) then
			local touched=false
			if doImage then
				local ok=pcall(function() (target::any).ExplorerIconContent=content end)
				if ok then touched=true else failed+=1 end
			end
			if doTint and folder then
				local ok=pcall(function() (target::any).IconTint=applyTint or Color3.new() end)
				if ok then touched=true else failed+=1 end
			end
			if touched then changed+=1 end
		end
	end
	FinishRecording(History,recording,if changed>0 then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
	status.Text=`Applied to {changed} objects; {failed} property writes failed.`
]====]

--#header<ExplorerIcons.Palette>
--[====[
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
		preview.Image=folderIcon
		preview.ImageRectOffset=Vector2.zero
		preview.ImageRectSize=Vector2.zero
		preview.ImageColor3=formTint
	else preview.Image="" end
	 end
	
	end)
]====]

--#header<ExplorerIcons.ImageFallback>
--[====[
	local usedThumbnail=false
	local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
	if imageId then
		local failed=false
		local assets:{any}={imageURI}
		local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
			if status~=Enum.AssetFetchStatus.Success then failed=true end
		end)
		if not loaded or failed then
			imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
			usedThumbnail=true
		end
	end
]====]

--Explorer Icon Library. Save this Script as a Local Plugin.
--Binary export: base64(EILB | u32 count | records), little endian.
--YS_EILP settings: base64(u8 apply filter | raw EILB library).
--Record: u8 (tint bit 7 | name length bits 0-6) | u8 image length | name | image | optional RGB8.
--There is no version field. Binary stays in a buffer; indexes contain byte offsets.
local EncodingService=game:GetService("EncodingService")
local ContentProvider=game:GetService("ContentProvider")
local HttpService=game:GetService("HttpService")
local ChangeHistoryService=game:GetService("ChangeHistoryService")
local Selection=game:GetService("Selection")
local StudioService=game:GetService("StudioService")
local PromptImportFileAsync=StudioService.PromptImportFileAsync
local ScriptEditorService=game:GetService("ScriptEditorService")
local InsertService=game:GetService("InsertService")
local MarketplaceService=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local Studio=((settings::any)()).Studio::Studio
local StudioTheme=Studio.Theme::StudioTheme
local GetColor=StudioTheme.GetColor
local MainBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainBackground)
local ButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button)
local ButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText)
local SelectedButton=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button,Enum.StudioStyleGuideModifier.Selected)
local SelectedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText,Enum.StudioStyleGuideModifier.Selected)
local MainText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainText)
local BrightText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.BrightText)
local DimmedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DimmedText)
local SubText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.SubText)
local InputBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBackground)
local BorderColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Border)
local ScrollBarColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ScrollBar)
local MainButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainButton)
local MainButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DialogMainButtonText)
local InputBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBorder)
local ButtonBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonBorder)
local ToHex = MainBackground.ToHex

local Base64Encode=EncodingService.Base64Encode
local PreloadAsync=ContentProvider.PreloadAsync
local Base64Decode=EncodingService.Base64Decode
local SetSetting=plugin.SetSetting
local GetSelection=Selection.Get
local TryBeginRecording=ChangeHistoryService.TryBeginRecording
local FinishRecording=ChangeHistoryService.FinishRecording
local GetProductInfo=MarketplaceService.GetProductInfoAsync
local LoadAsset=InsertService.LoadAsset
local UpdateSourceAsync=ScriptEditorService.UpdateSourceAsync
local GetEditorSource=ScriptEditorService.GetEditorSource
local OpenScriptDocumentAsync=ScriptEditorService.OpenScriptDocumentAsync
local Destroy=game.Destroy
local IsA=game.IsA
local FindFirstChildWhichIsA=game.FindFirstChildWhichIsA
local GetPropertyChangedSignal=game.GetPropertyChangedSignal
local Unloading = plugin.Unloading
local Connect = Unloading.Connect::index<RBXScriptSignal,"Connect">
local Color3_Red = Color3.new(1,0,0)
local FONT=Font.new("rbxasset://fonts/families/BuilderSans.json")
local FONT_MEDIUM=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Medium)
local FONT_BOLD=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold)
local FILTERS={"Both","Models","Folders"}
local FILTER_LABELS={"Both","Models only","Folders only"}
local FILE_TYPES:{any}={"txt","json","lua","luau"}
local alive=true
local library=buffer.create(8)
buffer.writeu32(library,0,0x424C4945)
local offsets:{number}={}
local identities:{string}={}
local tiles:{TextButton}={}
local tileNames:{TextLabel}={}
local tileDetails:{TextLabel}={}
local tileEdits:{TextButton}={}
local tileRemoves:{TextButton}={}
local tileImages:{ImageLabel}={}
local tileMiniImages:{ImageLabel}={}
local tileStrokes:{UIStroke}={}
local tileHolders:{Frame}={}
local searchNames:{string}={}
local searchImages:{string}={}
local tileLoading:{boolean}={}
local exportLoading:{boolean}={}
local searchTints:{string}={}
local order:{number}={}
local labels:{TextLabel}={}
local buttons:{TextButton}={}
local boxes:{TextBox}={}
local inputStrokes:{UIStroke}={}
local exportAll=true
local exportCount=0
local exportSelected:{boolean}={}
local exportRows:{TextButton}={}
local exportChecks:{ImageLabel}={}
local exportNames:{TextLabel}={}
local CHECK_ON="rbxassetid://131950065573162"
local CHECK_OFF="rbxassetid://78966475852487"
local exportPreviews:{ImageLabel}={}
local exportBadges:{Frame}={}
local exportScript:Script?=nil
local importScript:Script?=nil
local exportDocument:ScriptDocument?=nil
local importDocument:ScriptDocument?=nil
local openingExport=false
local openingImport=false
local importReplace=false
local editing=0
local filterMode=1
local Save=function():()
	local data=buffer.create(buffer.len(library)+1)
	buffer.writeu8(data,0,filterMode)
	buffer.copy(data,1,library)
	SetSetting(plugin,"YS_EILP",buffer.tostring(Base64Encode(EncodingService,data)))
end
local tintEnabled=false
local formTint=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainButton)
local previewToken=0
local previewTask:thread?=nil
local resolvedText=""
local resolvedImage=""
local previewBusy=false
local pickerH,pickerS,pickerV=0,0,0
local dragTarget=0
local dragConnection:RBXScriptConnection?=nil
local dragEndConnection:RBXScriptConnection?=nil
local toolbar=plugin:CreateToolbar("Explorer Icons")
local toggle=toolbar:CreateButton("ExplorerIconLibrary","Saved Explorer icons and folder tints","rbxassetid://71935232854380","Icon Library")
toggle.ClickableWhenViewportHidden=true
local widget=plugin:CreateDockWidgetPluginGuiAsync("ExplorerIconLibrary",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Float,false,false,340,660,180,180))
widget.Title="Explorer Icon Library"
widget.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local folderIcon=StudioService:GetClassIcon("Folder").Image
local root = Instance.new("ScrollingFrame") do
	root.Size=UDim2.fromScale(1,1)
	root.CanvasSize=UDim2.fromOffset(340,480)
	root.ScrollBarThickness=6
	root.ScrollingDirection=Enum.ScrollingDirection.XY
	root.ClipsDescendants=true
	root.BorderSizePixel=0
	root.Parent=widget
end
local content = Instance.new("Frame") do
	content.Size=UDim2.fromOffset(340,660)
	content.BackgroundTransparency=1
	content.BorderSizePixel=0
	content.Parent=root
end
local main = Instance.new("Frame") do
	main.Position=UDim2.fromOffset(10,10)
	main.Size=UDim2.new(1,-20,1,-20)
	main.BackgroundTransparency=1
	main.Visible=true
	main.BorderSizePixel=0
	main.Parent=content
end
local picker = Instance.new("Frame") do
	picker.Position=UDim2.fromOffset(10,10)
	picker.Size=UDim2.new(1,-20,1,-20)
	picker.BackgroundTransparency=1
	picker.Visible=false
	picker.BorderSizePixel=0
	picker.Parent=content
end
local transfer = Instance.new("Frame") do
	transfer.Position=UDim2.fromOffset(10,10)
	transfer.Size=UDim2.new(1,-20,1,-20)
	transfer.BackgroundTransparency=1
	transfer.Visible=false
	transfer.BorderSizePixel=0
	transfer.Parent=content
end
local formHeader = Instance.new("Frame") do
	formHeader.Size=UDim2.new(1,0,0,0)
	formHeader.AutomaticSize=Enum.AutomaticSize.Y
	formHeader.BackgroundTransparency=1
	formHeader.BorderSizePixel=0
	formHeader.Parent=main
end
local formLayout = Instance.new("UIListLayout") do
	formLayout.SortOrder=Enum.SortOrder.LayoutOrder
	formLayout.Padding=UDim.new(0,6)
	formLayout.Parent=formHeader
end
local titleRow = Instance.new("Frame") do
	titleRow.Size=UDim2.new(1,0,0,22)
	titleRow.BackgroundTransparency=1
	titleRow.LayoutOrder=1
	titleRow.BorderSizePixel=0
	titleRow.Parent=formHeader
end
local title = Instance.new("TextLabel") do
	table.insert(labels,title)
	title.Text="Save a preset"
	title.Position=UDim2.new()
	title.Size=UDim2.new(1,-136,1,0)
	title.BackgroundTransparency=1
	title.TextXAlignment=Enum.TextXAlignment.Left
	title.BorderSizePixel=0
	title.FontFace=FONT
	title.TextSize=13
	title.Parent=titleRow
end
title.FontFace=FONT_BOLD
local copyButton = Instance.new("TextButton") do
	table.insert(buttons,copyButton)
	copyButton.Text="Copy from selection"
	copyButton.Position=UDim2.new(1,-130,0,0)
	copyButton.Size=UDim2.fromOffset(130,22)
	copyButton.BorderSizePixel=0
	copyButton.FontFace=FONT_MEDIUM
	copyButton.TextSize=13
	copyButton.AutoButtonColor=true
	copyButton.Parent=titleRow
end
do
	local copyButtonCorner = Instance.new("UICorner") do
		copyButtonCorner.CornerRadius=UDim.new(0,4)
		copyButtonCorner.Parent=copyButton
	end
end
copyButton.TextSize=12
local editBar = Instance.new("Frame") do
	editBar.Size=UDim2.new(1,0,0,28)
	editBar.BackgroundTransparency=0.82
	editBar.Visible=false
	editBar.LayoutOrder=2
	editBar.BorderSizePixel=0
	editBar.Parent=formHeader
end
do
	local editBarCorner = Instance.new("UICorner") do
		editBarCorner.CornerRadius=UDim.new(0,4)
		editBarCorner.Parent=editBar
	end
end
local editAccent = Instance.new("Frame") do
	editAccent.Size=UDim2.new(0,3,1,0)
	editAccent.BorderSizePixel=0
	editAccent.Parent=editBar
end
local editBarLabel = Instance.new("TextLabel") do
	table.insert(labels,editBarLabel)
	editBarLabel.Text=""
	editBarLabel.Position=UDim2.fromOffset(10,0)
	editBarLabel.Size=UDim2.new(1,-86,1,0)
	editBarLabel.BackgroundTransparency=1
	editBarLabel.TextXAlignment=Enum.TextXAlignment.Left
	editBarLabel.BorderSizePixel=0
	editBarLabel.FontFace=FONT
	editBarLabel.TextSize=13
	editBarLabel.Parent=editBar
end
editBarLabel.TextSize=12
editBarLabel.TextTruncate=Enum.TextTruncate.AtEnd
local cancelButton = Instance.new("TextButton") do
	table.insert(buttons,cancelButton)
	cancelButton.Text="Cancel"
	cancelButton.Position=UDim2.new(1,-68,0,4)
	cancelButton.Size=UDim2.fromOffset(64,20)
	cancelButton.BorderSizePixel=0
	cancelButton.FontFace=FONT_MEDIUM
	cancelButton.TextSize=13
	cancelButton.AutoButtonColor=true
	cancelButton.Parent=editBar
end
do
	local cancelButtonCorner = Instance.new("UICorner") do
		cancelButtonCorner.CornerRadius=UDim.new(0,4)
		cancelButtonCorner.Parent=cancelButton
	end
end
cancelButton.TextSize=12
local nameBox = Instance.new("TextBox") do
	table.insert(boxes,nameBox)
	nameBox.PlaceholderText="Name (e.g. Weapons)"
	nameBox.Position=UDim2.new()
	nameBox.Size=UDim2.new(1,0,0,28)
	nameBox.TextSize=14
	nameBox.TextXAlignment=Enum.TextXAlignment.Left
	nameBox.BorderSizePixel=0
	nameBox.FontFace=FONT
	nameBox.Text=""
	nameBox.ClearTextOnFocus=false
	nameBox.Parent=formHeader
end
do
	local nameBoxCorner = Instance.new("UICorner") do
		nameBoxCorner.CornerRadius=UDim.new(0,4)
		nameBoxCorner.Parent=nameBox
	end
end
do
	local nameBoxStroke = Instance.new("UIStroke") do
		nameBoxStroke.Color=InputBorder
		nameBoxStroke.Thickness=1
		nameBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		nameBoxStroke.Parent=nameBox
	end
	table.insert(inputStrokes,nameBoxStroke)
	Connect(nameBox.Focused,function() nameBoxStroke.Color=MainButtonColor end)
	Connect(nameBox.FocusLost,function() nameBoxStroke.Color=InputBorder end)
	do
		local nameBoxPadding = Instance.new("UIPadding") do
			nameBoxPadding.PaddingLeft=UDim.new(0,8)
			nameBoxPadding.PaddingRight=UDim.new(0,8)
			nameBoxPadding.Parent=nameBox
		end
	end
end
nameBox.LayoutOrder=3
local idRow = Instance.new("Frame") do
	idRow.Size=UDim2.new(1,0,0,28)
	idRow.BackgroundTransparency=1
	idRow.LayoutOrder=4
	idRow.BorderSizePixel=0
	idRow.Parent=formHeader
end
local previewHolder = Instance.new("Frame") do
	previewHolder.Size=UDim2.fromOffset(28,28)
	previewHolder.BorderSizePixel=0
	previewHolder.Parent=idRow
end
do
	local previewCorner = Instance.new("UICorner") do
		previewCorner.CornerRadius=UDim.new(0,4)
		previewCorner.Parent=previewHolder
	end
end
local previewStroke = Instance.new("UIStroke") do
	previewStroke.Color=InputBorder
	previewStroke.Thickness=1
	previewStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	previewStroke.Parent=previewHolder
end
local preview = Instance.new("ImageLabel") do
	preview.BackgroundTransparency=1
	preview.Size=UDim2.fromOffset(20,20)
	preview.Position=UDim2.fromScale(0.5,0.5)
	preview.AnchorPoint=Vector2.new(0.5,0.5)
	preview.ScaleType=Enum.ScaleType.Fit
	preview.BorderSizePixel=0
	preview.Parent=previewHolder
end
local idBox = Instance.new("TextBox") do
	table.insert(boxes,idBox)
	idBox.PlaceholderText="Asset / decal / user:ID / link"
	idBox.Position=UDim2.fromOffset(34,0)
	idBox.Size=UDim2.new(1,-110,0,28)
	idBox.TextSize=14
	idBox.TextXAlignment=Enum.TextXAlignment.Left
	idBox.BorderSizePixel=0
	idBox.FontFace=FONT
	idBox.Text=""
	idBox.ClearTextOnFocus=false
	idBox.Parent=idRow
end
do
	local idBoxCorner = Instance.new("UICorner") do
		idBoxCorner.CornerRadius=UDim.new(0,4)
		idBoxCorner.Parent=idBox
	end
end
do
	local idBoxStroke = Instance.new("UIStroke") do
		idBoxStroke.Color=InputBorder
		idBoxStroke.Thickness=1
		idBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		idBoxStroke.Parent=idBox
	end
	table.insert(inputStrokes,idBoxStroke)
	Connect(idBox.Focused,function() idBoxStroke.Color=MainButtonColor end)
	Connect(idBox.FocusLost,function() idBoxStroke.Color=InputBorder end)
	do
		local idBoxPadding = Instance.new("UIPadding") do
			idBoxPadding.PaddingLeft=UDim.new(0,8)
			idBoxPadding.PaddingRight=UDim.new(0,8)
			idBoxPadding.Parent=idBox
		end
	end
end
local saveButton = Instance.new("TextButton") do
	table.insert(buttons,saveButton)
	saveButton.Text="Save"
	saveButton.Position=UDim2.new(1,-70,0,0)
	saveButton.Size=UDim2.fromOffset(70,28)
	saveButton.BorderSizePixel=0
	saveButton.FontFace=FONT_MEDIUM
	saveButton.TextSize=13
	saveButton.AutoButtonColor=true
	saveButton.Parent=idRow
end
do
	local saveButtonCorner = Instance.new("UICorner") do
		saveButtonCorner.CornerRadius=UDim.new(0,4)
		saveButtonCorner.Parent=saveButton
	end
end
local tintRow = Instance.new("Frame") do
	tintRow.Size=UDim2.new(1,0,0,28)
	tintRow.BackgroundTransparency=1
	tintRow.LayoutOrder=5
	tintRow.BorderSizePixel=0
	tintRow.Parent=formHeader
end
local tintButton = Instance.new("TextButton") do
	table.insert(buttons,tintButton)
	tintButton.BackgroundTransparency=1
	tintButton.Size=UDim2.fromOffset(86,28)
	tintButton.BorderSizePixel=0
	tintButton.FontFace=FONT_MEDIUM
	tintButton.TextSize=13
	tintButton.Text=""
	tintButton.AutoButtonColor=true
	tintButton.Parent=tintRow
end
do
	local tintButtonCorner = Instance.new("UICorner") do
		tintButtonCorner.CornerRadius=UDim.new(0,4)
		tintButtonCorner.Parent=tintButton
	end
end
local checkBox = Instance.new("Frame") do
	checkBox.Position=UDim2.fromOffset(0,6)
	checkBox.Size=UDim2.fromOffset(16,16)
	checkBox.BorderSizePixel=0
	checkBox.Parent=tintButton
end
do
	local checkCorner = Instance.new("UICorner") do
		checkCorner.CornerRadius=UDim.new(0,3)
		checkCorner.Parent=checkBox
	end
end
local checkStroke = Instance.new("UIStroke") do
	checkStroke.Color=InputBorder
	checkStroke.Thickness=1
	checkStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	checkStroke.Parent=checkBox
end
local checkMark = Instance.new("Frame") do
	checkMark.Position=UDim2.fromOffset(4,4)
	checkMark.Size=UDim2.fromOffset(8,8)
	checkMark.Visible=false
	checkMark.BorderSizePixel=0
	checkMark.Parent=checkBox
end
do
	local checkMarkCorner = Instance.new("UICorner") do
		checkMarkCorner.CornerRadius=UDim.new(0,2)
		checkMarkCorner.Parent=checkMark
	end
end
local tintLabel = Instance.new("TextLabel") do
	table.insert(labels,tintLabel)
	tintLabel.Text="Folder tint"
	tintLabel.Position=UDim2.fromOffset(22,0)
	tintLabel.Size=UDim2.new(1,-22,1,0)
	tintLabel.BackgroundTransparency=1
	tintLabel.TextXAlignment=Enum.TextXAlignment.Left
	tintLabel.BorderSizePixel=0
	tintLabel.FontFace=FONT
	tintLabel.TextSize=13
	tintLabel.Parent=tintButton
end
local swatch = Instance.new("TextButton") do
	table.insert(buttons,swatch)
	swatch.Text=""
	swatch.Position=UDim2.fromOffset(90,0)
	swatch.Size=UDim2.fromOffset(28,28)
	swatch.BorderSizePixel=0
	swatch.FontFace=FONT_MEDIUM
	swatch.TextSize=13
	swatch.AutoButtonColor=true
	swatch.Parent=tintRow
end
do
	local swatchCorner = Instance.new("UICorner") do
		swatchCorner.CornerRadius=UDim.new(0,4)
		swatchCorner.Parent=swatch
	end
end
table.remove(buttons)
local swatchStroke = Instance.new("UIStroke") do
	swatchStroke.Color=InputBorder
	swatchStroke.Thickness=1
	swatchStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	swatchStroke.Parent=swatch
end
local hexBox = Instance.new("TextBox") do
	table.insert(boxes,hexBox)
	hexBox.PlaceholderText="#RRGGBB or R, G, B"
	hexBox.Position=UDim2.fromOffset(124,0)
	hexBox.Size=UDim2.new(1,-124,0,28)
	hexBox.TextSize=14
	hexBox.TextXAlignment=Enum.TextXAlignment.Left
	hexBox.BorderSizePixel=0
	hexBox.FontFace=FONT
	hexBox.Text=""
	hexBox.ClearTextOnFocus=false
	hexBox.Parent=tintRow
end
do
	local hexBoxCorner = Instance.new("UICorner") do
		hexBoxCorner.CornerRadius=UDim.new(0,4)
		hexBoxCorner.Parent=hexBox
	end
end
do
	local hexBoxStroke = Instance.new("UIStroke") do
		hexBoxStroke.Color=InputBorder
		hexBoxStroke.Thickness=1
		hexBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		hexBoxStroke.Parent=hexBox
	end
	table.insert(inputStrokes,hexBoxStroke)
	Connect(hexBox.Focused,function() hexBoxStroke.Color=MainButtonColor end)
	Connect(hexBox.FocusLost,function() hexBoxStroke.Color=InputBorder end)
	do
		local hexBoxPadding = Instance.new("UIPadding") do
			hexBoxPadding.PaddingLeft=UDim.new(0,8)
			hexBoxPadding.PaddingRight=UDim.new(0,8)
			hexBoxPadding.Parent=hexBox
		end
	end
end
local palette = Instance.new("Frame") do
	palette.BackgroundTransparency=1
	palette.Size=UDim2.new(1,0,0,18)
	palette.LayoutOrder=6
	palette.BorderSizePixel=0
	palette.Parent=formHeader
end
do
	local color=Color3.fromRGB(229,72,77)
	local position=UDim2.fromOffset(0,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(247,107,21)
	local position=UDim2.fromOffset(23,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(255,197,61)
	local position=UDim2.fromOffset(46,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(70,167,88)
	local position=UDim2.fromOffset(69,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(18,165,148)
	local position=UDim2.fromOffset(92,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(0,144,255)
	local position=UDim2.fromOffset(115,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(62,99,221)
	local position=UDim2.fromOffset(138,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(142,78,198)
	local position=UDim2.fromOffset(161,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(214,64,159)
	local position=UDim2.fromOffset(184,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
do
	local color=Color3.fromRGB(139,141,152)
	local position=UDim2.fromOffset(207,0)

	--#include<ExplorerIcons.Palette>
	local dot = Instance.new("TextButton") do
		dot.Text=""
		dot.BorderSizePixel=0
		dot.Size=UDim2.fromOffset(18,18)
		dot.Position=position
		dot.BackgroundColor3=color
		dot.Parent=palette
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,9)
		corner.Parent=dot
	end
	dot.Activated:Connect(function()
		formTint=color
		tintEnabled=true
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end

	end)
	--\include

end
local hint = Instance.new("TextLabel") do
	table.insert(labels,hint)
	hint.Text="Decals and assets convert automatically. Use user:ID for a player."
	hint.Position=UDim2.new()
	hint.Size=UDim2.new(1,0,0,0)
	hint.BackgroundTransparency=1
	hint.TextXAlignment=Enum.TextXAlignment.Left
	hint.BorderSizePixel=0
	hint.FontFace=FONT
	hint.TextSize=13
	hint.Parent=formHeader
end
hint.TextSize=12
hint.TextWrapped=true
hint.AutomaticSize=Enum.AutomaticSize.Y
hint.LayoutOrder=7
local divider = Instance.new("Frame") do
	divider.Size=UDim2.new(1,0,0,1)
	divider.LayoutOrder=8
	divider.BorderSizePixel=0
	divider.Parent=formHeader
end
local searchRow = Instance.new("Frame") do
	searchRow.Size=UDim2.new(1,0,0,28)
	searchRow.BackgroundTransparency=1
	searchRow.LayoutOrder=9
	searchRow.BorderSizePixel=0
	searchRow.Parent=formHeader
end
local searchBox = Instance.new("TextBox") do
	table.insert(boxes,searchBox)
	searchBox.PlaceholderText="Search name, ID, #hex"
	searchBox.Position=UDim2.new()
	searchBox.Size=UDim2.new(1,-106,0,28)
	searchBox.TextSize=14
	searchBox.TextXAlignment=Enum.TextXAlignment.Left
	searchBox.BorderSizePixel=0
	searchBox.FontFace=FONT
	searchBox.Text=""
	searchBox.ClearTextOnFocus=false
	searchBox.Parent=searchRow
end
do
	local searchBoxCorner = Instance.new("UICorner") do
		searchBoxCorner.CornerRadius=UDim.new(0,4)
		searchBoxCorner.Parent=searchBox
	end
end
do
	local searchBoxStroke = Instance.new("UIStroke") do
		searchBoxStroke.Color=InputBorder
		searchBoxStroke.Thickness=1
		searchBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		searchBoxStroke.Parent=searchBox
	end
	table.insert(inputStrokes,searchBoxStroke)
	Connect(searchBox.Focused,function() searchBoxStroke.Color=MainButtonColor end)
	Connect(searchBox.FocusLost,function() searchBoxStroke.Color=InputBorder end)
	do
		local searchBoxPadding = Instance.new("UIPadding") do
			searchBoxPadding.PaddingLeft=UDim.new(0,8)
			searchBoxPadding.PaddingRight=UDim.new(0,8)
			searchBoxPadding.Parent=searchBox
		end
	end
end
local transferButton = Instance.new("TextButton") do
	table.insert(buttons,transferButton)
	transferButton.Text="Import / Export"
	transferButton.Position=UDim2.new(1,-100,0,0)
	transferButton.Size=UDim2.fromOffset(100,28)
	transferButton.BorderSizePixel=0
	transferButton.FontFace=FONT_MEDIUM
	transferButton.TextSize=13
	transferButton.AutoButtonColor=true
	transferButton.Parent=searchRow
end
do
	local transferButtonCorner = Instance.new("UICorner") do
		transferButtonCorner.CornerRadius=UDim.new(0,4)
		transferButtonCorner.Parent=transferButton
	end
end
transferButton.TextSize=12
local filterRow = Instance.new("Frame") do
	filterRow.Size=UDim2.new(1,0,0,24)
	filterRow.BackgroundTransparency=1
	filterRow.LayoutOrder=10
	filterRow.BorderSizePixel=0
	filterRow.Parent=formHeader
end
local filterCaption = Instance.new("TextLabel") do
	table.insert(labels,filterCaption)
	filterCaption.Text="Apply to"
	filterCaption.Position=UDim2.new()
	filterCaption.Size=UDim2.fromOffset(52,24)
	filterCaption.BackgroundTransparency=1
	filterCaption.TextXAlignment=Enum.TextXAlignment.Left
	filterCaption.BorderSizePixel=0
	filterCaption.FontFace=FONT
	filterCaption.TextSize=13
	filterCaption.Parent=filterRow
end
filterCaption.TextSize=12
local segment = Instance.new("Frame") do
	segment.Size=UDim2.new(1,-52,1,0)
	segment.Position=UDim2.fromOffset(52,0)
	segment.BackgroundTransparency=1
	segment.BorderSizePixel=0
	segment.Parent=filterRow
end
local status = Instance.new("TextLabel") do
	table.insert(labels,status)
	status.Text="Select a folder or model in the Explorer, then click a preset."
	status.Position=UDim2.new()
	status.Size=UDim2.new(1,0,0,30)
	status.BackgroundTransparency=1
	status.TextXAlignment=Enum.TextXAlignment.Left
	status.BorderSizePixel=0
	status.FontFace=FONT
	status.TextSize=13
	status.Parent=formHeader
end
status.TextSize=12
status.TextWrapped=true
status.LayoutOrder=11

local filterButtons:{TextButton}={}
for index,text in FILTERS do
	local button = Instance.new("TextButton") do
		button.FontFace=FONT_MEDIUM
		button.TextSize=12
		button.Text=FILTER_LABELS[index]
		button.BorderSizePixel=0
		button.Size=UDim2.new(1/3,-8/3,1,0)
		button.Position=UDim2.new((index-1)/3,(index-1)*4/3,0,0)
		button.Parent=segment
	end
	local corner = Instance.new("UICorner") do
		corner.CornerRadius=UDim.new(0,4)
		corner.Parent=button
	end
	table.insert(buttons,button)
	table.insert(filterButtons,button)
	Connect(button.Activated,function()
		filterMode=index

		--#include<ExplorerIcons.FilterTheme>
		for index,button in filterButtons do
			local selected=index==filterMode
			button.BackgroundColor3=if selected then MainButtonColor else ButtonColor
			button.TextColor3=if selected then MainButtonText else ButtonText
		end
		--\include

		Save()
	end)
end
local listArea = Instance.new("Frame") do
	listArea.BackgroundTransparency=1
	listArea.BorderSizePixel=0
	listArea.Parent=main
end
local scroller = Instance.new("ScrollingFrame") do
	scroller.Size=UDim2.fromScale(1,1)
	scroller.BackgroundTransparency=1
	scroller.CanvasSize=UDim2.new()
	scroller.AutomaticCanvasSize=Enum.AutomaticSize.Y
	scroller.ScrollBarThickness=6
	scroller.ScrollingDirection=Enum.ScrollingDirection.Y
	scroller.ClipsDescendants=true
	scroller.VerticalScrollBarInset=Enum.ScrollBarInset.ScrollBar
	scroller.BorderSizePixel=0
	scroller.Parent=listArea
end
do
	local gridPadding = Instance.new("UIPadding") do
		gridPadding.PaddingTop=UDim.new(0,2)
		gridPadding.PaddingBottom=UDim.new(0,2)
		gridPadding.PaddingLeft=UDim.new(0,2)
		gridPadding.PaddingRight=UDim.new(0,4)
		gridPadding.Parent=scroller
	end
end
local grid = Instance.new("UIGridLayout") do
	grid.CellSize=UDim2.fromOffset(92,124)
	grid.CellPadding=UDim2.fromOffset(6,6)
	grid.SortOrder=Enum.SortOrder.LayoutOrder
	grid.Parent=scroller
end
local emptyLabel = Instance.new("TextLabel") do
	table.insert(labels,emptyLabel)
	emptyLabel.Text="No saved presets yet.\nAdd an image ID and/or a folder tint above, then press Save."
	emptyLabel.Position=UDim2.fromOffset(0,24)
	emptyLabel.Size=UDim2.new(1,0,0,48)
	emptyLabel.BackgroundTransparency=1
	emptyLabel.TextXAlignment=Enum.TextXAlignment.Left
	emptyLabel.BorderSizePixel=0
	emptyLabel.FontFace=FONT
	emptyLabel.TextSize=13
	emptyLabel.Parent=listArea
end
emptyLabel.TextWrapped=true
emptyLabel.TextXAlignment=Enum.TextXAlignment.Center
local footer = Instance.new("Frame") do
	footer.BackgroundTransparency=1
	footer.AnchorPoint=Vector2.new(0,1)
	footer.Position=UDim2.fromScale(0,1)
	footer.Size=UDim2.new(1,0,0,28)
	footer.BorderSizePixel=0
	footer.Parent=main
end
local countLabel = Instance.new("TextLabel") do
	table.insert(labels,countLabel)
	countLabel.Text="0 saved presets"
	countLabel.Position=UDim2.new()
	countLabel.Size=UDim2.new(1,-150,1,0)
	countLabel.BackgroundTransparency=1
	countLabel.TextXAlignment=Enum.TextXAlignment.Left
	countLabel.BorderSizePixel=0
	countLabel.FontFace=FONT
	countLabel.TextSize=13
	countLabel.Parent=footer
end
countLabel.TextSize=12
local clearButton = Instance.new("TextButton") do
	table.insert(buttons,clearButton)
	clearButton.Text="Clear icon & tint"
	clearButton.Position=UDim2.new(1,-142,0,0)
	clearButton.Size=UDim2.fromOffset(142,28)
	clearButton.BorderSizePixel=0
	clearButton.FontFace=FONT_MEDIUM
	clearButton.TextSize=13
	clearButton.AutoButtonColor=true
	clearButton.Parent=footer
end
do
	local clearButtonCorner = Instance.new("UICorner") do
		clearButtonCorner.CornerRadius=UDim.new(0,4)
		clearButtonCorner.Parent=clearButton
	end
end
local ImageWhite=preview.ImageColor3
local pickerTitle = Instance.new("TextLabel") do
	table.insert(labels,pickerTitle)
	pickerTitle.Text="Folder tint"
	pickerTitle.Position=UDim2.fromOffset(8,8)
	pickerTitle.Size=UDim2.new(1,-16,0,24)
	pickerTitle.BackgroundTransparency=1
	pickerTitle.TextXAlignment=Enum.TextXAlignment.Left
	pickerTitle.BorderSizePixel=0
	pickerTitle.FontFace=FONT
	pickerTitle.TextSize=13
	pickerTitle.Parent=picker
end
pickerTitle.FontFace=FONT_BOLD
local sv = Instance.new("TextButton") do
	table.insert(buttons,sv)
	sv.Text=""
	sv.Position=UDim2.fromOffset(12,40)
	sv.Size=UDim2.new(1,-24,0,190)
	sv.BackgroundColor3=Color3.new(1,1,1)
	sv.ClipsDescendants=true
	sv.BorderSizePixel=0
	sv.FontFace=FONT_MEDIUM
	sv.TextSize=13
	sv.AutoButtonColor=true
	sv.Parent=picker
end
do
	local svCorner = Instance.new("UICorner") do
		svCorner.CornerRadius=UDim.new(0,4)
		svCorner.Parent=sv
	end
end
table.remove(buttons)
local svGradient = Instance.new("UIGradient") do
	svGradient.Parent=sv
end
local shade = Instance.new("Frame") do
	shade.Size=UDim2.fromScale(1,1)
	shade.BackgroundColor3=Color3.new()
	shade.Active=false
	shade.BorderSizePixel=0
	shade.Parent=sv
end
do
	local shadeCorner = Instance.new("UICorner") do
		shadeCorner.CornerRadius=UDim.new(0,4)
		shadeCorner.Parent=shade
	end
end
local shadeGradient = Instance.new("UIGradient") do
	shadeGradient.Rotation=90
	shadeGradient.Transparency=NumberSequence.new(1,0)
	shadeGradient.Parent=shade
end
local svCursor = Instance.new("Frame") do
	svCursor.Size=UDim2.fromOffset(8,8)
	svCursor.AnchorPoint=Vector2.new(0.5,0.5)
	svCursor.BackgroundColor3=BrightText
	svCursor.ZIndex=3
	svCursor.BorderSizePixel=0
	svCursor.Parent=sv
end
do
	local svCursorCorner = Instance.new("UICorner") do
		svCursorCorner.CornerRadius=UDim.new(0,4)
		svCursorCorner.Parent=svCursor
	end
end
local cursorStroke = Instance.new("UIStroke") do
	cursorStroke.Color=BorderColor
	cursorStroke.Thickness=1
	cursorStroke.Parent=svCursor
end
local hue = Instance.new("TextButton") do
	table.insert(buttons,hue)
	hue.Text=""
	hue.Position=UDim2.fromOffset(12,242)
	hue.Size=UDim2.new(1,-24,0,20)
	hue.BackgroundColor3=Color3.new(1,1,1)
	hue.ClipsDescendants=true
	hue.BorderSizePixel=0
	hue.FontFace=FONT_MEDIUM
	hue.TextSize=13
	hue.AutoButtonColor=true
	hue.Parent=picker
end
do
	local hueCorner = Instance.new("UICorner") do
		hueCorner.CornerRadius=UDim.new(0,4)
		hueCorner.Parent=hue
	end
end
table.remove(buttons)
local hueGradient = Instance.new("UIGradient") do
	hueGradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHSV(0,1,1)),ColorSequenceKeypoint.new(1/6,Color3.fromHSV(1/6,1,1)),ColorSequenceKeypoint.new(2/6,Color3.fromHSV(2/6,1,1)),ColorSequenceKeypoint.new(3/6,Color3.fromHSV(3/6,1,1)),ColorSequenceKeypoint.new(4/6,Color3.fromHSV(4/6,1,1)),ColorSequenceKeypoint.new(5/6,Color3.fromHSV(5/6,1,1)),ColorSequenceKeypoint.new(1,Color3.fromHSV(1,1,1))})
	hueGradient.Parent=hue
end
local hueCursor = Instance.new("Frame") do
	hueCursor.Size=UDim2.new(0,3,1,0)
	hueCursor.AnchorPoint=Vector2.new(0.5,0.5)
	hueCursor.BackgroundColor3=BrightText
	hueCursor.ZIndex=2
	hueCursor.BorderSizePixel=0
	hueCursor.Parent=hue
end
local oldSwatch = Instance.new("TextButton") do
	table.insert(buttons,oldSwatch)
	oldSwatch.Text="Original"
	oldSwatch.Position=UDim2.fromOffset(12,276)
	oldSwatch.Size=UDim2.new(0.5,-18,0,32)
	oldSwatch.BorderSizePixel=0
	oldSwatch.FontFace=FONT_MEDIUM
	oldSwatch.TextSize=13
	oldSwatch.AutoButtonColor=true
	oldSwatch.Parent=picker
end
do
	local oldSwatchCorner = Instance.new("UICorner") do
		oldSwatchCorner.CornerRadius=UDim.new(0,4)
		oldSwatchCorner.Parent=oldSwatch
	end
end
table.remove(buttons)
local newSwatch = Instance.new("Frame") do
	newSwatch.Position=UDim2.new(0.5,6,0,276)
	newSwatch.Size=UDim2.new(0.5,-18,0,32)
	newSwatch.BorderSizePixel=0
	newSwatch.Parent=picker
end
do
	local newSwatchCorner = Instance.new("UICorner") do
		newSwatchCorner.CornerRadius=UDim.new(0,4)
		newSwatchCorner.Parent=newSwatch
	end
end
local pickerHex = Instance.new("TextBox") do
	table.insert(boxes,pickerHex)
	pickerHex.PlaceholderText="#RRGGBB"
	pickerHex.Position=UDim2.fromOffset(12,320)
	pickerHex.Size=UDim2.new(1,-24,0,28)
	pickerHex.TextSize=14
	pickerHex.TextXAlignment=Enum.TextXAlignment.Left
	pickerHex.BorderSizePixel=0
	pickerHex.FontFace=FONT
	pickerHex.Text=""
	pickerHex.ClearTextOnFocus=false
	pickerHex.Parent=picker
end
do
	local pickerHexCorner = Instance.new("UICorner") do
		pickerHexCorner.CornerRadius=UDim.new(0,4)
		pickerHexCorner.Parent=pickerHex
	end
end
do
	local pickerHexStroke = Instance.new("UIStroke") do
		pickerHexStroke.Color=InputBorder
		pickerHexStroke.Thickness=1
		pickerHexStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		pickerHexStroke.Parent=pickerHex
	end
	table.insert(inputStrokes,pickerHexStroke)
	Connect(pickerHex.Focused,function() pickerHexStroke.Color=MainButtonColor end)
	Connect(pickerHex.FocusLost,function() pickerHexStroke.Color=InputBorder end)
	do
		local pickerHexPadding = Instance.new("UIPadding") do
			pickerHexPadding.PaddingLeft=UDim.new(0,8)
			pickerHexPadding.PaddingRight=UDim.new(0,8)
			pickerHexPadding.Parent=pickerHex
		end
	end
end
local redBox = Instance.new("TextBox") do
	table.insert(boxes,redBox)
	redBox.PlaceholderText="R"
	redBox.Position=UDim2.fromOffset(12,360)
	redBox.Size=UDim2.new(1/3,-16,0,28)
	redBox.TextSize=14
	redBox.TextXAlignment=Enum.TextXAlignment.Left
	redBox.BorderSizePixel=0
	redBox.FontFace=FONT
	redBox.Text=""
	redBox.ClearTextOnFocus=false
	redBox.Parent=picker
end
do
	local redBoxCorner = Instance.new("UICorner") do
		redBoxCorner.CornerRadius=UDim.new(0,4)
		redBoxCorner.Parent=redBox
	end
end
do
	local redBoxStroke = Instance.new("UIStroke") do
		redBoxStroke.Color=InputBorder
		redBoxStroke.Thickness=1
		redBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		redBoxStroke.Parent=redBox
	end
	table.insert(inputStrokes,redBoxStroke)
	Connect(redBox.Focused,function() redBoxStroke.Color=MainButtonColor end)
	Connect(redBox.FocusLost,function() redBoxStroke.Color=InputBorder end)
	do
		local redBoxPadding = Instance.new("UIPadding") do
			redBoxPadding.PaddingLeft=UDim.new(0,8)
			redBoxPadding.PaddingRight=UDim.new(0,8)
			redBoxPadding.Parent=redBox
		end
	end
end
local greenBox = Instance.new("TextBox") do
	table.insert(boxes,greenBox)
	greenBox.PlaceholderText="G"
	greenBox.Position=UDim2.new(1/3,4,0,360)
	greenBox.Size=UDim2.new(1/3,-16,0,28)
	greenBox.TextSize=14
	greenBox.TextXAlignment=Enum.TextXAlignment.Left
	greenBox.BorderSizePixel=0
	greenBox.FontFace=FONT
	greenBox.Text=""
	greenBox.ClearTextOnFocus=false
	greenBox.Parent=picker
end
do
	local greenBoxCorner = Instance.new("UICorner") do
		greenBoxCorner.CornerRadius=UDim.new(0,4)
		greenBoxCorner.Parent=greenBox
	end
end
do
	local greenBoxStroke = Instance.new("UIStroke") do
		greenBoxStroke.Color=InputBorder
		greenBoxStroke.Thickness=1
		greenBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		greenBoxStroke.Parent=greenBox
	end
	table.insert(inputStrokes,greenBoxStroke)
	Connect(greenBox.Focused,function() greenBoxStroke.Color=MainButtonColor end)
	Connect(greenBox.FocusLost,function() greenBoxStroke.Color=InputBorder end)
	do
		local greenBoxPadding = Instance.new("UIPadding") do
			greenBoxPadding.PaddingLeft=UDim.new(0,8)
			greenBoxPadding.PaddingRight=UDim.new(0,8)
			greenBoxPadding.Parent=greenBox
		end
	end
end
local blueBox = Instance.new("TextBox") do
	table.insert(boxes,blueBox)
	blueBox.PlaceholderText="B"
	blueBox.Position=UDim2.new(2/3,-4,0,360)
	blueBox.Size=UDim2.new(1/3,-16,0,28)
	blueBox.TextSize=14
	blueBox.TextXAlignment=Enum.TextXAlignment.Left
	blueBox.BorderSizePixel=0
	blueBox.FontFace=FONT
	blueBox.Text=""
	blueBox.ClearTextOnFocus=false
	blueBox.Parent=picker
end
do
	local blueBoxCorner = Instance.new("UICorner") do
		blueBoxCorner.CornerRadius=UDim.new(0,4)
		blueBoxCorner.Parent=blueBox
	end
end
do
	local blueBoxStroke = Instance.new("UIStroke") do
		blueBoxStroke.Color=InputBorder
		blueBoxStroke.Thickness=1
		blueBoxStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		blueBoxStroke.Parent=blueBox
	end
	table.insert(inputStrokes,blueBoxStroke)
	Connect(blueBox.Focused,function() blueBoxStroke.Color=MainButtonColor end)
	Connect(blueBox.FocusLost,function() blueBoxStroke.Color=InputBorder end)
	do
		local blueBoxPadding = Instance.new("UIPadding") do
			blueBoxPadding.PaddingLeft=UDim.new(0,8)
			blueBoxPadding.PaddingRight=UDim.new(0,8)
			blueBoxPadding.Parent=blueBox
		end
	end
end
local pickerCancel = Instance.new("TextButton") do
	table.insert(buttons,pickerCancel)
	pickerCancel.Text="Cancel"
	pickerCancel.Position=UDim2.new(0,12,1,-40)
	pickerCancel.Size=UDim2.new(0.5,-18,0,28)
	pickerCancel.BorderSizePixel=0
	pickerCancel.FontFace=FONT_MEDIUM
	pickerCancel.TextSize=13
	pickerCancel.AutoButtonColor=true
	pickerCancel.Parent=picker
end
do
	local pickerCancelCorner = Instance.new("UICorner") do
		pickerCancelCorner.CornerRadius=UDim.new(0,4)
		pickerCancelCorner.Parent=pickerCancel
	end
end
local pickerUse = Instance.new("TextButton") do
	table.insert(buttons,pickerUse)
	pickerUse.Text="Use color"
	pickerUse.Position=UDim2.new(0.5,6,1,-40)
	pickerUse.Size=UDim2.new(0.5,-18,0,28)
	pickerUse.BorderSizePixel=0
	pickerUse.FontFace=FONT_MEDIUM
	pickerUse.TextSize=13
	pickerUse.AutoButtonColor=true
	pickerUse.Parent=picker
end
do
	local pickerUseCorner = Instance.new("UICorner") do
		pickerUseCorner.CornerRadius=UDim.new(0,4)
		pickerUseCorner.Parent=pickerUse
	end
end
local transferTitle = Instance.new("TextLabel") do
	table.insert(labels,transferTitle)
	transferTitle.Text="Import / Export"
	transferTitle.Position=UDim2.fromOffset(8,8)
	transferTitle.Size=UDim2.new(1,-96,0,24)
	transferTitle.BackgroundTransparency=1
	transferTitle.TextXAlignment=Enum.TextXAlignment.Left
	transferTitle.BorderSizePixel=0
	transferTitle.FontFace=FONT
	transferTitle.TextSize=13
	transferTitle.Parent=transfer
end
local backButton = Instance.new("TextButton") do
	table.insert(buttons,backButton)
	backButton.Text="Back"
	backButton.Position=UDim2.new(1,-80,0,8)
	backButton.Size=UDim2.fromOffset(72,24)
	backButton.BorderSizePixel=0
	backButton.FontFace=FONT_MEDIUM
	backButton.TextSize=13
	backButton.AutoButtonColor=true
	backButton.Parent=transfer
end
do
	local backButtonCorner = Instance.new("UICorner") do
		backButtonCorner.CornerRadius=UDim.new(0,4)
		backButtonCorner.Parent=backButton
	end
end
local transferHint = Instance.new("TextLabel") do
	table.insert(labels,transferHint)
	transferHint.Text="Export opens a script document. To import, choose Merge or Replace, then Paste or Import file."
	transferHint.Position=UDim2.fromOffset(8,40)
	transferHint.Size=UDim2.new(1,-16,0,44)
	transferHint.BackgroundTransparency=1
	transferHint.TextXAlignment=Enum.TextXAlignment.Left
	transferHint.BorderSizePixel=0
	transferHint.FontFace=FONT
	transferHint.TextSize=13
	transferHint.Parent=transfer
end
transferHint.TextWrapped=true
local allExportButton = Instance.new("TextButton") do
	table.insert(buttons,allExportButton)
	allExportButton.Text="All presets"
	allExportButton.Position=UDim2.fromOffset(8,86)
	allExportButton.Size=UDim2.new(0.5,-12,0,26)
	allExportButton.BorderSizePixel=0
	allExportButton.FontFace=FONT_MEDIUM
	allExportButton.TextSize=13
	allExportButton.AutoButtonColor=true
	allExportButton.Parent=transfer
end
do
	local allExportButtonCorner = Instance.new("UICorner") do
		allExportButtonCorner.CornerRadius=UDim.new(0,4)
		allExportButtonCorner.Parent=allExportButton
	end
end
local chooseExportButton = Instance.new("TextButton") do
	table.insert(buttons,chooseExportButton)
	chooseExportButton.Text="Choose presets"
	chooseExportButton.Position=UDim2.new(0.5,4,0,86)
	chooseExportButton.Size=UDim2.new(0.5,-12,0,26)
	chooseExportButton.BorderSizePixel=0
	chooseExportButton.FontFace=FONT_MEDIUM
	chooseExportButton.TextSize=13
	chooseExportButton.AutoButtonColor=true
	chooseExportButton.Parent=transfer
end
do
	local chooseExportButtonCorner = Instance.new("UICorner") do
		chooseExportButtonCorner.CornerRadius=UDim.new(0,4)
		chooseExportButtonCorner.Parent=chooseExportButton
	end
end
local exportList = Instance.new("ScrollingFrame") do
	exportList.Position=UDim2.fromOffset(8,118)
	exportList.Size=UDim2.new(1,-16,0,112)
	exportList.BackgroundTransparency=1
	exportList.CanvasSize=UDim2.new()
	exportList.AutomaticCanvasSize=Enum.AutomaticSize.Y
	exportList.ScrollBarThickness=6
	exportList.Visible=false
	exportList.ScrollingDirection=Enum.ScrollingDirection.Y
	exportList.BorderSizePixel=0
	exportList.Parent=transfer
end
local exportListLayout = Instance.new("UIListLayout") do
	exportListLayout.SortOrder=Enum.SortOrder.LayoutOrder
	exportListLayout.Padding=UDim.new(0,4)
	exportListLayout.Parent=exportList
end
local transferStatus = Instance.new("TextLabel") do
	table.insert(labels,transferStatus)
	transferStatus.Text=""
	transferStatus.Position=UDim2.new(0,8,1,-154)
	transferStatus.Size=UDim2.new(1,-16,0,40)
	transferStatus.BackgroundTransparency=1
	transferStatus.TextXAlignment=Enum.TextXAlignment.Left
	transferStatus.BorderSizePixel=0
	transferStatus.FontFace=FONT
	transferStatus.TextSize=13
	transferStatus.Parent=transfer
end
transferStatus.TextWrapped=true
local binaryButton = Instance.new("TextButton") do
	table.insert(buttons,binaryButton)
	binaryButton.Text="Export binary"
	binaryButton.Position=UDim2.new(0,8,1,-108)
	binaryButton.Size=UDim2.new(0.5,-12,0,28)
	binaryButton.BorderSizePixel=0
	binaryButton.FontFace=FONT_MEDIUM
	binaryButton.TextSize=13
	binaryButton.AutoButtonColor=true
	binaryButton.Parent=transfer
end
do
	local binaryButtonCorner = Instance.new("UICorner") do
		binaryButtonCorner.CornerRadius=UDim.new(0,4)
		binaryButtonCorner.Parent=binaryButton
	end
end
local jsonButton = Instance.new("TextButton") do
	table.insert(buttons,jsonButton)
	jsonButton.Text="Export JSON"
	jsonButton.Position=UDim2.new(0.5,4,1,-108)
	jsonButton.Size=UDim2.new(0.5,-12,0,28)
	jsonButton.BorderSizePixel=0
	jsonButton.FontFace=FONT_MEDIUM
	jsonButton.TextSize=13
	jsonButton.AutoButtonColor=true
	jsonButton.Parent=transfer
end
do
	local jsonButtonCorner = Instance.new("UICorner") do
		jsonButtonCorner.CornerRadius=UDim.new(0,4)
		jsonButtonCorner.Parent=jsonButton
	end
end
local loadButton = Instance.new("TextButton") do
	table.insert(buttons,loadButton)
	loadButton.Text="Import file"
	loadButton.Position=UDim2.new(0,8,1,-74)
	loadButton.Size=UDim2.new(0.5,-12,0,28)
	loadButton.BorderSizePixel=0
	loadButton.FontFace=FONT_MEDIUM
	loadButton.TextSize=13
	loadButton.AutoButtonColor=true
	loadButton.Parent=transfer
end
do
	local loadButtonCorner = Instance.new("UICorner") do
		loadButtonCorner.CornerRadius=UDim.new(0,4)
		loadButtonCorner.Parent=loadButton
	end
end
local pasteButton = Instance.new("TextButton") do
	table.insert(buttons,pasteButton)
	pasteButton.Text="Paste into script"
	pasteButton.Position=UDim2.new(0.5,4,1,-74)
	pasteButton.Size=UDim2.new(0.5,-12,0,28)
	pasteButton.BorderSizePixel=0
	pasteButton.FontFace=FONT_MEDIUM
	pasteButton.TextSize=13
	pasteButton.AutoButtonColor=true
	pasteButton.Parent=transfer
end
do
	local pasteButtonCorner = Instance.new("UICorner") do
		pasteButtonCorner.CornerRadius=UDim.new(0,4)
		pasteButtonCorner.Parent=pasteButton
	end
end
local mergeButton = Instance.new("TextButton") do
	table.insert(buttons,mergeButton)
	mergeButton.Text="Merge"
	mergeButton.Position=UDim2.new(0,8,1,-40)
	mergeButton.Size=UDim2.new(0.5,-12,0,28)
	mergeButton.BorderSizePixel=0
	mergeButton.FontFace=FONT_MEDIUM
	mergeButton.TextSize=13
	mergeButton.AutoButtonColor=true
	mergeButton.Parent=transfer
end
do
	local mergeButtonCorner = Instance.new("UICorner") do
		mergeButtonCorner.CornerRadius=UDim.new(0,4)
		mergeButtonCorner.Parent=mergeButton
	end
end
local replaceButton = Instance.new("TextButton") do
	table.insert(buttons,replaceButton)
	replaceButton.Text="Replace all"
	replaceButton.Position=UDim2.new(0.5,4,1,-40)
	replaceButton.Size=UDim2.new(0.5,-12,0,28)
	replaceButton.BorderSizePixel=0
	replaceButton.FontFace=FONT_MEDIUM
	replaceButton.TextSize=13
	replaceButton.AutoButtonColor=true
	replaceButton.Parent=transfer
end
do
	local replaceButtonCorner = Instance.new("UICorner") do
		replaceButtonCorner.CornerRadius=UDim.new(0,4)
		replaceButtonCorner.Parent=replaceButton
	end
end

local LayoutMain=function()
	local top=formHeader.AbsoluteSize.Y+8
	listArea.Position=UDim2.fromOffset(0,top)
	listArea.Size=UDim2.new(1,0,0,math.max(0,main.AbsoluteSize.Y-top-36))
end
local LayoutViewport=function()
	local window=root.AbsoluteWindowSize
	local width=math.max(340,window.X)
	local height=math.max(480,window.Y)
	content.Size=UDim2.fromOffset(width,height)
	root.CanvasSize=UDim2.fromOffset(width,height)
end
Connect(GetPropertyChangedSignal(root,"AbsoluteWindowSize"),LayoutViewport)
Connect(GetPropertyChangedSignal(formHeader,"AbsoluteSize"),LayoutMain)
Connect(GetPropertyChangedSignal(main,"AbsoluteSize"),LayoutMain)
LayoutViewport()
LayoutMain()
local RefreshImages=function()
	if not alive or not widget.Enabled then return end
	if main.Visible then
		local top=scroller.AbsolutePosition.Y-124
		local bottom=top+scroller.AbsoluteWindowSize.Y+248
		for index,tile in tiles do
			local target=tileImages[index]
			local source=searchImages[index]
			if source~="" and tile.Visible and target.Image=="" and not tileLoading[index] and tile.AbsolutePosition.Y+124>=top and tile.AbsolutePosition.Y<=bottom then
				tileLoading[index]=true
				task.defer(function()
					local imageURI=source
					local thumbnailId:string?=nil

					--#include<ExplorerIcons.ImageFallback>
					local usedThumbnail=false
					local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
					if imageId then
						local failed=false
						local assets:{any}={imageURI}
						local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
							if status~=Enum.AssetFetchStatus.Success then failed=true end
						end)
						if not loaded or failed then
							imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
							usedThumbnail=true
						end
					end
					--\include

					if not alive or tileImages[index]~=target then return end
					tileLoading[index]=false
					target.Image=imageURI
					tileMiniImages[index].Image=imageURI
				end)
			end
		end
	elseif transfer.Visible and not exportAll then
		local top=exportList.AbsolutePosition.Y-26
		local bottom=top+exportList.AbsoluteWindowSize.Y+52
		for index,row in exportRows do
			local target=exportPreviews[index]
			local source=searchImages[index]
			if source~="" and target.Image=="" and not exportLoading[index] and row.AbsolutePosition.Y+26>=top and row.AbsolutePosition.Y<=bottom then
				exportLoading[index]=true
				task.defer(function()
					local imageURI=source
					local thumbnailId:string?=nil

					--#include<ExplorerIcons.ImageFallback>
					local usedThumbnail=false
					local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
					if imageId then
						local failed=false
						local assets:{any}={imageURI}
						local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
							if status~=Enum.AssetFetchStatus.Success then failed=true end
						end)
						if not loaded or failed then
							imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
							usedThumbnail=true
						end
					end
					--\include

					if not alive or exportPreviews[index]~=target then return end
					exportLoading[index]=false
					target.Image=imageURI
				end)
			end
		end
	end
end

local Refresh:()->()
Refresh=function()
	for _,row in exportRows do Destroy(row) end
	table.clear(exportRows)
	table.clear(exportChecks)
	table.clear(exportNames)
	table.clear(exportPreviews)
	table.clear(exportLoading)
	table.clear(exportBadges)
	table.clear(exportSelected)
	exportAll=true
	table.clear(offsets)
	table.clear(identities)
	table.clear(order)
	local data=library
	local offset=8
	for record=1,buffer.readu32(data,4) do

		--#include<ExplorerIcons.Read>
		local packed=buffer.readu8(data,offset)
		local nameLength=bit32.band(packed,127)
		local imageLength=buffer.readu8(data,offset+1)
		local hasTint=packed>=128
		local name=buffer.readstring(data,offset+2,nameLength)
		local image=buffer.readstring(data,offset+2+nameLength,imageLength)
		local tintOffset=offset+2+nameLength+imageLength
		local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
		local recordEnd=tintOffset+(if hasTint then 3 else 0)
		--\include


		--#include<ExplorerIcons.Identity>
		local identity=image.."|"..(if tint then ToHex(tint) else "")
		--\include

		table.insert(offsets,offset)
		table.insert(identities,identity)
		local hex=if tint then ToHex(tint) else ""
		if tiles[record] and tileNames[record].Text==name and searchImages[record]==image and searchTints[record]==hex then
			table.insert(order,record)
			offset=recordEnd
			continue
		end
		if tiles[record] then Destroy(tiles[record]) end
		searchNames[record]=string.lower(name)
		searchImages[record]=image
		searchTints[record]=hex
		table.insert(order,record)
		local tile = Instance.new("TextButton") do
			tile.Text=""
			tile.BorderSizePixel=0
			tile.Parent=scroller
		end
		local tileCorner = Instance.new("UICorner") do
			tileCorner.CornerRadius=UDim.new(0,6)
			tileCorner.Parent=tile
		end
		local tileStroke = Instance.new("UIStroke") do
			tileStroke.Color=ButtonBorder
			tileStroke.Thickness=1
			tileStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			tileStroke.Parent=tile
		end
		tileStrokes[record]=tileStroke
		tiles[record]=tile
		tileLoading[record]=false
		local holder = Instance.new("Frame") do
			holder.BorderSizePixel=0
			holder.BackgroundColor3=MainBackground
			holder.AnchorPoint=Vector2.new(0.5,0)
			holder.Position=UDim2.new(0.5,0,0,26)
			holder.Size=UDim2.new(1,-16,0,50)
			holder.Parent=tile
		end
		tileHolders[record]=holder
		local holderCorner = Instance.new("UICorner") do
			holderCorner.CornerRadius=UDim.new(0,4)
			holderCorner.Parent=holder
		end
		local preview = Instance.new("ImageLabel") do
			preview.BackgroundTransparency=1
			preview.Size=UDim2.fromOffset(36,36)
			preview.AnchorPoint=Vector2.new(0.5,0.5)
			preview.Position=UDim2.fromScale(0.5,0.5)
			preview.ScaleType=Enum.ScaleType.Fit
			preview.Image=""
			if image=="" then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=tint or Color3.new(1,1,1)
			end
			preview.Parent=holder
		end
		tileImages[record]=preview
		local mini = Instance.new("ImageLabel") do
			mini.BackgroundTransparency=1
			mini.Size=UDim2.fromOffset(16,16)
			mini.Position=UDim2.fromOffset(8,83)
			mini.ScaleType=Enum.ScaleType.Fit
			mini.Image=preview.Image
			mini.ImageColor3=preview.ImageColor3
			mini.ImageRectOffset=preview.ImageRectOffset
			mini.ImageRectSize=preview.ImageRectSize
			mini.Parent=tile
		end
		tileMiniImages[record]=mini
		local label = Instance.new("TextLabel") do
			label.FontFace=FONT
			label.TextSize=13
			label.Text=name
			label.TextTruncate=Enum.TextTruncate.AtEnd
			label.BackgroundTransparency=1
			label.Position=UDim2.fromOffset(28,82)
			label.Size=UDim2.new(1,-34,0,18)
			label.FontFace=FONT_MEDIUM
			label.TextXAlignment=Enum.TextXAlignment.Left
			label.Parent=tile
		end
		tileNames[record]=label
		local detail = Instance.new("TextLabel") do
			detail.FontFace=FONT
			detail.TextSize=11
			detail.Text=if tint then "#"..ToHex(tint) else image
			detail.TextTruncate=Enum.TextTruncate.AtEnd
			detail.BackgroundTransparency=1
			detail.Position=UDim2.fromOffset(if tint then 22 else 8,103)
			detail.Size=UDim2.new(1,if tint then -30 else -16,0,14)
			detail.TextXAlignment=Enum.TextXAlignment.Left
			detail.Parent=tile
		end
		tileDetails[record]=detail
		if tint then
			local chip = Instance.new("Frame") do
				chip.BorderSizePixel=0
				chip.BackgroundColor3=tint
				chip.Size=UDim2.fromOffset(10,10)
				chip.Position=UDim2.fromOffset(8,105)
				chip.Parent=tile
			end
			local chipCorner = Instance.new("UICorner") do
				chipCorner.CornerRadius=UDim.new(0,2)
				chipCorner.Parent=chip
			end
		end
		if tint and image~="" then
			local badge = Instance.new("Frame") do
				badge.BorderSizePixel=0
				badge.BackgroundColor3=tint
				badge.Size=UDim2.fromOffset(12,12)
				badge.AnchorPoint=Vector2.new(1,1)
				badge.Position=UDim2.new(1,-4,1,-4)
				badge.Parent=holder
			end
			local badgeCorner = Instance.new("UICorner") do
				badgeCorner.CornerRadius=UDim.new(0,6)
				badgeCorner.Parent=badge
			end
		end
		local edit = Instance.new("TextButton") do
			edit.Text="Edit"
			edit.FontFace=FONT
			edit.TextSize=11
			edit.BackgroundTransparency=1
			edit.Position=UDim2.fromOffset(4,4)
			edit.Size=UDim2.fromOffset(30,18)
			edit.Parent=tile
		end
		tileEdits[record]=edit
		local Edit=function()
			editing=record
			editBar.Visible=true
			title.Text="Edit preset"
			local data=library
			local offset=offsets[record]
			local packed=buffer.readu8(data,offset)
			local nameLength=bit32.band(packed,127)
			local imageLength=buffer.readu8(data,offset+1)
			local hasTint=packed>=128
			local name=buffer.readstring(data,offset+2,nameLength)
			local image=buffer.readstring(data,offset+2+nameLength,imageLength)
			local tintOffset=offset+2+nameLength+imageLength
			local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil

			nameBox.Text=name
			editBarLabel.Text=`Editing "{name}"`
			idBox.Text=image
			tintEnabled=hasTint
			if tint then formTint=tint end
			saveButton.Text="Update"
			swatch.BackgroundColor3=formTint
			hexBox.Text="#"..ToHex(formTint)
			checkMark.Visible=tintEnabled
			checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
			swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
			hexBox.TextTransparency=if tintEnabled then 0 else 0.5
			if idBox.Text=="" then if tintEnabled then
					preview.Image=folderIcon
					preview.ImageRectOffset=Vector2.zero
					preview.ImageRectSize=Vector2.zero
					preview.ImageColor3=formTint
				else preview.Image="" end
			end

			for index,stroke in tileStrokes do
				local selected=index==editing
				stroke.Thickness=if selected then 2 else 1
				stroke.Color=if selected then MainButtonColor else ButtonBorder
			end


		end
		Connect(edit.Activated,Edit)
		Connect(tile.MouseButton2Click,Edit)
		local remove = Instance.new("TextButton") do
			remove.Text="×"
			remove.FontFace=FONT
			remove.TextSize=11
			remove.BackgroundTransparency=1
			remove.BackgroundColor3=Color3_Red
			remove.AnchorPoint=Vector2.new(1,0)
			remove.Position=UDim2.new(1,-4,0,4)
			remove.Size=UDim2.fromOffset(20,18)
			remove.Parent=tile
		end
		local removeCorner = Instance.new("UICorner") do
			removeCorner.CornerRadius=UDim.new(0,4)
			removeCorner.Parent=remove
		end
		tileRemoves[record]=remove
		local armedUntil=0
		Connect(remove.Activated,function()
			if os.clock()>armedUntil then
				armedUntil=os.clock()+3
				remove.Text="Remove?"
				remove.BackgroundTransparency=0
				remove.TextColor3=MainButtonText
				remove.Size=UDim2.fromOffset(50,18)
				return
			end
			local start=offsets[record]
			local finish=offsets[record+1] or buffer.len(library)
			local output=buffer.create(buffer.len(library)-(finish-start))
			buffer.copy(output,0,library,0,start)
			buffer.copy(output,start,library,finish,buffer.len(library)-finish)
			buffer.writeu32(output,4,#offsets-1)
			library=output

			--#include<ExplorerIcons.ResetForm>
			editing=0
			editBar.Visible=false
			title.Text="Save a preset"
			nameBox.Text=""
			idBox.Text=""
			tintEnabled=false
			saveButton.Text="Save"
			swatch.BackgroundColor3=formTint
			hexBox.Text="#"..ToHex(formTint)
			checkMark.Visible=tintEnabled
			checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
			swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
			hexBox.TextTransparency=if tintEnabled then 0 else 0.5
			if idBox.Text=="" then if tintEnabled then
					preview.Image=folderIcon
					preview.ImageRectOffset=Vector2.zero
					preview.ImageRectSize=Vector2.zero
					preview.ImageColor3=formTint
				else preview.Image="" end
			end

			for index,stroke in tileStrokes do
				local selected=index==editing
				stroke.Thickness=if selected then 2 else 1
				stroke.Color=if selected then MainButtonColor else ButtonBorder
			end
			--\include

			Save()
			Refresh()
		end)
		Connect(tile.Activated,function()

			--#include<ExplorerIcons.Apply>
			local applyImage=""
			local applyTint:Color3?=nil
			if record>0 then
				local data=library
				local offset=offsets[record]
				local packed=buffer.readu8(data,offset)
				local nameLength=bit32.band(packed,127)
				local imageLength=buffer.readu8(data,offset+1)
				local hasTint=packed>=128
				local image=buffer.readstring(data,offset+2+nameLength,imageLength)
				local tintOffset=offset+2+nameLength+imageLength
				local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil

				applyImage=image
				applyTint=tint
			else
				applyImage=""
				applyTint=nil
			end
			local doImage=record==0 or applyImage~=""
			local doTint=record==0 or applyTint~=nil
			if applyImage~="" then
				local imageURI=applyImage
				local thumbnailId:string?=nil
				local usedThumbnail=false
				local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
				if imageId then
					local failed=false
					local assets:{any}={imageURI}
					local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
						if status~=Enum.AssetFetchStatus.Success then failed=true end
					end)
					if not loaded or failed then
						imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
						usedThumbnail=true
					end
				end

				if not alive then return end
				applyImage=imageURI
			end
			local content=if applyImage~="" then Content.fromUri(applyImage) else Content.none
			local recording=TryBeginRecording(ChangeHistoryService,"Explorer Icon Library")
			if not recording then status.Text="Could not start an undo recording."; return end
			local changed,failed=0,0
			for _,target in GetSelection(Selection) do
				if target.Parent==game then continue end
				local folder=IsA(target,"Folder")
				if (folder and filterMode~=2) or (IsA(target,"Model") and filterMode~=3) then
					local touched=false
					if doImage then
						local ok=pcall(function() (target::any).ExplorerIconContent=content end)
						if ok then touched=true else failed+=1 end
					end
					if doTint and folder then
						local ok=pcall(function() (target::any).IconTint=applyTint or Color3.new() end)
						if ok then touched=true else failed+=1 end
					end
					if touched then changed+=1 end
				end
			end
			FinishRecording(ChangeHistoryService,recording,if changed>0 then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
			status.Text=`Applied to {changed} objects; {failed} property writes failed.`
			--\include

		end)
		offset=recordEnd
	end
	for index=#tiles,#offsets+1,-1 do
		Destroy(tiles[index])
		tiles[index]=nil
		tileNames[index]=nil
		tileDetails[index]=nil
		tileEdits[index]=nil
		tileRemoves[index]=nil
		tileImages[index]=nil
		tileLoading[index]=nil
		tileMiniImages[index]=nil
		tileStrokes[index]=nil
		tileHolders[index]=nil
		searchNames[index]=nil
		searchImages[index]=nil
		searchTints[index]=nil
	end
	table.sort(identities)
	table.sort(order,function(a:number,b:number):boolean
		local an,bn=searchNames[a],searchNames[b]
		return if an==bn then a<b else an<bn
	end)
	for rank,index in order do tiles[index].LayoutOrder=rank end

	--#include<ExplorerIcons.Theme>
	root.BackgroundColor3=MainBackground
	for _,label in labels do label.TextColor3=MainText end
	for _,button in buttons do button.BackgroundColor3=ButtonColor; button.TextColor3=ButtonText end
	for index,box in boxes do
		box.BackgroundColor3=InputBackground
		box.TextColor3=MainText
		box.PlaceholderColor3=DimmedText
		inputStrokes[index].Color=if box:IsFocused() then MainButtonColor else InputBorder
	end
	saveButton.BackgroundColor3=MainButtonColor
	saveButton.TextColor3=MainButtonText
	editBar.BackgroundColor3=MainButtonColor
	editAccent.BackgroundColor3=MainButtonColor
	previewHolder.BackgroundColor3=InputBackground
	previewStroke.Color=InputBorder
	swatchStroke.Color=InputBorder
	checkBox.BackgroundColor3=InputBackground
	checkMark.BackgroundColor3=MainButtonColor
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	divider.BackgroundColor3=BorderColor
	hint.TextColor3=SubText
	status.TextColor3=SubText
	countLabel.TextColor3=DimmedText
	emptyLabel.TextColor3=DimmedText
	transferHint.TextColor3=SubText
	transferStatus.TextColor3=SubText
	scroller.ScrollBarImageColor3=ScrollBarColor
	exportList.ScrollBarImageColor3=ScrollBarColor
	root.ScrollBarImageColor3=ScrollBarColor
	svCursor.BackgroundColor3=BrightText
	cursorStroke.Color=BorderColor
	hueCursor.BackgroundColor3=BrightText
	oldSwatch.TextColor3=ButtonText
	binaryButton.BackgroundColor3=MainButtonColor
	binaryButton.TextColor3=MainButtonText
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText

	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	for index,row in exportRows do
		row.BackgroundColor3=if exportSelected[index] then SelectedButton else ButtonColor
		exportNames[index].TextColor3=if exportSelected[index] then SelectedText else ButtonText
	end
	for index,button in filterButtons do
		local selected=index==filterMode
		button.BackgroundColor3=if selected then MainButtonColor else ButtonColor
		button.TextColor3=if selected then MainButtonText else ButtonText
	end

	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end

	for index,tile in tiles do
		tile.BackgroundColor3=ButtonColor
		tileNames[index].TextColor3=MainText
		tileDetails[index].TextColor3=SubText
		tileEdits[index].TextColor3=DimmedText
		tileRemoves[index].TextColor3=if tileRemoves[index].BackgroundTransparency==0 then MainButtonText else DimmedText
		tileHolders[index].BackgroundColor3=MainBackground
	end
	--\include


	--#include<ExplorerIcons.Search>
	local query=string.lower(string.match(searchBox.Text,"^%s*(.-)%s*$") or "")
	local bare=string.gsub(query,"^#","")
	local shown=0
	for index,tile in tiles do
		local matches=query=="" or string.find(searchNames[index],query,1,true)~=nil
			or string.find(searchImages[index],bare,1,true)~=nil or string.find(searchTints[index],bare,1,true)~=nil
		tile.Visible=matches
		if matches then shown+=1 end
	end
	countLabel.Text=if query=="" then `{#tiles} saved presets` else `{shown} of {#tiles} shown`
	emptyLabel.Text=if #tiles==0 then "No saved presets yet.\nAdd an image ID and/or a folder tint above, then press Save." else `No presets match "{searchBox.Text}".`
	emptyLabel.Visible=shown==0
	--\include

	exportCount=#offsets

	--#include<ExplorerIcons.ExportLayout>
	exportList.Visible=not exportAll
	exportList.Size=UDim2.new(1,-16,1,-278)
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	--\include

	task.defer(RefreshImages)
end

local Submit=function()
	local imageText=string.match(idBox.Text,"^%s*(.-)%s*$") or ""
	local name=string.match(nameBox.Text,"^%s*(.-)%s*$") or ""
	local tint=if tintEnabled then Color3.fromHex(ToHex(formTint)) else nil
	local image=""
	if imageText~="" then
		if previewBusy or resolvedText~=imageText or resolvedImage=="" then
			status.Text="Wait for a valid image preview, then save."
			return
		end
		image=resolvedImage
	end
	if image=="" and not tint then status.Text="Add an image, a folder tint, or both."; return end
	if name=="" then
		name=if image~="" then "Icon "..image else "Tint #"..ToHex(tint::Color3)
		if #name>127 then name="Icon" end
	end
	if #name>127 or #image>255 then
		status.Text="Names are limited to 127 UTF-8 bytes; image URIs to 255 bytes."
		return
	end

	--#include<ExplorerIcons.Identity>
	local identity=image.."|"..(if tint then ToHex(tint) else "")
	--\include

	local first,last=1,#identities
	local found=false
	while first<=last do
		local middle=(first+last)//2
		local candidate=identities[middle]
		if candidate==identity then found=true; break end
		if candidate<identity then first=middle+1 else last=middle-1 end
	end

	if found then
		local same=false
		if editing>0 then
			local data=library
			local offset=offsets[editing]

			--#include<ExplorerIcons.Appearance>
			local packed=buffer.readu8(data,offset)
			local nameLength=bit32.band(packed,127)
			local imageLength=buffer.readu8(data,offset+1)
			local hasTint=packed>=128
			local image=buffer.readstring(data,offset+2+nameLength,imageLength)
			local tintOffset=offset+2+nameLength+imageLength
			local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
			--\include


			--#include<ExplorerIcons.Identity>
			local identity=image.."|"..(if tint then ToHex(tint) else "")
			--\include

			same=identities[first]==identity
		end
		if not same then status.Text="That image/tint combination is already saved."; return end
	end
	local start=if editing>0 then offsets[editing] else buffer.len(library)
	local finish=if editing>0 then offsets[editing+1] or buffer.len(library) else start
	local length=2+#name+#image+(if tint then 3 else 0)
	local output=buffer.create(buffer.len(library)-(finish-start)+length)
	buffer.copy(output,0,library,0,start)
	local cursor=start

	--#include<ExplorerIcons.Write>
	buffer.writeu8(output,cursor,#name+(if tint then 128 else 0))
	buffer.writeu8(output,cursor+1,#image)
	buffer.writestring(output,cursor+2,name)
	buffer.writestring(output,cursor+2+#name,image)
	cursor+=2+#name+#image
	if tint then
		buffer.writeu8(output,cursor,math.round(tint.R*255))
		buffer.writeu8(output,cursor+1,math.round(tint.G*255))
		buffer.writeu8(output,cursor+2,math.round(tint.B*255))
		cursor+=3
	end
	--\include

	buffer.copy(output,cursor,library,finish,buffer.len(library)-finish)
	buffer.writeu32(output,4,#offsets+(if editing==0 then 1 else 0))
	library=output

	--#include<ExplorerIcons.ResetForm>
	editing=0
	editBar.Visible=false
	title.Text="Save a preset"
	nameBox.Text=""
	idBox.Text=""
	tintEnabled=false
	saveButton.Text="Save"
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
	end

	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end
	--\include

	Save()
	Refresh()
	status.Text="Preset saved."
end
Connect(saveButton.Activated,Submit)
Connect(nameBox.FocusLost,function(enter:boolean) if enter then Submit() end end)
Connect(idBox.FocusLost,function(enter:boolean) if enter then Submit() end end)
Connect(cancelButton.Activated,function() 
	--#include<ExplorerIcons.ResetForm>
	editing=0
	editBar.Visible=false
	title.Text="Save a preset"
	nameBox.Text=""
	idBox.Text=""
	tintEnabled=false
	saveButton.Text="Save"
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
	end

	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end
	--\include
end)
Connect(clearButton.Activated,function()
	local record=0

	--#include<ExplorerIcons.Apply>
	local applyImage=""
	local applyTint:Color3?=nil
	if record>0 then
		local data=library
		local offset=offsets[record]
		local packed=buffer.readu8(data,offset)
		local nameLength=bit32.band(packed,127)
		local imageLength=buffer.readu8(data,offset+1)
		local hasTint=packed>=128
		local image=buffer.readstring(data,offset+2+nameLength,imageLength)
		local tintOffset=offset+2+nameLength+imageLength
		local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil

		applyImage=image
		applyTint=tint
	else
		applyImage=""
		applyTint=nil
	end
	local doImage=record==0 or applyImage~=""
	local doTint=record==0 or applyTint~=nil
	if applyImage~="" then
		local imageURI=applyImage
		local thumbnailId:string?=nil
		local usedThumbnail=false
		local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
		if imageId then
			local failed=false
			local assets:{any}={imageURI}
			local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
				if status~=Enum.AssetFetchStatus.Success then failed=true end
			end)
			if not loaded or failed then
				imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
				usedThumbnail=true
			end
		end

		if not alive then return end
		applyImage=imageURI
	end
	local content=if applyImage~="" then Content.fromUri(applyImage) else Content.none
	local recording=TryBeginRecording(ChangeHistoryService,"Explorer Icon Library")
	if not recording then status.Text="Could not start an undo recording."; return end
	local changed,failed=0,0
	for _,target in GetSelection(Selection) do
		if target.Parent==game then continue end
		local folder=IsA(target,"Folder")
		if (folder and filterMode~=2) or (IsA(target,"Model") and filterMode~=3) then
			local touched=false
			if doImage then
				local ok=pcall(function() (target::any).ExplorerIconContent=content end)
				if ok then touched=true else failed+=1 end
			end
			if doTint and folder then
				local ok=pcall(function() (target::any).IconTint=applyTint or Color3.new() end)
				if ok then touched=true else failed+=1 end
			end
			if touched then changed+=1 end
		end
	end
	FinishRecording(ChangeHistoryService,recording,if changed>0 then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
	status.Text=`Applied to {changed} objects; {failed} property writes failed.`
	--\include

end)
Connect(copyButton.Activated,function()
	for _,source in GetSelection(Selection) do
		local image=""
		local tint:Color3?=nil
		if IsA(source,"Folder") or IsA(source,"Model") then
			image=(source::any).ExplorerIconContent.Uri or ""
			if IsA(source,"Folder") and (source::any).IconTint~=Color3.new() then tint=(source::any).IconTint end
		elseif IsA(source,"Decal") then
			local uri=(source::Decal).TextureContent.Uri
			image=if uri and uri~="" then uri else (source::Decal).Texture
		elseif IsA(source,"ImageLabel") or IsA(source,"ImageButton") then image=(source::ImageLabel).Image
		elseif IsA(source,"Player") then image="user:"..tostring((source::Player).UserId)
		else continue end
		if image=="" and not tint then continue end
		idBox.Text=image
		if nameBox.Text=="" then nameBox.Text=source.Name end
		tintEnabled=tint~=nil
		if tint then formTint=tint end

		--#include<ExplorerIcons.TintForm>
		swatch.BackgroundColor3=formTint
		hexBox.Text="#"..ToHex(formTint)
		checkMark.Visible=tintEnabled
		checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
		swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
		hexBox.TextTransparency=if tintEnabled then 0 else 0.5
		if idBox.Text=="" then if tintEnabled then
				preview.Image=folderIcon
				preview.ImageRectOffset=Vector2.zero
				preview.ImageRectSize=Vector2.zero
				preview.ImageColor3=formTint
			else preview.Image="" end
		end
		--\include

		status.Text="Copied selection. Press Save to keep it."
		return
	end
	status.Text="Select a folder, model, decal, image GUI or player with an icon/tint."
end)

local Preview=function()
	previewToken+=1
	local token=previewToken
	if previewTask then task.cancel(previewTask); previewTask=nil end
	resolvedText=""
	resolvedImage=""
	previewBusy=false
	preview.Image=""
	preview.ImageColor3=ImageWhite
	preview.ImageRectOffset=Vector2.zero
	preview.ImageRectSize=Vector2.zero
	local imageText=string.match(idBox.Text,"^%s*(.-)%s*$") or ""
	if imageText=="" then

		--#include<ExplorerIcons.TintPreview>
		if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
		--\include

		hint.Text="Add an image and/or folder tint."
		return
	end
	--Normalize text only. Network resolution belongs to the form preview callback.
	local image=""
	local kind=""
	local id:string?=""
	local text=string.match(imageText,"^%s*(.-)%s*$") or ""
	if #text<=2048 then
		local lower=string.lower(text)
		if string.match(lower,"^rbxasset://[%w_/%-%.]+$") then
			image=text
			kind="direct"
		else
			local prefix,number=string.match(lower,"^(%a+):(%d+)$")
			if prefix=="user" or prefix=="player" then kind="user"; id=number
			elseif prefix=="image" then kind="direct"; id=number
			elseif prefix=="asset" then kind="auto"; id=number
			elseif string.sub(lower,1,11)=="rbxthumb://" then
				local thumb=string.match(text,"[?&/]type=([%a]+)")
				local number=string.match(lower,"[?&]id=([^&#]*)")
				if number and (thumb=="Asset" or thumb=="AvatarHeadShot" or thumb=="Avatar" or thumb=="AvatarBust") then
					kind=thumb; id=number
				end
			else
				id=string.match(lower,"^rbxassetid://(%d+)$") or string.match(lower,"^(%d+)$") or ""
				kind="auto"
				if id=="" then
					local host,path=string.match(lower,"^https?://([^/]+)(/.*)$")
					if host=="roblox.com" or host=="www.roblox.com" or host=="create.roblox.com" or host=="assetdelivery.roblox.com" then
						local path=path::string
						local suffix
						id,suffix=string.match(path,"^/users/(%d+)(.*)$")
						kind="user"
						if not id then
							kind="auto"
							id,suffix=string.match(path,"^/library/(%d+)(.*)$")
							if not id then id,suffix=string.match(path,"^/catalog/(%d+)(.*)$") end
							if not id then id,suffix=string.match(path,"^/store/asset/(%d+)(.*)$") end
							if not id then id,suffix=string.match(path,"^/dashboard/creations/store/(%d+)(.*)$") end
							if not id and (string.match(path,"^/asset[%?/]" ) or string.match(path,"^/v1/asset/")) then
								id=string.match(path,"[?&]id=([^&#]*)")
							end
						end
						if suffix and suffix~="" and not string.find("/?#",string.sub(suffix,1,1),1,true) then id=nil end
					end
					id=id or ""
				end
			end
			local normalized=if id and string.match(id,"^%d+$") then string.gsub(id,"^0+","") else ""
			id=normalized
			if normalized~="" and (#normalized<16 or (#normalized==16 and normalized<="9007199254740991")) then
				if kind=="direct" or kind=="auto" then image="rbxassetid://"..normalized
				elseif kind=="user" then image="rbxthumb://type=AvatarHeadShot&id="..normalized.."&w=150&h=150"
				elseif kind~="" then image="rbxthumb://type="..kind.."&id="..normalized.."&w=150&h=150" end
			end
		end
	end

	if image=="" then hint.Text="Invalid image ID or Roblox link."; return end
	if kind~="auto" then
		if string.match(image,"^rbxassetid://%d+$") then
			previewBusy=true
			hint.Text="Loading image..."
			previewTask=task.defer(function()
				previewTask=nil
				local imageURI=image
				local thumbnailId=id

				--#include<ExplorerIcons.ImageFallback>
				local usedThumbnail=false
				local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
				if imageId then
					local failed=false
					local assets:{any}={imageURI}
					local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
						if status~=Enum.AssetFetchStatus.Success then failed=true end
					end)
					if not loaded or failed then
						imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
						usedThumbnail=true
					end
				end
				--\include

				if not alive or token~=previewToken then return end
				previewBusy=false
				resolvedText=imageText
				resolvedImage=imageURI
				preview.Image=imageURI
				hint.Text=if usedThumbnail then "Image failed to load; using asset thumbnail." else "Image ready."
			end)
		else
			resolvedText=imageText
			resolvedImage=image
			preview.Image=image
			hint.Text="Image ready."
		end
		return
	end
	if not widget.Enabled then return end
	previewBusy=true
	hint.Text="Resolving asset..."
	previewTask=task.delay(0.3,function()
		previewTask=nil
		local assetId=tonumber(id)::number
		local ok,info=pcall(GetProductInfo,MarketplaceService,assetId,Enum.InfoType.Asset)
		if not alive or token~=previewToken then return end
		local result=""
		local message=""
		if ok then
			local assetType=info.AssetTypeId
			if assetType==Enum.AssetType.Image.Value then
				result="rbxassetid://"..(id::string)
			else
				local className=if assetType==Enum.AssetType.Decal.Value or assetType==Enum.AssetType.Face.Value then "Decal"
					elseif assetType==Enum.AssetType.Shirt.Value then "Shirt"
					elseif assetType==Enum.AssetType.Pants.Value then "Pants"
					elseif assetType==Enum.AssetType.TShirt.Value then "ShirtGraphic" else ""
				if className~="" then
					local loaded,model=pcall(LoadAsset,InsertService,assetId)
					if loaded then
						local object=if IsA(model,className) then model else FindFirstChildWhichIsA(model,className,true)
						if object then
							if IsA(object,"Decal") then
								local uri=(object::Decal).TextureContent.Uri
								result=if uri and uri~="" then uri else (object::Decal).Texture
							elseif IsA(object,"Shirt") then result=(object::Shirt).ShirtTemplate
							elseif IsA(object,"Pants") then result=(object::Pants).PantsTemplate
							else result=(object::ShirtGraphic).Graphic end
						end
						Destroy(model)
						if result~="" then
							local imageText=result
							--Normalize text only. Network resolution belongs to the form preview callback.
							local image=""
							local kind=""
							local id:string?=""
							local text=string.match(imageText,"^%s*(.-)%s*$") or ""
							if #text<=2048 then
								local lower=string.lower(text)
								if string.match(lower,"^rbxasset://[%w_/%-%.]+$") then
									image=text
									kind="direct"
								else
									local prefix,number=string.match(lower,"^(%a+):(%d+)$")
									if prefix=="user" or prefix=="player" then kind="user"; id=number
									elseif prefix=="image" then kind="direct"; id=number
									elseif prefix=="asset" then kind="auto"; id=number
									elseif string.sub(lower,1,11)=="rbxthumb://" then
										local thumb=string.match(text,"[?&/]type=([%a]+)")
										local number=string.match(lower,"[?&]id=([^&#]*)")
										if number and (thumb=="Asset" or thumb=="AvatarHeadShot" or thumb=="Avatar" or thumb=="AvatarBust") then
											kind=thumb; id=number
										end
									else
										id=string.match(lower,"^rbxassetid://(%d+)$") or string.match(lower,"^(%d+)$") or ""
										kind="auto"
										if id=="" then
											local host,path=string.match(lower,"^https?://([^/]+)(/.*)$")
											if host=="roblox.com" or host=="www.roblox.com" or host=="create.roblox.com" or host=="assetdelivery.roblox.com" then
												local path=path::string
												local suffix
												id,suffix=string.match(path,"^/users/(%d+)(.*)$")
												kind="user"
												if not id then
													kind="auto"
													id,suffix=string.match(path,"^/library/(%d+)(.*)$")
													if not id then id,suffix=string.match(path,"^/catalog/(%d+)(.*)$") end
													if not id then id,suffix=string.match(path,"^/store/asset/(%d+)(.*)$") end
													if not id then id,suffix=string.match(path,"^/dashboard/creations/store/(%d+)(.*)$") end
													if not id and (string.match(path,"^/asset[%?/]" ) or string.match(path,"^/v1/asset/")) then
														id=string.match(path,"[?&]id=([^&#]*)")
													end
												end
												if suffix and suffix~="" and not string.find("/?#",string.sub(suffix,1,1),1,true) then id=nil end
											end
											id=id or ""
										end
									end
									local normalized=if id and string.match(id,"^%d+$") then string.gsub(id,"^0+","") else ""
									id=normalized
									if normalized~="" and (#normalized<16 or (#normalized==16 and normalized<="9007199254740991")) then
										if kind=="direct" or kind=="auto" then image="rbxassetid://"..normalized
										elseif kind=="user" then image="rbxthumb://type=AvatarHeadShot&id="..normalized.."&w=150&h=150"
										elseif kind~="" then image="rbxthumb://type="..kind.."&id="..normalized.."&w=150&h=150" end
									end
								end
							end

							result=image
						end
						if result=="" then message="Loaded asset has no usable image texture." end
					else message="Asset load failed: "..tostring(model) end
				else
					result="rbxthumb://type=Asset&id="..(id::string).."&w=150&h=150"
					message="Asset thumbnail ready. Press Save to keep it."
				end
			end
		else message="Asset lookup failed: "..tostring(info) end
		if not alive or token~=previewToken then return end
		if result=="" then
			result="rbxthumb://type=Asset&id="..(id::string).."&w=150&h=150"
			message="Conversion failed; using asset thumbnail."
		end
		local imageURI=result
		local thumbnailId=id

		--#include<ExplorerIcons.ImageFallback>
		local usedThumbnail=false
		local imageId=string.match(imageURI,"^rbxassetid://(%d+)$")
		if imageId then
			local failed=false
			local assets:{any}={imageURI}
			local loaded=pcall(PreloadAsync,ContentProvider,assets,function(_content,status)
				if status~=Enum.AssetFetchStatus.Success then failed=true end
			end)
			if not loaded or failed then
				imageURI="rbxthumb://type=Asset&id="..(thumbnailId or imageId).."&w=150&h=150"
				usedThumbnail=true
			end
		end
		--\include

		if not alive or token~=previewToken then return end
		result=imageURI
		if usedThumbnail then message="Image failed to load; using asset thumbnail." end
		previewBusy=false
		resolvedText=imageText
		resolvedImage=result
		preview.Image=result
		hint.Text=if message~="" then message else "Image ready. Press Save to keep it."

	end)
end
Connect(GetPropertyChangedSignal(idBox,"Text"),Preview)
Connect(GetPropertyChangedSignal(searchBox,"Text"),function()

	--#include<ExplorerIcons.Search>
	local query=string.lower(string.match(searchBox.Text,"^%s*(.-)%s*$") or "")
	local bare=string.gsub(query,"^#","")
	local shown=0
	for index,tile in tiles do
		local matches=query=="" or string.find(searchNames[index],query,1,true)~=nil
			or string.find(searchImages[index],bare,1,true)~=nil or string.find(searchTints[index],bare,1,true)~=nil
		tile.Visible=matches
		if matches then shown+=1 end
	end
	countLabel.Text=if query=="" then `{#tiles} saved presets` else `{shown} of {#tiles} shown`
	emptyLabel.Text=if #tiles==0 then "No saved presets yet.\nAdd an image ID and/or a folder tint above, then press Save." else `No presets match "{searchBox.Text}".`
	emptyLabel.Visible=shown==0
	--\include

	task.defer(RefreshImages)
end)
Connect(tintButton.Activated,function()
	tintEnabled=not tintEnabled

	--#include<ExplorerIcons.TintForm>
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
	end
	--\include

end)
Connect(hexBox.FocusLost,function(enter:boolean)
	local colorText=hexBox.Text

	--#include<ExplorerIcons.Color>
	local color:Color3?=nil
	local text=string.match(colorText,"^%s*(.-)%s*$") or ""
	local hex=string.match(text,"^#?(%x%x%x%x%x%x)$")
	if hex then
		color=Color3.fromHex(hex)
	else
		local r,g,b=string.match(text,"^#?(%x)(%x)(%x)$")
		if r then
			color=Color3.fromHex(r..r..(g::string)..(g::string)..(b::string)..(b::string))
		else
			local rs,gs,bs=string.match(text,"^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
			if rs then color=Color3.fromRGB(math.min(tonumber(rs)::number,255),math.min(tonumber(gs::string)::number,255),math.min(tonumber(bs::string)::number,255)) end
		end
	end
	--\include

	if color then formTint=color; tintEnabled=true end

	--#include<ExplorerIcons.TintForm>
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
	end
	--\include

	if enter then Submit() end
end)
local OpenPicker=function() pickerH,pickerS,pickerV=formTint:ToHSV()
	oldSwatch.BackgroundColor3=formTint
	main.Visible=false
	transfer.Visible=false
	picker.Visible=true
	local color=Color3.fromHSV(pickerH,pickerS,pickerV)
	svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
	svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
	hueCursor.Position=UDim2.fromScale(pickerH,0.5)
	newSwatch.BackgroundColor3=color
	pickerHex.Text="#"..ToHex(color)
	redBox.Text=tostring(math.round(color.R*255))
	greenBox.Text=tostring(math.round(color.G*255))
	blueBox.Text=tostring(math.round(color.B*255))

end
Connect(swatch.Activated,OpenPicker)
Connect(pickerCancel.Activated,function()

	--#include<ExplorerIcons.StopDrag>
	dragTarget=0
	if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
	if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
	--\include

	picker.Visible=false
	main.Visible=true
end)
Connect(pickerUse.Activated,function()

	--#include<ExplorerIcons.StopDrag>
	dragTarget=0
	if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
	if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
	--\include

	formTint=Color3.fromHSV(pickerH,pickerS,pickerV)
	tintEnabled=true

	--#include<ExplorerIcons.TintForm>
	swatch.BackgroundColor3=formTint
	hexBox.Text="#"..ToHex(formTint)
	checkMark.Visible=tintEnabled
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
	hexBox.TextTransparency=if tintEnabled then 0 else 0.5
	if idBox.Text=="" then if tintEnabled then
			preview.Image=folderIcon
			preview.ImageRectOffset=Vector2.zero
			preview.ImageRectSize=Vector2.zero
			preview.ImageColor3=formTint
		else preview.Image="" end
	end
	--\include

	picker.Visible=false
	main.Visible=true
end)
Connect(oldSwatch.Activated,function()
	pickerH,pickerS,pickerV=formTint:ToHSV()

	--#include<ExplorerIcons.PickerRefresh>
	local color=Color3.fromHSV(pickerH,pickerS,pickerV)
	svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
	svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
	hueCursor.Position=UDim2.fromScale(pickerH,0.5)
	newSwatch.BackgroundColor3=color
	pickerHex.Text="#"..ToHex(color)
	redBox.Text=tostring(math.round(color.R*255))
	greenBox.Text=tostring(math.round(color.G*255))
	blueBox.Text=tostring(math.round(color.B*255))
	--\include

end)
Connect(pickerHex.FocusLost,function()
	local colorText=pickerHex.Text

	--#include<ExplorerIcons.Color>
	local color:Color3?=nil
	local text=string.match(colorText,"^%s*(.-)%s*$") or ""
	local hex=string.match(text,"^#?(%x%x%x%x%x%x)$")
	if hex then
		color=Color3.fromHex(hex)
	else
		local r,g,b=string.match(text,"^#?(%x)(%x)(%x)$")
		if r then
			color=Color3.fromHex(r..r..(g::string)..(g::string)..(b::string)..(b::string))
		else
			local rs,gs,bs=string.match(text,"^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
			if rs then color=Color3.fromRGB(math.min(tonumber(rs)::number,255),math.min(tonumber(gs::string)::number,255),math.min(tonumber(bs::string)::number,255)) end
		end
	end
	--\include

	if color then
		local h,s,v=color:ToHSV()
		if v>0 and s>0 then pickerH=h end
		if v>0 then pickerS=s end
		pickerV=v
	end

	--#include<ExplorerIcons.PickerRefresh>
	local color=Color3.fromHSV(pickerH,pickerS,pickerV)
	svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
	svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
	hueCursor.Position=UDim2.fromScale(pickerH,0.5)
	newSwatch.BackgroundColor3=color
	pickerHex.Text="#"..ToHex(color)
	redBox.Text=tostring(math.round(color.R*255))
	greenBox.Text=tostring(math.round(color.G*255))
	blueBox.Text=tostring(math.round(color.B*255))
	--\include

end)
for _,box in {redBox,greenBox,blueBox} do
	Connect(box.FocusLost,function()
		local r,g,b=tonumber(redBox.Text),tonumber(greenBox.Text),tonumber(blueBox.Text)
		if r and g and b and r==r and g==g and b==b then
			local color=Color3.fromRGB(math.clamp(math.round(r),0,255),math.clamp(math.round(g),0,255),math.clamp(math.round(b),0,255))
			local h,s,v=color:ToHSV()
			if v>0 and s>0 then pickerH=h end
			if v>0 then pickerS=s end
			pickerV=v
		end

		--#include<ExplorerIcons.PickerRefresh>
		local color=Color3.fromHSV(pickerH,pickerS,pickerV)
		svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
		svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
		hueCursor.Position=UDim2.fromScale(pickerH,0.5)
		newSwatch.BackgroundColor3=color
		pickerHex.Text="#"..ToHex(color)
		redBox.Text=tostring(math.round(color.R*255))
		greenBox.Text=tostring(math.round(color.G*255))
		blueBox.Text=tostring(math.round(color.B*255))
		--\include

	end)
end
local Drag=function()
	local mouse=widget:GetRelativeMousePosition()
	local target=if dragTarget==1 then sv else hue
	local position,size=target.AbsolutePosition,target.AbsoluteSize
	if size.X<=0 or size.Y<=0 then return end
	if dragTarget==1 then
		pickerS=math.clamp((mouse.X-position.X)/size.X,0,1)
		pickerV=1-math.clamp((mouse.Y-position.Y)/size.Y,0,1)
	elseif dragTarget==2 then pickerH=math.clamp((mouse.X-position.X)/size.X,0,1)
	else return end

	--#include<ExplorerIcons.PickerRefresh>
	local color=Color3.fromHSV(pickerH,pickerS,pickerV)
	svGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(pickerH,1,1))
	svCursor.Position=UDim2.fromScale(pickerS,1-pickerV)
	hueCursor.Position=UDim2.fromScale(pickerH,0.5)
	newSwatch.BackgroundColor3=color
	pickerHex.Text="#"..ToHex(color)
	redBox.Text=tostring(math.round(color.R*255))
	greenBox.Text=tostring(math.round(color.G*255))
	blueBox.Text=tostring(math.round(color.B*255))
	--\include

end
for index,target in {sv,hue} do
	Connect(target.InputBegan,function(input:InputObject)
		if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end

		--#include<ExplorerIcons.StopDrag>
		dragTarget=0
		if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
		if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
		--\include

		dragTarget=index
		Drag()
		dragConnection=Connect(RunService.Heartbeat,Drag)
		dragEndConnection=Connect(input.Changed,function()
			if input.UserInputState==Enum.UserInputState.End then 
				--#include<ExplorerIcons.StopDrag>
				dragTarget=0
				if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
				if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
				--\include
			end
		end)
	end)
end
Connect(widget.WindowFocusReleased,function() 
	--#include<ExplorerIcons.StopDrag>
	dragTarget=0
	if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
	if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
	--\include
end)

Connect(allExportButton.Activated,function()
	exportAll=true

	--#include<ExplorerIcons.ExportLayout>
	exportList.Visible=not exportAll
	exportList.Size=UDim2.new(1,-16,1,-278)
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	--\include

	transferStatus.Text=`Exporting all {#offsets} presets. Choose binary or JSON.`
end)
Connect(chooseExportButton.Activated,function()
	exportAll=false
	if #exportRows==0 then
		exportCount=0
		for index,offset in offsets do
			exportSelected[index]=false
			local length=bit32.band(buffer.readu8(library,offset),127)
			local name=buffer.readstring(library,offset+2,length)
			local row = Instance.new("TextButton") do
				row.BorderSizePixel=0
				row.FontFace=FONT
				row.TextSize=13
				row.Text=""
				row.TextXAlignment=Enum.TextXAlignment.Left
				row.TextTruncate=Enum.TextTruncate.AtEnd
				row.BackgroundColor3=ButtonColor
				row.TextColor3=ButtonText
				row.Size=UDim2.new(1,-8,0,26)
				row.LayoutOrder=index
				row.Parent=exportList
			end
			local corner = Instance.new("UICorner") do
				corner.CornerRadius=UDim.new(0,4)
				corner.Parent=row
			end
			table.insert(exportRows,row)
			local check = Instance.new("ImageLabel") do
				check.BackgroundTransparency=1
				check.Position=UDim2.fromOffset(6,3)
				check.Size=UDim2.fromOffset(20,20)
				check.ScaleType=Enum.ScaleType.Fit
				check.Image=CHECK_OFF
				check.Parent=row
			end
			table.insert(exportChecks,check)
			local label = Instance.new("TextLabel") do
				label.BackgroundTransparency=1
				label.FontFace=FONT
				label.TextSize=13
				label.Text=name
				label.TextColor3=ButtonText
				label.TextXAlignment=Enum.TextXAlignment.Left
				label.TextTruncate=Enum.TextTruncate.AtEnd
				label.Position=UDim2.fromOffset(58,0)
				label.Size=UDim2.new(1,-82,1,0)
				label.Parent=row
			end
			table.insert(exportNames,label)
			local data=library

			--#include<ExplorerIcons.Appearance>
			local packed=buffer.readu8(data,offset)
			local nameLength=bit32.band(packed,127)
			local imageLength=buffer.readu8(data,offset+1)
			local hasTint=packed>=128
			local image=buffer.readstring(data,offset+2+nameLength,imageLength)
			local tintOffset=offset+2+nameLength+imageLength
			local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
			--\include

			local icon = Instance.new("ImageLabel") do
				icon.BackgroundTransparency=1
				icon.Position=UDim2.fromOffset(34,5)
				icon.Size=UDim2.fromOffset(16,16)
				icon.ScaleType=Enum.ScaleType.Fit
				icon.Image=if image=="" then folderIcon else ""
				if image=="" then
					icon.ImageRectOffset=Vector2.zero
					icon.ImageRectSize=Vector2.zero
					icon.ImageColor3=tint or ImageWhite
				end
				icon.Parent=row
			end
			table.insert(exportPreviews,icon)
			exportLoading[index]=false
			local badge = Instance.new("Frame") do
				badge.BorderSizePixel=0
				badge.AnchorPoint=Vector2.new(1,0.5)
				badge.Position=UDim2.new(1,-5,0.5,0)
				badge.Size=UDim2.fromOffset(12,12)
				badge.Visible=tint~=nil and image~=""
				badge.BackgroundColor3=tint or MainBackground
				badge.Parent=row
			end
			table.insert(exportBadges,badge)
			local badgeCorner = Instance.new("UICorner") do
				badgeCorner.CornerRadius=UDim.new(0,3)
				badgeCorner.Parent=badge
			end
			Connect(row.Activated,function()
				local selected=not exportSelected[index]
				exportSelected[index]=selected
				exportCount+=if selected then 1 else -1
				check.Image=if selected then CHECK_ON else CHECK_OFF
				row.BackgroundColor3=if selected then SelectedButton else ButtonColor
				label.TextColor3=if selected then SelectedText else ButtonText
				transferStatus.Text=`{exportCount} of {#offsets} selected. Choose binary or JSON.`
			end)
		end
	end

	--#include<ExplorerIcons.ExportLayout>
	exportList.Visible=not exportAll
	exportList.Size=UDim2.new(1,-16,1,-278)
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	--\include

	transferStatus.Text=`{exportCount} of {#offsets} selected. Click a row to toggle it.`
	task.defer(RefreshImages)
end)
Connect(transferButton.Activated,function()
	main.Visible=false
	transfer.Visible=true

	--#include<ExplorerIcons.ExportLayout>
	exportList.Visible=not exportAll
	exportList.Size=UDim2.new(1,-16,1,-278)
	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	--\include

	transferStatus.Text="Binary is the default export. Choose all presets or individual presets."
end)
Connect(backButton.Activated,function() transfer.Visible=false; main.Visible=true end)


local Export=function(binary:boolean)
	if openingExport then return end
	openingExport=true
	local ok,message=pcall(function()

		--#include<ExplorerIcons.ExportBuffer>
		local exportBuffer=library
		if not exportAll then
			local length=8
			local count=0
			for index,selected in exportSelected do
				if selected then
					length+=(offsets[index+1] or buffer.len(library))-offsets[index]
					count+=1
				end
			end
			exportBuffer=buffer.create(length)
			buffer.writeu32(exportBuffer,0,0x424C4945)
			buffer.writeu32(exportBuffer,4,count)
			local cursor=8
			for index,selected in exportSelected do
				if selected then
					local start=offsets[index]
					local length=(offsets[index+1] or buffer.len(library))-start
					buffer.copy(exportBuffer,cursor,library,start,length)
					cursor+=length
				end
			end
		end
		--\include

		local count=buffer.readu32(exportBuffer,4)
		local exportText:string
		if binary then exportText=buffer.tostring(Base64Encode(EncodingService,exportBuffer))
		else
			local parts:{string}={}
			local data=exportBuffer
			local offset=8
			for _=1,buffer.readu32(data,4) do

				--#include<ExplorerIcons.Read>
				local packed=buffer.readu8(data,offset)
				local nameLength=bit32.band(packed,127)
				local imageLength=buffer.readu8(data,offset+1)
				local hasTint=packed>=128
				local name=buffer.readstring(data,offset+2,nameLength)
				local image=buffer.readstring(data,offset+2+nameLength,imageLength)
				local tintOffset=offset+2+nameLength+imageLength
				local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
				local recordEnd=tintOffset+(if hasTint then 3 else 0)
				--\include

				local json="{\"name\":"..HttpService:JSONEncode(name)
				if image~="" then json..=",\"id\":"..HttpService:JSONEncode(image) end
				if tint then json..=",\"tint\":\"#"..ToHex(tint).."\"" end
				table.insert(parts,json.."}")
				offset=recordEnd
			end
			exportText="["..table.concat(parts,",").."]"
		end
		local target=exportScript
		if not target then
			local editor = Instance.new("Script") do
				exportScript=editor
				editor.Name="Explorer Icon Library: Export"
				editor.Enabled=false
				editor.Archivable=false
				editor.RunContext=Enum.RunContext.Plugin
				editor.Parent=game
			end
			target=editor
		end
		local editor=target::Script
		UpdateSourceAsync(ScriptEditorService,editor,function():string return exportText end)
		if not alive or exportScript~=editor or not editor.Parent then return end
		local opened,reason=OpenScriptDocumentAsync(ScriptEditorService,editor,nil)
		if not alive or exportScript~=editor then return end
		if not opened then error(reason or "Studio denied opening the script editor",0) end
		if alive then transferStatus.Text=`Exported {count} presets to the script editor. Copy or save the document.` end
	end)
	openingExport=false
	if not ok then
		local editor=exportScript
		exportScript=nil
		exportDocument=nil
		if editor then Destroy(editor) end
		if alive then transferStatus.Text="Export failed: "..tostring(message) end
	end
end
Connect(binaryButton.Activated,function() Export(true) end)
Connect(jsonButton.Activated,function() Export(false) end)

local Import=function(text:string,replace:boolean):boolean
	if string.sub(text,1,3)=="\239\187\191" then text=string.sub(text,4) end
	text=string.match(text,"^%s*(.-)%s*$") or ""
	local imported=false
	local importMessage=""
	local incoming:buffer?=nil
	local first=string.sub(text,1,1)
	if first=="[" or first=="{" then
		local jsonOK,raw=pcall(HttpService.JSONDecode,HttpService,text)
		local incomingJSON:buffer?=nil
		do
			--JSON is an optional interchange boundary. Write its fields straight into a buffer.
			--No decoded preset records are created for the binary path.
			local incoming:buffer?=nil
			if jsonOK and type(raw)=="table" then
				if type(raw.presets)=="table" then raw=raw.presets
				elseif raw.name~=nil or raw.id~=nil or raw.tint~=nil then raw={raw} end
				local length=8
				local valid=true
				local count=0
				for _,entry in raw do
					if type(entry)~="table" then valid=false; break end
					local name=if type(entry.name)=="string" then string.match(entry.name,"^%s*(.-)%s*$") or "" else ""
					local imageText=if type(entry.id)=="string" then entry.id elseif type(entry.id)=="number" and entry.id>=1 and entry.id<=9007199254740991 and entry.id%1==0 then string.format("%.0f",entry.id) else ""
					local image=imageText
					local number=string.match(image,"^image:(%d+)$") or string.match(image,"^(%d+)$")
					if number then image="rbxassetid://"..number
					else
						number=string.match(image,"^user:(%d+)$") or string.match(image,"^player:(%d+)$")
						if number then image="rbxthumb://type=AvatarHeadShot&id="..number.."&w=150&h=150" end
					end
					if image~="" and not (string.match(image,"^rbxassetid://%d+$") or string.match(image,"^rbxasset://[%w_/%-%.]+$") or string.match(image,"^rbxthumb://type=Asset&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarHeadShot&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=Avatar&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarBust&id=%d+&w=150&h=150$")) then image="" end

					if imageText~="" and image=="" then valid=false; break end
					local tint:Color3?=nil
					if entry.tint~=nil then
						if type(entry.tint)~="string" then valid=false; break end
						local colorText=entry.tint
						local color:Color3?=nil
						local text=string.match(colorText,"^%s*(.-)%s*$") or ""
						local hex=string.match(text,"^#?(%x%x%x%x%x%x)$")
						if hex then
							color=Color3.fromHex(hex)
						else
							local r,g,b=string.match(text,"^#?(%x)(%x)(%x)$")
							if r then
								color=Color3.fromHex(r..r..(g::string)..(g::string)..(b::string)..(b::string))
							else
								local rs,gs,bs=string.match(text,"^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
								if rs then color=Color3.fromRGB(math.min(tonumber(rs)::number,255),math.min(tonumber(gs::string)::number,255),math.min(tonumber(bs::string)::number,255)) end
							end
						end

						tint=color
						if not tint then valid=false; break end
					end
					if image=="" and not tint then valid=false; break end
					if name=="" then
						name=if image~="" then "Icon "..image else "Tint #"..ToHex(tint::Color3)
						if #name>127 then name="Icon" end
					end
					if not utf8.len(name) or #name>127 or #image>255 then valid=false; break end
					length+=2+#name+#image+(if tint then 3 else 0)
					count+=1
				end
				if valid then
					local output=buffer.create(length)
					buffer.writeu32(output,0,0x424C4945)
					buffer.writeu32(output,4,count)
					local cursor=8
					for _,entry in raw do
						local name=if type(entry.name)=="string" then string.match(entry.name,"^%s*(.-)%s*$") or "" else ""
						local imageText=if type(entry.id)=="string" then entry.id elseif type(entry.id)=="number" then string.format("%.0f",entry.id) else ""
						local image=imageText
						local number=string.match(image,"^image:(%d+)$") or string.match(image,"^(%d+)$")
						if number then image="rbxassetid://"..number
						else
							number=string.match(image,"^user:(%d+)$") or string.match(image,"^player:(%d+)$")
							if number then image="rbxthumb://type=AvatarHeadShot&id="..number.."&w=150&h=150" end
						end
						if image~="" and not (string.match(image,"^rbxassetid://%d+$") or string.match(image,"^rbxasset://[%w_/%-%.]+$") or string.match(image,"^rbxthumb://type=Asset&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarHeadShot&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=Avatar&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarBust&id=%d+&w=150&h=150$")) then image="" end

						local tint:Color3?=nil
						if entry.tint~=nil then
							local colorText=entry.tint
							local color:Color3?=nil
							local text=string.match(colorText,"^%s*(.-)%s*$") or ""
							local hex=string.match(text,"^#?(%x%x%x%x%x%x)$")
							if hex then
								color=Color3.fromHex(hex)
							else
								local r,g,b=string.match(text,"^#?(%x)(%x)(%x)$")
								if r then
									color=Color3.fromHex(r..r..(g::string)..(g::string)..(b::string)..(b::string))
								else
									local rs,gs,bs=string.match(text,"^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
									if rs then color=Color3.fromRGB(math.min(tonumber(rs)::number,255),math.min(tonumber(gs::string)::number,255),math.min(tonumber(bs::string)::number,255)) end
								end
							end

							tint=color
						end
						if name=="" then
							name=if image~="" then "Icon "..image else "Tint #"..ToHex(tint::Color3)
							if #name>127 then name="Icon" end
						end
						buffer.writeu8(output,cursor,#name+(if tint then 128 else 0))
						buffer.writeu8(output,cursor+1,#image)
						buffer.writestring(output,cursor+2,name)
						buffer.writestring(output,cursor+2+#name,image)
						cursor+=2+#name+#image
						if tint then
							buffer.writeu8(output,cursor,math.round(tint.R*255))
							buffer.writeu8(output,cursor+1,math.round(tint.G*255))
							buffer.writeu8(output,cursor+2,math.round(tint.B*255))
							cursor+=3
						end

					end
					incoming=output
				end
			end

			incomingJSON=incoming
		end
		incoming=incomingJSON
	else
		local compact=string.gsub(text,"%s","")
		local ok,decoded=pcall(Base64Decode,EncodingService,buffer.fromstring(compact))
		if ok then incoming=decoded end
	end
	if not incoming then importMessage="Invalid JSON or base64 data."
	else
		--Validate the whole input before changing the live buffer.
		local valid=buffer.len(incoming)>=8
		local count=0
		if valid then
			valid=buffer.readu32(incoming,0)==0x424C4945
			count=buffer.readu32(incoming,4)
			valid=valid and count<=(buffer.len(incoming)-8)//4
		end
		local cursor=8
		if valid then
			for _=1,count do
				if cursor+2>buffer.len(incoming) then valid=false; break end
				local packed=buffer.readu8(incoming,cursor)
				local nameLength=bit32.band(packed,127)
				local imageLength=buffer.readu8(incoming,cursor+1)
				local tintBytes=if packed>=128 then 3 else 0
				local finish=cursor+2+nameLength+imageLength+tintBytes
				if finish>buffer.len(incoming) or nameLength==0 or (imageLength==0 and tintBytes==0) then valid=false; break end
				local name=buffer.readstring(incoming,cursor+2,nameLength)
				if not utf8.len(name) then valid=false; break end
				if imageLength>0 then
					local image=buffer.readstring(incoming,cursor+2+nameLength,imageLength)
					if not utf8.len(image) or not (string.match(image,"^rbxassetid://%d+$") or string.match(image,"^rbxasset://[%w_/%-%.]+$") or string.match(image,"^rbxthumb://type=Asset&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarHeadShot&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=Avatar&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarBust&id=%d+&w=150&h=150$")) then valid=false; break end
				end
				cursor=finish
			end
			valid=valid and cursor==buffer.len(incoming)
		end

		if not valid then importMessage="Invalid binary records. Library unchanged."
		else
			--Copy accepted source records directly. Only a sorted string identity index is built.
			local selected:{number}={}
			local keys:{string}=if replace then {} else table.clone(identities)
			local data=incoming
			local offset=8
			local addedBytes=0
			for _=1,count do
				local packed=buffer.readu8(data,offset)
				local nameLength=bit32.band(packed,127)
				local imageLength=buffer.readu8(data,offset+1)
				local hasTint=packed>=128
				local image=buffer.readstring(data,offset+2+nameLength,imageLength)
				local tintOffset=offset+2+nameLength+imageLength
				local tint=if hasTint then Color3.fromRGB(buffer.readu8(data,tintOffset),buffer.readu8(data,tintOffset+1),buffer.readu8(data,tintOffset+2)) else nil
				local recordEnd=tintOffset+(if hasTint then 3 else 0)

				local identity=image.."|"..(if tint then ToHex(tint) else "")

				local first,last=1,#keys
				local found=false
				while first<=last do
					local middle=(first+last)//2
					if keys[middle]==identity then found=true; break end
					if keys[middle]<identity then first=middle+1 else last=middle-1 end
				end
				if not found then
					table.insert(keys,first,identity)
					table.insert(selected,offset)
					table.insert(selected,recordEnd-offset)
					addedBytes+=recordEnd-offset
				end
				offset=recordEnd
			end
			local base=if replace then 8 else buffer.len(library)
			local output=buffer.create(base+addedBytes)
			if not replace then buffer.copy(output,0,library) else buffer.writeu32(output,0,0x424C4945) end
			buffer.writeu32(output,4,(if replace then 0 else #offsets)+#selected//2)
			local cursor=base
			for index=1,#selected,2 do
				local length=selected[index+1]
				buffer.copy(output,cursor,incoming,selected[index],length)
				cursor+=length
			end
			library=output
			imported=true
			editing=0
			editBar.Visible=false
			title.Text="Save a preset"
			nameBox.Text=""
			idBox.Text=""
			tintEnabled=false
			saveButton.Text="Save"
			swatch.BackgroundColor3=formTint
			hexBox.Text="#"..ToHex(formTint)
			checkMark.Visible=tintEnabled
			checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
			swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
			hexBox.TextTransparency=if tintEnabled then 0 else 0.5
			if idBox.Text=="" then if tintEnabled then
					preview.Image=folderIcon
					preview.ImageRectOffset=Vector2.zero
					preview.ImageRectSize=Vector2.zero
					preview.ImageColor3=formTint
				else preview.Image="" end
			end

			for index,stroke in tileStrokes do
				local selected=index==editing
				stroke.Thickness=if selected then 2 else 1
				stroke.Color=if selected then MainButtonColor else ButtonBorder
			end


			Save()
			Refresh()
			importMessage=`Imported {#selected//2} presets.`
		end
	end

	transferStatus.Text=importMessage
	return imported
end
Connect(mergeButton.Activated,function()
	importReplace=false

	--#include<ExplorerIcons.ImportMode>
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText
	--\include

	transferStatus.Text="Merge keeps existing presets and adds new ones. Paste or import a file."
end)
Connect(replaceButton.Activated,function()
	importReplace=true

	--#include<ExplorerIcons.ImportMode>
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText
	--\include

	transferStatus.Text="Replace clears the library after a valid import. Paste or import a file."
end)

local OpenImport=function()
	if openingImport then return end
	openingImport=true
	local editor=importScript
	local created=false
	if not editor then
		local newEditor = Instance.new("Script") do
			newEditor.Name="Explorer Icon Library: Import"
			newEditor.Enabled=false
			newEditor.Archivable=false
			newEditor.RunContext=Enum.RunContext.Plugin
			newEditor.Parent=game
		end
		editor=newEditor
		importScript=newEditor
		created=true
	end
	local target=editor::Script
	local ok,opened,reason=pcall(function():(boolean,string?)
		if created then UpdateSourceAsync(ScriptEditorService,target,function():string return "" end) end
		if not alive or importScript~=target or not target.Parent then return false,"Import closed" end
		return OpenScriptDocumentAsync(ScriptEditorService,target)
	end)
	openingImport=false
	if alive and importScript==target then
		if ok and opened then transferStatus.Text="Paste base64 binary or JSON into the import script. Valid data imports automatically."
		else
			transferStatus.Text="Could not open import: "..tostring(if ok then reason else opened)
			importScript=nil
			importDocument=nil
			Destroy(target)
		end
	end
end
Connect(pasteButton.Activated,OpenImport)
local editorOpenConnection=Connect(ScriptEditorService.TextDocumentDidOpen,function(document:ScriptDocument)
	local editor=document:GetScript()
	if not editor then return end
	if editor==importScript then importDocument=document
	elseif editor==exportScript then exportDocument=document end
end)
local editorChangeConnection=Connect(ScriptEditorService.TextDocumentDidChange,function(document:ScriptDocument)
	local editor=importScript
	if not editor or document~=importDocument then return end
	local text=GetEditorSource(ScriptEditorService,editor)
	if Import(text,importReplace) and importScript==editor then
		importScript=nil
		importDocument=nil
		Destroy(editor)
	end
end)
local editorCloseConnection=Connect(ScriptEditorService.TextDocumentDidClose,function(document:ScriptDocument)
	if document==importDocument then
		importDocument=nil
		local editor=importScript
		importScript=nil
		if editor then Destroy(editor) end
	elseif document==exportDocument then
		exportDocument=nil
		local editor=exportScript
		exportScript=nil
		if editor then Destroy(editor) end
	end
end)
Connect(loadButton.Activated,function()
	local replace=importReplace
	local ok,file=pcall(PromptImportFileAsync,StudioService,FILE_TYPES)
	if not alive then return end
	if not ok then transferStatus.Text=tostring(file); return end
	if not file then transferStatus.Text="No file selected."; return end
	local read,text=pcall(function() return (file::any):GetBinaryContents() end)
	if not alive then return end
	if not read then transferStatus.Text=tostring(text); return end
	if string.sub(text,1,3)=="\239\187\191" then text=string.sub(text,4) end
	Import(text,replace)
end)

local themeConnection=Connect(Studio.ThemeChanged,function()
	StudioTheme=Studio.Theme::StudioTheme

	--#include<ExplorerIcons.ThemeColors>
	MainBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainBackground)
	ButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button)
	ButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText)
	SelectedButton=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Button,Enum.StudioStyleGuideModifier.Selected)
	SelectedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonText,Enum.StudioStyleGuideModifier.Selected)
	MainText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainText)
	BrightText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.BrightText)
	DimmedText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DimmedText)
	SubText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.SubText)
	InputBackground=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBackground)
	BorderColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.Border)
	ScrollBarColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ScrollBar)
	MainButtonColor=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainButton)
	MainButtonText=GetColor(StudioTheme,Enum.StudioStyleGuideColor.DialogMainButtonText)
	InputBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.InputFieldBorder)
	ButtonBorder=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ButtonBorder)
	--\include


	--#include<ExplorerIcons.Theme>
	root.BackgroundColor3=MainBackground
	for _,label in labels do label.TextColor3=MainText end
	for _,button in buttons do button.BackgroundColor3=ButtonColor; button.TextColor3=ButtonText end
	for index,box in boxes do
		box.BackgroundColor3=InputBackground
		box.TextColor3=MainText
		box.PlaceholderColor3=DimmedText
		inputStrokes[index].Color=if box:IsFocused() then MainButtonColor else InputBorder
	end
	saveButton.BackgroundColor3=MainButtonColor
	saveButton.TextColor3=MainButtonText
	editBar.BackgroundColor3=MainButtonColor
	editAccent.BackgroundColor3=MainButtonColor
	previewHolder.BackgroundColor3=InputBackground
	previewStroke.Color=InputBorder
	swatchStroke.Color=InputBorder
	checkBox.BackgroundColor3=InputBackground
	checkMark.BackgroundColor3=MainButtonColor
	checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
	divider.BackgroundColor3=BorderColor
	hint.TextColor3=SubText
	status.TextColor3=SubText
	countLabel.TextColor3=DimmedText
	emptyLabel.TextColor3=DimmedText
	transferHint.TextColor3=SubText
	transferStatus.TextColor3=SubText
	scroller.ScrollBarImageColor3=ScrollBarColor
	exportList.ScrollBarImageColor3=ScrollBarColor
	root.ScrollBarImageColor3=ScrollBarColor
	svCursor.BackgroundColor3=BrightText
	cursorStroke.Color=BorderColor
	hueCursor.BackgroundColor3=BrightText
	oldSwatch.TextColor3=ButtonText
	binaryButton.BackgroundColor3=MainButtonColor
	binaryButton.TextColor3=MainButtonText
	mergeButton.BackgroundColor3=if importReplace then ButtonColor else MainButtonColor
	mergeButton.TextColor3=if importReplace then ButtonText else MainButtonText
	replaceButton.BackgroundColor3=if importReplace then MainButtonColor else ButtonColor
	replaceButton.TextColor3=if importReplace then MainButtonText else ButtonText

	allExportButton.BackgroundColor3=if exportAll then MainButtonColor else ButtonColor
	allExportButton.TextColor3=if exportAll then MainButtonText else ButtonText
	chooseExportButton.BackgroundColor3=if exportAll then ButtonColor else MainButtonColor
	chooseExportButton.TextColor3=if exportAll then ButtonText else MainButtonText
	for index,row in exportRows do
		row.BackgroundColor3=if exportSelected[index] then SelectedButton else ButtonColor
		exportNames[index].TextColor3=if exportSelected[index] then SelectedText else ButtonText
	end
	for index,button in filterButtons do
		local selected=index==filterMode
		button.BackgroundColor3=if selected then MainButtonColor else ButtonColor
		button.TextColor3=if selected then MainButtonText else ButtonText
	end

	for index,stroke in tileStrokes do
		local selected=index==editing
		stroke.Thickness=if selected then 2 else 1
		stroke.Color=if selected then MainButtonColor else ButtonBorder
	end

	for index,tile in tiles do
		tile.BackgroundColor3=ButtonColor
		tileNames[index].TextColor3=MainText
		tileDetails[index].TextColor3=SubText
		tileEdits[index].TextColor3=DimmedText
		tileRemoves[index].TextColor3=if tileRemoves[index].BackgroundTransparency==0 then MainButtonText else DimmedText
		tileHolders[index].BackgroundColor3=MainBackground
	end
	--\include

end)
local selectionConnection=Connect(Selection.SelectionChanged,function()
	local count=0
	for _,target in GetSelection(Selection) do
		if target.Parent~=game and ((filterMode~=2 and IsA(target,"Folder")) or (filterMode~=3 and IsA(target,"Model"))) then count+=1 end
	end
	status.Text=`{count} selected folders/models match the filter.`
end)
Connect(toggle.Click,function() widget.Enabled=not widget.Enabled end)
Connect(GetPropertyChangedSignal(widget,"Enabled"),function()
	if not widget.Enabled then 
		--#include<ExplorerIcons.StopDrag>
		dragTarget=0
		if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
		if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
		--\include
	end
	Preview()
	task.defer(RefreshImages)
end)
Connect(GetPropertyChangedSignal(scroller,"CanvasPosition"),RefreshImages)
Connect(GetPropertyChangedSignal(exportList,"CanvasPosition"),RefreshImages)
Connect(GetPropertyChangedSignal(exportList,"AbsoluteSize"),RefreshImages)
Connect(GetPropertyChangedSignal(scroller,"AbsoluteSize"),RefreshImages)
Connect(GetPropertyChangedSignal(grid,"AbsoluteContentSize"),RefreshImages)
Connect(GetPropertyChangedSignal(main,"Visible"),function() task.defer(RefreshImages) end)
Connect(Unloading,function()
	alive=false
	previewToken+=1
	if previewTask then task.cancel(previewTask); previewTask=nil end

	--#include<ExplorerIcons.StopDrag>
	dragTarget=0
	if dragConnection then dragConnection:Disconnect(); dragConnection=nil end
	if dragEndConnection then dragEndConnection:Disconnect(); dragEndConnection=nil end
	--\include

	editorChangeConnection:Disconnect()
	editorOpenConnection:Disconnect()
	editorCloseConnection:Disconnect()
	importDocument=nil
	exportDocument=nil
	if importScript then Destroy(importScript); importScript=nil end
	if exportScript then Destroy(exportScript); exportScript=nil end
	themeConnection:Disconnect()
	selectionConnection:Disconnect()
	Destroy(widget)
	Destroy(toolbar)
end)

--The setting is read once; all subsequent reads use the in-memory buffer.
--Stored bytes: u8 apply filter followed by the raw EILB library. Exports remain raw EILB.
local saved=plugin:GetSetting("YS_EILP")
if type(saved)=="string" then
	local decoded,data=pcall(Base64Decode,EncodingService,buffer.fromstring(saved))
	if decoded and buffer.len(data)>=9 then
		local filter=buffer.readu8(data,0)
		local incoming=buffer.create(buffer.len(data)-1)
		buffer.copy(incoming,0,data,1)

		--#include<ExplorerIcons.Validate>
		--Validate the whole input before changing the live buffer.
		local valid=buffer.len(incoming)>=8
		local count=0
		if valid then
			valid=buffer.readu32(incoming,0)==0x424C4945
			count=buffer.readu32(incoming,4)
			valid=valid and count<=(buffer.len(incoming)-8)//4
		end
		local cursor=8
		if valid then
			for _=1,count do
				if cursor+2>buffer.len(incoming) then valid=false; break end
				local packed=buffer.readu8(incoming,cursor)
				local nameLength=bit32.band(packed,127)
				local imageLength=buffer.readu8(incoming,cursor+1)
				local tintBytes=if packed>=128 then 3 else 0
				local finish=cursor+2+nameLength+imageLength+tintBytes
				if finish>buffer.len(incoming) or nameLength==0 or (imageLength==0 and tintBytes==0) then valid=false; break end
				local name=buffer.readstring(incoming,cursor+2,nameLength)
				if not utf8.len(name) then valid=false; break end
				if imageLength>0 then
					local image=buffer.readstring(incoming,cursor+2+nameLength,imageLength)
					if not utf8.len(image) or not (string.match(image,"^rbxassetid://%d+$") or string.match(image,"^rbxasset://[%w_/%-%.]+$") or string.match(image,"^rbxthumb://type=Asset&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarHeadShot&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=Avatar&id=%d+&w=150&h=150$") or string.match(image,"^rbxthumb://type=AvatarBust&id=%d+&w=150&h=150$")) then valid=false; break end
				end
				cursor=finish
			end
			valid=valid and cursor==buffer.len(incoming)
		end
		--\include

		if valid and filter>=1 and filter<=3 then
			library=incoming
			filterMode=filter
		else status.Text="Saved data is invalid; it has not been overwritten." end
	else status.Text="Saved data is invalid; it has not been overwritten." end
end

--#include<ExplorerIcons.TintForm>
swatch.BackgroundColor3=formTint
hexBox.Text="#"..ToHex(formTint)
checkMark.Visible=tintEnabled
checkStroke.Color=if tintEnabled then MainButtonColor else InputBorder
swatch.BackgroundTransparency=if tintEnabled then 0 else 0.65
hexBox.TextTransparency=if tintEnabled then 0 else 0.5
if idBox.Text=="" then if tintEnabled then
		preview.Image=folderIcon
		preview.ImageRectOffset=Vector2.zero
		preview.ImageRectSize=Vector2.zero
		preview.ImageColor3=formTint
	else preview.Image="" end
end
--\include

Refresh()
