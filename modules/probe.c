#include "module_abi.h"

#include <string.h>

/* Exercise state changes from enter and leave across a module reload. */
static unsigned updates;
static unsigned current_scene;

static int32_t enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t scene_id)
{
    if (host->abi_version != WRF_SCENE_ABI_V2 || host->struct_size < sizeof(*host))
        return 1;

    /* leave deliberately keeps updates set. Reopening the library should give
       us fresh module globals while retaining the runner's state. */
    if (updates != 0 || scene_id > 1)
        return 2;
    current_scene = scene_id;
    if (scene_id == 1)
        return state->credits == 1 && state->fade_in_menu ? 0 : 3;

    uint8_t data[4];
    uint32_t count = 0;
    int32_t status = host->read_resource(host->context, "resources/probe.txt", 1,
                                         data, sizeof(data), &count);
    if (status)
        return status;
    if (count != 4 || memcmp(data, "RF1\n", 4) != 0)
        return 4;
    state->credits = data[2] - '0';
    return 0;
}

static int32_t update(const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    (void)host;
    if (state->credits != 1 || updates >= 2)
        return 5;
    ++updates;
    if (updates == 1) {
        result->action = WRF_CONTINUE;
        result->next_scene = current_scene;
    } else {
        result->action = current_scene == 0 ? WRF_RELOAD : WRF_FINISH;
        result->next_scene = 1;
    }
    return 0;
}

static void leave(const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)host;
    if (updates == 2)
        state->fade_in_menu = 1;
}

const wrf_scene_v2 *wrf_get_scene(void)
{
    static const wrf_scene_v2 scene = {
        WRF_SCENE_ABI_V2, sizeof(wrf_scene_v2), enter, update, leave
    };
    return &scene;
}
