# HTML5 Export Guide for Souls of the Aether

This guide will walk you through the process of exporting your game to HTML5 for web browser play.

## Prerequisites

1. Make sure you have the latest version of Godot Engine installed
2. Ensure you have properly configured your project for HTML5 export (already done)
3. The game should be tested and working correctly in the Godot editor

## Export Steps

1. Open your project in the Godot Engine editor
2. Go to `Project` > `Export...` in the top menu
3. In the Export window, you should see the "HTML5" preset that's already configured
4. Click on the "Export Project..." button
5. Choose a folder where you want to export the game (the default is set to "export/html5/")
6. Click "Save" to start the export process
7. Wait for the export to complete - this may take a few minutes depending on your project size

## Export Files

After exporting, you should see the following files in your export folder:
- `souls_of_the_aether.html` - The main HTML file that loads your game
- `souls_of_the_aether.js` - The JavaScript code for your game
- `souls_of_the_aether.wasm` - WebAssembly binary containing your game code
- `souls_of_the_aether.pck` - Package containing your game resources

## Testing Your HTML5 Export

To test your HTML5 export:
1. You'll need a web server to serve the files (browsers have security restrictions for local files)
2. You can use a simple Python HTTP server by running:
   - Navigate to your export directory in a terminal
   - Run `python -m http.server 8000`
   - Open `http://localhost:8000/souls_of_the_aether.html` in your browser

## Web Server Configuration Notes

For proper hosting on a web server:
1. Configure the server to use proper MIME types:
   - `.wasm` files should be served with the `application/wasm` MIME type
   - `.pck` files should be served with the `application/octet-stream` MIME type
2. Enable HTTP compression for faster loading
3. Consider using a Content Delivery Network (CDN) for better performance

## Optimization Tips for HTML5

1. Compress textures when possible to reduce file size
2. Minimize the use of large audio files
3. Use texture atlases to reduce draw calls
4. Consider implementing a loading screen for larger games
5. Test on different browsers (Chrome, Firefox, Safari) to ensure compatibility

## Common HTML5 Export Issues and Solutions

1. Audio not working in some browsers
   - Solution: Use the `SceneTree.set_audio_mode(SceneTree.AUDIO_MODE_MIX_TARGET)` method

2. Game performance issues
   - Solution: Reduce particle effects, simplify shaders, and optimize resource usage

3. Loading takes too long
   - Solution: Implement asset streaming or a progressive loading system

4. Input handling issues on mobile browsers
   - Solution: Implement custom touch controls for mobile devices

Remember to thoroughly test your HTML5 export on different browsers and devices before publishing it online.