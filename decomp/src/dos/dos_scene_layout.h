#ifndef WRF_DOS_SCENE_LAYOUT_H
#define WRF_DOS_SCENE_LAYOUT_H

/* Shared engine code in the prepared HISCORE and BIGI LE files. Offsets are
   relative to object 1. Keep both values explicit: the shift varies by field. */
#ifdef WRF_BIGI_RUNTIME
#define SCENE_OFFSET(hiscore, bigi) (bigi)
#else
#define SCENE_OFFSET(hiscore, bigi) (hiscore)
#endif

#endif
