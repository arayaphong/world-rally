.intel_syntax noprefix
.code32
.text
.extern road_track_map_rows, road_track_object_groups, road_track_initial_moving
.extern road_track_initial_triggers, road_track_initial_oscillators, road_track_raise_scenery
.extern road_track_map_format_error, road_track_groups_error, road_track_moving_error

.macro initializer name, target, error=
    .global \name
\name:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call \target
    add esp, 4
.ifnb \error
    test eax, eax
    popad
    jz \error
.else
    popad
.endif
    ret
.endm

initializer road_track_rows_abi, road_track_map_rows, road_track_map_format_error
initializer road_track_groups_abi, road_track_object_groups, road_track_groups_error
initializer road_track_moving_abi, road_track_initial_moving, road_track_moving_error
initializer road_track_triggers_abi, road_track_initial_triggers
initializer road_track_oscillators_abi, road_track_initial_oscillators
initializer road_track_elevation_abi, road_track_raise_scenery

.section .note.GNU-stack,"",@progbits
