#pragma once

#include "game_files.h"

#include <android/asset_manager.h>

// Reads game files straight from the APK. A save in the app's own folder replaces its default.
class AssetFiles : public GameFiles {
public:
    AssetFiles(AAssetManager* manager, std::filesystem::path saves) : manager(manager), saves(std::move(saves)) {}
    std::unique_ptr<GameFile> open(const std::string& path) const override;
    std::string name(const std::string& path) const override { return path; }

private:
    AAssetManager* manager;
    FolderFiles saves;
};
