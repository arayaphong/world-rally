#ifndef RALLY_RUNTIME_H
#define RALLY_RUNTIME_H

#include <stdint.h>

enum { RALLY_SHARED_SIZE = 219 };

extern uint8_t rally_stage;
extern uint8_t rally_shared[RALLY_SHARED_SIZE];
extern uint8_t rally_previous_mode;
extern uint16_t rally_program_root_offset;
extern uint16_t rally_resource_root_offset;

int rally_main(void);
void rally_roots_parsed(void);
void rally_dispatch_ready(void);
void rally_state_readback(void);

/* DOS errors are returned as the negative AX error code. */
int rally_dos_open(const char *path);
int rally_dos_read(uint16_t handle, void *buffer, uint16_t count);
int rally_dos_close(uint16_t handle);
int rally_dos_chdir(const char *path);
uint8_t rally_dos_select_drive(uint8_t drive);
void rally_dos_print(const char *dollar_terminated);
uint16_t rally_dos_max_free(void);
int rally_dos_exec(const char *path);
uint16_t rally_dos_child_status(void);

uint8_t rally_get_video_mode(void);
void rally_bios_video_mode(uint8_t mode);
void rally_far_read(uint16_t segment, uint16_t offset, void *buffer, uint16_t count);
void rally_far_write(uint16_t segment, uint16_t offset, const void *buffer, uint16_t count);

#endif
