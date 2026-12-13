.intel_syntax noprefix
.code32
.text
.extern road_init_car_templates, road_init_rally_cars, road_init_lap_limit, road_init_grid_distances
.extern road_init_template_error, road_init_state_error

.macro initializer name, target, error=
    .global \name
\name:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    cld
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

initializer road_init_templates_abi, road_init_car_templates, road_init_template_error
initializer road_init_rally_abi, road_init_rally_cars, road_init_state_error
initializer road_init_laps_abi, road_init_lap_limit, road_init_state_error
initializer road_init_grid_abi, road_init_grid_distances

.section .note.GNU-stack,"",@progbits
