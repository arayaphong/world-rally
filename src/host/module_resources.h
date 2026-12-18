#pragma once
#include "module_abi.h"

// Owned by one LoadedModule. No cache is shared between game installations.
class ModuleResources {
public:
    explicit ModuleResources(const wrf_scene_v3* scene) : descriptor(scene)
    {
        if (scene->struct_size >= sizeof(wrf_scene_with_resources)) {
            auto* ext = reinterpret_cast<const wrf_scene_with_resources*>(scene);
            if (ext->enter_cached && ext->release_resources)
                extension = ext;
        }
    }
    ModuleResources(const ModuleResources&) = delete;
    ModuleResources& operator=(const ModuleResources&) = delete;

    ~ModuleResources()
    {
        if (slot) extension->release_resources(slot);
    }

    const wrf_scene_v3* scene() const { return descriptor; }

    int32_t enter(const wrf_host_v2* host, wrf_state_v2* state, uint32_t id, void** instance)
    {
        if (extension)
            return extension->enter_cached(host, state, id, instance, &slot);
        return descriptor->enter(host, state, id, instance);
    }

private:
    const wrf_scene_v3* descriptor;
    const wrf_scene_with_resources* extension{};
    void* slot{};
};
