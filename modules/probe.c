#include "module_abi.h"

#include <string.h>

/* Diagnostic scene for the V1 loader. The state bytes below are private to this
   test. The first and last bytes exercise both ends of the host-owned handoff. */
enum { LAST_BYTE = sizeof(((wrf_state_v1 *)0)->bytes) - 1 };
static unsigned updates;
static unsigned current_scene;

static int32_t enter(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t scene_id)
{
    if (host->abi_version != WRF_SCENE_ABI_V1 || host->struct_size < sizeof(*host))
        return 1;

    /* leave deliberately keeps updates set. Reopening the library should give
       us fresh module globals while retaining the runner's state. */
    if (updates != 0 || scene_id > 1)
        return 2;
    current_scene = scene_id;
    if (scene_id == 1)
        return state->bytes[0] == '1' && state->bytes[LAST_BYTE] == 'L' ? 0 : 3;

    uint8_t data[4];
    uint32_t count = 0;
    int32_t status = host->read_resource(host->context, "resources/probe.txt", 1,
                                         data, sizeof(data), &count);
    if (status)
        return status;
    if (count != 4 || memcmp(data, "RF1\n", 4) != 0)
        return 4;
    state->bytes[0] = data[2];
    return 0;
}

static int32_t update(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result)
{
    (void)host;
    if (state->bytes[0] != '1' || updates >= 2)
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

static void leave(const wrf_host_v1 *host, wrf_state_v1 *state)
{
    (void)host;
    if (updates == 2)
        state->bytes[LAST_BYTE] = 'L';
}

const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 scene = {
        WRF_SCENE_ABI_V1, sizeof(wrf_scene_v1), enter, update, leave
    };
    return &scene;
}
