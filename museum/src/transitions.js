// ============================================================================
// WebGPU Shader Transition Pipeline
// ============================================================================
// Manages visual transitions between museum eras using WebGPU shaders.
// When the user scrolls from one era to the next, a GPU-rendered transition
// animates the change. Each transition has a unique character:
//
//   1. Dawn -> Golden Age:      Green phosphor dissolves to colored pixels
//   2. Golden Age -> Renaissance: Pixel grid refines (resolution increase)
//   3. Renaissance -> Frontier:  Pixels smooth to vectors, glow appears
//
// If WebGPU is unavailable, transitions fall back to CSS opacity crossfade.
//
// Architecture:
//   - Each era has a "background shader" that runs when that era is active
//   - Between eras, a "transition shader" (pixelate.wgsl) blends them
//   - The TransitionController owns the GPU canvas and render loop
//
// WebGPU Concept: A render pipeline defines the full GPU pipeline:
//   vertex shader -> rasterizer -> fragment shader -> output
// We create separate pipelines for each shader and swap between them.
// ============================================================================

/**
 * Color palettes for each era — passed to shaders as uniforms.
 * These match the CSS custom properties in style.css.
 */
const ERA_COLORS = {
    dawn: {
        bg:     [0.102, 0.102, 0.039, 1.0],  // #1a1a0a
        accent: [0.722, 0.784, 0.627, 1.0],  // #b8c8a0
    },
    golden: {
        bg:     [0.114, 0.169, 0.325, 1.0],  // #1d2b53
        accent: [1.000, 0.467, 0.659, 1.0],  // #ff77a8
    },
    renaissance: {
        bg:     [0.102, 0.110, 0.173, 1.0],  // #1a1c2c
        accent: [1.000, 0.804, 0.459, 1.0],  // #ffcd75
    },
    frontier: {
        bg:     [0.039, 0.039, 0.102, 1.0],  // #0a0a1a
        accent: [0.000, 1.000, 0.667, 1.0],  // #00ffaa
    },
};

/**
 * Ordered list of era IDs, matching section order in the DOM.
 */
const ERA_ORDER = ['dawn', 'golden', 'renaissance', 'frontier'];

/**
 * TransitionController manages WebGPU rendering for background shaders
 * and inter-era transitions.
 *
 * Lifecycle:
 *   1. constructor() — stores canvas reference
 *   2. init() — async: requests GPU adapter/device, creates pipelines
 *   3. setEra() — switches active background shader
 *   4. render loop runs continuously via requestAnimationFrame
 *   5. destroy() — clean up GPU resources
 */
export class TransitionController {
    /**
     * @param {HTMLCanvasElement} canvas - The full-screen background canvas
     */
    constructor(canvas) {
        this.canvas = canvas;
        this.device = null;
        this.context = null;
        this.format = null;

        // Render state
        this.currentEra = 'dawn';
        this.targetEra = null;
        this.transitionProgress = 0;
        this.isTransitioning = false;
        this.startTime = performance.now() / 1000;
        this.lastFrameTime = this.startTime;

        // GPU pipeline objects (populated in init())
        this.pipelines = {};
        this.uniformBuffers = {};
        this.bindGroups = {};

        // Animation frame handle
        this._rafHandle = null;
        this._isRunning = false;
    }

    /**
     * Initialize WebGPU: request adapter, device, configure canvas context,
     * load shaders, and create render pipelines.
     *
     * @returns {boolean} true if WebGPU initialized successfully
     */
    async init() {
        // Step 1: Check for WebGPU support
        if (!navigator.gpu) {
            console.warn('WebGPU not supported in this browser.');
            return false;
        }

        // Step 2: Request GPU adapter (represents the physical GPU)
        // An adapter is the browser's handle to a GPU. Requesting one
        // might fail if no GPU is available or if the browser blocks it.
        const adapter = await navigator.gpu.requestAdapter({
            powerPreference: 'high-performance',
        });

        if (!adapter) {
            console.warn('Could not get WebGPU adapter.');
            return false;
        }

        // Step 3: Request logical device (our interface to the GPU)
        // The device is our connection for creating buffers, shaders, etc.
        this.device = await adapter.requestDevice();

        // Handle device loss gracefully (can happen on GPU driver crash, tab sleep, etc.)
        this.device.lost.then((info) => {
            console.warn('WebGPU device lost:', info.message);
            this._isRunning = false;
        });

        // Step 4: Configure the canvas context
        // The context bridges WebGPU rendering to the HTML canvas element.
        this.context = this.canvas.getContext('webgpu');
        this.format = navigator.gpu.getPreferredCanvasFormat();

        this.context.configure({
            device: this.device,
            format: this.format,
            alphaMode: 'premultiplied',
        });

        // Step 5: Size the canvas to the viewport
        this._resizeCanvas();

        // Step 6: Load shaders and create pipelines
        await this._createPipelines();

        // Step 7: Start render loop
        this._isRunning = true;
        this._renderLoop();

        // Step 8: Listen for resize events
        this._onResize = () => this._resizeCanvas();
        window.addEventListener('resize', this._onResize);

        return true;
    }

    /**
     * Resizes the canvas to match the viewport.
     * WebGPU canvases need explicit pixel sizing (not just CSS sizing)
     * to avoid blurry rendering. We use devicePixelRatio for crisp output.
     */
    _resizeCanvas() {
        const dpr = Math.min(window.devicePixelRatio || 1, 2);  // Cap at 2x for performance
        this.canvas.width = window.innerWidth * dpr;
        this.canvas.height = window.innerHeight * dpr;
    }

    /**
     * Loads WGSL shader source from a file.
     * Uses fetch() to load .wgsl files as text.
     *
     * @param {string} path - Relative path to the .wgsl file
     * @returns {string} Shader source code
     */
    async _loadShader(path) {
        try {
            const response = await fetch(path);
            if (!response.ok) throw new Error(`HTTP ${response.status}`);
            return await response.text();
        } catch (e) {
            console.warn(`Failed to load shader ${path}:`, e);
            return null;
        }
    }

    /**
     * Creates all GPU render pipelines and their associated resources.
     * Each pipeline = shader module + pipeline layout + uniform buffer + bind group.
     *
     * WebGPU Concept: A render pipeline is the complete GPU configuration:
     *   - Which shaders to run
     *   - How vertices are assembled (we use none — full-screen quad trick)
     *   - What format to output (the canvas format)
     *   - What uniform data the shaders can access
     */
    async _createPipelines() {
        // Load all shader files in parallel
        const [crtSrc, pixelateSrc, fractalSrc, geometrySrc] = await Promise.all([
            this._loadShader('src/shaders/crt.wgsl'),
            this._loadShader('src/shaders/pixelate.wgsl'),
            this._loadShader('src/shaders/fractal.wgsl'),
            this._loadShader('src/shaders/geometry.wgsl'),
        ]);

        // Create shader modules from source code
        // A shader module is the compiled GPU program.
        const shaderModules = {};

        if (crtSrc) {
            shaderModules.crt = this.device.createShaderModule({
                label: 'CRT shader module',
                code: crtSrc,
            });
        }

        if (pixelateSrc) {
            shaderModules.pixelate = this.device.createShaderModule({
                label: 'Pixelate transition shader module',
                code: pixelateSrc,
            });
        }

        if (fractalSrc) {
            shaderModules.fractal = this.device.createShaderModule({
                label: 'Fractal shader module',
                code: fractalSrc,
            });
        }

        if (geometrySrc) {
            shaderModules.geometry = this.device.createShaderModule({
                label: 'Geometry shader module',
                code: geometrySrc,
            });
        }

        // Create uniform buffers — these hold per-frame data sent to shaders.
        // WebGPU Concept: Uniform buffers are small, frequently-updated GPU buffers.
        // They're the main way to pass changing data (time, resolution) to shaders.

        // Standard uniform buffer (16 bytes: time + resolution + padding)
        // Used by CRT, fractal, and geometry shaders
        this.uniformBuffers.standard = this.device.createBuffer({
            label: 'Standard uniforms',
            size: 16,  // f32 time + vec2f resolution + f32 padding
            usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST,
        });

        // Transition uniform buffer (larger: includes color palettes for both eras)
        this.uniformBuffers.transition = this.device.createBuffer({
            label: 'Transition uniforms',
            size: 80,  // time + progress + resolution + 4 vec4f colors
            usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST,
        });

        // Create bind group layouts — define what resources each shader can access.
        // WebGPU Concept: A bind group layout declares the "shape" of shader inputs.
        // The bind group itself provides the actual buffer references.
        const standardLayout = this.device.createBindGroupLayout({
            label: 'Standard bind group layout',
            entries: [{
                binding: 0,
                visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT,
                buffer: { type: 'uniform' },
            }],
        });

        const transitionLayout = this.device.createBindGroupLayout({
            label: 'Transition bind group layout',
            entries: [{
                binding: 0,
                visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT,
                buffer: { type: 'uniform' },
            }],
        });

        // Create bind groups — connect uniform buffers to shader bindings.
        this.bindGroups.standard = this.device.createBindGroup({
            label: 'Standard bind group',
            layout: standardLayout,
            entries: [{
                binding: 0,
                resource: { buffer: this.uniformBuffers.standard },
            }],
        });

        this.bindGroups.transition = this.device.createBindGroup({
            label: 'Transition bind group',
            layout: transitionLayout,
            entries: [{
                binding: 0,
                resource: { buffer: this.uniformBuffers.transition },
            }],
        });

        // Create pipeline layouts
        const standardPipelineLayout = this.device.createPipelineLayout({
            label: 'Standard pipeline layout',
            bindGroupLayouts: [standardLayout],
        });

        const transitionPipelineLayout = this.device.createPipelineLayout({
            label: 'Transition pipeline layout',
            bindGroupLayouts: [transitionLayout],
        });

        // Create render pipelines for each shader.
        // Pipeline descriptor = vertex stage + fragment stage + output format.

        if (shaderModules.crt) {
            this.pipelines.crt = this.device.createRenderPipeline({
                label: 'CRT render pipeline',
                layout: standardPipelineLayout,
                vertex: {
                    module: shaderModules.crt,
                    entryPoint: 'vs_main',
                },
                fragment: {
                    module: shaderModules.crt,
                    entryPoint: 'fs_main',
                    targets: [{ format: this.format }],
                },
                primitive: {
                    topology: 'triangle-list',
                },
            });
        }

        if (shaderModules.pixelate) {
            this.pipelines.pixelate = this.device.createRenderPipeline({
                label: 'Pixelate transition pipeline',
                layout: transitionPipelineLayout,
                vertex: {
                    module: shaderModules.pixelate,
                    entryPoint: 'vs_main',
                },
                fragment: {
                    module: shaderModules.pixelate,
                    entryPoint: 'fs_main',
                    targets: [{ format: this.format }],
                },
                primitive: {
                    topology: 'triangle-list',
                },
            });
        }

        if (shaderModules.fractal) {
            this.pipelines.fractal = this.device.createRenderPipeline({
                label: 'Fractal render pipeline',
                layout: standardPipelineLayout,
                vertex: {
                    module: shaderModules.fractal,
                    entryPoint: 'vs_main',
                },
                fragment: {
                    module: shaderModules.fractal,
                    entryPoint: 'fs_main',
                    targets: [{ format: this.format }],
                },
                primitive: {
                    topology: 'triangle-list',
                },
            });
        }

        if (shaderModules.geometry) {
            this.pipelines.geometry = this.device.createRenderPipeline({
                label: 'Geometry render pipeline',
                layout: standardPipelineLayout,
                vertex: {
                    module: shaderModules.geometry,
                    entryPoint: 'vs_main',
                },
                fragment: {
                    module: shaderModules.geometry,
                    entryPoint: 'fs_main',
                    targets: [{ format: this.format }],
                },
                primitive: {
                    topology: 'triangle-list',
                },
            });
        }
    }

    /**
     * Sets the active era, triggering a transition if the era changed.
     * @param {string} eraId - 'dawn', 'golden', 'renaissance', or 'frontier'
     */
    setEra(eraId) {
        if (eraId === this.currentEra && !this.isTransitioning) return;

        if (eraId !== this.currentEra) {
            this.targetEra = eraId;
            this.isTransitioning = true;
            this.transitionProgress = 0;
        }
    }

    /**
     * Sets the scroll-based transition progress directly.
     * Called by main.js based on scroll position between sections.
     * @param {string} fromEra - Source era ID
     * @param {string} toEra - Target era ID
     * @param {number} progress - 0.0 (source) to 1.0 (target)
     */
    setTransitionProgress(fromEra, toEra, progress) {
        if (progress <= 0.01) {
            // Fully in source era
            this.currentEra = fromEra;
            this.isTransitioning = false;
            this.transitionProgress = 0;
            return;
        }
        if (progress >= 0.99) {
            // Fully in target era
            this.currentEra = toEra;
            this.isTransitioning = false;
            this.transitionProgress = 0;
            return;
        }

        // Mid-transition
        this.currentEra = fromEra;
        this.targetEra = toEra;
        this.isTransitioning = true;
        this.transitionProgress = progress;
    }

    /**
     * Main render loop. Called once per frame via requestAnimationFrame.
     * Updates uniform data and issues GPU draw commands.
     */
    _renderLoop() {
        if (!this._isRunning) return;

        this._rafHandle = requestAnimationFrame(() => this._renderLoop());

        const now = performance.now() / 1000;
        const time = now - this.startTime;
        this.lastFrameTime = now;

        // Get the current canvas texture to render to.
        // WebGPU Concept: Each frame, we get a new texture from the swap chain.
        // We render to this texture, then the browser composites it on screen.
        let texture;
        try {
            texture = this.context.getCurrentTexture();
        } catch (e) {
            // Context might be lost — skip this frame
            return;
        }

        const textureView = texture.createView();
        const width = this.canvas.width;
        const height = this.canvas.height;

        // Choose which pipeline to render based on current state
        if (this.isTransitioning && this.pipelines.pixelate) {
            this._renderTransition(textureView, time, width, height);
        } else {
            this._renderEraBackground(textureView, time, width, height);
        }
    }

    /**
     * Renders the active era's background shader (no transition).
     */
    _renderEraBackground(textureView, time, width, height) {
        // Select pipeline based on current era
        let pipeline;
        switch (this.currentEra) {
            case 'dawn':
                pipeline = this.pipelines.crt;
                break;
            case 'frontier':
                pipeline = this.pipelines.fractal || this.pipelines.geometry;
                break;
            case 'golden':
            case 'renaissance':
                // For middle eras, use CRT with modified parameters
                // (In a full implementation, each era would have its own shader)
                pipeline = this.pipelines.crt;
                break;
        }

        if (!pipeline) return;

        // Update uniform buffer with current time and resolution
        const uniformData = new Float32Array([time, width, height, 0.0]);
        this.device.queue.writeBuffer(this.uniformBuffers.standard, 0, uniformData);

        // Create a command encoder — records GPU commands to execute
        // WebGPU Concept: Commands are recorded into a buffer first,
        // then submitted all at once. This lets the GPU driver optimize.
        const encoder = this.device.createCommandEncoder({
            label: 'Era background render encoder',
        });

        // Begin a render pass — clears the canvas and prepares for drawing
        const pass = encoder.beginRenderPass({
            colorAttachments: [{
                view: textureView,
                clearValue: { r: 0, g: 0, b: 0, a: 1 },
                loadOp: 'clear',
                storeOp: 'store',
            }],
        });

        // Set the render pipeline and bind uniform data
        pass.setPipeline(pipeline);
        pass.setBindGroup(0, this.bindGroups.standard);

        // Draw 6 vertices (2 triangles = 1 full-screen quad)
        // The vertex shader generates positions from vertex_index
        pass.draw(6);

        // End the render pass
        pass.end();

        // Submit all commands to the GPU
        this.device.queue.submit([encoder.finish()]);
    }

    /**
     * Renders the transition shader between two eras.
     * Uses the pixelate shader with source/target era color palettes.
     */
    _renderTransition(textureView, time, width, height) {
        const pipeline = this.pipelines.pixelate;
        if (!pipeline) return;

        const srcColors = ERA_COLORS[this.currentEra] || ERA_COLORS.dawn;
        const tgtColors = ERA_COLORS[this.targetEra] || ERA_COLORS.frontier;

        // Pack transition uniforms: time, progress, resolution, source colors, target colors
        const uniformData = new Float32Array([
            time,                          // offset 0:  time
            this.transitionProgress,       // offset 4:  progress
            width,                         // offset 8:  resolution.x
            height,                        // offset 12: resolution.y
            ...srcColors.bg,               // offset 16: source_bg (vec4f)
            ...srcColors.accent,           // offset 32: source_accent (vec4f)
            ...tgtColors.bg,               // offset 48: target_bg (vec4f)
            ...tgtColors.accent,           // offset 64: target_accent (vec4f)
        ]);
        this.device.queue.writeBuffer(this.uniformBuffers.transition, 0, uniformData);

        const encoder = this.device.createCommandEncoder({
            label: 'Transition render encoder',
        });

        const pass = encoder.beginRenderPass({
            colorAttachments: [{
                view: textureView,
                clearValue: { r: 0, g: 0, b: 0, a: 1 },
                loadOp: 'clear',
                storeOp: 'store',
            }],
        });

        pass.setPipeline(pipeline);
        pass.setBindGroup(0, this.bindGroups.transition);
        pass.draw(6);
        pass.end();

        this.device.queue.submit([encoder.finish()]);
    }

    /**
     * Returns the pipeline for a specific Frontier room shader demo.
     * Used by the Frontier section to render individual shader canvases.
     *
     * @param {string} shaderName - 'fractal', 'particles', or 'geometry'
     * @returns {object|null} Pipeline and bind group, or null if unavailable
     */
    getShaderDemo(shaderName) {
        const pipeline = this.pipelines[shaderName];
        if (!pipeline) return null;

        return {
            pipeline,
            uniformBuffer: this.uniformBuffers.standard,
            bindGroup: this.bindGroups.standard,
        };
    }

    /**
     * Clean up all GPU resources and stop the render loop.
     */
    destroy() {
        this._isRunning = false;
        if (this._rafHandle) {
            cancelAnimationFrame(this._rafHandle);
        }
        window.removeEventListener('resize', this._onResize);

        // Destroy GPU buffers
        for (const buffer of Object.values(this.uniformBuffers)) {
            buffer.destroy();
        }

        // Note: pipelines and bind groups don't need explicit destruction
        // — they're garbage collected when the device is released.
    }
}

/**
 * Standalone shader demo renderer for Frontier room canvases.
 * Each of the 3 Frontier demos gets its own canvas and renderer.
 * This is separate from the main TransitionController because each
 * demo runs independently with its own render loop.
 */
export class ShaderDemoRenderer {
    /**
     * @param {HTMLCanvasElement} canvas - The demo's canvas element
     * @param {GPUDevice} device - Shared GPU device from main controller
     * @param {string} shaderType - 'fractal', 'geometry', or 'particles'
     */
    constructor(canvas, device, shaderType) {
        this.canvas = canvas;
        this.device = device;
        this.shaderType = shaderType;
        this.pipeline = null;
        this.uniformBuffer = null;
        this.bindGroup = null;
        this.context = null;
        this.startTime = performance.now() / 1000;
        this._isRunning = false;
        this._rafHandle = null;
    }

    /**
     * Initialize this demo's render pipeline.
     * @param {string} shaderSource - WGSL source code
     */
    async init(shaderSource) {
        if (!shaderSource || !this.device) return false;

        // Configure canvas context
        this.context = this.canvas.getContext('webgpu');
        const format = navigator.gpu.getPreferredCanvasFormat();

        this.context.configure({
            device: this.device,
            format: format,
            alphaMode: 'premultiplied',
        });

        // Size canvas
        const rect = this.canvas.getBoundingClientRect();
        const dpr = Math.min(window.devicePixelRatio || 1, 2);
        this.canvas.width = rect.width * dpr;
        this.canvas.height = rect.height * dpr;

        // Create shader module
        const module = this.device.createShaderModule({
            label: `${this.shaderType} demo shader`,
            code: shaderSource,
        });

        // Create uniform buffer
        this.uniformBuffer = this.device.createBuffer({
            label: `${this.shaderType} demo uniforms`,
            size: 16,
            usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST,
        });

        // Create bind group layout and bind group
        const layout = this.device.createBindGroupLayout({
            entries: [{
                binding: 0,
                visibility: GPUShaderStage.VERTEX | GPUShaderStage.FRAGMENT,
                buffer: { type: 'uniform' },
            }],
        });

        this.bindGroup = this.device.createBindGroup({
            layout: layout,
            entries: [{
                binding: 0,
                resource: { buffer: this.uniformBuffer },
            }],
        });

        // Create render pipeline
        this.pipeline = this.device.createRenderPipeline({
            label: `${this.shaderType} demo pipeline`,
            layout: this.device.createPipelineLayout({
                bindGroupLayouts: [layout],
            }),
            vertex: {
                module: module,
                entryPoint: 'vs_main',
            },
            fragment: {
                module: module,
                entryPoint: 'fs_main',
                targets: [{ format: format }],
            },
            primitive: {
                topology: 'triangle-list',
            },
        });

        return true;
    }

    /**
     * Start the render loop for this demo.
     * Only renders when the canvas is visible (IntersectionObserver).
     */
    start() {
        this._isRunning = true;
        this._render();
    }

    /**
     * Stop the render loop (e.g., when scrolled out of view).
     */
    stop() {
        this._isRunning = false;
        if (this._rafHandle) {
            cancelAnimationFrame(this._rafHandle);
        }
    }

    /**
     * Single frame render.
     */
    _render() {
        if (!this._isRunning || !this.pipeline) return;

        this._rafHandle = requestAnimationFrame(() => this._render());

        const time = performance.now() / 1000 - this.startTime;
        const width = this.canvas.width;
        const height = this.canvas.height;

        // Update uniforms
        const data = new Float32Array([time, width, height, 0.0]);
        this.device.queue.writeBuffer(this.uniformBuffer, 0, data);

        let texture;
        try {
            texture = this.context.getCurrentTexture();
        } catch {
            return;
        }

        const encoder = this.device.createCommandEncoder();
        const pass = encoder.beginRenderPass({
            colorAttachments: [{
                view: texture.createView(),
                clearValue: { r: 0, g: 0, b: 0, a: 1 },
                loadOp: 'clear',
                storeOp: 'store',
            }],
        });

        pass.setPipeline(this.pipeline);
        pass.setBindGroup(0, this.bindGroup);
        pass.draw(6);
        pass.end();

        this.device.queue.submit([encoder.finish()]);
    }

    destroy() {
        this.stop();
        if (this.uniformBuffer) {
            this.uniformBuffer.destroy();
        }
    }
}
