#ifndef WRF_BOINK_VIDEO_H
#define WRF_BOINK_VIDEO_H

#include <stdbool.h>
#include <stdint.h>

/* The circuit value is the inverted dword at byte C7h in the shared state. */
bool boink_video_load(uint32_t circuit);
const char *boink_video_error_asset(void);
void boink_video_clear(void);
void boink_video_begin(void);
bool boink_video_step(unsigned ticks);
/* Estimated 386 work of the reference turn, used by instruction-clock emulators. */

#endif
