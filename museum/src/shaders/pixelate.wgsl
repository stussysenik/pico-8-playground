// ============================================================================
// Pixel Dissolution Transition Shader
// ============================================================================
// This shader handles the visual transition between museum eras.
// As the user scrolls from one era to the next, pixels break apart
// and reassemble in the new era's color palette.
//
// The `progress` uniform controls the transition:
//   0.0 = Source era fully visible
//   0.5 = Maximum pixel dissolution (image in scattered blocks)
//   1.0 = Target era fully assembled
//
// WebGPU Concept: Uniforms are small buffers that change each frame.
// Here we pass the transition progress and color palettes for both eras.
// The fragment shader samples these to compute per-pixel transitions.
// ============================================================================

struct Uniforms {
    time: f32,                // Elapsed time for animation wobble
    progress: f32,            // Transition progress: 0.0 to 1.0
    resolution: vec2f,        // Canvas dimensions in pixels
    source_bg: vec4f,         // Background color of the source era
    source_accent: vec4f,     // Accent color of the source era
    target_bg: vec4f,         // Background color of the target era
    target_accent: vec4f,     // Accent color of the target era
}

@group(0) @binding(0) var<uniform> uniforms: Uniforms;

struct VertexOutput {
    @builtin(position) position: vec4f,
    @location(0) uv: vec2f,
}

// Full-screen quad — same technique as the CRT shader.
// Two triangles cover the entire viewport.
@vertex
fn vs_main(@builtin(vertex_index) vi: u32) -> VertexOutput {
    var out: VertexOutput;
    var positions = array<vec2f, 6>(
        vec2f(-1.0, -1.0), vec2f(1.0, -1.0), vec2f(-1.0, 1.0),
        vec2f(-1.0,  1.0), vec2f(1.0, -1.0), vec2f( 1.0, 1.0),
    );
    let pos = positions[vi];
    out.position = vec4f(pos, 0.0, 1.0);
    out.uv = pos * 0.5 + 0.5;
    return out;
}

// Pseudo-random hash — maps 2D coordinate to "random" 0..1 value.
fn hash2(p: vec2f) -> f32 {
    let h = dot(p, vec2f(127.1, 311.7));
    return fract(sin(h) * 43758.5453123);
}

// 2D noise using bilinear interpolation of hash values.
// Creates smooth random patterns for organic-looking dissolution.
fn noise2d(p: vec2f) -> f32 {
    let i = floor(p);
    let f = fract(p);

    // Sample hash at 4 surrounding integer points
    let a = hash2(i);
    let b = hash2(i + vec2f(1.0, 0.0));
    let c = hash2(i + vec2f(0.0, 1.0));
    let d = hash2(i + vec2f(1.0, 1.0));

    // Smooth interpolation (Hermite curve) — avoids blocky artifacts
    let u = f * f * (3.0 - 2.0 * f);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// ---- Fragment Shader ----
// Computes the pixel dissolution transition effect.
@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4f {
    let uv = in.uv;
    let progress = uniforms.progress;
    let time = uniforms.time;

    // === Phase 1: Determine block size based on progress ===
    // At progress 0.0: tiny blocks (high resolution, looks normal)
    // At progress 0.5: largest blocks (maximum pixelation)
    // At progress 1.0: tiny blocks again (resolved to new image)
    //
    // The smoothstep creates a bell curve peaking at 0.5
    let dissolve_amount = 1.0 - abs(progress - 0.5) * 2.0;  // 0 at edges, 1 at center
    let min_block = 1.0;   // Smallest block = 1 pixel (no pixelation)
    let max_block = 64.0;  // Largest block at peak dissolution
    let block_size = mix(min_block, max_block, dissolve_amount * dissolve_amount);

    // === Phase 2: Snap UV to block grid ===
    // This creates the pixelation effect — many pixels share the same color
    let pixel_count = uniforms.resolution / block_size;
    let block_uv = floor(uv * pixel_count) / pixel_count;
    let block_center = block_uv + 0.5 / pixel_count;

    // === Phase 3: Per-block random offset ===
    // Each block gets a random "shake" that increases with dissolution
    // This makes blocks appear to scatter rather than just resize
    let block_id = floor(uv * pixel_count);
    let rand_offset = vec2f(
        hash2(block_id) - 0.5,
        hash2(block_id + vec2f(42.0, 0.0)) - 0.5
    );
    let shake_amount = dissolve_amount * 0.05;
    let shaken_uv = block_center + rand_offset * shake_amount;

    // === Phase 4: Color mixing between eras ===
    // Before midpoint: source era dominates
    // After midpoint: target era dominates
    let mix_factor = smoothstep(0.3, 0.7, progress);

    // Generate era-specific patterns
    // Source era pattern: grid-like (representing pixels/calculators)
    let src_pattern = sin(shaken_uv.x * 20.0) * sin(shaken_uv.y * 20.0);
    let src_color = mix(
        uniforms.source_bg.rgb,
        uniforms.source_accent.rgb,
        clamp(src_pattern * 0.5 + 0.3, 0.0, 1.0)
    );

    // Target era pattern: slightly different frequency
    let tgt_pattern = sin(shaken_uv.x * 25.0 + 1.0) * sin(shaken_uv.y * 25.0 + 1.0);
    let tgt_color = mix(
        uniforms.target_bg.rgb,
        uniforms.target_accent.rgb,
        clamp(tgt_pattern * 0.5 + 0.3, 0.0, 1.0)
    );

    // Blend source and target based on progress
    var color = mix(src_color, tgt_color, mix_factor);

    // === Phase 5: Block edge highlighting ===
    // During dissolution, highlight block boundaries for a "digital" feel
    let block_local = fract(uv * pixel_count);
    let edge_dist = min(
        min(block_local.x, 1.0 - block_local.x),
        min(block_local.y, 1.0 - block_local.y)
    );
    let edge_glow = (1.0 - smoothstep(0.0, 0.1, edge_dist)) * dissolve_amount * 0.3;
    let accent = mix(uniforms.source_accent.rgb, uniforms.target_accent.rgb, mix_factor);
    color = color + accent * edge_glow;

    // === Phase 6: Noise sparkle during transition ===
    // Random bright pixels that appear during dissolution — like data transferring
    let sparkle_threshold = 1.0 - dissolve_amount * 0.15;
    let sparkle = step(sparkle_threshold, hash2(block_id + vec2f(time * 10.0, 0.0)));
    color = color + accent * sparkle * dissolve_amount * 0.5;

    return vec4f(color, 1.0);
}
