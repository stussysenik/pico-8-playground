// ============================================================================
// Epochs Museum — Embed Controller
// ============================================================================
// Manages loading retro app simulations into the museum's launch modal.
// Each app is ported to JavaScript Canvas 2D, rendering at the original
// platform's resolution and palette.
//
// Architecture:
//   - EmbedController manages a single <canvas> in the modal
//   - Each app is a render function that draws to the canvas
//   - Animation loops use requestAnimationFrame for smooth updates
//   - Cleanup via unload() stops animations and frees resources
//
// Platform resolutions:
//   TI Calculator: 96×64, monochrome (#b8c8a0 / #1a2a1a)
//   PICO-8:       128×128, 16 colors
//   TIC-80:       240×136, 16 colors (Sweetie-16)
// ============================================================================

// ---- Color Palettes ----

// TI Calculator: classic green LCD
const TI_BG = '#b8c8a0';
const TI_FG = '#1a2a1a';

// PICO-8 16-color palette
const PICO8_PALETTE = [
    '#000000', '#1d2b53', '#7e2553', '#008751',
    '#ab5236', '#5f574f', '#c2c3c7', '#fff1e8',
    '#ff004d', '#ffa300', '#ffec27', '#00e436',
    '#29adff', '#83769c', '#ff77a8', '#ffccaa'
];

// Sweetie-16 palette (TIC-80)
const SWEETIE16 = [
    '#1a1c2c', '#5d275d', '#b13e53', '#ef7d57',
    '#ffcd75', '#a7f070', '#38b764', '#257179',
    '#29366f', '#3b5dc9', '#41a6f6', '#73eff7',
    '#f4f4f4', '#94b0c2', '#566c86', '#333c57'
];

// ============================================================================
// Embed Controller Class
// ============================================================================

export class EmbedController {
    constructor(modalEmbed) {
        this.container = modalEmbed;
        this.canvas = null;
        this.ctx = null;
        this.animId = null;
        this.running = false;
    }

    /**
     * Load and run an app simulation in the modal.
     * @param {string} appId — matches data-app attribute on cards
     */
    load(appId) {
        this.unload();

        // Create canvas sized to the app's native resolution
        const config = APP_CONFIGS[appId];
        if (!config) {
            this.container.textContent = `Unknown app: ${appId}`;
            return;
        }

        this.canvas = document.createElement('canvas');
        this.canvas.width = config.width;
        this.canvas.height = config.height;
        this.canvas.style.width = '100%';
        this.canvas.style.maxWidth = `${config.width * config.scale}px`;
        this.canvas.style.imageRendering = 'pixelated';
        this.canvas.style.borderRadius = '4px';
        this.canvas.style.display = 'block';
        this.canvas.style.margin = '0 auto';

        this.container.innerHTML = '';
        this.container.appendChild(this.canvas);

        // Add controls hint
        if (config.controls) {
            const hint = document.createElement('p');
            hint.textContent = config.controls;
            hint.style.cssText = 'text-align:center;color:#888;font-size:0.8em;margin-top:8px;font-family:monospace;';
            this.container.appendChild(hint);
        }

        this.ctx = this.canvas.getContext('2d');
        this.running = true;

        // Launch the app's render function
        config.render(this.ctx, this.canvas, this);
    }

    /** Stop animation and clean up */
    unload() {
        this.running = false;
        if (this.animId) {
            cancelAnimationFrame(this.animId);
            this.animId = null;
        }
        if (this.container) {
            this.container.innerHTML = '';
        }
        this.canvas = null;
        this.ctx = null;
    }

    /** Schedule next animation frame */
    frame(fn) {
        if (this.running) {
            this.animId = requestAnimationFrame(fn);
        }
    }
}

// ============================================================================
// App Configurations
// ============================================================================

const APP_CONFIGS = {
    // -- TI Calculator Apps --
    'fractal-explorer': {
        width: 96, height: 64, scale: 6,
        controls: 'Animated Mandelbrot zoom — watch the fractal unfold',
        render: renderFractalExplorer
    },
    'mirror-serpent': {
        width: 96, height: 64, scale: 6,
        controls: 'Mirror Serpent — two snakes move in perfect symmetry',
        render: renderMirrorSerpent
    },
    'symmetric-spirograph': {
        width: 96, height: 64, scale: 6,
        controls: 'Symmetric Spirograph — parametric curves draw in real time',
        render: renderSpirograph
    },

    // -- PICO-8 Apps --
    'crystal-symmetry': {
        width: 128, height: 128, scale: 4,
        controls: 'Crystal Symmetry Engine — 6-fold crystal growth animation',
        render: renderCrystalSymmetry
    },
    'reflecta': {
        width: 128, height: 128, scale: 4,
        controls: 'Reflecta — symmetry puzzle preview',
        render: renderReflecta
    },
    'plasma-vortex': {
        width: 128, height: 128, scale: 4,
        controls: 'Plasma Vortex — demoscene plasma effect',
        render: renderPlasmaVortex
    },

    // -- TIC-80 Apps --
    'symmetra-cards': {
        width: 240, height: 136, scale: 3,
        controls: 'Symmetra Cards — a hand of symmetric poker',
        render: renderSymmetraCards
    },
    'tessellation-lab': {
        width: 240, height: 136, scale: 3,
        controls: 'Tessellation Lab — hexagonal honeycomb tiling',
        render: renderTessellationLab
    },
    'waveform-mirror': {
        width: 240, height: 136, scale: 3,
        controls: 'Waveform Mirror — symmetric audio visualization',
        render: renderWaveformMirror
    },

    // -- Frontier WebGPU demos (canvas 2D fallback) --
    'fractal-zoom': {
        width: 320, height: 240, scale: 2,
        controls: 'Fractal Zoom — infinite Mandelbrot descent',
        render: renderFractalExplorer
    },
    'particle-symmetry': {
        width: 320, height: 240, scale: 2,
        controls: 'Particle Symmetry — GPU-style symmetric particles',
        render: renderParticleSymmetry
    },
    'geometric-pulse': {
        width: 320, height: 240, scale: 2,
        controls: 'Geometric Pulse — breathing symmetric polygons',
        render: renderGeometricPulse
    }
};

// ============================================================================
// TI Calculator Renderers
// ============================================================================

/** Mandelbrot set renderer — animated zoom into the fractal */
function renderFractalExplorer(ctx, canvas, controller) {
    let zoom = 1.0;
    // Zoom target: the "Seahorse Valley" — a beautiful symmetric region
    const targetX = -0.745, targetY = 0.0;

    function draw() {
        const w = canvas.width, h = canvas.height;
        ctx.fillStyle = TI_BG;
        ctx.fillRect(0, 0, w, h);

        const scale = 3.0 / zoom;
        const cx = targetX, cy = targetY;

        for (let px = 0; px < w; px++) {
            for (let py = 0; py < h / 2; py++) { // Mirror optimization
                const x0 = cx + (px / w - 0.5) * scale * (w / h);
                const y0 = cy + (py / h - 0.5) * scale;

                let x = 0, y = 0, iter = 0;
                while (x * x + y * y <= 4 && iter < 20) {
                    const xtemp = x * x - y * y + x0;
                    y = 2 * x * y + y0;
                    x = xtemp;
                    iter++;
                }

                if (iter === 20) {
                    ctx.fillStyle = TI_FG;
                    ctx.fillRect(px, py, 1, 1);
                    ctx.fillRect(px, h - 1 - py, 1, 1); // Mirror!
                }
            }
        }

        // Slowly zoom in
        zoom *= 1.005;
        if (zoom > 200) zoom = 1.0; // Reset when zoomed too far

        controller.frame(draw);
    }
    draw();
}

/** Mirror Serpent — animated symmetric snake demo */
function renderMirrorSerpent(ctx, canvas, controller) {
    const w = canvas.width, h = canvas.height;
    const cellSize = 8;
    const gridW = Math.floor(w / cellSize / 2); // Half grid (mirrored)
    const gridH = Math.floor(h / cellSize);
    let snake = [{ x: 3, y: 4 }, { x: 2, y: 4 }, { x: 1, y: 4 }];
    let dir = { x: 1, y: 0 };
    let food = { x: 4, y: 2 };
    let tick = 0;

    function draw() {
        tick++;
        // Move every 10 frames (~6 FPS like real TI)
        if (tick % 10 === 0) {
            // Simple AI: chase food
            const head = snake[0];
            if (head.x < food.x) dir = { x: 1, y: 0 };
            else if (head.x > food.x) dir = { x: -1, y: 0 };
            else if (head.y < food.y) dir = { x: 0, y: 1 };
            else if (head.y > food.y) dir = { x: 0, y: -1 };

            const newHead = { x: head.x + dir.x, y: head.y + dir.y };
            // Wrap around
            newHead.x = ((newHead.x % gridW) + gridW) % gridW;
            newHead.y = ((newHead.y % gridH) + gridH) % gridH;
            snake.unshift(newHead);

            if (newHead.x === food.x && newHead.y === food.y) {
                food = { x: Math.floor(Math.random() * gridW), y: Math.floor(Math.random() * gridH) };
            } else {
                snake.pop();
            }
        }

        // Draw
        ctx.fillStyle = TI_BG;
        ctx.fillRect(0, 0, w, h);

        // Mirror line
        ctx.strokeStyle = TI_FG;
        ctx.setLineDash([2, 2]);
        ctx.beginPath();
        ctx.moveTo(w / 2, 0);
        ctx.lineTo(w / 2, h);
        ctx.stroke();
        ctx.setLineDash([]);

        ctx.fillStyle = TI_FG;
        // Draw snake + mirror
        for (const seg of snake) {
            ctx.fillRect(seg.x * cellSize, seg.y * cellSize, cellSize - 1, cellSize - 1);
            ctx.fillRect((w - (seg.x + 1) * cellSize), seg.y * cellSize, cellSize - 1, cellSize - 1);
        }
        // Draw food + mirror
        ctx.fillRect(food.x * cellSize + 2, food.y * cellSize + 2, cellSize - 4, cellSize - 4);
        ctx.fillRect((w - (food.x + 1) * cellSize) + 2, food.y * cellSize + 2, cellSize - 4, cellSize - 4);

        controller.frame(draw);
    }
    draw();
}

/** Symmetric Spirograph — parametric curves drawn in real-time */
function renderSpirograph(ctx, canvas, controller) {
    const w = canvas.width, h = canvas.height;
    const R = 5, r = 3, d = 3;
    let t = 0;
    let prevX = null, prevY = null;

    ctx.fillStyle = TI_BG;
    ctx.fillRect(0, 0, w, h);
    ctx.strokeStyle = TI_FG;
    ctx.lineWidth = 1;

    function draw() {
        for (let i = 0; i < 3; i++) { // Draw 3 segments per frame
            const x = (R - r) * Math.cos(t) + d * Math.cos((R - r) * t / r);
            const y = (R - r) * Math.sin(t) + d * Math.sin((R - r) * t / r);

            const px = w / 2 + x * 4;
            const py = h / 2 + y * 4;

            if (prevX !== null) {
                ctx.beginPath();
                ctx.moveTo(prevX, prevY);
                ctx.lineTo(px, py);
                ctx.stroke();
            }
            prevX = px;
            prevY = py;
            t += 0.02;
        }

        // Reset when pattern completes (LCM of R,r determines period)
        if (t > Math.PI * 2 * r) {
            t = 0;
            prevX = null;
            prevY = null;
            ctx.fillStyle = TI_BG;
            ctx.fillRect(0, 0, w, h);
        }

        controller.frame(draw);
    }
    draw();
}

// ============================================================================
// PICO-8 Renderers
// ============================================================================

/** Helper: fill a pixel in PICO-8 palette */
function p8fill(ctx, x, y, colorIndex, size = 1) {
    ctx.fillStyle = PICO8_PALETTE[colorIndex % 16];
    ctx.fillRect(x, y, size, size);
}

/** Crystal Symmetry Engine — animated N-fold crystal growth */
function renderCrystalSymmetry(ctx, canvas, controller) {
    const N = 6; // 6-fold (snowflake)
    let branches = [{ angle: 0, len: 0, maxLen: 45, gen: 0 }];
    let tick = 0;

    function draw() {
        tick++;
        ctx.fillStyle = PICO8_PALETTE[1]; // dark navy
        ctx.fillRect(0, 0, 128, 128);

        // Grow branches
        for (const b of branches) {
            if (b.len < b.maxLen) b.len += 0.3;
        }

        // Fork occasionally
        if (tick % 40 === 0 && branches.length < 100) {
            const tips = branches.filter(b => b.len >= b.maxLen && b.gen < 3);
            for (const tip of tips) {
                branches.push({ angle: tip.angle - 0.08, len: 0, maxLen: tip.maxLen * 0.6, gen: tip.gen + 1, parent: tip });
                branches.push({ angle: tip.angle + 0.08, len: 0, maxLen: tip.maxLen * 0.6, gen: tip.gen + 1, parent: tip });
            }
        }

        // Draw all branches × N rotations
        const cx = 64, cy = 64;
        for (const b of branches) {
            const colors = [12, 13, 6, 7]; // blue, lavender, light_gray, white
            const color = colors[Math.min(b.gen, 3)];
            for (let i = 0; i < N; i++) {
                const a = b.angle + (i / N) * Math.PI * 2;
                const parentLen = b.parent ? b.parent.len : 0;
                const pa = b.parent ? b.parent.angle + (i / N) * Math.PI * 2 : a;
                const startX = cx + Math.cos(pa) * parentLen;
                const startY = cy + Math.sin(pa) * parentLen;
                const endX = startX + Math.cos(a) * b.len;
                const endY = startY + Math.sin(a) * b.len;

                ctx.strokeStyle = PICO8_PALETTE[color];
                ctx.beginPath();
                ctx.moveTo(startX, startY);
                ctx.lineTo(endX, endY);
                ctx.stroke();

                // Sparkle at tip
                if (b.len < b.maxLen) {
                    ctx.fillStyle = PICO8_PALETTE[7]; // white
                    ctx.fillRect(Math.round(endX), Math.round(endY), 1, 1);
                }
            }
        }

        // Title
        ctx.fillStyle = PICO8_PALETTE[6];
        ctx.font = '5px monospace';
        ctx.fillText('crystal symmetry', 30, 8);
        ctx.fillText(`${N}-fold`, 52, 16);

        // Reset when full
        if (tick > 600) {
            tick = 0;
            branches = [{ angle: 0, len: 0, maxLen: 45, gen: 0 }];
        }

        controller.frame(draw);
    }
    draw();
}

/** Reflecta — show a sample puzzle level */
function renderReflecta(ctx, canvas, controller) {
    const cellSize = 14;
    const gap = 2;
    const colors = [8, 12, 11, 9]; // red, blue, green, orange

    // Sample level: left side pattern
    const pattern = [
        { x: 0, y: 1, c: 0 }, { x: 1, y: 0, c: 1 },
        { x: 2, y: 2, c: 2 }, { x: 3, y: 1, c: 3 },
        { x: 1, y: 3, c: 0 }, { x: 0, y: 2, c: 1 },
    ];
    // Right side (mirror) — some filled, some blinking as "missing"
    const filled = [
        { x: 7, y: 1, c: 0 }, { x: 5, y: 2, c: 2 },
    ];
    const missing = [
        { x: 6, y: 0, c: 1 }, { x: 4, y: 1, c: 3 },
        { x: 6, y: 3, c: 0 }, { x: 7, y: 2, c: 1 },
    ];

    let tick = 0;

    function draw() {
        tick++;
        ctx.fillStyle = PICO8_PALETTE[1];
        ctx.fillRect(0, 0, 128, 128);

        const ox = 4, oy = 20; // grid offset

        // Draw grid background
        for (let gx = 0; gx < 8; gx++) {
            for (let gy = 0; gy < 8; gy++) {
                const px = ox + gx * (cellSize + gap);
                const py = oy + gy * (cellSize + gap);
                ctx.fillStyle = gx < 4 ? PICO8_PALETTE[3] + '33' : PICO8_PALETTE[2] + '33';
                ctx.fillRect(px, py, cellSize, cellSize);
            }
        }

        // Mirror line
        ctx.strokeStyle = PICO8_PALETTE[10];
        ctx.setLineDash([3, 2]);
        ctx.beginPath();
        const mx = ox + 4 * (cellSize + gap) - gap / 2;
        ctx.moveTo(mx, oy - 4);
        ctx.lineTo(mx, oy + 8 * (cellSize + gap));
        ctx.stroke();
        ctx.setLineDash([]);

        // Draw pattern (left side)
        for (const p of pattern) {
            const px = ox + p.x * (cellSize + gap);
            const py = oy + p.y * (cellSize + gap);
            ctx.fillStyle = PICO8_PALETTE[colors[p.c]];
            ctx.fillRect(px, py, cellSize, cellSize);
        }

        // Draw filled (right side)
        for (const p of filled) {
            const px = ox + p.x * (cellSize + gap);
            const py = oy + p.y * (cellSize + gap);
            ctx.fillStyle = PICO8_PALETTE[colors[p.c]];
            ctx.fillRect(px, py, cellSize, cellSize);
        }

        // Draw missing (blinking outline)
        const blink = Math.floor(tick / 20) % 2 === 0;
        if (blink) {
            for (const p of missing) {
                const px = ox + p.x * (cellSize + gap);
                const py = oy + p.y * (cellSize + gap);
                ctx.strokeStyle = PICO8_PALETTE[colors[p.c]];
                ctx.lineWidth = 1;
                ctx.setLineDash([2, 1]);
                ctx.strokeRect(px + 0.5, py + 0.5, cellSize - 1, cellSize - 1);
                ctx.setLineDash([]);
            }
        }

        // Title and HUD
        ctx.fillStyle = PICO8_PALETTE[6];
        ctx.font = '5px monospace';
        ctx.fillText('reflecta', 44, 10);
        ctx.fillText('lv.03', 10, 124);
        ctx.fillStyle = PICO8_PALETTE[10];
        ctx.fillText('stars: 2/3', 80, 124);

        controller.frame(draw);
    }
    draw();
}

/** Plasma Vortex — the real deal, animated plasma effect */
function renderPlasmaVortex(ctx, canvas, controller) {
    let t = 0;

    function draw() {
        t += 0.016;

        // Half-res rendering: 64×64, draw as 2×2 blocks
        for (let y = 0; y < 64; y++) {
            for (let x = 0; x < 64; x++) {
                // Classic plasma: sum of sine waves
                const v = Math.sin(x * 0.08 + t)
                    + Math.sin(y * 0.06 + t * 0.7)
                    + Math.sin((x + y) * 0.04 + t * 0.5)
                    + Math.sin(Math.sqrt(x * x + y * y) * 0.05 + t * 0.3);

                // Map [-4, 4] to [0, 15]
                const ci = Math.floor((v + 4) * 1.875) % 16;
                ctx.fillStyle = PICO8_PALETTE[ci];
                ctx.fillRect(x * 2, y * 2, 2, 2);
            }
        }

        // Tunnel: concentric circles
        const cx = 64, cy = 64;
        for (let r = 8; r <= 60; r += 10) {
            const ci = Math.floor((r * 0.1 + t * 3) % 16);
            ctx.strokeStyle = PICO8_PALETTE[ci];
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.stroke();
        }

        // Radial lines for symmetry
        ctx.strokeStyle = PICO8_PALETTE[1];
        ctx.lineWidth = 0.5;
        for (let i = 0; i < 8; i++) {
            const a = (i / 8) * Math.PI * 2 + t * 0.1;
            ctx.beginPath();
            ctx.moveTo(cx, cy);
            ctx.lineTo(cx + Math.cos(a) * 60, cy + Math.sin(a) * 60);
            ctx.stroke();
        }

        // Title
        ctx.fillStyle = PICO8_PALETTE[7];
        ctx.font = '5px monospace';
        ctx.fillText('plasma vortex', 36, 8);

        controller.frame(draw);
    }
    draw();
}

// ============================================================================
// TIC-80 Renderers
// ============================================================================

/** Helper: fill a pixel in Sweetie-16 */
function s16fill(ctx, x, y, colorIndex, w = 1, h = 1) {
    ctx.fillStyle = SWEETIE16[colorIndex % 16];
    ctx.fillRect(x, y, w, h);
}

/** Symmetra Cards — show a sample hand with symmetric card art */
function renderSymmetraCards(ctx, canvas, controller) {
    let tick = 0;

    function drawHeart(cx, cy) {
        ctx.fillStyle = SWEETIE16[2]; // red
        ctx.beginPath();
        ctx.arc(cx - 3, cy - 2, 3, 0, Math.PI * 2);
        ctx.arc(cx + 3, cy - 2, 3, 0, Math.PI * 2);
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(cx - 6, cy);
        ctx.lineTo(cx, cy + 7);
        ctx.lineTo(cx + 6, cy);
        ctx.fill();
    }

    function drawDiamond(cx, cy) {
        ctx.fillStyle = SWEETIE16[3]; // orange
        ctx.beginPath();
        ctx.moveTo(cx, cy - 6);
        ctx.lineTo(cx + 5, cy);
        ctx.lineTo(cx, cy + 6);
        ctx.lineTo(cx - 5, cy);
        ctx.closePath();
        ctx.fill();
    }

    function drawSpade(cx, cy) {
        ctx.fillStyle = SWEETIE16[15]; // dark gray
        ctx.beginPath();
        ctx.arc(cx - 3, cy, 3, 0, Math.PI * 2);
        ctx.arc(cx + 3, cy, 3, 0, Math.PI * 2);
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(cx - 6, cy + 2);
        ctx.lineTo(cx, cy - 7);
        ctx.lineTo(cx + 6, cy + 2);
        ctx.fill();
        ctx.fillRect(cx - 1, cy + 2, 2, 4);
    }

    function drawClub(cx, cy) {
        ctx.fillStyle = SWEETIE16[6]; // green
        ctx.beginPath();
        ctx.arc(cx, cy - 4, 3, 0, Math.PI * 2);
        ctx.arc(cx - 4, cy + 1, 3, 0, Math.PI * 2);
        ctx.arc(cx + 4, cy + 1, 3, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillRect(cx - 1, cy + 2, 2, 4);
    }

    const hand = [
        { rank: 'A', suit: 0 },
        { rank: '7', suit: 1 },
        { rank: 'K', suit: 2 },
        { rank: '7', suit: 3 },
        { rank: 'A', suit: 0 },
    ]; // Palindrome! A-7-K-7-A

    const suitDrawers = [drawHeart, drawDiamond, drawSpade, drawClub];

    function draw() {
        tick++;
        ctx.fillStyle = SWEETIE16[0];
        ctx.fillRect(0, 0, 240, 136);

        // Title
        ctx.fillStyle = SWEETIE16[12];
        ctx.font = '8px monospace';
        ctx.fillText('SYMMETRA CARDS', 70, 14);
        ctx.fillStyle = SWEETIE16[14];
        ctx.font = '6px monospace';
        ctx.fillText('Build symmetric hands for bonus multipliers', 30, 26);

        // Draw 5 cards
        const startX = 20;
        for (let i = 0; i < 5; i++) {
            const cx = startX + i * 44;
            const cy = 70;
            // Card background
            ctx.fillStyle = SWEETIE16[12];
            ctx.fillRect(cx, cy, 24, 32);
            ctx.strokeStyle = SWEETIE16[14];
            ctx.strokeRect(cx, cy, 24, 32);

            // Rank
            ctx.fillStyle = SWEETIE16[0];
            ctx.font = '6px monospace';
            ctx.fillText(hand[i].rank, cx + 2, cy + 8);

            // Suit
            suitDrawers[hand[i].suit](cx + 12, cy + 18);
        }

        // Score panel
        ctx.fillStyle = SWEETIE16[8];
        ctx.fillRect(170, 35, 60, 30);
        ctx.fillStyle = SWEETIE16[4];
        ctx.font = '6px monospace';
        ctx.fillText('PALINDROME', 174, 48);
        ctx.fillStyle = SWEETIE16[12];
        ctx.font = '8px monospace';
        ctx.fillText('x3', 194, 60);

        // Blinking bonus indicator
        if (Math.floor(tick / 30) % 2 === 0) {
            ctx.fillStyle = SWEETIE16[4];
            ctx.font = '6px monospace';
            ctx.fillText('SYMMETRY BONUS!', 72, 115);
        }

        // Round info
        ctx.fillStyle = SWEETIE16[13];
        ctx.font = '6px monospace';
        ctx.fillText('Round 3/8', 8, 130);
        ctx.fillText('Score: 1240', 170, 130);

        controller.frame(draw);
    }
    draw();
}

/** Tessellation Lab — animated hexagonal honeycomb */
function renderTessellationLab(ctx, canvas, controller) {
    let tick = 0;
    let colorOffset = 0;

    function drawHexagon(cx, cy, r, color, wireframe) {
        const points = [];
        for (let i = 0; i < 6; i++) {
            const a = (i / 6) * Math.PI * 2 - Math.PI / 6;
            points.push({ x: cx + Math.cos(a) * r, y: cy + Math.sin(a) * r });
        }

        if (!wireframe) {
            ctx.fillStyle = color;
            ctx.beginPath();
            ctx.moveTo(points[0].x, points[0].y);
            for (let i = 1; i < 6; i++) ctx.lineTo(points[i].x, points[i].y);
            ctx.closePath();
            ctx.fill();
        }

        ctx.strokeStyle = wireframe ? color : SWEETIE16[0];
        ctx.lineWidth = wireframe ? 1 : 0.5;
        ctx.beginPath();
        ctx.moveTo(points[0].x, points[0].y);
        for (let i = 1; i < 6; i++) ctx.lineTo(points[i].x, points[i].y);
        ctx.closePath();
        ctx.stroke();
    }

    function draw() {
        tick++;
        if (tick % 60 === 0) colorOffset = (colorOffset + 1) % 16;

        ctx.fillStyle = SWEETIE16[0];
        ctx.fillRect(0, 0, 240, 136);

        const r = 12;
        const w = r * 2;
        const h = r * Math.sqrt(3);

        // Slowly pan
        const camX = tick * 0.2 % w;
        const camY = tick * 0.1 % h;

        for (let row = -1; row < 10; row++) {
            for (let col = -1; col < 14; col++) {
                let x = col * w * 0.75 - camX;
                let y = row * h - camY;
                if (col % 2 === 1) y += h / 2;

                const ci = ((col + row + colorOffset) % 6 + 5) % 16;
                drawHexagon(x, y, r - 1, SWEETIE16[ci], false);
            }
        }

        // HUD
        ctx.fillStyle = SWEETIE16[0] + 'cc';
        ctx.fillRect(0, 0, 100, 16);
        ctx.fillStyle = SWEETIE16[11];
        ctx.font = '6px monospace';
        ctx.fillText('MODE: HEXAGONAL', 4, 11);

        ctx.fillStyle = SWEETIE16[0] + 'cc';
        ctx.fillRect(0, 120, 240, 16);
        ctx.fillStyle = SWEETIE16[13];
        ctx.font = '6px monospace';
        ctx.fillText('A=mode  Arrows=pan  B=color  X=wireframe', 4, 131);

        controller.frame(draw);
    }
    draw();
}

/** Waveform Mirror — animated symmetric audio visualization */
function renderWaveformMirror(ctx, canvas, controller) {
    let t = 0;

    function draw() {
        t += 0.016;
        const w = 240, h = 136;
        const cx = 120, cy = 68;

        ctx.fillStyle = SWEETIE16[0];
        ctx.fillRect(0, 0, w, h);

        // Center crosshairs
        ctx.strokeStyle = SWEETIE16[15];
        ctx.setLineDash([2, 2]);
        ctx.beginPath();
        ctx.moveTo(cx, 0); ctx.lineTo(cx, h);
        ctx.moveTo(0, cy); ctx.lineTo(w, cy);
        ctx.stroke();
        ctx.setLineDash([]);

        // Left waveform (warm colors)
        ctx.strokeStyle = SWEETIE16[2]; // red
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        for (let i = 0; i < 120; i++) {
            const val = Math.sin(i * 0.08 + t * 3) * 25 + Math.sin(i * 0.04 + t * 2) * 12;
            const x = i;
            const y = cy / 2 + val;
            i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
        }
        ctx.stroke();

        // Left mirror (below)
        ctx.strokeStyle = SWEETIE16[3]; // orange, faded
        ctx.globalAlpha = 0.4;
        ctx.beginPath();
        for (let i = 0; i < 120; i++) {
            const val = Math.sin(i * 0.08 + t * 3) * 25 + Math.sin(i * 0.04 + t * 2) * 12;
            const x = i;
            const y = cy + (cy / 2 - val) + cy / 2;
            i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
        }
        ctx.stroke();
        ctx.globalAlpha = 1.0;

        // Right waveform (cool colors)
        ctx.strokeStyle = SWEETIE16[10]; // light blue
        ctx.beginPath();
        for (let i = 0; i < 120; i++) {
            const val = Math.sin(i * 0.08 + t * 3 + Math.PI) * 25 + Math.sin(i * 0.04 + t * 2 + 1.5) * 12;
            const x = cx + i;
            const y = cy / 2 + val;
            i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
        }
        ctx.stroke();

        // Right mirror (below)
        ctx.strokeStyle = SWEETIE16[9]; // blue
        ctx.globalAlpha = 0.4;
        ctx.beginPath();
        for (let i = 0; i < 120; i++) {
            const val = Math.sin(i * 0.08 + t * 3 + Math.PI) * 25 + Math.sin(i * 0.04 + t * 2 + 1.5) * 12;
            const x = cx + i;
            const y = cy + (cy / 2 - val) + cy / 2;
            i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
        }
        ctx.stroke();
        ctx.globalAlpha = 1.0;

        // Frequency bars (symmetric from center)
        for (let i = 0; i < 8; i++) {
            const amp = Math.abs(Math.sin(i * 0.5 + t * 4)) * 25;
            const barColors = [2, 3, 5, 6, 9, 10, 11, 4];
            ctx.fillStyle = SWEETIE16[barColors[i]];
            // Left of center, growing left
            ctx.fillRect(cx - 4 - i * 7, cy - amp, 5, amp);
            ctx.fillRect(cx - 4 - i * 7, cy, 5, amp);
            // Right of center, growing right
            ctx.fillRect(cx + i * 7, cy - amp, 5, amp);
            ctx.fillRect(cx + i * 7, cy, 5, amp);
        }

        // HUD
        ctx.fillStyle = SWEETIE16[12];
        ctx.font = '7px monospace';
        ctx.fillText('WAVEFORM MIRROR', 72, 10);
        ctx.fillStyle = SWEETIE16[2];
        ctx.font = '5px monospace';
        ctx.fillText('L CHANNEL', 20, 20);
        ctx.fillStyle = SWEETIE16[10];
        ctx.fillText('R CHANNEL', 180, 20);

        controller.frame(draw);
    }
    draw();
}

// ============================================================================
// Frontier Renderers (Canvas 2D fallbacks for WebGPU demos)
// ============================================================================

/** Particle Symmetry — N-fold symmetric particle system */
function renderParticleSymmetry(ctx, canvas, controller) {
    const w = canvas.width, h = canvas.height;
    const cx = w / 2, cy = h / 2;
    const N = 6; // 6-fold symmetry
    const particles = [];

    // Spawn initial particles
    for (let i = 0; i < 200; i++) {
        particles.push({
            angle: Math.random() * Math.PI * 2 / N,
            radius: Math.random() * 80 + 10,
            speed: (Math.random() - 0.5) * 0.02,
            radialSpeed: (Math.random() - 0.5) * 0.3,
            color: `hsl(${Math.random() * 60 + 150}, 100%, ${50 + Math.random() * 30}%)`
        });
    }

    function draw() {
        ctx.fillStyle = 'rgba(10, 10, 26, 0.1)';
        ctx.fillRect(0, 0, w, h);

        for (const p of particles) {
            p.angle += p.speed;
            p.radius += p.radialSpeed;
            if (p.radius > 110 || p.radius < 5) p.radialSpeed *= -1;

            // Draw N copies
            for (let i = 0; i < N; i++) {
                const a = p.angle + (i / N) * Math.PI * 2;
                const x = cx + Math.cos(a) * p.radius;
                const y = cy + Math.sin(a) * p.radius;
                ctx.fillStyle = p.color;
                ctx.fillRect(x, y, 2, 2);
            }
        }

        controller.frame(draw);
    }
    // Initial clear
    ctx.fillStyle = '#0a0a1a';
    ctx.fillRect(0, 0, w, h);
    draw();
}

/** Geometric Pulse — breathing nested polygons */
function renderGeometricPulse(ctx, canvas, controller) {
    const w = canvas.width, h = canvas.height;
    const cx = w / 2, cy = h / 2;
    let t = 0;

    function drawPolygon(x, y, r, sides, rotation, color) {
        ctx.strokeStyle = color;
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        for (let i = 0; i <= sides; i++) {
            const a = (i / sides) * Math.PI * 2 + rotation;
            const px = x + Math.cos(a) * r;
            const py = y + Math.sin(a) * r;
            i === 0 ? ctx.moveTo(px, py) : ctx.lineTo(px, py);
        }
        ctx.stroke();
    }

    function draw() {
        t += 0.01;
        ctx.fillStyle = 'rgba(10, 10, 26, 0.05)';
        ctx.fillRect(0, 0, w, h);

        const breathe = Math.sin(t) * 0.3 + 1.0;

        for (let i = 0; i < 8; i++) {
            const sides = 3 + i; // triangle → decagon
            const r = (20 + i * 12) * breathe;
            const rotation = t * (0.5 - i * 0.08);
            const hue = (i * 45 + t * 50) % 360;
            drawPolygon(cx, cy, r, sides, rotation, `hsl(${hue}, 80%, 60%)`);
        }

        controller.frame(draw);
    }
    ctx.fillStyle = '#0a0a1a';
    ctx.fillRect(0, 0, w, h);
    draw();
}
