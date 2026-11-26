# LoveScale

A lightweight resolution scaling library for [LÖVE](https://love2d.org/) that allows you to develop games using a fixed virtual resolution while automatically adapting to different window sizes.
**This library is on its very early stages and will be subject to change**

## Features

- **Virtual Resolution** – Set a fixed resolution for your game.
- **Letterbox Scaling** – Maintains aspect ratio with black bars when necessary.
- **Stretch Scaling** – Stretches the game to fill the entire window.
- **Mouse Conversion** – Convert real mouse coordinates to virtual game coordinates.
- **Bounds Checking** – Check whether the mouse is inside the game area.
- **Coordinate Clamping** – Keep positions within the virtual resolution.
- **Scissor Management** – Automatically clips drawing to the virtual game area.

## Installation

Download `lovescale.lua` and place it inside your project.

```lua
local lovescale = require("lovescale")
```

## Basic Usage

Initialize LoveScale in `love.load()`:

```lua
function love.load()
    lovescale.setVirtualResolution(1280, 720)
    lovescale.setScalingMode("letterbox")
end
```

Wrap your drawing code with `beginDraw()` and `endDraw()`:

```lua
function love.draw()
    lovescale.beginDraw()

    -- Draw your game here using virtual coordinates

    lovescale.endDraw()
end
```

Update the scaling whenever the window is resized:

```lua
function love.resize(w, h)
    lovescale.update(w, h)
end
```

## Scaling Modes

| Mode | Description |
|---|---|
| `letterbox` | Maintains aspect ratio and adds empty space when necessary. |
| `stretch` | Stretches the game to fill the entire window. |

```lua
lovescale.setScalingMode("stretch")
```

## Utility Functions

### Coordinate Clamping

Clamp coordinates to keep them within the virtual resolution.

```lua
local x, y = lovescale.clamp(x, y)
```

### Point Clamping

Clamp an object's position while accounting for its width and height, ensuring the entire object stays within the virtual bounds.

```lua
local x, y = lovescale.clampPointToBounds(x, y, objectWidth, objectHeight)
```

### Mouse Position

Get the current mouse position converted to virtual game coordinates.

```lua
local x, y = lovescale.mousePosition()
```

### Bounds Checking

Check whether a coordinate is inside the virtual game area.

```lua
if lovescale.isInsideGame(x, y) then
    -- Position is inside the game
end
```

### Window Information

Retrieve information about the current scaling configuration.

```lua
local info = lovescale.getInfo()

print(info.virtualWidth)
print(info.virtualHeight)
print(info.scale)
print(info.offsetX)
print(info.offsetY)
```

## API Reference

All functions are accessed through the LoveScale module:

```lua
local lovescale = require("lovescale")
```

### `setVirtualResolution(width, height)`

Sets the virtual resolution used by LoveScale.

| Parameter | Type | Description |
|---|---|---|
| `width` | number | Virtual screen width. |
| `height` | number | Virtual screen height. |

**Returns:** Nothing.

**Example:**

```lua
lovescale.setVirtualResolution(1280, 720)
```

Both dimensions must be positive numbers. Calling this function automatically recalculates the scaling values.

### `setBackgroundColor(r, g, b, a)`

Sets the background color used when clearing the screen in `beginDraw()`.

| Parameter | Type | Description |
|---|---|---|
| `r` | number | Red component (0–1). |
| `g` | number | Green component (0–1). |
| `b` | number | Blue component (0–1). |
| `a` | number? | Alpha component (0–1). Defaults to `1`. |

**Returns:** Nothing.

**Example:**

```lua
lovescale.setBackgroundColor(0.1, 0.1, 0.15)
```

### `setScalingMode(mode)`

Sets how the virtual resolution adapts to the actual window size.

| Parameter | Type | Description |
|---|---|---|
| `mode` | string | Either `"letterbox"` or `"stretch"`. |

**Returns:** Nothing.

**Scaling modes:**

- `letterbox` – Maintains the aspect ratio and adds empty space where necessary.
- `stretch` – Stretches the game to fill the entire window.

**Example:**

```lua
lovescale.setScalingMode("letterbox")
```

### `update(actualWidth, actualHeight)`

Recalculates scaling factors and offsets based on the actual window dimensions.

| Parameter | Type | Description |
|---|---|---|
| `actualWidth` | number? | Actual window width. Defaults to `love.graphics.getWidth()`. |
| `actualHeight` | number? | Actual window height. Defaults to `love.graphics.getHeight()`. |

**Returns:** Nothing.

**Example:**

```lua
function love.resize(w, h)
    lovescale.update(w, h)
end
```

You can also call it manually:

```lua
lovescale.update(1920, 1080)
```

This function is automatically called when changing the virtual resolution or scaling mode.

### `beginDraw()`

Begins drawing using the virtual resolution.

It clears the screen using the configured background color, applies scaling and translation, and enables scissor clipping to the virtual game area.

**Parameters:** None.

**Returns:** Nothing.

**Example:**

```lua
function love.draw()
    lovescale.beginDraw()

    love.graphics.rectangle("fill", 100, 100, 200, 100)

    lovescale.endDraw()
end
```

All drawing between `beginDraw()` and `endDraw()` uses virtual coordinates.

### `endDraw()`

Ends virtual resolution drawing and restores the previous graphics transformation and scissor state.

**Parameters:** None.

**Returns:** Nothing.

**Example:**

```lua
lovescale.beginDraw()

-- Draw your game here

lovescale.endDraw()
```

Must be called after `beginDraw()`. Calling it without an active drawing session raises an error.

### `toGame(x, y)`

Converts actual window coordinates into virtual game coordinates.

| Parameter | Type | Description |
|---|---|---|
| `x` | number | Actual window X coordinate. |
| `y` | number | Actual window Y coordinate. |

**Returns:**

| Value | Type | Description |
|---|---|---|
| `gameX` | number or nil | Virtual X coordinate. |
| `gameY` | number or nil | Virtual Y coordinate. |

Returns `nil, nil` if the scaling factors are invalid.

**Example:**

```lua
local gameX, gameY = lovescale.toGame(640, 360)
```

Useful for converting mouse positions, touch input, or other window-space coordinates.

### `isInsideGame(x, y)`

Checks whether actual window coordinates fall inside the virtual game area.

| Parameter | Type | Description |
|---|---|---|
| `x` | number | Actual window X coordinate. |
| `y` | number | Actual window Y coordinate. |

**Returns:** Boolean.

- `true` – The position is inside the virtual game area.
- `false` – The position is outside the virtual game area.

**Example:**

```lua
if lovescale.isInsideGame(love.mouse.getX(), love.mouse.getY()) then
    print("Mouse is inside the game!")
end
```

### `mousePosition()`

Returns the current mouse position converted into virtual game coordinates.

**Parameters:** None.

**Returns:**

| Value | Type | Description |
|---|---|---|
| `x` | number or nil | Virtual mouse X coordinate. |
| `y` | number or nil | Virtual mouse Y coordinate. |

**Example:**

```lua
local mouseX, mouseY = lovescale.mousePosition()

if mouseX and mouseY then
    love.graphics.circle("fill", mouseX, mouseY, 10)
end
```

### `clamp(x, y)`

Clamps coordinates to stay within the virtual resolution.

| Parameter | Type | Description |
|---|---|---|
| `x` | number | X coordinate. |
| `y` | number | Y coordinate. |

**Returns:**

| Value | Type | Description |
|---|---|---|
| `x` | number | Clamped X coordinate. |
| `y` | number | Clamped Y coordinate. |

**Example:**

```lua
player.x, player.y = lovescale.clamp(player.x, player.y)
```

Coordinates are restricted between `0` and the virtual width and height.

### `clampPointToBounds(x, y, width, height)`

Clamps an object's position while accounting for its dimensions, ensuring the entire object stays inside the virtual resolution.
This assumes that the object's X and Y coordinates are its left-upper most point.

| Parameter | Type | Description |
|---|---|---|
| `x` | number | Object X coordinate. |
| `y` | number | Object Y coordinate. |
| `width` | number? | Object width. Defaults to `0`. |
| `height` | number? | Object height. Defaults to `0`. |

**Returns:**

| Value | Type | Description |
|---|---|---|
| `x` | number | Clamped X coordinate. |
| `y` | number | Clamped Y coordinate. |

**Example:**

```lua
player.x, player.y = lovescale.clampPointToBounds(
    player.x,
    player.y,
    player.width,
    player.height
)
```

### `getInfo()`

Returns a table containing information about the current virtual resolution and scaling configuration.

**Parameters:** None.

**Returns:** Table.

| Field | Type | Description |
|---|---|---|
| `virtualWidth` | number | Configured virtual width. |
| `virtualHeight` | number | Configured virtual height. |
| `actualWidth` | number | Actual window width. |
| `actualHeight` | number | Actual window height. |
| `scalingMode` | string | Current scaling mode. |
| `scale` | number | Primary scaling factor (same as `scaleX`). |
| `scaleX` | number | Horizontal scaling factor. |
| `scaleY` | number | Vertical scaling factor. |
| `offsetX` | number | Horizontal letterbox offset. |
| `offsetY` | number | Vertical letterbox offset. |

**Example:**

```lua
local info = lovescale.getInfo()

print("Virtual Resolution:", info.virtualWidth, info.virtualHeight)
print("Window Resolution:", info.actualWidth, info.actualHeight)
print("Scaling Mode:", info.scalingMode)
print("Scale:", info.scale)
```

## Notes


### Planned Features

- [ ] Give me ideas

### Known Issues

- Visual artifacts when resizing a window by dragging from corners.

### Additional Notes

- Yes, this README was made with help from AI but still human verified.

## License

MIT License
