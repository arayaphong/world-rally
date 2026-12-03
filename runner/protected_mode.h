#pragma once

#include "dos.h"
#include "video_bios.h"

enum class SetupCheckpoint { protected_instruction, le_jump, config_write, terminate };
enum class FadeCheckpoint { unpack, logo_read, logo_frames, terminate };

std::optional<unsigned> run_setup(RealMode& machine, Dos& dos, VideoBios& video,
                                  SetupCheckpoint checkpoint);
std::optional<unsigned> run_fade(RealMode& machine, Dos& dos, VideoBios& video,
                                 FadeCheckpoint checkpoint);
unsigned run_split(RealMode& machine, Dos& dos, VideoBios& video);
std::optional<unsigned> run_bigi(RealMode& machine, Dos& dos, VideoBios& video, bool stop_at_music);
void run_start(RealMode& machine, Dos& dos, VideoBios& video, bool wait_for_input);
