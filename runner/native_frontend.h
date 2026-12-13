#pragma once

#include <cstdint>
#include <memory>

enum class NativeKey { none, up, down, left, right, enter, space, escape };

struct NativeKeyEvent {
    NativeKey key;
    bool pressed;
};

class NativeFrontend {
public:
    struct Closed {};

    explicit NativeFrontend(bool trace);
    ~NativeFrontend();

    void present(const std::uint8_t* indices, const std::uint8_t* palette);
    bool poll(NativeKeyEvent& event);
    void check() const;

private:
    struct Window;
    std::unique_ptr<Window> window;
};
