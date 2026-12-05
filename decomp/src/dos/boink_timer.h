#ifndef WRF_BOINK_TIMER_H
#define WRF_BOINK_TIMER_H

#include <stdbool.h>

bool boink_timer_start(bool advance_ultrasound);
unsigned boink_timer_wait_next(unsigned minimum_ticks);
void boink_timer_stop(void);

#endif
