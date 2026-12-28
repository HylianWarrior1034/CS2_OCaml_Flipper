import '@testing-library/jest-dom';

// jsdom has no ResizeObserver, which the graph uses to fit its container.
globalThis.ResizeObserver = class {
  observe() {}
  unobserve() {}
  disconnect() {}
};
