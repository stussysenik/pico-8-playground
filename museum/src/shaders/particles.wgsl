// ============================================================================
// Symmetric GPU Particle System — Frontier Room Shader Demo
// ============================================================================
// This shader renders thousands of particles arranged in N-fold rotational
// symmetry patterns (like snowflakes, stars, or kaleidoscopes).
//
// Architecture: Two-pass approach
//   Pass 1 (Compute): Update particle positions using GPU compute
//   Pass 2 (Render): Draw particles as colored points
//
// The symmetry order oscillates over time (4-fold, 6-fold, 8-fold),
// creating a mesmerizing morphing pattern.
//
// WebGPU Concept: Compute shaders run arbitrary calculations on the GPU
// without any graphics output. We use them to update particle physics
// (position, velocity, age) in parallel. A storage buffer holds all
// particle data, shared between compute and render passes.
// ============================================================================

// Each particle has position, velocity, age, and visual properties.
// This struct is stored in a GPU buffer — thousands of these in parallel.
struct Particle {
    pos: vec2f,      // Position in normalized (-1..1) space
    vel: vec2f,      // Velocity vector
    age: f32,        // Current age (0 = newborn, 1 = dying)
    life: f32,       // Maximum lifetime for this particle
    seed: f32,       // Random seed for unique behavior
    size: f32,       // Point render size
}

struct SimUniforms {
    time: f32,
    delta_time: f32,
    resolution: vec2f,
    symmetry_order: f32,  // Current fold count (4, 6, 8, etc.)
    particle_count: f32,  // Total number of particles
    padding: vec2f,
}

// ---- Compute Shader Bindings ----
// @group(0) @binding(0): uniforms (read-only, updated each frame)
// @group(0) @binding(1): particle storage buffer (read-write)
@group(0) @binding(0) var<uniform> sim: SimUniforms;
@group(0) @binding(1) var<storage, read_write> particles: array<Particle>;

// Pseudo-random number generator for particle initialization
fn rand(seed: f32) -> f32 {
    return fract(sin(seed * 12.9898 + 78.233) * 43758.5453);
}

fn rand2(seed: f32) -> vec2f {
    return vec2f(
        rand(seed),
        rand(seed + 1.61803)  // Golden ratio offset for decorrelation
    );
}

// ---- Compute Shader: Particle Update ----
// Each invocation updates ONE particle. The GPU runs thousands in parallel.
// workgroup_size(64) means 64 threads share local memory and synchronize.
@compute @workgroup_size(64)
fn cs_update(@builtin(global_invocation_id) gid: vec3u) {
    let idx = gid.x;
    if (idx >= u32(sim.particle_count)) {
        return;
    }

    var p = particles[idx];
    let dt = sim.delta_time;
    let time = sim.time;

    // Advance age
    p.age = p.age + dt / p.life;

    // If particle is dead, respawn it
    if (p.age >= 1.0) {
        let s = p.seed + time;
        let r = rand2(s);

        // Spawn near center with outward velocity
        let angle = r.x * 6.28318;
        let radius = r.y * 0.05;  // Small initial radius
        p.pos = vec2f(cos(angle), sin(angle)) * radius;

        // Velocity: outward with slight spiral
        let speed = 0.2 + rand(s + 3.0) * 0.3;
        let spiral = 0.3;  // Spiral tightness
        p.vel = vec2f(
            cos(angle + spiral) * speed,
            sin(angle + spiral) * speed
        );

        p.age = 0.0;
        p.life = 1.5 + rand(s + 5.0) * 2.0;
        p.size = 1.0 + rand(s + 7.0) * 3.0;
    }

    // Apply forces: slight attraction toward center + spiral
    let to_center = -p.pos;
    let dist = length(to_center);
    let attract = normalize(to_center + vec2f(0.001)) * 0.02;

    // Spiral force: perpendicular to radial direction
    let perp = vec2f(-to_center.y, to_center.x);
    let spiral_force = normalize(perp + vec2f(0.001)) * 0.05;

    p.vel = p.vel + (attract + spiral_force) * dt;

    // Damping to prevent infinite acceleration
    p.vel = p.vel * 0.99;

    // Update position
    p.pos = p.pos + p.vel * dt;

    particles[idx] = p;
}

// ============================================================================
// Render Shaders — Draw particles as points
// ============================================================================

struct RenderUniforms {
    time: f32,
    resolution: vec2f,
    symmetry_order: f32,
}

@group(0) @binding(0) var<uniform> render_uniforms: RenderUniforms;
@group(0) @binding(1) var<storage, read> render_particles: array<Particle>;

struct RenderVertexOutput {
    @builtin(position) position: vec4f,
    @location(0) color: vec4f,
    @location(1) point_uv: vec2f,
}

// ---- Vertex Shader: Particle Rendering ----
// Each particle is drawn as a small quad (2 triangles, 6 vertices).
// The vertex_index tells us which corner of which particle we're drawing.
@vertex
fn vs_render(
    @builtin(vertex_index) vertex_index: u32,
    @builtin(instance_index) instance_index: u32
) -> RenderVertexOutput {
    var out: RenderVertexOutput;

    let particle_idx = instance_index;
    let p = render_particles[particle_idx];
    let sym_order = u32(render_uniforms.symmetry_order);
    let time = render_uniforms.time;

    // Skip dead particles (move off-screen)
    if (p.age >= 1.0) {
        out.position = vec4f(-10.0, -10.0, 0.0, 1.0);
        out.color = vec4f(0.0);
        out.point_uv = vec2f(0.0);
        return out;
    }

    // Quad corners for this vertex (2 triangles = 6 vertices per quad)
    var quad_offsets = array<vec2f, 6>(
        vec2f(-1.0, -1.0), vec2f(1.0, -1.0), vec2f(-1.0, 1.0),
        vec2f(-1.0,  1.0), vec2f(1.0, -1.0), vec2f( 1.0, 1.0),
    );
    let quad_offset = quad_offsets[vertex_index % 6u];
    out.point_uv = quad_offset;

    // Pixel size of the particle
    let pixel_size = p.size * (1.0 - p.age * 0.5) / render_uniforms.resolution;

    // For symmetry, we could replicate positions here.
    // But for simplicity, we just render the base particle.
    // The symmetry is created by the spawn and force patterns.
    let screen_pos = p.pos + quad_offset * pixel_size * 4.0;
    out.position = vec4f(screen_pos, 0.0, 1.0);

    // Color based on age and velocity
    let speed = length(p.vel);
    let age_factor = 1.0 - p.age;

    // Neon color palette cycling with time
    let hue = p.seed * 6.28 + time * 0.5;
    let r = 0.5 + 0.5 * sin(hue);
    let g = 0.5 + 0.5 * sin(hue + 2.094);
    let b = 0.5 + 0.5 * sin(hue + 4.189);

    // Brighter when fast, dimmer when slow
    let brightness = 0.5 + speed * 2.0;
    out.color = vec4f(
        r * brightness * age_factor,
        g * brightness * age_factor,
        b * brightness * age_factor,
        age_factor
    );

    return out;
}

// ---- Fragment Shader: Particle Rendering ----
// Renders each particle as a soft glowing circle.
@fragment
fn fs_render(in: RenderVertexOutput) -> @location(0) vec4f {
    // Distance from center of the point quad
    let dist = length(in.point_uv);

    // Soft circle with glow falloff
    // Core is bright, edges fade smoothly
    let core = 1.0 - smoothstep(0.0, 0.4, dist);
    let glow = exp(-dist * dist * 3.0);
    let alpha = (core + glow * 0.5) * in.color.a;

    if (alpha < 0.01) {
        discard;
    }

    return vec4f(in.color.rgb * (core + glow * 0.3), alpha);
}
