// Setup and HighScores, compared with the older code that reads the same files.
#include "setup.h"
#include "fake_host.h"
#include "high_scores.h"
#include "little_endian.h"
#include "require.h"
#include <optional>
#include <random>

using wrf::HighScores, wrf::Host, wrf::HostError, wrf::Setup;

namespace {
constexpr const char* scores_path = "data/HISCORE/HISCORE.DAT";

void check_setup()
{
    FakeHost fake, old_fake;
    const Host host(fake.base());
    std::uint8_t old[SETUP_SIZE];
    require(setup_load(&old_fake.base(), old) == 0 && Setup::load(host) == Setup{}, "defaults for a new player");
    require(fake.files == old_fake.files && fake.files.at(WRF_SETUP_PATH).size() == SETUP_SIZE, "saved in the same bytes");

    std::mt19937 random_numbers(1996);
    const auto good = fake.files[WRF_SETUP_PATH];
    int accepted = 0;
    for (int i = 0; i < 20000; ++i) {
        // Mostly small damage, so that many files still load.
        auto file = good;
        for (int n = i % 4; n > 0; --n) file[1 + random_numbers() % (SETUP_SIZE - 1)] = std::uint8_t(random_numbers());
        if (i % 2)
            for (int n = 0; n < SETUP_PAD_COUNT; ++n) file[std::size_t(SETUP_PAD_BINDINGS + n)] = std::uint8_t(WRF_PAD_A + random_numbers() % 10);
        if (i % 50 == 0) file.resize(random_numbers() % 80);
        if (i % 70 == 0 && !file.empty()) file[0] = 10;
        fake.files[WRF_SETUP_PATH] = old_fake.files[WRF_SETUP_PATH] = file;
        bool loads = false;
        printed([&] { loads = setup_load(&old_fake.base(), old) == 0; });
        std::optional<Setup> setup;
        const auto error = error_of<std::runtime_error>([&] { setup = Setup::load(host); });
        require(setup.has_value() == loads && (loads || error.starts_with(WRF_SETUP_PATH ": ")), "both refuse the same files");
        if (!loads) continue;
        ++accepted;
        require(setup->effects_enabled() == bool(setup_effects_enabled(old)) && setup->music_level() == setup_music_volume(old) &&
                    std::ranges::equal(setup->pad_buttons(), std::span(setup_pad_bindings(old), SETUP_PAD_COUNT)), "same meaning");
        old_fake.take_calls();
        fake.take_calls();
        setup_apply_effect_volume(&old_fake.base(), old);
        host.set_effect_volume(setup->effect_level());
        require(old_fake.take_calls() == fake.take_calls(), "same volume");
        fake.files.clear();
        setup->save(host);
        require(fake.files[WRF_SETUP_PATH] == file, "every byte survives saving");
    }
    require(accepted > 5000 && accepted < 19000, "the files are a mix of good and damaged ones");

    const Setup setup;
    require(setup.music_volume == 255 && setup.bindings[4] == 28 && setup.camera == 2 && setup.language == 0, "members");
    fake.files[WRF_SETUP_PATH] = good;
    fake.failing = "first read";
    fake.take_calls();
    require(error_of<HostError>([&] { Setup::load(host); }) == "cannot read " WRF_SETUP_PATH && fake.take_calls().empty(),
            "an unreadable file is not replaced");
}

void check_scores()
{
    FakeHost fake;
    const Host host(fake.base());
    const auto fresh = HighScores::load(host);
    require(fresh.origin == HighScores::Origin::defaults && fake.take_calls().empty(), "no scores yet");
    require(fresh.courses[15].fastest[1] == wrf::Score{1, {'l', 'e', 'm'}, 25200}, "the scores of a new game");
    fresh.save(host);
    const auto bytes = fake.files.at(scores_path);
    require(bytes.size() == 512 && std::string(bytes.begin() + 25, bytes.begin() + 28) == "wrf" &&
                wrf::load_le<std::uint32_t>(bytes, 28) == 8400, "their file");
    auto loaded = HighScores::load(host);
    require(loaded.origin == HighScores::Origin::file && loaded.courses == fresh.courses, "they load again");
    loaded.courses[3].best_lap = {7, {'a', '.', '!'}, 0x01020304};
    loaded.save(host);
    require(HighScores::load(host).courses == loaded.courses, "a changed score");

    auto& file = fake.files.at(scores_path);
    file[8 * 14] = 8; // no such driver
    file.resize(8 * 60 + 5);
    const auto repaired = HighScores::load(host);
    require(repaired.origin == HighScores::Origin::repaired && repaired.courses[3].best_lap.driver == 7, "good records stay");
    require(repaired.courses[3].fastest[2] == fresh.courses[3].fastest[2] && repaired.courses[15] == fresh.courses[15],
            "damaged and missing records are new");
    fake.failing = "first read";
    require(error_of<HostError>([&] { HighScores::load(host); }) != "no error", "unreadable scores");

    require(wrf::race_time(0, '[', ']') == "00[00]00" && wrf::race_time(8475, ':', '.') == "02:01.07", "times");
    require(wrf::race_time(UINT32_MAX, ':', '.').size() == 8, "the longest time");
}

void check_numbers()
{
    std::array<std::uint8_t, 6> bytes{1, 2, 3, 4, 5, 6};
    static_assert(wrf::load_le<std::uint16_t>(std::array<std::uint8_t, 2>{0xfe, 0xff}) == 0xfffe);
    require(wrf::load_le<std::uint16_t>(bytes, 4) == 0x0605 && wrf::load_le<std::uint32_t>(bytes, 2) == 0x06050403, "load_le");
    wrf::store_le<std::uint16_t>(bytes, 0, 0xabcd);
    require(bytes[0] == 0xcd && bytes[1] == 0xab && bytes[2] == 3, "store_le");
    for (const std::size_t at : {std::size_t(3), std::size_t(7), SIZE_MAX}) {
        require(error_of<std::out_of_range>([&] { wrf::load_le<std::uint32_t>(bytes, at); }) != "no error", "a cut number");
        require(error_of<std::out_of_range>([&] { wrf::store_le<std::uint32_t>(bytes, at, 1); }) != "no error", "no room");
    }
}
}  // namespace

int main()
{
    check_setup();
    check_scores();
    check_numbers();
}
