# dynamic-wasm-dom

A work-in-progress (WIP) dynamic DOM implementation for WebAssembly using Zig.

## Overview

`zig-dynamic-dom` is a lightweight library designed to build dynamic web interfaces from Zig. It draws inspiration from **Angular's** architecture, particularly its dependency injection principles and component factory pattern, signals and lview, to provide a structured way to manage the DOM via WASM.

## Architecture

- **Generic Core**: Everything under `src/` is built to be a reusable library, providing the base `Component` traits and `Factory` logic.
- **Factory Pattern**: Components are registered to a central `Factory`, allowing for dynamic mounting based on string identifiers (e.g., `"counter"`, `"button"`).
- **Emscripten Integration**: Uses Emscripten's HTML5 headers and JS injection to bridge the gap between Zig and the browser's DOM.

## Getting Started
### Prerequisites
Zig 0.15.2
Emscripten SDK
### Build
To compile the project to WebAssembly:

```sh
zig build -Doptimize=ReleaseFast
```

The output will be generated in zig-out, including main.mjs, main.wasm, and index.html.

Run with
```sh
emrun zig-out/index.html
```

### Development Status
This project is currently a WIP. Future goals include:

Advanced change detection.
Unified state management.
More robust event handling.

### License
MIT