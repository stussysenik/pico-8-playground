// ============================================================================
// Real-Time Mandelbrot Fractal — Frontier Room Shader Demo
// ============================================================================
// The Mandelbrot set is the most famous fractal in mathematics.
// It's defined by iterating z = z^2 + c for each point c in the complex plane.
// If the iteration stays bounded (|z| < 2), the point is "in the set."
//
// This shader computes the fractal entirely on the GPU — every pixel runs
// the iteration independently and in parallel. A modern GPU can evaluate
// millions of pixels simultaneously, making real-time fractal zoom possible.
//
// The shader auto-zooms into a visually interesting region of the fractal,
// revealing the infinite self-similar detail that makes fractals famous.
//
// WebGPU Concept: This is a render pipeline (vertex + fragment) shader.
// The fragment shader does the heavy lifting — running up to 500 iterations
// per pixel. On a GPU with thousands of cores, this is fast.
// ============================================================================

struct Uniforms {
    time: f32,          // Elapsed seconds — drives the auto-zoom
    resolution: vec2f,  // Canvas size in pixels
    padding: f32,       // 16-byte alignment padding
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

// ---- Color Palette ----
// Maps iteration count to a neon color using cosine-based palettes.
// This technique (by Inigo Quilez) produces smooth, cycling color gradients.
// The formula is: color = a + b * cos(2pi * (c * t + d))
// Different a/b/c/d vectors create different color schemes.
fn palette(t: f32) -> vec3f {
    // Neon palette: cycles through cyan, magenta, gold, lime
    let a = vec3f(0.5, 0.5, 0.5);
    let b = vec3f(0.5, 0.5, 0.5);
    let c = vec3f(1.0, 1.0, 1.0);
    let d = vec3f(0.0, 0.33, 0.67);

    return a + b * cos(6.28318 * (c * t + d));
}

// ---- Fragment Shader ----
@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4f {
    let time = uniforms.time;
    let res = uniforms.resolution;

    // === Auto-zoom target ===
    // We zoom into the "Seahorse Valley" region of the Mandelbrot set,
    // located near (-0.745, 0.186). This area has beautiful spiral structures.
    let target = vec2f(-0.7453, 0.1862);

    // Zoom level increases exponentially over time.
    // Every ~15 seconds, we zoom 10x deeper into the fractal.
    // The modulo creates a repeating zoom cycle.
    let zoom_cycle = 20.0;
    let t = time % zoom_cycle;  // Use modulo operator instead
    let zoom = pow(2.0, t * 1.5);  // Exponential zoom

    // === Map pixel to complex plane coordinate ===
    // Each pixel represents a point 'c' in the complex number plane.
    // The zoom and center determine which region we're viewing.
    let aspect = res.x / res.y;
    let scale = 2.0 / zoom;

    // Map UV (0..1) to complex plane coordinates centered on target
    let c = vec2f(
        (in.uv.x - 0.5) * scale * aspect + target.x,
        (in.uv.y - 0.5) * scale + target.y
    );

    // === Mandelbrot iteration ===
    // The core algorithm: z(n+1) = z(n)^2 + c
    // Starting with z = 0, we iterate and check if |z| exceeds 2.
    // Points that never exceed 2 are "in the set."
    // Points that escape tell us HOW FAST they escaped (iteration count),
    // which we use for coloring.
    var z = vec2f(0.0, 0.0);
    let max_iter = 300;
    var iter = 0;

    // We also track |z|^2 to avoid computing sqrt each iteration
    // (comparing |z|^2 > 4 is equivalent to |z| > 2)
    for (var i = 0; i < max_iter; i = i + 1) {
        // Complex multiplication: (a+bi)^2 = (a^2 - b^2) + (2ab)i
        let z_new = vec2f(
            z.x * z.x - z.y * z.y + c.x,  // Real part
            2.0 * z.x * z.y + c.y          // Imaginary part
        );
        z = z_new;
        iter = i;

        // Escape check: if |z|^2 > 4, the point has escaped
        if (dot(z, z) > 4.0) {
            break;
        }
    }

    // === Smooth coloring ===
    // Without smoothing, iteration bands create harsh color boundaries.
    // "Continuous potential" smoothing interpolates between iteration levels
    // using the final |z| value, creating silky-smooth gradients.
    if (iter >= max_iter - 1) {
        // Point is in the Mandelbrot set — color it black
        // (the "lake" at the center of the fractal)
        return vec4f(0.0, 0.0, 0.02, 1.0);
    }

    // Smooth iteration count using the "normalized iteration count" formula
    let zn = sqrt(dot(z, z));
    let smooth_iter = f32(iter) + 1.0 - log(log(zn)) / log(2.0);

    // Map smooth iteration to color palette
    // The time offset makes colors slowly cycle, creating a "breathing" effect
    let color_t = smooth_iter * 0.02 + time * 0.05;
    var color = palette(color_t);

    // === Glow effect ===
    // Points near the set boundary have higher iteration counts before escaping.
    // We add extra brightness to these "almost in the set" points,
    // creating a glowing halo around the fractal boundary.
    let normalized_iter = f32(iter) / f32(max_iter);
    let glow = exp(-normalized_iter * 5.0) * 0.3;
    color = color + vec3f(glow * 0.2, glow * 1.0, glow * 0.6);

    // Brighten slightly for visual impact
    color = color * 1.2;

    return vec4f(clamp(color, vec3f(0.0), vec3f(1.0)), 1.0);
}
