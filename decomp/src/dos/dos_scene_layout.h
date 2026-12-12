#ifndef WRF_DOS_SCENE_LAYOUT_H
#define WRF_DOS_SCENE_LAYOUT_H

/* Offsets in LE object 1, listed in executable order. */
#if defined(WRF_START_RUNTIME)
#define SCENE_OFFSET(hiscore, bigi, start) (start)
#elif defined(WRF_BIGI_RUNTIME)
#define SCENE_OFFSET(hiscore, bigi, start) (bigi)
#else
#define SCENE_OFFSET(hiscore, bigi, start) (hiscore)
#endif

#endif
