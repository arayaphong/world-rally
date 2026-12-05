#ifndef WRF_BOINK_TIMER_H
#define WRF_BOINK_TIMER_H

#include <stdbool.h>

bool boink_timer_start(void);
void boink_timer_align_audio(void);
unsigned boink_timer_wait(unsigned minimum_ticks);
unsigned boink_timer_draw_ticks(unsigned draw_cost);
void boink_timer_finish_frame(unsigned draw_cost);
void boink_timer_stop(void);

#endif
