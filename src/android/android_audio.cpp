// Android implementation of AudioOutput. It is silent until the AAudio stream is added.
#include "audio_output.h"

#include <ostream>

struct AudioOutput::Device {};

AudioOutput::AudioOutput() = default;
AudioOutput::~AudioOutput() = default;

void AudioOutput::submit(unsigned, const std::uint8_t*, std::size_t count) { submitted += count; }

long AudioOutput::queued() { return -1; }

void AudioOutput::finish() {}

void AudioOutput::print_trace(std::ostream& output) const
{
    output << "android_audio submitted=" << submitted << '\n';
}
