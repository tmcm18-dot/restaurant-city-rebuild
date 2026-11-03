export default {
  build: {
    target: "esnext",
    rollupOptions: {
      input: {
        remote: "remote.html",
        beta: "beta.html",
        pixiPrototype: "pixi-prototype.html",
        canvasPrototype: "canvas-prototype.html",
        phaserPrototype: "phaser-prototype.html"
      }
    }
  }
};
