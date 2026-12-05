#pragma once

#include "dos.h"
#include "video_bios.h"

class Frontend;

enum class SetupCheckpoint { protected_instruction, le_jump, config_write, terminate, interactive };
enum class FadeCheckpoint { first_instruction, logo_read, logo_frames, terminate };
enum class StartCheckpoint { menu, idle, interactive };
enum class SceneProgram { hiscore, intro2, boink };
enum class RoadCheckpoint { ready, controls, audio_capture, audio_playback, acceptance, interactive };

std::optional<unsigned> run_setup(RealMode& machine, Dos& dos, VideoBios& video,
                                  SetupCheckpoint checkpoint, Frontend* frontend = nullptr);
std::optional<unsigned> run_fade(RealMode& machine, Dos& dos, VideoBios& video,
                                 FadeCheckpoint checkpoint, Frontend* frontend = nullptr);
unsigned run_split(RealMode& machine, Dos& dos, VideoBios& video, Frontend* frontend = nullptr);
std::optional<unsigned> run_bigi(RealMode& machine, Dos& dos, VideoBios& video, bool stop_at_music,
                                 Frontend* frontend = nullptr, bool playback = false);
std::optional<unsigned> run_start(RealMode& machine, Dos& dos, VideoBios& video,
                                  StartCheckpoint checkpoint, Frontend* frontend = nullptr);
unsigned run_scene(RealMode& machine, Dos& dos, VideoBios& video, SceneProgram program, Frontend* frontend,
                   bool playback);
int run_road(RealMode& machine, Dos& dos, VideoBios& video, RoadCheckpoint checkpoint, Frontend* frontend);
