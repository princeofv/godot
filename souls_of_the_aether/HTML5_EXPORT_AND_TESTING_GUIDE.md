# HTML5 Export and Testing Guide for "Souls of the Aether"

## HTML5 Support Implemented

We've implemented comprehensive HTML5 support for your game with the following features:

### 1. Core HTML5 Compatibility
- Custom HTML template with loading progress indicator
- Browser detection to optimize experience per browser
- Mobile detection with touch-friendly controls for mobile devices
- Full-screen toggle button

### 2. Save System
- Local storage-based save system for HTML5 browsers
- Automatic save data migration between platforms

### 3. Input Handling
- Virtual joystick and touch buttons for mobile devices
- Keyboard input handling for desktop browsers
- Event focus handling to pause game when browser tab loses focus

### 4. Performance Optimizations
- Audio initialization fixes for mobile browsers
- Resource management optimized for web

### 5. Testing Tools
- HTML5 compatibility test scene
- Automatic browser capabilities detection

## How to Export and Test

### Export Process

1. Open the Godot Engine editor
2. Select "Project" > "Export..." from the menu
3. Click on the "HTML5" preset
4. Click "Export Project..."
5. Choose a destination folder and click "Save"
6. Wait for the export to complete

### Testing Locally

To test your HTML5 export locally, you'll need a web server because browsers restrict loading files via file:// URLs. Use one of these methods:

#### Option 1: Python Simple HTTP Server
```
cd [your-export-directory]
python -m http.server 8000
```
Then open http://localhost:8000 in your browser

#### Option 2: VS Code Live Server Extension
If you have VS Code with the Live Server extension, right-click on your HTML file and select "Open with Live Server"

#### Option 3: Godot's built-in HTTP server
When exporting, check "Export with Debug" and Godot will start a local server automatically

### Mobile Testing

For testing on mobile devices:
1. Make sure your computer and mobile device are on the same network
2. Start a local server using one of the methods above
3. On your mobile device, open the browser and navigate to:
   `http://[your-computer-ip]:8000`
4. You may need to enable mobile device mode in your desktop browser for initial testing

## Common Issues and Fixes

### Audio Not Playing
- Audio playback in browsers requires user interaction first
- Solution: We've implemented an audio unlock system on first click

### Touch Controls Not Working
- Mobile detection might fail on some browsers
- Solution: Force touch controls by adding "?touch=true" to the URL

### Game Freezes When Switching Tabs
- This is intentional - the game pauses when the tab loses focus
- It resumes automatically when you return to the tab

### Local Storage Not Working
- Some browsers block local storage in private browsing mode
- Solution: We display a warning when save data cannot be stored

## HTML5 Testing Scene

We've created a special testing scene to validate HTML5 compatibility:
- Path: `res://scenes/tests/HTML5TestScene.tscn`
- Run this scene to perform automated tests of HTML5 features
- It will validate audio, storage, input, and performance

## Distribution

Once tested, you can distribute your HTML5 game by:

1. Uploading the exported files to a web server
2. Configuring your web server with proper MIME types:
   - `.wasm` files: `application/wasm`
   - `.pck` files: `application/octet-stream`

3. Consider using a CDN for better loading performance
4. Enable HTTP compression on your server for faster loading

## Resources

- [Godot HTML5 Documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
- [HTML5 Game Distribution Platforms](https://itch.io/, https://gamejolt.com/, etc.)
- [Browser Feature Compatibility](https://caniuse.com/)

---

Remember to test thoroughly across different browsers and devices before final release!