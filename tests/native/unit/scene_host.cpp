// Host: reading, writing, services that older hosts lack, and errors.
#include "host.h"
#include "fake_host.h"
#include "make_png.h"
#include "require.h"

using wrf::Host, wrf::HostError, wrf::ReadError;

namespace {
void check_files()
{
    FakeHost fake;
    const Host host(fake.base());
    const auto reason = [&](std::size_t max_size = 100) {
        const auto file = host.try_read("file", max_size);
        require(!file && file.error().status != 0, "the read fails with a status");
        return file.error().reason;
    };
    require(reason() == ReadError::Reason::missing && host.try_read("file").error().missing(), "a missing file");
    require(error_of<HostError>([&] { host.read("file"); }) == "missing file file", "its message");

    for (const std::size_t size : {0, 1, 99, 100, 65535, 65536, 65537, 200000})
        for (const std::uint32_t longest : {7u, 65536u, UINT32_MAX}) {
            auto& file = fake.files["file"];
            file.resize(size);
            for (std::size_t i = 0; i < size; ++i) file[i] = std::uint8_t(i * 31 + i / 256);
            fake.longest_read = longest;
            require(host.read("file") == file, "a file arrives whole, in pieces of any size");
            const auto limited = host.try_read("file", 100);
            require(limited.has_value() == (size <= 100), "the limit counts the whole file");
            if (!limited) require(reason() == ReadError::Reason::too_large, "a file over the limit");
        }

    const Bytes large(3 * 1024 * 1024);
    fake.files["large"] = large;
    fake.longest_read = UINT32_MAX;
    require(host.read("large", large.size()) == large, "a caller can raise the limit");
    require(error_of<std::runtime_error>([&] { host.read("large"); }) == "oversized file large", "its message");
    require(!host.read_save("no save") && host.read_save("file") == fake.files["file"], "saves");
    fake.failing = "first read";
    require(error_of<HostError>([&] { host.read_save("file"); }) == "cannot read file", "an unreadable save is not a missing one");
    require(reason() == ReadError::Reason::failed && host.try_read("file").error().status == 14, "an unreadable file");
    fake.failing = "read";
    require(reason(300000) == ReadError::Reason::failed, "a file that disappears halfway is not missing");
    fake.failing = "write";
    try {
        host.write("save", Bytes{1, 2});
        require(false, "a failed write throws");
    } catch (const HostError& error) {
        require(error.status() == 14 && std::string(error.what()) == "cannot write save", "status and message");
    }
    fake.failing.clear();
    host.write("save", Bytes{1, 2});
    require(host.read("save") == Bytes{1, 2}, "a written file");
}

void check_services()
{
    FakeHost fake;
    const Host host(fake.base());
    const auto use_all = [&] {
        host.set_effect_volume(70);
        host.rumble(30);
        host.set_menu_open(true);
        fake.wheel = -500;
        return host.steering();
    };
    require(use_all() == -500 && fake.take_calls() == "volume 70, rumble 30, menu 1, wheel", "all services");
    fake.services.base.base.base.base.base.held[WRF_KEY_UP] = 1;
    require(host.held_keys().size() == WRF_KEY_COUNT && host.held_keys()[WRF_KEY_UP] == 1, "held keys");

    require(host.world_renderer().empty(), "the usual pictures unless the player chooses others");
    fake.services.world_renderer = "3d/wireframe";
    require(host.world_renderer() == "3d/wireframe", "the chosen renderer");
    host.load_world({});
    host.draw_world({});
    require(fake.take_calls() == "load world, draw world", "the graphics card");
    fake.base().struct_size = sizeof(wrf_host_with_menu);
    require(host.world_renderer().empty() && error_of<std::runtime_error>([&] { host.load_world({}); }) == "the host has no graphics card"
            && error_of<std::runtime_error>([&] { host.draw_world({}); }) == "the host has no graphics card", "a host without a graphics card");

    fake.base().struct_size = sizeof(wrf_host_with_steering);
    require(use_all() == -500 && fake.take_calls() == "volume 70, wheel", "a host without rumble");
    fake.base().struct_size = sizeof(wrf_host_v2);
    require(use_all() == 0 && fake.take_calls().empty() && host.held_keys().empty(), "a host without extensions");

    host.play_track(12, 200);
    host.play_effect(5);
    host.set_engine(120, true);
    host.stop_track();
    require(fake.take_calls() == "track 12 200, effect 5, engine 120 1, track 0 0", "sound");

    fake.keys = {{WRF_KEY_UP, 1}, {WRF_KEY_UP, 0}};
    const auto down = host.poll_key(), up = host.poll_key();
    require(down && down->key == WRF_KEY_UP && down->pressed && up && !up->pressed && !host.poll_key(), "keys in order");

    wrf::Frame frame;
    frame[199, 319] = 9;
    wrf::Palette palette{};
    palette[1] = {1, 2, 3};
    host.present(frame, palette);
    require(fake.frame[63999] == 9 && fake.palette[3] == 1 && fake.palette[5] == 3, "the picture and its colors");

    fake.base().struct_size = sizeof(fake.services);
    const std::pair<const char*, void (*)(const Host&)> failures[] = {
        {"present", [](const Host& h) { h.present({}, {}); }}, {"poll", [](const Host& h) { h.poll_key(); }},
        {"track", [](const Host& h) { h.play_track(1, 1); }}, {"effect", [](const Host& h) { h.play_effect(1); }},
        {"engine", [](const Host& h) { h.set_engine(1, false); }}, {"volume", [](const Host& h) { h.set_effect_volume(1); }},
        {"wheel", [](const Host& h) { h.steering(); }}, {"rumble", [](const Host& h) { h.rumble(1); }},
        {"menu", [](const Host& h) { h.set_menu_open(false); }}, {"load world", [](const Host& h) { h.load_world({}); }},
        {"draw world", [](const Host& h) { h.draw_world({}); }}};
    for (const auto& [name, call] : failures) {
        fake.failing = name;
        require(error_of<HostError>([&] { call(host); }) != "no error", std::string(name) + " reports its error");
    }
    fake.failing = "track";
    host.stop_track();
}

void check_old_hosts()
{
    FakeHost fake;
    const auto refused = [&] { return error_of<std::runtime_error>([&] { Host host(fake.base()); }) != "no error"; };
    require(!refused(), "a complete host");
    fake.base().abi_version = 2;
    require(refused(), "another interface version");
    fake.base().abi_version = WRF_SCENE_ABI_V3;
    fake.base().struct_size = sizeof(wrf_host_v2) - 1;
    require(refused(), "a host that is too short");
    fake.base().struct_size = sizeof(fake.services);
    fake.base().play_effect = nullptr;
    require(refused(), "a host without effects");
}

void check_images()
{
    FakeHost fake;
    const Host host(fake.base());
    fake.files["a.png"] = make_png(PNG_COLOR_TYPE_PALETTE, 8, 8, 24);
    fake.files["bad.png"] = {1, 2, 3};
    require(wrf::load_image(host, "a.png", 8, 24).pixels.size() == 192, "an image of the right size");
    const auto strip = wrf::load_strip(host, "a.png", 8, 8, 3);
    require(strip.count == 3 && strip[2][0, 1] == 1 && strip[2][1, 1] == 0, "a strip");
    require(error_of<std::runtime_error>([&] { wrf::load_strip(host, "a.png", 8, 8, 4); }) ==
                "a.png: expected 8 by 32 pixels, got 8 by 24", "a strip of another size");
    require(error_of<std::runtime_error>([&] { wrf::load_image(host, "bad.png"); }) == "invalid indexed PNG bad.png", "a damaged image");
    require(error_of<HostError>([&] { wrf::load_small_font(host); }) == "missing file assets/DATA/FONT8X82.png", "the small font");
    require(error_of<HostError>([&] { wrf::load_large_font(host); }) == "missing file assets/DATA/FON16X16.png", "the large font");
}
}  // namespace

int main()
{
    check_files();
    check_services();
    check_old_hosts();
    check_images();
}
