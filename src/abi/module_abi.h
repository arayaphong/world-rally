#ifndef WRF_MODULE_ABI_H
#define WRF_MODULE_ABI_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define WRF_SCENE_ABI_V3 3u
#define WRF_FRAME_WIDTH 320u
#define WRF_FRAME_HEIGHT 200u
#define WRF_PALETTE_BYTES 768u
#define WRF_RACER_COUNT 8u

enum wrf_course {
    WRF_COURSE_NONE = 0,
    WRF_COURSE_SCOTLAND = 1,   /* 1.1 LEVEL00 */
    WRF_COURSE_RIO = 2,        /* 1.2 LEVEL01 */
    WRF_COURSE_FRANCE = 3,     /* 1.3 LEVEL02 */
    WRF_COURSE_NEW_YORK = 4,   /* 1.4 LEVEL03 */
    WRF_COURSE_TOKYO = 5,      /* 2.1 LEVEL10 */
    WRF_COURSE_UTAH = 6,       /* 2.2 LEVEL11 */
    WRF_COURSE_SCOTLAND_2 = 7, /* 2.3 LEVEL12 */
    WRF_COURSE_HAWAII = 8,     /* 2.4 LEVEL13 */
    WRF_COURSE_UTAH_2 = 9,     /* 3.1 LEVEL20 */
    WRF_COURSE_KYOTO = 10,     /* 3.2 LEVEL21 */
    WRF_COURSE_HAWAII_2 = 11,  /* 3.3 LEVEL22 */
    WRF_COURSE_ITALY = 12,     /* 3.4 LEVEL23 */
    WRF_COURSE_FRANCE_2 = 13,  /* 4.1 LEVEL30 */
    WRF_COURSE_KYOTO_2 = 14,   /* 4.2 LEVEL31 */
    WRF_COURSE_NEW_YORK_2 = 15,/* 4.3 LEVEL32 */
    WRF_COURSE_HIMALAYAS = 16, /* 4.4 LEVEL33 */
    WRF_COURSE_COUNT = 16
};

typedef struct wrf_grid_entry_v2 {
    uint32_t driver;
    uint8_t is_player;
    uint8_t alternate_color;
} wrf_grid_entry_v2;

typedef struct wrf_race_entry_v2 {
    uint32_t driver;
    int32_t finish_rank;      /* 0..7 or -1 for NOT RANKED */
    uint32_t total_ticks;     /* 0 when unranked, else 70 Hz race ticks */
    uint32_t best_lap_ticks;  /* best completed lap ticks, preserved on timeout/lose */
    uint8_t is_player;
    uint8_t alternate_color;
} wrf_race_entry_v2;

typedef struct wrf_race_result_v2 {
    wrf_race_entry_v2 entries[WRF_RACER_COUNT];
    uint32_t course;
    uint8_t result_ready;     /* 1 on finish/timeout/lose, 0 on quit */
    uint8_t finish_status;    /* 0=none, 1=normal finish, 2=timeout/lose */
} wrf_race_result_v2;

/* Owned by the runner for the lifetime of the session. Never serialized as a struct.
   The name has exactly three characters. The grid is ordered from front to back. */
typedef struct wrf_state_v2 {
    wrf_grid_entry_v2 grid[WRF_RACER_COUNT];
    uint32_t course;
    uint32_t lap_limit;
    char driver_name[3];
    uint8_t grid_ready;
    uint8_t skip_setup;
    uint8_t fade_in_menu;
    wrf_race_result_v2 race_result;
    uint8_t attract_index;
    uint8_t rolling_index;
} wrf_state_v2;

typedef uint8_t wrf_key;
enum wrf_key_code {
    WRF_KEY_NONE = 0, WRF_KEY_UP, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT,
    WRF_KEY_ENTER, WRF_KEY_SPACE, WRF_KEY_ESCAPE, WRF_KEY_RSHIFT,
    WRF_KEY_TAB, WRF_KEY_Q, WRF_KEY_W, WRF_KEY_E, WRF_KEY_R, WRF_KEY_T,
    WRF_KEY_Y, WRF_KEY_U, WRF_KEY_I, WRF_KEY_O, WRF_KEY_P,
    WRF_KEY_LBRACKET, WRF_KEY_RBRACKET, WRF_KEY_CTRL,
    WRF_KEY_A, WRF_KEY_S, WRF_KEY_D, WRF_KEY_F, WRF_KEY_G, WRF_KEY_H,
    WRF_KEY_J, WRF_KEY_K, WRF_KEY_L, WRF_KEY_SEMICOLON, WRF_KEY_APOSTROPHE,
    WRF_KEY_GRAVE, WRF_KEY_LSHIFT,
    WRF_KEY_Z, WRF_KEY_X, WRF_KEY_C, WRF_KEY_V, WRF_KEY_B, WRF_KEY_N,
    WRF_KEY_M, WRF_KEY_COMMA, WRF_KEY_PERIOD, WRF_KEY_SLASH,
    WRF_KEY_ALT, WRF_KEY_CAPSLOCK,
    WRF_KEY_HOME, WRF_KEY_PAGEUP, WRF_KEY_END, WRF_KEY_PAGEDOWN,
    WRF_KEY_INSERT, WRF_KEY_DELETE, WRF_KEY_BACKSLASH,
    WRF_KEY_COUNT
};

/* Physical buttons in SETUP and ROAD. Saved button codes must remain stable. */
enum wrf_pad_code {
    WRF_PAD_UP = 128, WRF_PAD_DOWN, WRF_PAD_LEFT, WRF_PAD_RIGHT,
    WRF_PAD_A, WRF_PAD_X, WRF_PAD_RT, WRF_PAD_LT, WRF_PAD_START, WRF_PAD_B,
    WRF_PAD_Y, WRF_PAD_LB, WRF_PAD_RB, WRF_PAD_BACK,
    WRF_PAD_END
};

static inline int wrf_is_pad_key(unsigned key)
{
    return key >= WRF_PAD_UP && key < WRF_PAD_END;
}

/* On entering ROAD, report buttons already down separately from fresh presses. */
enum { WRF_PAD_HELD = 2 };

typedef struct wrf_key_event {
    wrf_key key;
    uint8_t pressed; /* 0 released, 1 pressed, or WRF_PAD_HELD */
} wrf_key_event;

enum wrf_scene_action {
    WRF_CONTINUE = 0, WRF_RELOAD = 1, WRF_FINISH = 2
};

enum wrf_road_instrument {
    WRF_ROAD_CAR_IMPACT = 10,
    WRF_ROAD_LAP_BEEP = 0x23,
    WRF_ROAD_LONG_FALL = 0x24,
    WRF_ROAD_HIT_WALL = 0x25,
    WRF_ROAD_JUMP_UP = 0x26,
    WRF_ROAD_LANDING = 0x27,
    WRF_ROAD_SKID_TURN = 0x28,
    WRF_ROAD_SKID_BRAKE = 0x29,
    WRF_ROAD_AI_WEAPON = 0x2b,
    WRF_ROAD_CRASH_ROCK = 0x2c,
    WRF_ROAD_CRASH_WOOD = 0x2d,
    WRF_ROAD_CRASH_TREE = 0x2e,
    WRF_ROAD_CRASH_POLE = 0x2f,
    WRF_ROAD_CRASH_BUSH = 0x30,
    WRF_ROAD_CRASH_IRON = 0x31,
    WRF_ROAD_CRASH_SPECIAL = 0x32,
    WRF_ROAD_USE_WEAPON = 0x33,
    WRF_ROAD_HIT_CRATE = 0x34,
    WRF_ROAD_BOMB_EXPLODE = 0x35,
    WRF_ROAD_REVERSE_HIT = 0x36,
    WRF_ROAD_COLLECT_WEAPON = 0x37,
    WRF_ROAD_FINISH_BOO = 0x3c,
    WRF_ROAD_FINISH_CHEER = 0x3d,
    WRF_ROAD_SKID_STOP = 0x3e
};

typedef struct wrf_result_v2 {
    uint32_t action;
    uint32_t next_scene;
} wrf_result_v2;

/* Calls are synchronous on the scene thread. Data pointers are borrowed for
   one call. Return 0 on success or a nonzero error code. Paths are relative
   to the installation root. An EOF read succeeds with zero bytes. */
typedef struct wrf_host_v2 {
    uint32_t abi_version;
    uint32_t struct_size;
    void *context;
    int32_t (*read_resource)(void *context, const char *path, uint64_t offset,
                             uint8_t *out, uint32_t capacity, uint32_t *bytes_read);
    /* 64,000 palette indices in row order and 256 RGB triplets in 0..255. */
    int32_t (*present_frame)(void *context, const uint8_t *indices, const uint8_t *palette_rgb);
    /* One complete press or release event, or WRF_KEY_NONE if the queue is empty. */
    int32_t (*poll_key)(void *context, wrf_key_event *event);
    int32_t (*submit_pcm)(void *context, uint32_t rate_hz,
                          const uint8_t *mono_u8, uint32_t sample_count);
    int32_t (*write_resource)(void *context, const char *path, const uint8_t *data, uint32_t size);
    int32_t (*set_track)(void *context, uint32_t cd_track, uint32_t volume);
    int32_t (*set_engine)(void *context, uint32_t speed_kmh, uint32_t throttle);
    int32_t (*play_effect)(void *context, uint32_t mod_instrument);
} wrf_host_v2;

/* Optional v3 host extension. Keys reflect events already returned by poll_key,
   including those delivered to a previous scene. Unread events stay in order. */
typedef struct wrf_host_with_keys {
    wrf_host_v2 base;
    uint8_t held[WRF_KEY_COUNT];
} wrf_host_with_keys;

/* Optional v3 host extension. The volume (0..100) scales the engine, skid and
   play_effect voices and stays in force until the next call. */
typedef struct wrf_host_with_effect_volume {
    wrf_host_with_keys base;
    int32_t (*set_effect_volume)(void *context, uint32_t percent);
} wrf_host_with_effect_volume;

/* Optional v3 host extension. Reads the wheel position of a stick or slider:
   -WRF_STEERING_FULL is full left, WRF_STEERING_FULL full right. Zero means
   centred or absent. Held steering keys take precedence. */
enum { WRF_STEERING_FULL = 65536 };
typedef struct wrf_host_with_steering {
    wrf_host_with_effect_volume base;
    int32_t (*read_steering)(void *context, int32_t *position);
} wrf_host_with_steering;

/* Optional v3 host extension. Trigger a short pulse (1..100), or stop it (0). */
typedef struct wrf_host_with_rumble {
    wrf_host_with_steering base;
    int32_t (*rumble)(void *context, uint32_t percent);
} wrf_host_with_rumble;

/* Optional v3 host extension. ROAD tells every tick whether it reads menu keys,
   in its pause menu and after the finish, so that on-screen controls can follow. */
typedef struct wrf_host_with_menu {
    wrf_host_with_rumble base;
    int32_t (*set_menu_open)(void *context, uint32_t open);
} wrf_host_with_menu;

/* A world for the graphics card, in the units of the scene: right, up, and ahead.
   Things at the same way ahead of the eye all move to the side by the same bend. */
typedef struct wrf_world_vertex {
    float place[3];
    uint8_t color[4]; /* red, green, blue and one of WRF_PAINT_..., the same for a whole triangle. The colors blend between its corners. */
    /* For the ground: across and along a tile, which goes on beside itself, and its number. For things: a place in their
       picture from its first pixel on, whose parts of the width and the height are texture[0] and texture[1] /
       texture[2]. The division comes last, at each pixel. */
    float texture[3];
} wrf_world_vertex;
#define WRF_PAINT_PLAIN 255u  /* the color itself */
#define WRF_PAINT_GROUND 254u /* a tile of the ground */
#define WRF_PAINT_THING 253u  /* the picture of the things. A red of 128 leaves it as it is, and 64 makes it half as bright.
                                 Green is 128 and how far ahead of the middle of its thing the vertex lies, and
                                 blue the same for the nearest vertex of the thing. */

typedef struct wrf_world_point {
    float place[3];
    uint8_t color[4]; /* red, green, blue and 255 */
} wrf_world_point;

typedef struct wrf_world_line {
    wrf_world_point from, to;
    float width; /* in pixels of the 320x200 picture, however large it is drawn */
    float reach; /* fades out until its nearer end is this way ahead, or 0 to show at any distance */
} wrf_world_line;

/* Triangles hide what lies behind them. Lines on their surface stay visible. */
typedef struct wrf_world_model {
    const wrf_world_vertex *triangles; /* three vertices for each */
    uint32_t triangle_vertex_count;
    const wrf_world_line *lines;
    uint32_t line_count;
} wrf_world_model;

/* Pictures on the surfaces of the loaded model: pixels of red, green, blue and 255, from the first row on. */
typedef struct wrf_world_textures {
    /* One tile after the other, or null. Each comes ground_shades times in a row, first as it is far away. The last
       one is for the way ahead shades_from and nearer, and the one before it for shade_length further on. */
    const uint8_t *ground;
    uint32_t ground_width, ground_height, ground_count, ground_shades;
    float shades_from, shade_length;
    const uint8_t *things; /* or null */
    uint32_t things_width, things_height;
} wrf_world_textures;

/* From the eye, with the bend, a place lies this much to the right and down in the picture before it turns:
   r = (place[0] + bend - eye[0]) * scale / way ahead, d = (eye[1] - place[1]) * scale / way ahead.
   It goes to center + (r * turn[0] + d * turn[1], d * turn[0] - r * turn[1]), in pixels of the 320x200 picture. */
typedef struct wrf_world_picture {
    float eye[3], center[2], scale;
    float turn[2];        /* the cosine and the sine of the angle, times the enlargement */
    float light;          /* 1, or less while the picture turns black */
    float farthest;       /* way ahead */
    const int16_t *bends; /* for each unit of the way ahead, to the right. The last one goes on. */
    uint32_t bend_count;
    uint32_t first_vertex, vertex_count, first_line, line_count; /* of the loaded model */
    wrf_world_model moving; /* for this picture only */
    uint8_t background[4];
    /* A picture behind everything: 320x200 pixels of red, green, blue and 255 from the top row on, or null for the
       background alone. It goes on beside itself, and with its first and last rows above and below. It turns with the
       world, and backdrop_center is the place in it that comes to center. Surfaces fade into its colors from the way
       ahead fade_from on, first without its details, and into itself at the farthest. */
    const uint8_t *backdrop;
    float backdrop_center[2];
    float fade_from;
    uint8_t see_through;  /* the color of the next frame that shows the world below it */
} wrf_world_picture;

/* Optional v3 host extension for hosts that draw with a graphics card. world_renderer is the name of the
   renderer that ROAD shall use, or null for the pictures of the DOS game. Then the host may lack the calls.
   load_world copies the model and the textures and drops the last ones. draw_world is followed by present_frame, or by
   another draw_world if the picture is not shown. */
typedef struct wrf_host_with_world {
    wrf_host_with_menu base;
    const char *world_renderer;
    int32_t (*load_world)(void *context, const wrf_world_model *model, const wrf_world_textures *textures);
    int32_t (*draw_world)(void *context, const wrf_world_picture *picture);
} wrf_host_with_world;

typedef struct wrf_scene_v3 {
    uint32_t abi_version;
    uint32_t struct_size;
    int32_t (*enter)(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t scene_id, void **instance);
    int32_t (*update)(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result);
    void (*leave)(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state);
} wrf_scene_v3;

/* Optional v3 extension. One opaque resource slot per loaded module and runner.
   The slot starts null. Only fully initialized resources may be published.
   The runner calls release_resources after the last leave and before dlclose.
   enter remains usable without a persistent slot. */
typedef struct wrf_scene_with_resources {
    wrf_scene_v3 base;
    int32_t (*enter_cached)(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t scene_id,
                            void **instance, void **resources);
    void (*release_resources)(void *resources);
} wrf_scene_with_resources;

/* Optional v3 extension after the resource slots (which may both be null).
   advance consumes one tick, including input, audio events and transitions.
   render flushes pending visuals once per successful batch, before leave even
   on a transition. It must not advance the game or replay events.
   The original update remains a complete single tick for older hosts. */
typedef struct wrf_scene_with_render {
    wrf_scene_with_resources base;
    int32_t (*advance)(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result);
    int32_t (*render)(void *instance, const wrf_host_v2 *host);
} wrf_scene_with_render;

/* The descriptor and function addresses are valid until the runner unloads
   the library. No scene may retain host or state pointers after leave.
   The host owns the 70 Hz fixed-timestep loop and calls update or advance once per tick
   with the opaque instance pointer created by enter; scenes should not sleep
   or store mutable global state across instances.
   Module callbacks must not throw exceptions across the C ABI. */
const wrf_scene_v3 *wrf_get_scene(void);

#ifdef __cplusplus
}
#endif
#endif
