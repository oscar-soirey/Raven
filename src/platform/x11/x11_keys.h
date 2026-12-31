/**
 * Raven - platform/x11/x11_keys.h
 * The key symbols and modifier masks of X11 to Raven keys (x11_keys.c).
 * xkbcommon gives the same key symbols, so the Wayland platform uses them
 * too; this header needs no Xlib, and a build with Wayland only needs the
 * headers <X11/X.h> and <X11/keysym.h> (xorgproto), not libX11.
 */

#ifndef RVN_X11_KEYS_H
#define RVN_X11_KEYS_H

#include "../platform.h"

/** Maps an X11 (or xkbcommon) key symbol to a Raven key, or R_KEY_UNKNOWN. */
RKey rvn_x11_translate_keysym(unsigned long symbol);

/** Converts the modifier bits of an X11 event state. */
uint32_t rvn_x11_translate_modifiers(unsigned int state);

#endif /* RVN_X11_KEYS_H */
