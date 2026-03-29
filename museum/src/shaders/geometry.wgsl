// ============================================================================
// Animated Symmetric Geometry — Frontier Room Shader Demo
// ============================================================================
// Renders rotating, nested regular polygons using signed distance functions
// (SDFs). Each polygon is slightly rotated relative to the previous one,
// creating a mesmerizing spiraling tunnel effect.
//
// Features:
//   - Polygon morph: triangle -> square -> pentagon -> hexagon -> ...
//   - Nested layers with incremental rotation
//   - Breathing/pulsing scale animation
//   - Bloom/glow on polygon edges
//   - Time-based color cycling through neon palette
//
// WebGPU Concept: Signed Distance Functions (SDFs) are a powerful technique
// for rendering shapes on the GPU. Instead of using vertices and triangles,
// we compute the distance from each pixel to the nearest shape edge.
// This lets us render perfect, infinitely smooth shapes with glow effects.
// ============================================================================

struct Uniforms {
    time: f32,
    resolution: vec2f,
    padding: f32,
}

@group(0) @binding(0) var<uniform> uniforms: Uniforms;

struct VertexOutput {
    @builtin(position) position: vec4f,
    @location(0) uv: vec2f,
}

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

// ---- Constants ----
const PI: f32 = 3.14159265;
const TAU: f32 = 6.28318530;

// ---- SDF: Regular Polygon ----
// Computes the signed distance from point p to a regular polygon.
// Negative = inside the polygon, positive = outside.
// n = number of sides, r = circumradius (distance from center to vertex).
//
// Algorithm: Exploit the polygon's rotational symmetry.
// Fold the point into a single "wedge" using modular arithmetic on the angle,
// then compute the distance to one edge.
fn sdf_polygon(p: vec2f, n: f32, r: f32) -> f32 {
    // Angle of the point relative to center
    let angle = atan2(p.y, p.x);

    // Fold into one wedge of the polygon using modular arithmetic
    // Each wedge spans TAU/n radians
    let wedge = TAU / n;
    let half_wedge = wedge * 0.5;

    // Fold angle into range [-half_wedge, half_wedge]
    // This maps every wedge to the same reference wedge
    let folded_angle = ((angle % wedge) + wedge) % wedge - half_wedge;

    // Distance from center
    let dist = length(p);

    // Convert to Cartesian in the folded wedge
    let folded = vec2f(cos(folded_angle), abs(sin(folded_angle))) * dist;

    // The polygon edge in this wedge is a line at x = r * cos(half_wedge)
    // Distance to this line:
    let edge_x = r * cos(half_wedge);
    let edge_normal = vec2f(cos(half_wedge), sin(half_wedge));

    return dot(folded, edge_normal) - r * cos(half_wedge);
}

// 2D rotation matrix application
fn rotate2d(p: vec2f, angle: f32) -> vec2f {
    let c = cos(angle);
    let s = sin(angle);
    return vec2f(p.x * c - p.y * s, p.x * s + p.y * c);
}

// Neon color palette — same cosine palette technique as fractal shader
fn neon_palette(t: f32) -> vec3f {
    let a = vec3f(0.5, 0.5, 0.5);
    let b = vec3f(0.5, 0.5, 0.5);
    let c = vec3f(1.0, 1.0, 0.5);
    let d = vec3f(0.8, 0.2, 0.5);
    return a + b * cos(TAU * (c * t + d));
}

// ---- Fragment Shader ----
@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4f {
    let time = uniforms.time;
    let res = uniforms.resolution;
    let aspect = res.x / res.y;

    // Map UV to centered coordinates with aspect correction
    var p = (in.uv - 0.5) * 2.0;
    p.x *= aspect;

    // === Polygon parameters ===
    // The number of sides smoothly morphs over time: 3 -> 4 -> 5 -> 6 -> 7 -> 8
    // We use the floor for the actual polygon and the fract for glow interpolation
    let sides_float = 3.0 + (sin(time * 0.3) * 0.5 + 0.5) * 5.0;  // 3 to 8
    let sides = floor(sides_float);

    // Breathing/pulsing scale — the whole pattern expands and contracts
    let breath = 1.0 + sin(time * 0.8) * 0.1;

    // === Render nested polygon layers ===
    // We draw 12 concentric polygons, each slightly rotated
    var color = vec3f(0.0);  // Start with black background
    let num_layers = 12;

    for (var i = 0; i < num_layers; i = i + 1) {
        let layer = f32(i);
        let layer_norm = layer / f32(num_layers);  // 0..1

        // Each layer has a different radius (largest to smallest)
        let radius = (1.0 - layer_norm) * 0.9 * breath;

        // Each layer is rotated slightly more than the previous
        // This creates the spiral tunnel effect
        let rotation = time * (0.2 + layer_norm * 0.3) + layer * 0.15;
        let rotated_p = rotate2d(p, rotation);

        // Compute SDF for this layer's polygon
        let d = sdf_polygon(rotated_p, sides, radius);

        // === Edge glow ===
        // We want bright lines at the polygon edges (where d ~ 0)
        // and the glow falls off with distance from the edge
        let edge_width = 0.008;
        let glow_width = 0.06;

        // Sharp edge line
        let edge = 1.0 - smoothstep(0.0, edge_width, abs(d));

        // Soft glow around edge
        let glow = exp(-abs(d) * 25.0) * 0.6;

        // Color for this layer — each layer gets a different hue
        let hue = layer_norm + time * 0.1;
        let layer_color = neon_palette(hue);

        // Accumulate: inner layers are drawn on top of outer ones
        color = color + layer_color * (edge + glow) * (0.5 + 0.5 * (1.0 - layer_norm));
    }

    // === Center glow ===
    // A bright spot at the center adds depth — like looking down a tunnel
    let center_dist = length(p);
    let center_glow = exp(-center_dist * center_dist * 8.0) * 0.3;
    let center_color = neon_palette(time * 0.15);
    color = color + center_color * center_glow;

    // === Outer vignette ===
    // Darken edges for focus
    let vignette = 1.0 - smoothstep(0.5, 1.5, center_dist);
    color = color * vignette;

    // === Background subtle grid ===
    // Faint grid lines in the background for depth
    let grid = sin(p.x * 30.0) * sin(p.y * 30.0);
    let grid_line = smoothstep(0.98, 1.0, abs(grid));
    color = color + vec3f(0.0, 0.02, 0.01) * grid_line;

    // Tone mapping — prevent over-bright values while keeping HDR feel
    color = color / (color + vec3f(1.0));

    return vec4f(color, 1.0);
}
