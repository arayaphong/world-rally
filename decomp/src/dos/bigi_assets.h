#ifndef WRF_BIGI_ASSETS_H
#define WRF_BIGI_ASSETS_H
#include "bigi_scene.h"

enum {
    ArenaBase = 0x1048c, ArenaCursor = 0x33819, SpriteDescriptors = 0x78948,
    RawWidth = 0x33878, RawHeight = 0x3387a, ZoomFrames = 0x76d1c,
    ZoomLookup = 0x76c9c, ZoomSource = 0x33890,
};
void bigi_prepare_zoom(BigiImage image, uint8_t *raw);
void bigi_prepare_masks(BigiImage image);
#endif
