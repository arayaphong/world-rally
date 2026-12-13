#ifndef WRF_RALLY_H
#define WRF_RALLY_H

#include <stdint.h>

extern uint8_t rally_shared[219];
uint8_t rally_dispatch(uint8_t stage);
void rally_exec_scene(const char *name, uint8_t use_shared);
void rally_set_video_mode(uint8_t mode);

#endif
