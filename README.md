# Explorer Icon Library

<img src="logo.png" alt="#Include logo" width="128">

A Roblox Studio plugin for saving reusable Explorer icons and folder colors.

## Features

- Save, edit, search, and apply presets to selected Folders and Models.
- Combine an image with a folder tint, or save either separately.
- Resolve image, decal, and classic clothing IDs; use asset thumbnails for plugins and other asset types.
- Fall back to thumbnails when conversion or image loading fails.
- Export all presets or choose individual presets, with icon and color previews.
- Import by merging into the library or replacing it entirely.
- Binary/Base64 export by default, with optional JSON.
- Studio theme colors, rounded controls, and scrolling for small widgets.

## Installation

https://create.roblox.com/store/asset/116721106393621/Explorer-Icon-Library

or

1. Paste `ExplorerIconLibrary.luau` into a Script in Studio.
2. Right-click the Script and choose **Save as Local Plugin**.
3. Open **Plugins → Explorer Icons → Icon Library**.

## Usage

Enter an asset ID or Roblox link, optionally choose a folder tint, then save the preset. Select Folders or Models and click a preset to apply it. Tints apply only to Folders. Use **Copy from selection** to capture an existing look.

Import/export uses disabled temporary Script documents instead of large TextBoxes. Closing a document deletes its temporary Script. Studio may request script-editing permission.

## Storage

Settings use one key: `YS_EILP`, read once at startup. Binary records stay in buffers.

```text
[tint:1 | name length:7] [image URI length:8]
[name] [image URI] [optional RGB8]
```

## Credits

[real_ryanx](https://www.roblox.com/users/2671225556/profile) for the prototype

Names are limited to **127 UTF-8 bytes** and image URIs to **255 bytes**. Save and import reject overlong values without silently truncating them.
