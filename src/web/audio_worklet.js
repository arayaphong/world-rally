// Plays the mixer's 22,222 Hz mono U8 stream at the device rate.
class RallyAudio extends AudioWorkletProcessor {
  constructor() {
    super();
    this.ring = new Float32Array(16384);
    this.read = 0; // fractional sample position
    this.write = 0;
    this.playing = false;
    this.target = 0.06; // seconds kept queued
    this.rate = 22222;
    this.last = 0;
    this.stats = { played: 0, underruns: 0, skipped: 0, peak: 0, queued: 0 };
    this.reportAt = 0;
    this.port.onmessage = ({ data }) => {
      if (data === 'clear') {
        this.read = this.write;
        this.playing = false;
        return;
      }
      this.rate = data.rate;
      const samples = new Uint8Array(data.samples);
      for (const sample of samples) this.ring[this.write++ & 16383] = (sample - 128) / 128;
      // After a stall, drop old sound instead of playing it late.
      const limit = (this.target + 0.15) * this.rate;
      if (this.write - this.read > limit) {
        const next = this.write - this.target * this.rate;
        this.stats.skipped += Math.round(next - this.read);
        this.read = next;
      }
    };
  }

  process(inputs, outputs) {
    const output = outputs[0][0];
    const target = this.target * this.rate;
    if (!this.playing && this.write - this.read >= target) this.playing = true;
    // Follow the game clock by changing the speed by at most half a percent.
    const error = (this.write - this.read - target) / target;
    const step = (this.rate / sampleRate) * (1 + Math.max(-1, Math.min(1, error)) * 0.005);
    for (let i = 0; i < output.length; ++i) {
      if (this.playing && this.write - this.read < 2) {
        this.playing = false;
        ++this.stats.underruns;
        this.target = Math.min(0.2, this.target * 1.25);
      }
      if (this.playing) {
        const at = Math.floor(this.read), mix = this.read - at;
        this.last = this.ring[at & 16383] * (1 - mix) + this.ring[(at + 1) & 16383] * mix;
        this.read += step;
        this.stats.peak = Math.max(this.stats.peak, Math.abs(this.last));
        ++this.stats.played;
      } else {
        this.last *= 0.99; // fade instead of clicking
      }
      output[i] = this.last;
    }
    for (let c = 1; c < outputs[0].length; ++c) outputs[0][c].set(output);
    if (currentTime >= this.reportAt) {
      this.reportAt = currentTime + 0.5;
      this.stats.queued = Math.round(this.write - this.read);
      this.port.postMessage(this.stats);
      this.stats.peak = 0;
    }
    return true;
  }
}
registerProcessor('rally-audio', RallyAudio);
