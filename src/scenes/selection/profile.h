#ifndef WRF_SELECTION_PROFILE_H
#define WRF_SELECTION_PROFILE_H

#include "module_abi.h"

#include <stdbool.h>
#include <stdint.h>

/* The player's name and progress, kept as text in data/profile.ini. */
struct profile {
    bool named;
    char name[3];
    uint8_t stars[4][4]; /* best result by cup and stage: 3, 2, 1 for first to third, 0 when not passed */
};

/* Players may edit the file, so anything the game could not have written counts as absent. */
void profile_parse(struct profile *profile, const char *text);
int profile_save(const struct profile *profile, const wrf_host_v2 *host);

/* Characters of a name, in the order the name page shows them. */
extern const char profile_alphabet[];
extern const char *const cup_names[4];

/* A cup is won by passing all its stages with enough stars, which opens the next cup.
   old_wins has a bit for each cup won in SETUP.CFG before stars were counted. */
bool cup_won(const struct profile *profile, uint8_t old_wins, unsigned cup);
bool cup_open(const struct profile *profile, uint8_t old_wins, unsigned cup);
/* What a stage needs besides an open cup. */
bool earlier_stages_passed(const struct profile *profile, uint8_t old_wins, unsigned cup, unsigned stage);

#endif
