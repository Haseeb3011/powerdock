// SPDX-License-Identifier: GPL-2.0-or-later
// Pointer and key events for the test desktop only (scripts/nest/nest), sent
// through KWin's fake-input protocol, which the nested KWin lets anyone use.
//
// One process serves the whole session: like a real mouse, it stays plugged in.
// (A device that goes away leaves the windows never told the pointer moved on.)
// `inject DONEFILE` reads one line of actions at a time from standard input and
// writes the number of lines finished to DONEFILE.
//
//   move X Y          jump the pointer there
//   glide X Y         travel there in small steps, as a hand would
//   sweep X Y MS HZ   travel there in MS milliseconds, reporting HZ times a second, as
//                     a mouse does (125 to 1000): for measuring
//   down|up BUTTON    left or right; a press ends when this program does
//   scroll N          N wheel notches, positive is down
//   key NAME          press and release; keydown/keyup NAME hold and let go
//   type TEXT         letters and digits; _ types a space
//   sleep MS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <wayland-client.h>
#include "fake-input.h"

static struct org_kde_kwin_fake_input *fake;
static struct wl_display *display;
static double x, y;

static void add(void *data, struct wl_registry *r, uint32_t name, const char *iface, uint32_t version) {
    (void)data;
    if (!strcmp(iface, "org_kde_kwin_fake_input"))
        fake = wl_registry_bind(r, name, &org_kde_kwin_fake_input_interface, version < 4 ? version : 4);
}
static void gone(void *d, struct wl_registry *r, uint32_t n) { (void)d; (void)r; (void)n; }
static const struct wl_registry_listener listener = { add, gone };

// Linux key codes, US layout.
static const struct { const char *name; uint32_t code; } keys[] = {
    {"esc", 1}, {"backspace", 14}, {"tab", 15}, {"enter", 28}, {"ctrl", 29}, {"shift", 42},
    {"alt", 56}, {"space", 57}, {"up", 103}, {"left", 105}, {"right", 106}, {"down", 108},
    {"delete", 111}, {"home", 102}, {"end", 107}, {"super", 125}, {"menu", 127},
};
static const char *letters = "qwertyuiop\0asdfghjkl\0zxcvbnm";

static uint32_t code_of(const char *name) {
    for (size_t i = 0; i < sizeof keys / sizeof *keys; ++i)
        if (!strcmp(name, keys[i].name))
            return keys[i].code;
    if (name[0] && !name[1]) {
        const char *row = letters;
        const uint32_t first[] = {16, 30, 44};
        for (int i = 0; i < 3; ++i, row += strlen(row) + 1) {
            const char *at = strchr(row, name[0]);
            if (at)
                return first[i] + (uint32_t)(at - row);
        }
        if (name[0] >= '1' && name[0] <= '9')
            return (uint32_t)(name[0] - '1') + 2;
        if (name[0] == '0')
            return 11;
        if (name[0] == '_')
            return 57;
    }
    const int number = atoi(name);
    if (number > 0)
        return (uint32_t)number;
    fprintf(stderr, "inject: unknown key %s\n", name);
    exit(2);
}

static void settle(int ms) {
    wl_display_roundtrip(display);
    usleep(ms * 1000);
}

static void key(uint32_t code, int down) {
    org_kde_kwin_fake_input_keyboard_key(fake, code, down);
    settle(20);
}

static void tap(uint32_t code) {
    key(code, 1);
    key(code, 0);
}

static void act(int argc, char **argv) {
    for (int i = 0; i < argc; ++i) {
        const char *c = argv[i];
        if ((!strcmp(c, "move") || !strcmp(c, "glide")) && i + 2 < argc) {
            const double tx = atof(argv[++i]), ty = atof(argv[++i]);
            const int steps = strcmp(c, "glide") ? 1 : 20;
            for (int s = 1; s <= steps; ++s) {
                org_kde_kwin_fake_input_pointer_motion_absolute(fake, wl_fixed_from_double(x + (tx - x) * s / steps),
                                                                wl_fixed_from_double(y + (ty - y) * s / steps));
                settle(15);
            }
            x = tx;
            y = ty;
        } else if (!strcmp(c, "sweep") && i + 4 < argc) {
            const double tx = atof(argv[++i]), ty = atof(argv[++i]);
            const int ms = atoi(argv[++i]), hz = atoi(argv[++i]);
            const int steps = ms * hz / 1000 > 0 ? ms * hz / 1000 : 1;
            struct timespec next;
            clock_gettime(CLOCK_MONOTONIC, &next);
            for (int s = 1; s <= steps; ++s) {
                org_kde_kwin_fake_input_pointer_motion_absolute(fake, wl_fixed_from_double(x + (tx - x) * s / steps),
                                                                wl_fixed_from_double(y + (ty - y) * s / steps));
                wl_display_flush(display);
                next.tv_nsec += 1000000000L / hz;
                if (next.tv_nsec >= 1000000000L) {
                    next.tv_nsec -= 1000000000L;
                    ++next.tv_sec;
                }
                clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &next, NULL);
            }
            x = tx;
            y = ty;
            continue; // no pause: the next sweep follows on
        } else if ((!strcmp(c, "down") || !strcmp(c, "up")) && i + 1 < argc) {
            const uint32_t button = strcmp(argv[++i], "right") ? 0x110 : 0x111;
            org_kde_kwin_fake_input_button(fake, button, c[0] == 'd');
        } else if (!strcmp(c, "scroll") && i + 1 < argc) {
            const int notches = atoi(argv[++i]);
            for (int n = 0; n < abs(notches); ++n) {
                org_kde_kwin_fake_input_axis(fake, 0, wl_fixed_from_int(notches > 0 ? 15 : -15));
                settle(60);
            }
        } else if (!strcmp(c, "key") && i + 1 < argc) {
            tap(code_of(argv[++i]));
        } else if ((!strcmp(c, "keydown") || !strcmp(c, "keyup")) && i + 1 < argc) {
            key(code_of(argv[++i]), c[3] == 'd');
        } else if (!strcmp(c, "type") && i + 1 < argc) {
            for (const char *t = argv[++i]; *t; ++t) {
                const char one[2] = {*t, 0};
                tap(code_of(one));
            }
        } else if (!strcmp(c, "sleep") && i + 1 < argc) {
            usleep(atoi(argv[++i]) * 1000);
        } else {
            fprintf(stderr, "inject: cannot do %s\n", c);
        }
        settle(30);
    }
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fputs("usage: inject DONEFILE (actions on standard input)\n", stderr);
        return 2;
    }
    display = wl_display_connect(NULL);
    if (!display) return 1;
    struct wl_registry *registry = wl_display_get_registry(display);
    wl_registry_add_listener(registry, &listener, NULL);
    wl_display_roundtrip(display);
    if (!fake) return 2;
    org_kde_kwin_fake_input_authenticate(fake, "test", "nested test");
    // KWin drops what arrives before it has set the new device up.
    wl_display_roundtrip(display);
    usleep(150000);

    char line[4096];
    for (int done = 1; fgets(line, sizeof line, stdin); ++done) {
        char *words[512];
        int count = 0;
        for (char *w = strtok(line, " \n"); w && count < 512; w = strtok(NULL, " \n"))
            words[count++] = w;
        act(count, words);
        wl_display_roundtrip(display);
        FILE *file = fopen(argv[1], "w");
        if (file) {
            fprintf(file, "%d\n", done);
            fclose(file);
        }
    }
    wl_display_disconnect(display);
    return 0;
}
