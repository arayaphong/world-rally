// Saves through the app's file services, with a pretend APK that holds the default settings.
#include "asset_files.h"
#include "module_services.h"
#include "require.h"
#include "setup_config.h"

#include <aaudio/AAudio.h>

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <unistd.h>
#include <vector>

struct AAsset {
    std::size_t at = 0;
};
static std::uint8_t packed[SETUP_SIZE];

extern "C" {
AAsset* AAssetManager_open(AAssetManager*, const char* path, int)
{
    return std::strcmp(path, WRF_SETUP_PATH) == 0 ? new AAsset : nullptr;
}
void AAsset_close(AAsset* asset) { delete asset; }
off64_t AAsset_getLength64(AAsset*) { return SETUP_SIZE; }
off64_t AAsset_seek64(AAsset* asset, off64_t offset, int) { return static_cast<off64_t>(asset->at = offset); }
int AAsset_read(AAsset* asset, void* out, std::size_t count)
{
    count = std::min(count, std::min<std::size_t>(sizeof packed - asset->at, 7)); // the real one may return less too
    std::memcpy(out, packed + asset->at, count);
    asset->at += count;
    return static_cast<int>(count);
}
// Nothing here makes a sound.
int __android_log_print(int, const char*, const char*, ...) { return 0; }
aaudio_result_t AAudio_createStreamBuilder(AAudioStreamBuilder**) { return AAUDIO_ERROR_UNAVAILABLE; }
aaudio_result_t AAudioStreamBuilder_delete(AAudioStreamBuilder*) { std::abort(); }
void AAudioStreamBuilder_setPerformanceMode(AAudioStreamBuilder*, aaudio_performance_mode_t) {}
void AAudioStreamBuilder_setSharingMode(AAudioStreamBuilder*, aaudio_sharing_mode_t) {}
void AAudioStreamBuilder_setUsage(AAudioStreamBuilder*, aaudio_usage_t) {}
void AAudioStreamBuilder_setFormat(AAudioStreamBuilder*, aaudio_format_t) {}
void AAudioStreamBuilder_setDataCallback(AAudioStreamBuilder*, AAudioStream_dataCallback, void*) {}
void AAudioStreamBuilder_setErrorCallback(AAudioStreamBuilder*, AAudioStream_errorCallback, void*) {}
aaudio_result_t AAudioStreamBuilder_openStream(AAudioStreamBuilder*, AAudioStream**) { std::abort(); }
aaudio_result_t AAudioStream_requestStart(AAudioStream*) { std::abort(); }
aaudio_result_t AAudioStream_requestStop(AAudioStream*) { std::abort(); }
aaudio_result_t AAudioStream_close(AAudioStream*) { std::abort(); }
int32_t AAudioStream_getChannelCount(AAudioStream*) { std::abort(); }
int32_t AAudioStream_getFramesPerBurst(AAudioStream*) { std::abort(); }
int32_t AAudioStream_getSampleRate(AAudioStream*) { std::abort(); }
int32_t AAudioStream_getXRunCount(AAudioStream*) { std::abort(); }
int32_t AAudioStream_getBufferSizeInFrames(AAudioStream*) { std::abort(); }
aaudio_result_t AAudioStream_setBufferSizeInFrames(AAudioStream*, int32_t) { std::abort(); }
aaudio_performance_mode_t AAudioStream_getPerformanceMode(AAudioStream*) { std::abort(); }
aaudio_sharing_mode_t AAudioStream_getSharingMode(AAudioStream*) { std::abort(); }
const char* AAudio_convertResultToText(aaudio_result_t) { return ""; }
}

int main()
{
    namespace fs = std::filesystem;
    const char* temporary = std::getenv("TMPDIR");
    const fs::path root = std::string(temporary ? temporary : "/tmp") + "/wrf-saves-" + std::to_string(::getpid());
    fs::create_directories(root);
    packed[0] = SETUP_VERSION;
    packed[SETUP_MUSIC_VOLUME] = 255;
    const auto start_game = [&] {
        return std::make_unique<NativeServices>(root, std::make_unique<AssetFiles>(nullptr, root));
    };
    const char* const scores = "data/HISCORE/HISCORE.DAT";
    std::uint8_t cfg[SETUP_SIZE];
    std::vector<std::uint8_t> table(512, 42), read_back(512);
    std::uint32_t count = 0;
    {
        const auto game = start_game();
        const auto& host = game->host();
        require(setup_load(&host, cfg) == 0 && cfg[SETUP_MUSIC_VOLUME] == 255, "settings from the APK");
        require(host.read_resource(host.context, scores, 0, read_back.data(), 512, &count) == -2, "no scores yet");
        cfg[SETUP_MUSIC_VOLUME] = 100;
        require(setup_save(&host, cfg) == 0, "save settings");
        require(setup_load(&host, cfg) == 0 && cfg[SETUP_MUSIC_VOLUME] == 100, "used at once");
        require(host.write_resource(host.context, scores, table.data(), 512) == 0, "save scores");
        require(host.write_resource(host.context, WRF_PROFILE_PATH, table.data(), 128) == 0, "save the name and stars");
        require(host.write_resource(host.context, WRF_PROFILE_PATH, table.data(), 129) != 0, "the profile is short");
        require(host.write_resource(host.context, "data/other", table.data(), 512) != 0, "nothing else is written");
    }
    {
        // An update brings new defaults. What the player saved stays.
        packed[SETUP_MUSIC_VOLUME] = 200;
        const auto game = start_game();
        const auto& host = game->host();
        require(setup_load(&host, cfg) == 0 && cfg[SETUP_MUSIC_VOLUME] == 100, "settings after a restart");
        require(host.read_resource(host.context, scores, 0, read_back.data(), 512, &count) == 0 && read_back == table,
                "scores after a restart");
        require(host.read_resource(host.context, WRF_PROFILE_PATH, 0, read_back.data(), 512, &count) == 0 && count == 128,
                "profile after a restart");
    }
    int files = 0;
    for (const auto& entry : fs::recursive_directory_iterator(root)) files += entry.is_regular_file();
    require(files == 3, "no temporary files left");
    fs::remove_all(root);
}
