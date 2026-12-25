#include "profile.h"
#include "setup_config.h"

#include <stdio.h>
#include <string.h>

const char profile_alphabet[] = "abcdefghijklmnopqrstuvwxyz 0123456789-.!?";
const char *const cup_names[4] = {"rookie", "amateur", "pro-am", "pro"};

/* The text after "\nkey=", or NULL. */
static const char *find(const char *text, const char *key)
{
    char line[16];
    snprintf(line, sizeof(line), "\n%s=", key);
    const char *found = strstr(text, line);
    return found ? found + strlen(line) : NULL;
}

static bool parse_name(char name[3], const char *value)
{
    size_t length = value ? strcspn(value, "\r\n") : 0;
    if (!length || length > 3)
        return false;
    memset(name, ' ', 3); /* editors may strip the spaces at the end */
    for (size_t i = 0; i < length; ++i) {
        name[i] = value[i] >= 'A' && value[i] <= 'Z' ? value[i] - 'A' + 'a' : value[i];
        if (!strchr(profile_alphabet, name[i]))
            return false;
    }
    return true;
}

void profile_parse(struct profile *profile, const char *text)
{
    memset(profile, 0, sizeof(*profile));
    profile->named = parse_name(profile->name, find(text, "name"));
    for (unsigned cup = 0; cup < 4; ++cup) {
        const char *value = find(text, cup_names[cup]);
        if (!value || strcspn(value, "\r\n") != 7 || strspn(value, "0123 ") < 7)
            continue;
        for (unsigned stage = 0; stage < 4; ++stage)
            if (value[stage * 2] != ' ')
                profile->stars[cup][stage] = (uint8_t)(value[stage * 2] - '0');
    }
}

int profile_save(const struct profile *profile, const wrf_host_v2 *host)
{
    if (!host->write_resource)
        return 0;
    char text[128];
    int size = snprintf(text, sizeof(text), "[player]\n");
    if (profile->named)
        size += snprintf(text + size, sizeof(text) - (size_t)size, "name=%.3s\n", profile->name);
    for (unsigned cup = 0; cup < 4; ++cup) {
        const uint8_t *stars = profile->stars[cup];
        size += snprintf(text + size, sizeof(text) - (size_t)size, "%s=%u %u %u %u\n",
                         cup_names[cup], stars[0], stars[1], stars[2], stars[3]);
    }
    return host->write_resource(host->context, WRF_PROFILE_PATH, (const uint8_t *)text, (uint32_t)size);
}

bool cup_won(const struct profile *profile, uint8_t old_wins, unsigned cup)
{
    /* An average of 2.00, 1.50 and 1.00 stars: the harder the cup, the less it asks. */
    static const unsigned needed[4] = {8, 6, 4, 4};
    unsigned total = 0;
    if (old_wins & (1u << cup))
        return true;
    for (unsigned stage = 0; stage < 4; ++stage) {
        if (!profile->stars[cup][stage])
            return false;
        total += profile->stars[cup][stage];
    }
    return total >= needed[cup];
}

bool cup_open(const struct profile *profile, uint8_t old_wins, unsigned cup)
{
    return cup == 0 || cup_won(profile, old_wins, cup - 1) || cup_won(profile, old_wins, cup);
}

bool earlier_stages_passed(const struct profile *profile, uint8_t old_wins, unsigned cup, unsigned stage)
{
    if (cup_won(profile, old_wins, cup))
        return true;
    for (unsigned i = 0; i < stage; ++i)
        if (!profile->stars[cup][i])
            return false;
    return true;
}
