// Browser implementation of AudioOutput. The page forwards the samples to its AudioWorklet.
#include "audio_output.h"

#include <emscripten/val.h>

#include <ostream>

struct AudioOutput::Device {};

AudioOutput::AudioOutput() = default;
AudioOutput::~AudioOutput() = default;

void AudioOutput::submit(unsigned rate, const std::uint8_t* samples, std::size_t count)
{
    if (!count) return;
    submitted += count;
    emscripten::val::module_property("audioPush")(rate, emscripten::typed_memory_view(count, samples));
}

// The worklet corrects its own queue.
long AudioOutput::queued() { return -1; }

void AudioOutput::finish() {}

void AudioOutput::print_trace(std::ostream& output) const
{
    output << "web_audio submitted=" << submitted << '\n';
}
