// ============================================================================
// Timeline Navigation — Scroll-Based Era Indicator
// ============================================================================
// Creates and manages the fixed timeline bar at the bottom of the viewport.
// The timeline shows 4 era dots connected by a progress line.
//
// Responsibilities:
//   - Create the timeline DOM elements
//   - Track horizontal scroll position to highlight the active era
//   - Animate the progress bar between dots as the user scrolls
//   - Handle dot clicks for jump-to-era navigation
//   - Show era label tooltips on hover
//
// This module is imported by main.js and initialized after the DOM is ready.
// ============================================================================

/**
 * Era configuration — defines each timeline dot's label and target section.
 * These labels appear as tooltips when hovering over dots.
 */
const ERA_CONFIG = [
    { id: 'dawn',        label: 'The Dawn (1975-1985)',     index: 0 },
    { id: 'golden',      label: 'Golden Age (1985-1995)',   index: 1 },
    { id: 'renaissance', label: 'Renaissance (1995-2005)',  index: 2 },
    { id: 'frontier',    label: 'The Frontier (2025+)',     index: 3 },
];

/**
 * TimelineController manages the scroll-tracking timeline bar.
 *
 * Usage:
 *   const timeline = new TimelineController(scrollContainer);
 *   // timeline auto-creates DOM, listens to scroll events
 *   // Call timeline.destroy() to clean up event listeners
 */
export class TimelineController {
    /**
     * @param {HTMLElement} scrollContainer - The main horizontal scroll element
     */
    constructor(scrollContainer) {
        this.container = scrollContainer;
        this.activeIndex = 0;
        this.dots = [];
        this.onEraChange = null;  // Callback: (eraId, index) => void

        // Build the timeline DOM and attach event listeners
        this._createDOM();
        this._bindEvents();

        // Initial state
        this._updateFromScroll();
    }

    /**
     * Creates the timeline bar DOM structure:
     *   .timeline-bar
     *     .timeline-track
     *       .timeline-progress
     *       .timeline-dot[data-label] x4
     */
    _createDOM() {
        // Create the fixed bar container
        this.bar = document.createElement('nav');
        this.bar.className = 'timeline-bar';
        this.bar.setAttribute('aria-label', 'Museum timeline navigation');

        // Create the track (the line connecting dots)
        this.track = document.createElement('div');
        this.track.className = 'timeline-track';

        // Create the progress fill indicator
        this.progress = document.createElement('div');
        this.progress.className = 'timeline-progress';
        this.track.appendChild(this.progress);

        // Create a dot for each era
        ERA_CONFIG.forEach((era, i) => {
            const dot = document.createElement('button');
            dot.className = 'timeline-dot';
            dot.setAttribute('data-label', era.label);
            dot.setAttribute('data-era', era.id);
            dot.setAttribute('aria-label', `Navigate to ${era.label}`);
            dot.setAttribute('role', 'tab');

            // First dot starts active
            if (i === 0) {
                dot.classList.add('active');
            }

            this.dots.push(dot);
            this.track.appendChild(dot);
        });

        this.bar.appendChild(this.track);
        document.body.appendChild(this.bar);
    }

    /**
     * Binds scroll and click event listeners.
     * Uses passive scroll listeners for better performance.
     */
    _bindEvents() {
        // Track scroll position to update active dot and progress bar.
        // requestAnimationFrame throttles updates to once per frame.
        this._scrollRAF = null;
        this._onScroll = () => {
            if (this._scrollRAF) return;
            this._scrollRAF = requestAnimationFrame(() => {
                this._updateFromScroll();
                this._scrollRAF = null;
            });
        };

        this.container.addEventListener('scroll', this._onScroll, { passive: true });

        // Dot clicks navigate to the corresponding era section
        this.dots.forEach((dot, i) => {
            dot.addEventListener('click', () => {
                this._scrollToEra(i);
            });
        });
    }

    /**
     * Reads the current scroll position and updates the timeline UI.
     * Called on every scroll frame via requestAnimationFrame.
     */
    _updateFromScroll() {
        const scrollLeft = this.container.scrollLeft;
        const maxScroll = this.container.scrollWidth - this.container.clientWidth;

        // Prevent division by zero on initial load
        if (maxScroll <= 0) return;

        // Calculate overall progress (0..1 across the full timeline)
        const overallProgress = scrollLeft / maxScroll;

        // Determine which era section is most visible
        const sectionWidth = this.container.clientWidth;
        const newIndex = Math.round(scrollLeft / sectionWidth);
        const clampedIndex = Math.max(0, Math.min(newIndex, ERA_CONFIG.length - 1));

        // Update progress bar width
        // The bar fills proportionally to scroll position
        this.progress.style.width = `${overallProgress * 100}%`;

        // Update active dot if era changed
        if (clampedIndex !== this.activeIndex) {
            this.dots[this.activeIndex].classList.remove('active');
            this.dots[clampedIndex].classList.add('active');
            this.activeIndex = clampedIndex;

            // Notify listeners of era change
            if (this.onEraChange) {
                this.onEraChange(ERA_CONFIG[clampedIndex].id, clampedIndex);
            }
        }
    }

    /**
     * Smoothly scrolls the container to show the specified era section.
     * @param {number} index - Era index (0-3)
     */
    _scrollToEra(index) {
        const sectionWidth = this.container.clientWidth;
        this.container.scrollTo({
            left: sectionWidth * index,
            behavior: 'smooth',
        });
    }

    /**
     * Programmatically set the active era (called from main.js).
     * @param {number} index - Era index (0-3)
     */
    setActiveEra(index) {
        if (index >= 0 && index < ERA_CONFIG.length) {
            this._scrollToEra(index);
        }
    }

    /**
     * Returns the current active era ID string.
     * @returns {string} e.g. 'dawn', 'golden', 'renaissance', 'frontier'
     */
    getActiveEra() {
        return ERA_CONFIG[this.activeIndex].id;
    }

    /**
     * Returns the current era index (0-3).
     * @returns {number}
     */
    getActiveIndex() {
        return this.activeIndex;
    }

    /**
     * Clean up event listeners and DOM elements.
     * Call this if the timeline needs to be removed/rebuilt.
     */
    destroy() {
        this.container.removeEventListener('scroll', this._onScroll);
        if (this._scrollRAF) {
            cancelAnimationFrame(this._scrollRAF);
        }
        this.bar.remove();
    }
}
