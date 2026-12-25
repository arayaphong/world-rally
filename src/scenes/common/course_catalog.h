#ifndef WRF_COURSE_CATALOG_H
#define WRF_COURSE_CATALOG_H

#include "module_abi.h"

struct course_entry {
    const char *bg;
    const char *label;
    const char *caption;
    uint32_t lap_limit;
};

/* courses.def is in course order. road_course_config.cpp checks that at compile time. */
static const struct course_entry course_info[WRF_COURSE_COUNT] = {
#define WRF_COURSE(symbol, code, objects, textures, music, bg, name, label, caption, laps, ...) \
    {bg, label, caption, laps},
#include "courses.def"
#undef WRF_COURSE
};

#endif
