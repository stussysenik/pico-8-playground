// ============================================================================
// CRT Scanline Effect — "The Dawn" Era Background Shader
// ============================================================================
// Recreates the look of a 1970s-80s CRT monitor with green phosphor display.
// This is the kind of screen you'd see on a TI terminal or early Apple II.
//
// Techniques used:
//   - Scanline overlay: dark horizontal bands every few pixels
//   - Barrel distortion: slight curvature like a real CRT tube
//   - Green phosphor glow: bloom effect on the green channel
//   - Flicker/noise: subtle random brightness variation
//
// WebGPU Concept: This shader pair (vertex + fragment) runs on the GPU.
// The vertex shader positions a full-screen quad. The fragment shader
// runs once per pixel, computing the CRT effect procedurally.
// ============================================================================

// Uniforms are values sent from JavaScript each frame.
// They let us animate the shader over time and adapt to screen size.
struct Uniforms {
    time: f32,           // Elapsed time in seconds (drives animation)
    resolution: vec2f,   // Canvas width and height in pixels
    era_progress: f32,   // 0.0 = fully in this era, 1.0 = transitioning out
    padding: f32,        // Alignment padding (WebGPU requires 16-byte alignment)
}

@group(0) @binding(0) var<uniform> uniforms: Uniforms;

// Vertex output — data passed from vertex shader to fragment shader.
// The GPU interpolates these values across each triangle.
struct VertexOutput {
    @builtin(position) position: vec4f,  // Clip-space position (required)
    @location(0) uv: vec2f,             // Texture coordinates (0..1)
}

// ---- Vertex Shader ----
// Draws a full-screen triangle pair (quad) using vertex index tricks.
// No vertex buffer needed — we generate positions from the vertex ID.
// This is a common WebGPU pattern for full-screen post-processing.
@vertex
fn vs_main(@builtin(vertex_index) vertex_index: u32) -> VertexOutput {
    var out: VertexOutput;

    // Generate a full-screen quad from 6 vertices (2 triangles).
    // Positions map to clip space: (-1,-1) bottom-left to (1,1) top-right.
    var positions = array<vec2f, 6>(
        vec2f(-1.0, -1.0),  // Triangle 1
        vec2f( 1.0, -1.0),
        vec2f(-1.0,  1.0),
        vec2f(-1.0,  1.0),  // Triangle 2
        vec2f( 1.0, -1.0),
        vec2f( 1.0,  1.0),
    );

    let pos = positions[vertex_index];
    out.position = vec4f(pos, 0.0, 1.0);

    // Convert from clip space (-1..1) to UV space (0..1).
    // UV (0,0) is top-left, (1,1) is bottom-right.
    out.uv = pos * 0.5 + 0.5;

    return out;
}

// ---- Helper Functions ----

// Attempt at pseudo-random hash for noise generation.
// Takes a 2D coordinate, returns a "random" float in 0..1.
// This is a common shader trick — not truly random, but looks random enough.
fn hash(p: vec2f) -> f32 {
    let k = vec2f(127.1, 311.7);
    let d = dot(p, k);
    return fract(sin(d) * 43758.5453);
}

// Barrel distortion simulates CRT screen curvature.
// Real CRT tubes are convex glass — the image bows outward at edges.
// amount controls distortion strength (0.0 = none, higher = more curved).
fn barrel_distort(uv: vec2f, amount: f32) -> vec2f {
    // Center UV at (0,0) so distortion radiates from center
    let centered = uv - 0.5;

    // Distance from center — edges have larger offset
    let dist = dot(centered, centered);

    // Apply radial distortion: push pixels outward proportional to distance^2
    let distorted = centered * (1.0 + amount * dist);

    return distorted + 0.5;
}

// ---- Fragment Shader ----
// Runs once per pixel. Computes the final color including all CRT effects.
@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4f {
    let time = uniforms.time;
    let res = uniforms.resolution;

    // Step 1: Apply barrel distortion to simulate curved CRT glass
    let distort_strength = 0.15;
    let uv = barrel_distort(in.uv, distort_strength);

    // If UV goes outside 0..1 after distortion, we're "off the screen"
    // Real CRTs have a black bezel around the curved display area
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
        return vec4f(0.0, 0.0, 0.0, 1.0);
    }

    // Step 2: Base pattern — a slowly shifting grid of phosphor dots
    // On real CRTs, the image is made of tiny phosphor dots that glow
    let grid_x = sin(uv.x * 120.0 + time * 0.3) * 0.5 + 0.5;
    let grid_y = sin(uv.y * 80.0 - time * 0.2) * 0.5 + 0.5;
    let pattern = grid_x * grid_y;

    // Gentle wave distortion — simulates electromagnetic interference
    let wave = sin(uv.y * 40.0 + time * 2.0) * 0.003;
    let uv_shifted = vec2f(uv.x + wave, uv.y);

    // Step 3: Green phosphor base color
    // TI calculators and early terminals used green phosphor CRTs
    // The color varies slightly based on position for visual interest
    let base_green = 0.08 + pattern * 0.06;
    let bright_green = 0.15 + pattern * 0.1;

    // Add some floating "data" patterns — like text scrolling on an old terminal
    let text_row = floor(uv_shifted.y * 32.0);
    let text_col = floor(uv_shifted.x * 48.0);
    let char_hash = hash(vec2f(text_row, text_col + floor(time * 0.5)));
    let is_text = step(0.7, char_hash);  // ~30% of cells have "text"
    let text_brightness = is_text * 0.12 * (0.8 + 0.2 * sin(time * 3.0 + text_row));

    // Step 4: Scanline overlay
    // Real CRTs draw one horizontal line at a time. Between lines,
    // there's a slight dark gap. This creates the classic scanline look.
    let pixel_y = uv.y * res.y;
    let scanline_period = 3.0;  // Dark line every 3 pixels
    let scanline = 0.7 + 0.3 * cos(pixel_y * 3.14159 / scanline_period);

    // Step 5: Noise/flicker
    // Analog signals had noise. CRTs flickered slightly at their refresh rate.
    let noise = hash(vec2f(uv.x * res.x, uv.y * res.y + time * 60.0));
    let flicker = 0.95 + 0.05 * sin(time * 120.0);  // 60Hz flicker

    // Step 6: Vignette — darken the edges like a real CRT
    // The electron beam is strongest at center, weaker at edges
    let vignette_center = uv - 0.5;
    let vignette = 1.0 - dot(vignette_center, vignette_center) * 1.5;
    let vignette_clamped = clamp(vignette, 0.0, 1.0);

    // Step 7: Compose final color
    // Combine all effects into the final green phosphor color
    let green_intensity = (base_green + text_brightness)
                          * scanline
                          * flicker
                          * vignette_clamped
                          + noise * 0.015;  // Subtle noise floor

    // Phosphor glow: green channel dominant, slight blue/red bleed
    // Real green phosphors aren't pure green — they have a warm tint
    let r = green_intensity * 0.2;    // Slight warm bleed
    let g = green_intensity * 1.0;    // Primary green
    let b = green_intensity * 0.3;    // Slight cyan bleed

    // Bloom/glow effect: bright areas bleed into neighbors
    // We approximate this by adding a soft glow based on brightness
    let bloom = max(green_intensity - 0.12, 0.0) * 0.5;
    let final_r = r + bloom * 0.1;
    let final_g = g + bloom * 0.8;
    let final_b = b + bloom * 0.2;

    return vec4f(final_r, final_g, final_b, 1.0);
}
