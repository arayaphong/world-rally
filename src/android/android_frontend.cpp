// Android implementation of NativeFrontend. android_main.cpp shows the picture and fills the controls.
#include "android_frontend.h"
#include "native_frontend.h"

#include <algorithm>

AndroidFrontend android_frontend;

struct NativeFrontend::Window {};

NativeFrontend::NativeFrontend(bool) {}
NativeFrontend::~NativeFrontend() = default;

void NativeFrontend::present(const std::uint8_t* indices, const std::uint8_t* palette)
{
    auto& screen = android_frontend;
    std::copy_n(indices, screen.indices.size(), screen.indices.begin());
    std::copy_n(palette, screen.palette.size(), screen.palette.begin());
    screen.changed = true;
}

bool NativeFrontend::poll(wrf_key_event& event) { return android_frontend.controls.next(event); }

void NativeFrontend::check() const {}
