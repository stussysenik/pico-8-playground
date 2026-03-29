// ============================================================================
// Epochs Museum — Main Entry Point
// ============================================================================
// Bootstraps the entire museum application:
//   1. Checks for WebGPU support and initializes the GPU
//   2. Creates the timeline navigation controller
//   3. Creates the code panel controller
//   4. Sets up IntersectionObserver to track visible eras
//   5. Manages scroll-based transitions between eras
//   6. Initializes Frontier room shader demos
//
// This file is the "conductor" — it imports specialized modules and
// coordinates their interactions. No rendering logic lives here.
//
// WebGPU Concept: The entry point checks for `navigator.gpu`, which is
// the WebGPU API entry. If absent, the browser doesn't support WebGPU,
// and we fall back to CSS-only aesthetics (still looks good, just no shaders).
// ============================================================================

import { TimelineController } from './timeline.js';
import { TransitionController, ShaderDemoRenderer } from './transitions.js';
import { CodePanelController } from './code-panels.js';
import { EmbedController } from './embeds.js';

// ---- Shared Application State ----
// Other modules can import these to check current status.
// We use a simple object rather than a state management library
// because the app is small and vanilla JS keeps things transparent.

/** @type {string} Current active era: 'dawn' | 'golden' | 'renaissance' | 'frontier' */
export let currentEra = 'dawn';

/** @type {GPUDevice|null} The WebGPU device, or null if unsupported */
export let gpuDevice = null;

/** @type {GPURenderBundleEncoder|null} The canvas rendering context */
export let canvasContext = null;

// ---- Era order for index-based lookups ----
const ERA_IDS = ['dawn', 'golden', 'renaissance', 'frontier'];

// ============================================================================
// Initialization
// ============================================================================

/**
 * Main initialization function. Called when the DOM is ready.
 * Follows the "progressive enhancement" pattern:
 *   - Core museum (HTML/CSS) works without JS
 *   - JS adds timeline, code panels, scroll tracking
 *   - WebGPU adds shader backgrounds and transitions (bonus layer)
 */
async function init() {
    console.log('%c[Epochs Museum]%c Initializing...', 'color: #00ffaa; font-weight: bold', 'color: inherit');

    // ---- Step 1: Grab DOM references ----
    const main = document.querySelector('.museum-timeline');
    const canvas = document.getElementById('gpu-canvas');
    const sections = document.querySelectorAll('.era-section');

    if (!main || !canvas) {
        console.error('Required DOM elements not found. Check index.html structure.');
        return;
    }

    // ---- Step 2: Initialize Timeline ----
    const timeline = new TimelineController(main);

    // ---- Step 3: Initialize Code Panels ----
    const codePanel = new CodePanelController();

    // Wire up all "View Code" buttons to open the code panel
    document.querySelectorAll('[data-action="view-code"]').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const appId = e.currentTarget.getAttribute('data-app');
            if (appId) {
                codePanel.open(appId);
            }
        });
    });

    // Wire up all "Launch" buttons (placeholder for Phase 2)
    document.querySelectorAll('[data-action="launch"]').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const appId = e.currentTarget.getAttribute('data-app');
            const appName = e.currentTarget.getAttribute('data-name') || appId;
            showLaunchModal(appName, appId);
        });
    });

    // ---- Step 4: Set up Intersection Observer ----
    // Tracks which era section is currently visible in the viewport.
    // When the visible section changes, we update the theme and shaders.
    //
    // WebGPU Concept: We only run shaders for the visible era.
    // This saves GPU power — no point rendering fractal zoom if the
    // user is looking at the TI Calculator era.
    const observerOptions = {
        root: main,              // Observe within the scroll container
        threshold: [0, 0.25, 0.5, 0.75, 1.0],  // Fire at multiple visibility levels
        rootMargin: '0px',
    };

    let transitionController = null;

    const observer = new IntersectionObserver((entries) => {
        // Find the most visible section
        let maxRatio = 0;
        let mostVisible = null;

        entries.forEach(entry => {
            // Add/remove visible class for CSS animations
            if (entry.intersectionRatio > 0.3) {
                entry.target.classList.add('visible');
            } else {
                entry.target.classList.remove('visible');
            }

            if (entry.intersectionRatio > maxRatio) {
                maxRatio = entry.intersectionRatio;
                mostVisible = entry.target;
            }
        });

        if (mostVisible && maxRatio > 0.4) {
            const newEra = mostVisible.getAttribute('data-era');
            if (newEra && newEra !== currentEra) {
                currentEra = newEra;
                onEraChange(newEra);

                if (transitionController) {
                    transitionController.setEra(newEra);
                }
            }
        }

        // Calculate transition progress for scroll-based blending
        if (transitionController) {
            updateScrollTransition(main, transitionController);
        }
    }, observerOptions);

    sections.forEach(section => observer.observe(section));

    // ---- Step 5: Initialize WebGPU (if available) ----
    transitionController = new TransitionController(canvas);
    const gpuReady = await transitionController.init();

    if (gpuReady) {
        gpuDevice = transitionController.device;
        canvasContext = transitionController.context;
        console.log('%c[Epochs Museum]%c WebGPU initialized successfully', 'color: #00ffaa; font-weight: bold', 'color: #00ff00');

        // Initialize Frontier room shader demos
        await initFrontierShaderDemos(transitionController.device);
    } else {
        // Graceful degradation: add no-webgpu class for CSS fallbacks
        document.body.classList.add('no-webgpu');
        console.log('%c[Epochs Museum]%c WebGPU not available — using CSS fallbacks', 'color: #ffcd75; font-weight: bold', 'color: inherit');
    }

    // ---- Step 6: Set up app card hover effects ----
    setupCardHoverEffects();

    // ---- Step 7: Remove scroll hint after first scroll ----
    const scrollHint = document.querySelector('.scroll-hint');
    if (scrollHint) {
        const removeHint = () => {
            scrollHint.style.opacity = '0';
            scrollHint.style.transition = 'opacity 0.5s ease';
            setTimeout(() => scrollHint.remove(), 500);
            main.removeEventListener('scroll', removeHint);
        };
        main.addEventListener('scroll', removeHint, { once: true, passive: true });
    }

    // Mark first section as visible on load
    if (sections[0]) {
        sections[0].classList.add('visible');
    }

    // ---- Step 8: Keyboard navigation ----
    setupKeyboardNav(main, timeline);

    console.log('%c[Epochs Museum]%c Ready!', 'color: #00ffaa; font-weight: bold', 'color: inherit');
}

// ============================================================================
// Era Change Handler
// ============================================================================

/**
 * Called whenever the active era changes.
 * Updates the body's data attribute so CSS can theme accordingly.
 *
 * @param {string} eraId - The new active era
 */
function onEraChange(eraId) {
    document.body.setAttribute('data-era', eraId);

    // Update the page title to reflect the current era
    const titles = {
        dawn: 'The Dawn — Epochs Museum',
        golden: 'Golden Age — Epochs Museum',
        renaissance: 'Renaissance — Epochs Museum',
        frontier: 'The Frontier — Epochs Museum',
    };
    document.title = titles[eraId] || 'Epochs Museum';
}

// ============================================================================
// Scroll-Based Transition Tracking
// ============================================================================

/**
 * Calculates the transition progress between two adjacent eras
 * based on the current scroll position. Passes this to the
 * TransitionController for shader-based transitions.
 *
 * @param {HTMLElement} scrollContainer - The main scroll container
 * @param {TransitionController} controller - The shader transition manager
 */
function updateScrollTransition(scrollContainer, controller) {
    const scrollLeft = scrollContainer.scrollLeft;
    const sectionWidth = scrollContainer.clientWidth;

    // Determine which two sections we're between
    const exactPosition = scrollLeft / sectionWidth;
    const fromIndex = Math.floor(exactPosition);
    const toIndex = Math.min(fromIndex + 1, ERA_IDS.length - 1);
    const progress = exactPosition - fromIndex;

    // Only trigger transition shader when between sections (not fully in one)
    if (fromIndex >= 0 && fromIndex < ERA_IDS.length) {
        controller.setTransitionProgress(
            ERA_IDS[fromIndex],
            ERA_IDS[toIndex],
            progress
        );
    }
}

// ============================================================================
// Frontier Room Shader Demos
// ============================================================================

/**
 * Initializes the 3 shader demo canvases in the Frontier room.
 * Each canvas gets its own ShaderDemoRenderer with its own render loop.
 * Demos only render when visible (controlled by IntersectionObserver).
 *
 * @param {GPUDevice} device - The shared WebGPU device
 */
async function initFrontierShaderDemos(device) {
    const demoCanvases = document.querySelectorAll('.shader-canvas[data-shader]');
    const renderers = [];

    for (const canvas of demoCanvases) {
        const shaderType = canvas.getAttribute('data-shader');

        // Load the shader source for this demo
        let shaderPath;
        switch (shaderType) {
            case 'fractal':
                shaderPath = 'src/shaders/fractal.wgsl';
                break;
            case 'geometry':
                shaderPath = 'src/shaders/geometry.wgsl';
                break;
            // Particles requires compute pipeline — use geometry as fallback
            case 'particles':
                shaderPath = 'src/shaders/geometry.wgsl';
                break;
            default:
                continue;
        }

        try {
            const response = await fetch(shaderPath);
            if (!response.ok) continue;
            const shaderSource = await response.text();

            const renderer = new ShaderDemoRenderer(canvas, device, shaderType);
            const success = await renderer.init(shaderSource);

            if (success) {
                renderers.push(renderer);

                // Use IntersectionObserver to start/stop rendering
                // when the canvas scrolls in/out of view.
                // This is a performance optimization — no point burning
                // GPU cycles on invisible content.
                const demoObserver = new IntersectionObserver((entries) => {
                    entries.forEach(entry => {
                        if (entry.isIntersecting) {
                            renderer.start();
                        } else {
                            renderer.stop();
                        }
                    });
                }, { threshold: 0.1 });

                demoObserver.observe(canvas);
            }
        } catch (e) {
            console.warn(`Failed to init ${shaderType} demo:`, e);
        }
    }

    return renderers;
}

// ============================================================================
// UI Interactions
// ============================================================================

/**
 * Sets up the mouse-tracking hover glow effect on app cards.
 * As the mouse moves over a card, the radial glow follows the cursor.
 * This is done by setting CSS custom properties (--mouse-x, --mouse-y)
 * that the card's ::after pseudo-element uses for its gradient position.
 */
function setupCardHoverEffects() {
    document.querySelectorAll('.app-card').forEach(card => {
        card.addEventListener('mousemove', (e) => {
            const rect = card.getBoundingClientRect();
            const x = ((e.clientX - rect.left) / rect.width) * 100;
            const y = ((e.clientY - rect.top) / rect.height) * 100;
            card.style.setProperty('--mouse-x', `${x}%`);
            card.style.setProperty('--mouse-y', `${y}%`);
        });
    });
}

// ---- Embed Controller (Phase 2 integration) ----
// Loads interactive Canvas2D ports of the retro apps into the modal.
let embedController = null;

/**
 * Shows a modal with a live, interactive embed of the selected app.
 * Each app is ported to JavaScript Canvas 2D, rendering at the
 * original platform's resolution and color palette.
 *
 * @param {string} appName - Display name of the app
 * @param {string} appId - data-app identifier for the embed
 */
function showLaunchModal(appName, appId) {
    const overlay = document.querySelector('.modal-overlay');
    const title = overlay?.querySelector('.modal-title');
    const embedContainer = overlay?.querySelector('.modal-embed');

    if (!overlay) return;

    if (title) title.textContent = appName;

    // Initialize embed controller if needed
    if (!embedController && embedContainer) {
        embedController = new EmbedController(embedContainer);
    }

    // Load the app simulation
    if (embedController && appId) {
        embedController.load(appId);
    }

    overlay.classList.add('open');
}

/**
 * Closes the launch modal and stops any running embed.
 */
function closeLaunchModal() {
    const overlay = document.querySelector('.modal-overlay');
    if (overlay) {
        overlay.classList.remove('open');
    }
    if (embedController) {
        embedController.unload();
    }
}

/**
 * Sets up keyboard navigation for accessibility and convenience.
 * Left/Right arrows navigate between eras. Escape closes modals/panels.
 */
function setupKeyboardNav(scrollContainer, timeline) {
    document.addEventListener('keydown', (e) => {
        // Don't capture if user is typing in an input
        if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;

        switch (e.key) {
            case 'ArrowRight':
            case 'ArrowDown': {
                e.preventDefault();
                const nextIndex = Math.min(timeline.getActiveIndex() + 1, ERA_IDS.length - 1);
                timeline.setActiveEra(nextIndex);
                break;
            }
            case 'ArrowLeft':
            case 'ArrowUp': {
                e.preventDefault();
                const prevIndex = Math.max(timeline.getActiveIndex() - 1, 0);
                timeline.setActiveEra(prevIndex);
                break;
            }
            case 'Escape': {
                closeLaunchModal();
                break;
            }
        }
    });
}

// ============================================================================
// DOM Ready — Kick off initialization
// ============================================================================

// Wait for the DOM to be fully loaded before initializing.
// We use DOMContentLoaded (not load) because we don't need to wait
// for images/fonts — just the HTML structure.
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    // DOM is already ready (script was deferred or loaded late)
    init();
}

// Also expose close modal globally for the HTML onclick handler
window.closeLaunchModal = closeLaunchModal;
