/**
 * Raven tests - test_wayland.c
 * The Wayland platform against a small compositor run in this process: a
 * window is made, configured, resized, scaled, clicked, typed into (also
 * through an input method: text-input-v3), scrolled and pinched with a
 * trackpad, given the clipboard, dropped on, hidden and closed, and what
 * Raven asked of the compositor is checked.
 *
 * The compositor is written here on libwayland-server, opened at run time.
 * No GPU is used (null backend): what is tested is the dialogue with the
 * compositor. Skipped (77) where libwayland-server, libwayland-client or
 * libxkbcommon is missing.
 */

#if defined(__linux__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE
#endif

#include "test.h"

#include <dlfcn.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

/* ---------------------------------------------------------------------------
 *  The protocol tables of Raven (wayland_protocols.h), shared with the server side
 * ------------------------------------------------------------------------- */

struct wl_proxy;
struct wl_message { const char* name; const char* signature; const struct wl_interface** types; };
struct wl_interface { const char* name; int version; int method_count; const struct wl_message* methods; int event_count; const struct wl_message* events; };
struct wl_array { size_t size; size_t alloc; void* data; };

/* (the client side of the tables is not used here) */
static struct wl_proxy* test_no_marshal(struct wl_proxy* proxy, uint32_t opcode, const struct wl_interface* interface, uint32_t version, uint32_t flags, ...) {
	(void)opcode; (void)interface; (void)version; (void)flags;
	return proxy;
}
static int test_no_listener(struct wl_proxy* proxy, void (**listener)(void), void* data) { (void)proxy; (void)listener; (void)data; return 0; }
static void test_no_proxy(struct wl_proxy* proxy) { (void)proxy; }
static uint32_t test_no_version(struct wl_proxy* proxy) { (void)proxy; return 1; }
static void test_no_set(struct wl_proxy* proxy, void* data) { (void)proxy; (void)data; }
static void* test_no_get(struct wl_proxy* proxy) { (void)proxy; return NULL; }
#define RVN_WL_MARSHAL test_no_marshal
#define RVN_WL_MARSHAL_FLAG_DESTROY 1
#define RVN_WL_ADD_LISTENER test_no_listener
#define RVN_WL_PROXY_DESTROY test_no_proxy
#define RVN_WL_GET_VERSION test_no_version
#define RVN_WL_SET_USER_DATA test_no_set
#define RVN_WL_GET_USER_DATA test_no_get

#include "wayland_protocols.h"

/* ---------------------------------------------------------------------------
 *  libwayland-server and libxkbcommon
 * ------------------------------------------------------------------------- */

struct wl_display;
struct wl_event_loop;
struct wl_client;
struct wl_resource;
struct wl_global;
typedef void (*wl_bind_fn)(struct wl_client* client, void* data, uint32_t version, uint32_t id);

static struct {
	void* library;
	struct wl_display* (*display_create)(void);
	void (*display_destroy)(struct wl_display* display);
	void (*display_destroy_clients)(struct wl_display* display);
	const char* (*display_add_socket_auto)(struct wl_display* display);
	struct wl_event_loop* (*display_get_event_loop)(struct wl_display* display);
	void (*display_flush_clients)(struct wl_display* display);
	uint32_t (*display_next_serial)(struct wl_display* display);
	int (*event_loop_dispatch)(struct wl_event_loop* loop, int timeout);
	struct wl_global* (*global_create)(struct wl_display* display, const struct wl_interface* interface, int version, void* data, wl_bind_fn bind);
	struct wl_resource* (*resource_create)(struct wl_client* client, const struct wl_interface* interface, int version, uint32_t id);
	void (*resource_set_implementation)(struct wl_resource* resource, const void* implementation, void* data, void (*destroy)(struct wl_resource*));
	void (*resource_post_event)(struct wl_resource* resource, uint32_t opcode, ...);
	void* (*resource_get_user_data)(struct wl_resource* resource);
	void (*resource_destroy)(struct wl_resource* resource);
	struct wl_client* (*resource_get_client)(struct wl_resource* resource);
	int (*resource_get_version)(struct wl_resource* resource);
} S;

struct xkb_rule_names { const char *rules, *model, *layout, *variant, *options; };
static struct {
	void* library;
	void* (*context_new)(int flags);
	void* (*keymap_new_from_names)(void* context, const struct xkb_rule_names* names, int flags);
	char* (*keymap_get_as_string)(void* keymap, int format);
	uint32_t (*keymap_mod_get_index)(void* keymap, const char* name);
	void (*keymap_unref)(void* keymap);
	void (*context_unref)(void* context);
} X;

static int test_symbol(void* library, const char* name, void* out) {
	void* symbol = dlsym(library, name);
	memcpy(out, &symbol, sizeof(void*));
	return symbol != NULL;
}

static int test_load(void) {
	int ok = 1;
	void* client = dlopen("libwayland-client.so.0", RTLD_NOW);
	S.library = dlopen("libwayland-server.so.0", RTLD_NOW);
	X.library = dlopen("libxkbcommon.so.0", RTLD_NOW);
	if (!client || !S.library || !X.library) return 0;
	dlclose(client);
	ok &= test_symbol(S.library, "wl_display_create", &S.display_create);
	ok &= test_symbol(S.library, "wl_display_destroy", &S.display_destroy);
	ok &= test_symbol(S.library, "wl_display_destroy_clients", &S.display_destroy_clients);
	ok &= test_symbol(S.library, "wl_display_add_socket_auto", &S.display_add_socket_auto);
	ok &= test_symbol(S.library, "wl_display_get_event_loop", &S.display_get_event_loop);
	ok &= test_symbol(S.library, "wl_display_flush_clients", &S.display_flush_clients);
	ok &= test_symbol(S.library, "wl_display_next_serial", &S.display_next_serial);
	ok &= test_symbol(S.library, "wl_event_loop_dispatch", &S.event_loop_dispatch);
	ok &= test_symbol(S.library, "wl_global_create", &S.global_create);
	ok &= test_symbol(S.library, "wl_resource_create", &S.resource_create);
	ok &= test_symbol(S.library, "wl_resource_set_implementation", &S.resource_set_implementation);
	ok &= test_symbol(S.library, "wl_resource_post_event", &S.resource_post_event);
	ok &= test_symbol(S.library, "wl_resource_get_user_data", &S.resource_get_user_data);
	ok &= test_symbol(S.library, "wl_resource_destroy", &S.resource_destroy);
	ok &= test_symbol(S.library, "wl_resource_get_client", &S.resource_get_client);
	ok &= test_symbol(S.library, "wl_resource_get_version", &S.resource_get_version);
	ok &= test_symbol(X.library, "xkb_context_new", &X.context_new);
	ok &= test_symbol(X.library, "xkb_keymap_new_from_names", &X.keymap_new_from_names);
	ok &= test_symbol(X.library, "xkb_keymap_get_as_string", &X.keymap_get_as_string);
	ok &= test_symbol(X.library, "xkb_keymap_mod_get_index", &X.keymap_mod_get_index);
	ok &= test_symbol(X.library, "xkb_keymap_unref", &X.keymap_unref);
	ok &= test_symbol(X.library, "xkb_context_unref", &X.context_unref);
	return ok;
}

/* ---------------------------------------------------------------------------
 *  The compositor
 *
 *  Each interface gets a table of request handlers built from its
 *  description: "destroy" and "release" destroy the resource, the others do
 *  nothing unless the test gives them something to do. (A handler that
 *  ignores its arguments is called with more than it declares; the C
 *  calling conventions of Linux allow it, and it is test code.)
 * ------------------------------------------------------------------------- */

typedef void (*test_handler)(void);

#define TEST_MAX_HANDLERS 32
typedef struct test_impl {
	const struct wl_interface* interface;
	test_handler handlers[TEST_MAX_HANDLERS];
} test_impl;

static void test_request_ignored(void) {}
static void test_request_destroy(struct wl_client* client, struct wl_resource* resource) {
	(void)client;
	S.resource_destroy(resource);
}

static void test_impl_init(test_impl* impl, const struct wl_interface* interface) {
	int i;
	impl->interface = interface;
	for (i = 0; i < interface->method_count && i < TEST_MAX_HANDLERS; i++) {
		const char* name = interface->methods[i].name;
		if (strcmp(name, "destroy") == 0 || strcmp(name, "release") == 0) impl->handlers[i] = (test_handler)test_request_destroy;
		else impl->handlers[i] = test_request_ignored;
	}
}

static int test_opcode(const struct wl_interface* interface, const char* name, int request) {
	int i, count = request ? interface->method_count : interface->event_count;
	const struct wl_message* messages = request ? interface->methods : interface->events;
	for (i = 0; i < count; i++) if (strcmp(messages[i].name, name) == 0) return i;
	printf("  (no %s %s.%s)\n", request ? "request" : "event", interface->name, name);
	abort();
}

static void test_on(test_impl* impl, const char* request, test_handler handler) {
	impl->handlers[test_opcode(impl->interface, request, 1)] = handler;
}

#define EVENT(resource, interface, name, ...) S.resource_post_event((resource), (uint32_t)test_opcode(&rvn_##interface##_interface, name, 0), __VA_ARGS__)
#define EVENT0(resource, interface, name) S.resource_post_event((resource), (uint32_t)test_opcode(&rvn_##interface##_interface, name, 0))

static struct wl_resource* test_create(struct wl_client* client, test_impl* impl, uint32_t version, uint32_t id, void* data) {
	struct wl_resource* resource = S.resource_create(client, impl->interface, (int)version, id);
	S.resource_set_implementation(resource, impl->handlers, data, NULL);
	return resource;
}

static test_impl I_compositor, I_surface, I_region, I_subcompositor, I_subsurface, I_shm, I_seat, I_pointer, I_keyboard, I_touch,
	I_output, I_wm_base, I_xdg_surface, I_toplevel, I_decoration_manager, I_decoration, I_viewporter, I_viewport,
	I_fractional_manager, I_fractional, I_shape_manager, I_shape_device, I_ddm, I_data_device, I_data_source, I_data_offer,
	I_tablet_manager, I_tablet_seat, I_tablet, I_tool, I_tool_shape,
	I_gestures, I_swipe, I_pinch, I_hold, I_text_input_manager, I_text_input;

/* What the compositor saw, and what the test asks it to do: shared between the two threads. */
static pthread_mutex_t g_lock = PTHREAD_MUTEX_INITIALIZER;
static struct {
	struct wl_display* display;
	char socket[64];
	int ready, stop;

	struct wl_resource* surface;          /* of the toplevel */
	struct wl_resource* last_surface;     /* the last one made, whatever it is for */
	struct wl_resource* xdg_surface;
	struct wl_resource* toplevel;
	struct wl_resource* fractional;
	struct wl_resource* pointer;
	struct wl_resource* keyboard;
	struct wl_resource* touch;
	struct wl_resource* tablet_seat;
	int tool_shape_made;
	struct wl_resource* swipe;
	struct wl_resource* pinch;
	struct wl_resource* hold;
	struct wl_resource* data_device;
	struct wl_resource* shape_device;
	struct wl_resource* selection_source;
	struct wl_client* client;

	char title[128];
	char app_id[128];
	int toplevels_made;
	int decoration_mode;
	uint32_t configure_serial, acked_serial;
	int null_attached;
	int viewport_width, viewport_height;
	uint32_t last_shape;
	uint32_t shape_serial, enter_serial;
	uint32_t button_serial, move_serial;
	int moves;
	char copied[256];
	int copied_done;
	char selection_mimes[256];
	const char* read_mime;     /* what do_read_selection asks for (NULL: plain text) */

	const char* offer_text;    /* what our offers hold when they are read */

	/* the text input of the seat (text-input-v3) and what Raven told it */
	struct wl_resource* text_input;
	int ti_enabled, ti_enables, ti_disables, ti_commits, ti_cause_other;
	char ti_surrounding[256];
	int ti_cursor, ti_anchor;
	uint32_t ti_hint, ti_purpose;
	int ti_rect[4];

	/* a command from the test thread, run by the compositor thread */
	void (*command)(void*);
	void* argument;
	int command_done;
} C;

static char* g_keymap;
static uint32_t g_shift_mask;

/* ---- wl_surface ---- */

static void surface_attach(struct wl_client* client, struct wl_resource* resource, struct wl_resource* buffer, int32_t x, int32_t y) {
	(void)client; (void)resource; (void)x; (void)y;
	if (!buffer && resource == C.surface) C.null_attached++;
}

static void surface_commit(struct wl_client* client, struct wl_resource* resource) {
	(void)client;
	/* the initial commit of a toplevel: configure it */
	if (resource == C.surface && C.toplevel && C.configure_serial == 0) {
		struct wl_array states = { 0, 0, NULL };
		EVENT(C.toplevel, xdg_toplevel, "configure", 0, 0, &states);
		C.configure_serial = S.display_next_serial(C.display);
		EVENT(C.xdg_surface, xdg_surface, "configure", C.configure_serial);
	}
}

static void compositor_create_surface(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	C.last_surface = test_create(client, &I_surface, (uint32_t)S.resource_get_version(resource), id, NULL);
}

static void compositor_create_region(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	test_create(client, &I_region, 1, id, NULL);
	(void)resource;
}

static void bind_compositor(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	C.client = client;
	test_create(client, &I_compositor, version, id, NULL);
}

static void subcompositor_get_subsurface(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* surface, struct wl_resource* parent) {
	(void)resource; (void)surface; (void)parent;
	test_create(client, &I_subsurface, 1, id, NULL);
}
static void bind_subcompositor(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_subcompositor, version, id, NULL);
}
static void bind_shm(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	struct wl_resource* shm = test_create(client, &I_shm, version, id, NULL);
	(void)data;
	EVENT(shm, wl_shm, "format", 0u);
	EVENT(shm, wl_shm, "format", 1u);
}

/* ---- seat ---- */

static void seat_get_pointer(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	C.pointer = test_create(client, &I_pointer, (uint32_t)S.resource_get_version(resource), id, NULL);
}

static void seat_get_touch(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	C.touch = test_create(client, &I_touch, (uint32_t)S.resource_get_version(resource), id, NULL);
}

static void seat_get_keyboard(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	size_t size = strlen(g_keymap) + 1;
#if defined(__linux__)
	int fd = (int)memfd_create("keymap", MFD_CLOEXEC);
#else
	/* (no memfd_create on every BSD: a temporary file with no name) */
	FILE* file = tmpfile();
	int fd = file ? dup(fileno(file)) : -1;
	if (file) fclose(file);
#endif
	C.keyboard = test_create(client, &I_keyboard, (uint32_t)S.resource_get_version(resource), id, NULL);
	if (fd >= 0 && write(fd, g_keymap, size) == (ssize_t)size) {
		EVENT(C.keyboard, wl_keyboard, "keymap", 1u, fd, (uint32_t)size);
	}
	if (fd >= 0) close(fd);
	EVENT(C.keyboard, wl_keyboard, "repeat_info", 40, 60);
}

static void bind_seat(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	struct wl_resource* seat = test_create(client, &I_seat, version, id, NULL);
	(void)data;
	EVENT(seat, wl_seat, "capabilities", 7u);   /* pointer | keyboard | touch */
	if (version >= 2) EVENT(seat, wl_seat, "name", "seat0");
}

static void bind_output(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	struct wl_resource* output = test_create(client, &I_output, version, id, NULL);
	(void)data;
	EVENT(output, wl_output, "geometry", 0, 0, 600, 340, 0, "Raven", "Test", 0);
	EVENT(output, wl_output, "mode", 3u, 1920, 1080, 60000);
	if (version >= 2) EVENT(output, wl_output, "scale", 1);
	if (version >= 2) EVENT0(output, wl_output, "done");
}

/* ---- xdg-shell ---- */

static void toplevel_set_title(struct wl_client* client, struct wl_resource* resource, const char* title) {
	(void)client; (void)resource;
	snprintf(C.title, sizeof(C.title), "%s", title);
}
static void toplevel_set_app_id(struct wl_client* client, struct wl_resource* resource, const char* app_id) {
	(void)client; (void)resource;
	snprintf(C.app_id, sizeof(C.app_id), "%s", app_id);
}
static void toplevel_move(struct wl_client* client, struct wl_resource* resource, struct wl_resource* seat, uint32_t serial) {
	(void)client; (void)resource; (void)seat;
	C.move_serial = serial;
	C.moves++;
}
static void toplevel_destroy(struct wl_client* client, struct wl_resource* resource) {
	(void)client;
	if (resource == C.toplevel) C.toplevel = NULL;
	S.resource_destroy(resource);
}
static void srv_xdg_surface_get_toplevel(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	C.toplevel = test_create(client, &I_toplevel, (uint32_t)S.resource_get_version(resource), id, NULL);
	C.xdg_surface = resource;
	C.configure_serial = 0;
	C.toplevels_made++;
}
static void xdg_surface_ack(struct wl_client* client, struct wl_resource* resource, uint32_t serial) {
	(void)client; (void)resource;
	C.acked_serial = serial;
}
static void srv_xdg_surface_destroy(struct wl_client* client, struct wl_resource* resource) {
	(void)client;
	if (resource == C.xdg_surface) C.xdg_surface = NULL;
	S.resource_destroy(resource);
}
static void wm_base_get_xdg_surface(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* surface) {
	test_create(client, &I_xdg_surface, (uint32_t)S.resource_get_version(resource), id, NULL);
	C.surface = surface;
}
static void bind_wm_base(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_wm_base, version, id, NULL);
}

/* ---- decorations, viewports, fractional scale, cursor shapes ---- */

static struct wl_resource* g_decoration;
static void decoration_set_mode(struct wl_client* client, struct wl_resource* resource, uint32_t mode) {
	(void)client;
	C.decoration_mode = (int)mode;
	EVENT(resource, zxdg_toplevel_decoration_v1, "configure", mode);
}
static void decoration_manager_get(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* toplevel) {
	(void)resource; (void)toplevel;
	g_decoration = test_create(client, &I_decoration, 1, id, NULL);
}
static void bind_decoration_manager(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_decoration_manager, version, id, NULL);
}

static void viewport_set_destination(struct wl_client* client, struct wl_resource* resource, int32_t width, int32_t height) {
	(void)client; (void)resource;
	C.viewport_width = width;
	C.viewport_height = height;
}
static void viewporter_get(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* surface) {
	(void)resource; (void)surface;
	test_create(client, &I_viewport, 1, id, NULL);
}
static void bind_viewporter(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_viewporter, version, id, NULL);
}

static void fractional_get(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* surface) {
	struct wl_resource* fractional = test_create(client, &I_fractional, 1, id, NULL);
	(void)resource; (void)surface;
	if (!C.fractional) C.fractional = fractional;
}
static void bind_fractional(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_fractional_manager, version, id, NULL);
}

static void shape_set_shape(struct wl_client* client, struct wl_resource* resource, uint32_t serial, uint32_t shape) {
	(void)client; (void)resource;
	C.shape_serial = serial;
	C.last_shape = shape;
}
static void shape_get_pointer(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* pointer) {
	(void)resource; (void)pointer;
	C.shape_device = test_create(client, &I_shape_device, 1, id, NULL);
}
static void shape_get_tablet_tool(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* tool) {
	(void)resource; (void)tool;
	test_create(client, &I_tool_shape, 1, id, NULL);
	C.tool_shape_made++;
}

/* ---- tablets ---- */

static void tablet_manager_get_seat(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* seat) {
	(void)resource; (void)seat;
	C.tablet_seat = test_create(client, &I_tablet_seat, 1, id, NULL);
}
static void bind_tablet_manager(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_tablet_manager, version, id, NULL);
}

/* ---- the gestures of a trackpad ---- */

static void gestures_get_swipe(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* pointer) {
	(void)pointer;
	C.swipe = test_create(client, &I_swipe, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void gestures_get_pinch(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* pointer) {
	(void)pointer;
	C.pinch = test_create(client, &I_pinch, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void gestures_get_hold(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* pointer) {
	(void)pointer;
	C.hold = test_create(client, &I_hold, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void bind_gestures(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_gestures, version, id, NULL);
}

/* ---- input methods (text-input-v3) ---- */

static void ti_enable(struct wl_client* client, struct wl_resource* resource) {
	(void)client; (void)resource;
	C.ti_enabled = 1;
	C.ti_enables++;
}
static void ti_disable(struct wl_client* client, struct wl_resource* resource) {
	(void)client; (void)resource;
	C.ti_enabled = 0;
	C.ti_disables++;
}
static void ti_set_surrounding_text(struct wl_client* client, struct wl_resource* resource, const char* text, int32_t cursor, int32_t anchor) {
	(void)client; (void)resource;
	snprintf(C.ti_surrounding, sizeof(C.ti_surrounding), "%s", text);
	C.ti_cursor = cursor;
	C.ti_anchor = anchor;
}
static void ti_set_text_change_cause(struct wl_client* client, struct wl_resource* resource, uint32_t cause) {
	(void)client; (void)resource;
	if (cause == ZWP_TEXT_INPUT_V3_CHANGE_CAUSE_OTHER) C.ti_cause_other++;
}
static void ti_set_content_type(struct wl_client* client, struct wl_resource* resource, uint32_t hint, uint32_t purpose) {
	(void)client; (void)resource;
	C.ti_hint = hint;
	C.ti_purpose = purpose;
}
static void ti_set_cursor_rectangle(struct wl_client* client, struct wl_resource* resource, int32_t x, int32_t y, int32_t width, int32_t height) {
	(void)client; (void)resource;
	C.ti_rect[0] = x;
	C.ti_rect[1] = y;
	C.ti_rect[2] = width;
	C.ti_rect[3] = height;
}
static void ti_commit(struct wl_client* client, struct wl_resource* resource) {
	(void)client; (void)resource;
	C.ti_commits++;
}
static void ti_manager_get_text_input(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* seat) {
	(void)seat;
	C.text_input = test_create(client, &I_text_input, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void bind_text_input_manager(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_text_input_manager, version, id, NULL);
}

static void bind_shape_manager(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_shape_manager, version, id, NULL);
}

/* ---- data devices ---- */

static void source_offer(struct wl_client* client, struct wl_resource* resource, const char* mime) {
	(void)client; (void)resource;
	if (strlen(C.selection_mimes) + strlen(mime) + 2 < sizeof(C.selection_mimes)) {
		strcat(C.selection_mimes, mime);
		strcat(C.selection_mimes, " ");
	}
}
static void ddm_create_source(struct wl_client* client, struct wl_resource* resource, uint32_t id) {
	test_create(client, &I_data_source, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void device_set_selection(struct wl_client* client, struct wl_resource* resource, struct wl_resource* source, uint32_t serial) {
	(void)client; (void)resource; (void)serial;
	C.selection_source = source;
}
static void ddm_get_device(struct wl_client* client, struct wl_resource* resource, uint32_t id, struct wl_resource* seat) {
	(void)seat;
	C.data_device = test_create(client, &I_data_device, (uint32_t)S.resource_get_version(resource), id, NULL);
}
static void bind_ddm(struct wl_client* client, void* data, uint32_t version, uint32_t id) {
	(void)data;
	test_create(client, &I_ddm, version, id, NULL);
}
/* Raven reads one of our offers: another application answers. */
static void offer_receive(struct wl_client* client, struct wl_resource* resource, const char* mime, int32_t fd) {
	const char* text = C.offer_text ? C.offer_text : "";
	(void)client; (void)resource; (void)mime;
	if (write(fd, text, strlen(text)) < 0) {}
	close(fd);
}

static void* compositor_thread(void* unused) {
	struct wl_event_loop* loop;
	const char* socket;
	(void)unused;
	C.display = S.display_create();
	socket = S.display_add_socket_auto(C.display);
	snprintf(C.socket, sizeof(C.socket), "%s", socket ? socket : "");
	loop = S.display_get_event_loop(C.display);

	S.global_create(C.display, &rvn_wl_compositor_interface, 6, NULL, bind_compositor);
	S.global_create(C.display, &rvn_wl_subcompositor_interface, 1, NULL, bind_subcompositor);
	S.global_create(C.display, &rvn_wl_shm_interface, 1, NULL, bind_shm);
	S.global_create(C.display, &rvn_wl_seat_interface, 8, NULL, bind_seat);
	S.global_create(C.display, &rvn_wl_output_interface, 4, NULL, bind_output);
	S.global_create(C.display, &rvn_xdg_wm_base_interface, 5, NULL, bind_wm_base);
	S.global_create(C.display, &rvn_zxdg_decoration_manager_v1_interface, 1, NULL, bind_decoration_manager);
	S.global_create(C.display, &rvn_wp_viewporter_interface, 1, NULL, bind_viewporter);
	S.global_create(C.display, &rvn_wp_fractional_scale_manager_v1_interface, 1, NULL, bind_fractional);
	S.global_create(C.display, &rvn_wp_cursor_shape_manager_v1_interface, 1, NULL, bind_shape_manager);
	S.global_create(C.display, &rvn_wl_data_device_manager_interface, 3, NULL, bind_ddm);
	S.global_create(C.display, &rvn_zwp_tablet_manager_v2_interface, 1, NULL, bind_tablet_manager);
	S.global_create(C.display, &rvn_zwp_pointer_gestures_v1_interface, 3, NULL, bind_gestures);
	S.global_create(C.display, &rvn_zwp_text_input_manager_v3_interface, 1, NULL, bind_text_input_manager);

	pthread_mutex_lock(&g_lock);
	C.ready = 1;
	pthread_mutex_unlock(&g_lock);
	for (;;) {
		int stop;
		S.event_loop_dispatch(loop, 5);
		pthread_mutex_lock(&g_lock);
		if (C.command) {
			C.command(C.argument);
			C.command = NULL;
			C.command_done = 1;
		}
		stop = C.stop;
		pthread_mutex_unlock(&g_lock);
		S.display_flush_clients(C.display);
		if (stop) break;
	}
	S.display_destroy_clients(C.display);
	S.display_destroy(C.display);
	return NULL;
}

/* Runs a function on the compositor thread and waits for it, while Raven keeps answering. */
static void compositor_do(void (*command)(void*), void* argument) {
	int done = 0;
	struct timespec start, now;
	clock_gettime(CLOCK_MONOTONIC, &start);
	now = start;
	pthread_mutex_lock(&g_lock);
	C.command = command;
	C.argument = argument;
	C.command_done = 0;
	pthread_mutex_unlock(&g_lock);
	/* (by the clock: while something coasts Rwait_frame does not wait, and a count of frames went by before
	 * the compositor had its turn; the next command then took the place of this one) */
	while (!done && now.tv_sec - start.tv_sec < 10) {
		Rwait_frame(0.005);
		clock_gettime(CLOCK_MONOTONIC, &now);
		pthread_mutex_lock(&g_lock);
		done = C.command_done;
		pthread_mutex_unlock(&g_lock);
	}
}

/* Lets the two sides talk for a while. */
static void settle(int milliseconds) {
	struct timespec start, now;
	clock_gettime(CLOCK_MONOTONIC, &start);
	do {
		Rwait_frame(0.005);
		clock_gettime(CLOCK_MONOTONIC, &now);
	} while ((now.tv_sec - start.tv_sec) * 1000 + (now.tv_nsec - start.tv_nsec) / 1000000 < milliseconds);
}

/* ---------------------------------------------------------------------------
 *  Input sent by the compositor
 * ------------------------------------------------------------------------- */

typedef struct point { double x, y; } point;

static void do_pointer_enter(void* argument) {
	point* p = (point*)argument;
	C.enter_serial = S.display_next_serial(C.display);
	EVENT(C.pointer, wl_pointer, "enter", C.enter_serial, C.surface, (int32_t)(p->x * 256.0), (int32_t)(p->y * 256.0));
	EVENT0(C.pointer, wl_pointer, "frame");
}

static void do_pointer_click(void* unused) {
	(void)unused;
	C.button_serial = S.display_next_serial(C.display);
	EVENT(C.pointer, wl_pointer, "button", C.button_serial, 1u, 0x110u, 1u);
	EVENT0(C.pointer, wl_pointer, "frame");
	EVENT(C.pointer, wl_pointer, "button", S.display_next_serial(C.display), 2u, 0x110u, 0u);
	EVENT0(C.pointer, wl_pointer, "frame");
}

static void do_pointer_enter_last_surface(void* unused) {
	(void)unused;
	EVENT(C.pointer, wl_pointer, "enter", S.display_next_serial(C.display), C.last_surface, 0, 0);
	EVENT0(C.pointer, wl_pointer, "frame");
}

/* ---------------------------------------------------------------------------
 *  A surface that is not Raven's, on the connection of Raven
 *
 *  The title bar drawn by libdecor is one: it gets the same input events as
 *  the windows, and its user data belongs to libdecor. This one has user data
 *  that crashes whoever takes it for a window (a pointer made of 0x41 where a
 *  window has its parent). Only this part needs the client side of Wayland.
 * ------------------------------------------------------------------------- */

static char g_not_a_window[4096];
static struct wl_proxy* g_foreign_compositor;
static struct wl_proxy* (*g_marshal)(struct wl_proxy* proxy, uint32_t opcode, const struct wl_interface* interface, uint32_t version, uint32_t flags, ...);

static void foreign_global(void* data, struct wl_registry* registry, uint32_t name, const char* interface_, uint32_t version) {
	(void)data; (void)version;
	if (strcmp(interface_, "wl_compositor") == 0) {
		g_foreign_compositor = g_marshal((struct wl_proxy*)registry, 0, &rvn_wl_compositor_interface, 1, 0,
			name, rvn_wl_compositor_interface.name, 1u, NULL);
	}
}

static void foreign_global_remove(void* data, struct wl_registry* registry, uint32_t name) {
	(void)data; (void)registry; (void)name;
}

static int make_foreign_surface(void* display) {
	static const struct wl_registry_listener listener = { foreign_global, foreign_global_remove };
	int (*add_listener)(struct wl_proxy* proxy, const void* implementation, void* data);
	void (*set_user_data)(struct wl_proxy* proxy, void* data);
	int (*roundtrip)(void* display);
	struct wl_proxy* registry;
	struct wl_proxy* surface;
	void* client = dlopen("libwayland-client.so.0", RTLD_NOW);
	if (!client || !test_symbol(client, "wl_proxy_marshal_flags", &g_marshal) || !test_symbol(client, "wl_proxy_add_listener", &add_listener)
			|| !test_symbol(client, "wl_proxy_set_user_data", &set_user_data) || !test_symbol(client, "wl_display_roundtrip", &roundtrip)) {
		return 0;
	}
	registry = g_marshal((struct wl_proxy*)display, 1, &rvn_wl_registry_interface, 1, 0, NULL);
	add_listener(registry, &listener, NULL);
	roundtrip(display);
	if (!g_foreign_compositor) return 0;
	surface = g_marshal(g_foreign_compositor, 0, &rvn_wl_surface_interface, 1, 0, NULL);
	memset(g_not_a_window, 0x41, sizeof(g_not_a_window));
	set_user_data(surface, g_not_a_window);
	roundtrip(display);
	return 1;
}

/* A pen comes near, presses at a point with half of its pressure, and goes away. */
static void do_pen_stroke(void* argument) {
	point* p = (point*)argument;
	struct wl_resource* tablet = S.resource_create(C.client, &rvn_zwp_tablet_v2_interface, 1, 0);
	struct wl_resource* tool = S.resource_create(C.client, &rvn_zwp_tablet_tool_v2_interface, 1, 0);
	int32_t x = (int32_t)(p->x * 256.0), y = (int32_t)(p->y * 256.0);
	S.resource_set_implementation(tablet, I_tablet.handlers, NULL, NULL);
	S.resource_set_implementation(tool, I_tool.handlers, NULL, NULL);
	EVENT(C.tablet_seat, zwp_tablet_seat_v2, "tablet_added", tablet);
	EVENT0(tablet, zwp_tablet_v2, "done");
	EVENT(C.tablet_seat, zwp_tablet_seat_v2, "tool_added", tool);
	EVENT(tool, zwp_tablet_tool_v2, "type", 0x140u);
	EVENT0(tool, zwp_tablet_tool_v2, "done");
	EVENT(tool, zwp_tablet_tool_v2, "proximity_in", S.display_next_serial(C.display), tablet, C.surface);
	EVENT(tool, zwp_tablet_tool_v2, "motion", x, y);
	EVENT(tool, zwp_tablet_tool_v2, "frame", 1u);
	EVENT(tool, zwp_tablet_tool_v2, "down", S.display_next_serial(C.display));
	EVENT(tool, zwp_tablet_tool_v2, "pressure", 32768u);
	EVENT(tool, zwp_tablet_tool_v2, "tilt", 20 * 256, 0);
	EVENT(tool, zwp_tablet_tool_v2, "frame", 2u);
	EVENT0(tool, zwp_tablet_tool_v2, "up");
	EVENT(tool, zwp_tablet_tool_v2, "frame", 3u);
	EVENT0(tool, zwp_tablet_tool_v2, "proximity_out");
	EVENT(tool, zwp_tablet_tool_v2, "frame", 4u);
}

/* A finger taps at a point: down, then up. */
static void do_touch_tap(void* argument) {
	point* p = (point*)argument;
	EVENT(C.touch, wl_touch, "down", S.display_next_serial(C.display), 10u, C.surface, 3, (int32_t)(p->x * 256.0), (int32_t)(p->y * 256.0));
	EVENT0(C.touch, wl_touch, "frame");
	EVENT(C.touch, wl_touch, "up", S.display_next_serial(C.display), 20u, 3);
	EVENT0(C.touch, wl_touch, "frame");
}

static void do_pointer_press(void* unused) {
	(void)unused;
	C.button_serial = S.display_next_serial(C.display);
	EVENT(C.pointer, wl_pointer, "button", C.button_serial, 1u, 0x110u, 1u);
	EVENT0(C.pointer, wl_pointer, "frame");
}

static void do_wheel(void* unused) {
	(void)unused;
	EVENT(C.pointer, wl_pointer, "axis_source", 0u);
	EVENT(C.pointer, wl_pointer, "axis_value120", 0u, 120);
	EVENT(C.pointer, wl_pointer, "axis", 3u, 0u, 10 * 256);
	EVENT0(C.pointer, wl_pointer, "frame");
}

/* Two fingers on a trackpad that scroll toward the user (the content goes up) and to the left, then leave it. */
static void do_finger_scroll(void* unused) {
	(void)unused;
	EVENT(C.pointer, wl_pointer, "axis_source", 1u);
	EVENT(C.pointer, wl_pointer, "axis", 3u, 0u, 12 * 256);
	EVENT(C.pointer, wl_pointer, "axis", 3u, 1u, -6 * 256);
	EVENT0(C.pointer, wl_pointer, "frame");
}
static void do_finger_lift(void* unused) {
	(void)unused;
	EVENT(C.pointer, wl_pointer, "axis_source", 1u);
	EVENT(C.pointer, wl_pointer, "axis_stop", 6u, 0u);
	EVENT(C.pointer, wl_pointer, "axis_stop", 6u, 1u);
	EVENT0(C.pointer, wl_pointer, "frame");
}

/* A pinch that doubles and turns 30 degrees, then a swipe of three fingers toward the right, then fingers that rest. */
static void do_trackpad_gestures(void* unused) {
	(void)unused;
	EVENT(C.pinch, zwp_pointer_gesture_pinch_v1, "begin", S.display_next_serial(C.display), 10u, C.surface, 2u);
	EVENT(C.pinch, zwp_pointer_gesture_pinch_v1, "update", 11u, 4 * 256, 0, (int32_t)(1.5 * 256), 20 * 256);
	EVENT(C.pinch, zwp_pointer_gesture_pinch_v1, "update", 12u, 0, 0, 2 * 256, 10 * 256);
	EVENT(C.pinch, zwp_pointer_gesture_pinch_v1, "end", S.display_next_serial(C.display), 13u, 0);
	EVENT(C.swipe, zwp_pointer_gesture_swipe_v1, "begin", S.display_next_serial(C.display), 20u, C.surface, 3u);
	EVENT(C.swipe, zwp_pointer_gesture_swipe_v1, "update", 21u, 90 * 256, 2 * 256);
	EVENT(C.swipe, zwp_pointer_gesture_swipe_v1, "update", 22u, 90 * 256, 0);
	EVENT(C.swipe, zwp_pointer_gesture_swipe_v1, "end", S.display_next_serial(C.display), 23u, 0);
	EVENT(C.hold, zwp_pointer_gesture_hold_v1, "begin", S.display_next_serial(C.display), 30u, C.surface, 2u);
	EVENT(C.hold, zwp_pointer_gesture_hold_v1, "end", S.display_next_serial(C.display), 31u, 0);
}

static void do_keyboard_enter(void* unused) {
	struct wl_array keys = { 0, 0, NULL };
	(void)unused;
	EVENT(C.keyboard, wl_keyboard, "enter", S.display_next_serial(C.display), C.surface, &keys);
	EVENT(C.keyboard, wl_keyboard, "modifiers", S.display_next_serial(C.display), 0u, 0u, 0u, 0u);
}

typedef struct key_action { uint32_t key; int pressed; uint32_t modifiers; } key_action;

static void do_key(void* argument) {
	key_action* k = (key_action*)argument;
	EVENT(C.keyboard, wl_keyboard, "modifiers", S.display_next_serial(C.display), k->modifiers, 0u, 0u, 0u);
	EVENT(C.keyboard, wl_keyboard, "key", S.display_next_serial(C.display), 0u, k->key, k->pressed ? 1u : 0u);
}

static void type_key(uint32_t key, uint32_t modifiers) {
	key_action press = { key, 1, modifiers }, release = { key, 0, modifiers };
	compositor_do(do_key, &press);
	compositor_do(do_key, &release);
}

/* What the input method sends, then done: with the serial of every commit Raven made, or one behind (stale). */
typedef struct ti_events { const char* preedit; int begin, end; const char* commit; uint32_t before, after; int stale; } ti_events;

static void do_ti_enter(void* unused) {
	(void)unused;
	EVENT(C.text_input, zwp_text_input_v3, "enter", C.surface);
}
static void do_ti_leave(void* unused) {
	(void)unused;
	EVENT(C.text_input, zwp_text_input_v3, "leave", C.surface);
}
static void do_ti_events(void* argument) {
	ti_events* e = (ti_events*)argument;
	if (e->preedit) EVENT(C.text_input, zwp_text_input_v3, "preedit_string", e->preedit, e->begin, e->end);
	if (e->before || e->after) EVENT(C.text_input, zwp_text_input_v3, "delete_surrounding_text", e->before, e->after);
	if (e->commit) EVENT(C.text_input, zwp_text_input_v3, "commit_string", e->commit);
	EVENT(C.text_input, zwp_text_input_v3, "done", (uint32_t)(C.ti_commits - (e->stale ? 1 : 0)));
}

typedef struct configure_args { int width, height, maximized; } configure_args;

static void do_configure(void* argument) {
	configure_args* a = (configure_args*)argument;
	uint32_t maximized = 1;   /* XDG_TOPLEVEL_STATE_MAXIMIZED */
	struct wl_array states = { 0, 0, NULL };
	if (a->maximized) {
		states.size = states.alloc = sizeof(uint32_t);
		states.data = &maximized;
	}
	EVENT(C.toplevel, xdg_toplevel, "configure", a->width, a->height, &states);
	C.configure_serial = S.display_next_serial(C.display);
	EVENT(C.xdg_surface, xdg_surface, "configure", C.configure_serial);
}

static void do_scale(void* argument) {
	EVENT(C.fractional, wp_fractional_scale_v1, "preferred_scale", *(uint32_t*)argument);
}

static void do_close(void* unused) {
	(void)unused;
	EVENT0(C.toplevel, xdg_toplevel, "close");
}

/* The selection we were given: read it, as another application would. */
static void do_read_selection(void* unused) {
	int fds[2];
	ssize_t count;
	(void)unused;
	C.copied[0] = '\0';
	C.copied_done = 0;
	if (!C.selection_source || pipe(fds) != 0) {
		C.copied_done = 1;
		return;
	}
	EVENT(C.selection_source, wl_data_source, "send", C.read_mime ? C.read_mime : "text/plain;charset=utf-8", fds[1]);
	close(fds[1]);
	S.display_flush_clients(C.display);
	/* (Raven writes it when it dispatches the event, on the test thread: wait for it) */
	C.command_done = 1;
	pthread_mutex_unlock(&g_lock);
	{
		size_t used = 0;
		while (used + 1 < sizeof(C.copied)) {
			count = read(fds[0], C.copied + used, sizeof(C.copied) - 1 - used);
			if (count <= 0) break;
			used += (size_t)count;
		}
		C.copied[used] = '\0';
	}
	pthread_mutex_lock(&g_lock);
	C.copied_done = 1;
	close(fds[0]);
}

/* Another application takes the clipboard. */
static void do_offer_selection(void* unused) {
	struct wl_resource* offer = S.resource_create(C.client, &rvn_wl_data_offer_interface, S.resource_get_version(C.data_device), 0);
	(void)unused;
	S.resource_set_implementation(offer, I_data_offer.handlers, NULL, NULL);
	EVENT(C.data_device, wl_data_device, "data_offer", offer);
	EVENT(offer, wl_data_offer, "offer", "text/plain;charset=utf-8");
	EVENT(offer, wl_data_offer, "offer", "text/plain");
	if (C.selection_source) EVENT0(C.selection_source, wl_data_source, "cancelled");
	C.selection_source = NULL;
	EVENT(C.data_device, wl_data_device, "selection", offer);
}

/* Files from another application, dragged over the window and dropped. */
static void do_drop(void* argument) {
	point* p = (point*)argument;
	struct wl_resource* offer = S.resource_create(C.client, &rvn_wl_data_offer_interface, S.resource_get_version(C.data_device), 0);
	S.resource_set_implementation(offer, I_data_offer.handlers, NULL, NULL);
	EVENT(C.data_device, wl_data_device, "data_offer", offer);
	EVENT(offer, wl_data_offer, "offer", "text/uri-list");
	EVENT(offer, wl_data_offer, "source_actions", 1u);
	EVENT(C.data_device, wl_data_device, "enter", S.display_next_serial(C.display), C.surface,
		(int32_t)(p->x * 256.0), (int32_t)(p->y * 256.0), offer);
	EVENT(C.data_device, wl_data_device, "motion", 0u, (int32_t)((p->x + 1.0) * 256.0), (int32_t)(p->y * 256.0));
}

static void do_drop_release(void* unused) {
	(void)unused;
	EVENT0(C.data_device, wl_data_device, "drop");
}

/* ---------------------------------------------------------------------------
 *  The application side
 * ------------------------------------------------------------------------- */

static int g_clicks, g_closes, g_drops, g_wheels;
static char g_dropped[256];

static void on_go(Rid sender, const char* action, void* user) {
	(void)sender; (void)action; (void)user;
	g_clicks++;
}

static int g_pen_downs;
static float g_pen_pressure, g_pen_tilt;
static int on_pen(Rid widget, const RPenEvent* event, void* user) {
	(void)widget; (void)user;
	if (event->phase == R_PEN_DOWN) {
		g_pen_downs++;
		g_pen_pressure = event->pressure;
		g_pen_tilt = event->tilt_x;
	}
	return R_FALSE;
}

static int on_close(Rid window, void* user) {
	(void)window; (void)user;
	g_closes++;
	return R_FALSE;   /* keep the window */
}

static int on_drop(Rid target, const RDropEvent* event, void* user) {
	(void)target; (void)user;
	if (event->phase == R_DROP_DROPPED) {
		g_drops++;
		snprintf(g_dropped, sizeof(g_dropped), "%s", event->path_count > 0 ? event->paths[0] : "");
	}
	return R_TRUE;
}

static float g_wheel_x, g_wheel_y, g_precise_x, g_precise_y;
static int g_precise, g_backs;

/* sees every event of the window before its widgets */
static int on_event(Rid window, const REvent* event, void* user) {
	(void)window; (void)user;
	if (event->type == R_EVENT_MOUSE_WHEEL) {
		g_wheels++;
		g_wheel_x = event->wheel_x;
		g_wheel_y = event->wheel_y;
		if (event->wheel_precise) {
			g_precise++;
			g_precise_x += event->wheel_x;
			g_precise_y += event->wheel_y;
		}
	}
	if (event->type == R_EVENT_MOUSE_DOWN && event->button == R_MOUSE_X1) g_backs++;
	return R_FALSE;
}

static int g_pinch_begins, g_pinch_ends, g_swipe_fingers;
static float g_pinch_scale, g_pinch_rotation, g_pinch_pan, g_swipe_total;
static int on_gesture(Rid widget, const RGestureEvent* event, void* user) {
	(void)widget; (void)user;
	if (event->device != R_GESTURE_DEVICE_TRACKPAD) return R_FALSE;
	if (event->kind == R_GESTURE_PINCH) {
		if (event->phase == R_GESTURE_BEGIN) g_pinch_begins++;
		if (event->phase == R_GESTURE_END) g_pinch_ends++;
		g_pinch_scale = event->scale;
		g_pinch_rotation = event->rotation;
		g_pinch_pan = event->total_x;
	} else {
		g_swipe_fingers = event->fingers;
		g_swipe_total = event->total_x;
	}
	return R_FALSE;
}

static void center_of(Rid widget, point* p) {
	float x, y, w, h;
	Rwidget_get_rect(widget, &x, &y, &w, &h);
	p->x = x + w * 0.5f;
	p->y = y + h * 0.5f;
}

static const char* XML_WINDOW =
	"<Window Title=\"Raven on Wayland\" Width=\"400\" Height=\"300\">"
	"  <VBox Spacing=\"8\" Slot.Padding=\"12\">"
	"    <TextInput Name=\"input\"/>"
	"    <Button Name=\"go\" Text=\"Go\" OnClicked=\"go\"/>"
	"    <Label Name=\"label\" Text=\"wheel here\" Slot.Fill=\"1\"/>"
	"  </VBox>"
	"</Window>";

static void test_wayland(void) {
	RInitDesc desc;
	RNativeWindow native;
	Rid window, hidden, input, go, label;
	point p;
	int width = 0, height = 0;
	configure_args resize = { 500, 350, 0 }, maximize = { 500, 350, 1 }, restore = { 500, 350, 0 };
	uint32_t scale150 = 180;
	int i;

	memset(&desc, 0, sizeof(desc));
	desc.backend = R_BACKEND_NULL;
	desc.headless = R_FALSE;
	Rerror_set_callback(test_error_callback);
	CHECK(Rinit_ex(&desc));
	if (!Ris_initialized()) return;
	Rset_animations_enabled(R_FALSE);

	window = Rwindow_create_from_xml(XML_WINDOW, strlen(XML_WINDOW));
	input = Rwidget_find(window, "input");
	go = Rwidget_find(window, "go");
	label = Rwidget_find(window, "label");
	Raction_bind("go", on_go, NULL);
	Rwindow_set_close_callback(window, on_close, NULL);
	Rwindow_set_drop_callback(window, on_drop, NULL);
	Rwindow_set_event_hook(window, on_event, NULL);
	settle(50);

	/* the window, as the compositor knows it */
	CHECK(Rwindow_get_native_handle(window, &native));
	CHECK(native.system == R_WINDOW_SYSTEM_WAYLAND);
	pthread_mutex_lock(&g_lock);
	CHECK_STR(C.title, "Raven on Wayland");
	CHECK_STR(C.app_id, "org.raven.test");
	CHECK(C.toplevels_made == 1);
	CHECK(C.configure_serial != 0 && C.acked_serial == C.configure_serial);
	CHECK(C.decoration_mode == 2);   /* server side */
	CHECK(C.viewport_width == 400 && C.viewport_height == 300);
	pthread_mutex_unlock(&g_lock);
	Rwindow_get_size(window, &width, &height);
	CHECK(width == 400 && height == 300);
	CHECK_NEAR(Rwindow_get_scale(window), 1.0);

	/* a click on the button */
	center_of(go, &p);
	compositor_do(do_pointer_enter, &p);
	compositor_do(do_pointer_click, NULL);
	settle(20);
	CHECK(g_clicks == 1);

	/* the pointer on a surface that is not ours: no window gets its click, and it does no harm */
	CHECK(make_foreign_surface(native.display));
	compositor_do(do_pointer_enter_last_surface, NULL);
	compositor_do(do_pointer_click, NULL);
	settle(20);
	CHECK(g_clicks == 1);
	/* ...and back on the window, the window has the pointer again */
	compositor_do(do_pointer_enter, &p);
	compositor_do(do_pointer_click, NULL);
	settle(20);
	CHECK(g_clicks == 2);
	g_clicks = 1;

	/* a tap of a finger clicks it too */
	compositor_do(do_touch_tap, &p);
	settle(20);
	CHECK(g_clicks == 2);
	CHECK(Rwindow_is_touch_active(window));
	CHECK(Rwindow_get_touch_count(window) == 0);
	g_clicks = 1;

	/* a pen: its pressure reaches the application, and it clicks */
	Rwidget_set_pen_callback(go, on_pen, NULL);
	compositor_do(do_pen_stroke, &p);
	settle(20);
	CHECK(g_clicks == 2);
	CHECK(g_pen_downs == 1);
	CHECK(g_pen_pressure > 0.45f && g_pen_pressure < 0.55f);
	CHECK(g_pen_tilt > 19.0f && g_pen_tilt < 21.0f);
	CHECK(!Rwindow_is_pen_in_range(window));
	pthread_mutex_lock(&g_lock);
	CHECK(C.tool_shape_made == 1);
	pthread_mutex_unlock(&g_lock);
	g_clicks = 1;
	/* (the palm rejection would take the next fingers for the palm) */
	Rwindow_advance_touch(window, 1.0);

	/* the cursor follows what is under the pointer */
	center_of(input, &p);
	compositor_do(do_pointer_enter, &p);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.last_shape == WP_CURSOR_SHAPE_DEVICE_V1_SHAPE_TEXT);
	CHECK(C.shape_serial == C.enter_serial);
	pthread_mutex_unlock(&g_lock);

	/* typing: click into the field, then keys (evdev codes), with Shift */
	compositor_do(do_pointer_click, NULL);
	compositor_do(do_keyboard_enter, NULL);
	type_key(35, 0);              /* h */
	type_key(23, 0);              /* i */
	type_key(30, g_shift_mask);   /* A */
	settle(20);
	CHECK_STR(Rtext_input_get_text(input), "hiA");

	/* a dead key of the international layout, then e */
	type_key(40, 0);   /* ' : dead acute in us(intl) */
	type_key(18, 0);   /* e */
	settle(20);
	CHECK_STR(Rtext_input_get_text(input), "hiA\xC3\xA9");

	/* a held key repeats (40 per second after 60 ms) */
	{
		key_action press = { 48, 1, 0 }, release = { 48, 0, 0 };   /* b */
		const char* text;
		int count = 0;
		compositor_do(do_key, &press);
		settle(250);
		compositor_do(do_key, &release);
		settle(20);
		for (text = Rtext_input_get_text(input); *text; text++) count += *text == 'b';
		CHECK(count >= 4);
	}

	/* an input method (text-input-v3): enabled for the field, with its kind, its text and its caret */
	Rtext_input_set_text(input, "ab");
	compositor_do(do_ti_enter, NULL);
	settle(50);
	{
		ti_events preedit = { "nihon", 5, 5, NULL, 0, 0, 0 };
		ti_events kanji = { NULL, 0, 0, "\xE6\x97\xA5\xE6\x9C\xAC", 0, 0, 0 };     /* 日本 */
		ti_events replace = { NULL, 0, 0, "x", 3, 0, 0 };                          /* 本 replaced by x */
		ti_events stale = { NULL, 0, 0, "y", 0, 0, 1 };
		ti_events composing = { "\xE3\x81\x8B", 3, 3, NULL, 0, 0, 0 };            /* か */
		const char* composition;
		int start = -1, end = -1, caret_x, commits;

		pthread_mutex_lock(&g_lock);
		CHECK(C.text_input != NULL);
		CHECK(C.ti_enabled && C.ti_enables == 1);
		CHECK(C.ti_purpose == ZWP_TEXT_INPUT_V3_CONTENT_PURPOSE_NORMAL);
		CHECK_STR(C.ti_surrounding, "ab");
		CHECK(C.ti_cursor == 2 && C.ti_anchor == 2);
		CHECK(C.ti_rect[2] > 0 && C.ti_rect[3] > 0);
		CHECK(C.ti_rect[0] >= 0 && C.ti_rect[0] < 400 && C.ti_rect[1] >= 0 && C.ti_rect[1] < 300);
		CHECK(C.ti_commits >= 1);
		caret_x = C.ti_rect[0];
		pthread_mutex_unlock(&g_lock);

		/* a composition: shown in the field, not in its text; the candidates follow its caret */
		compositor_do(do_ti_events, &preedit);
		settle(50);
		composition = Rwindow_get_text_composition(window, &start, &end);
		CHECK(composition != NULL);
		if (composition) CHECK_STR(composition, "nihon");
		CHECK(start == 5 && end == 5);
		CHECK_STR(Rtext_input_get_text(input), "ab");
		pthread_mutex_lock(&g_lock);
		CHECK(C.ti_rect[0] > caret_x);
		pthread_mutex_unlock(&g_lock);

		/* committed: typed at the caret, the composition gone (a done without preedit_string ends it) */
		compositor_do(do_ti_events, &kanji);
		settle(50);
		CHECK_STR(Rtext_input_get_text(input), "ab\xE6\x97\xA5\xE6\x9C\xAC");
		CHECK(Rwindow_get_text_composition(window, NULL, NULL) == NULL);
		/* the input method is told the new text, as its own change */
		pthread_mutex_lock(&g_lock);
		CHECK_STR(C.ti_surrounding, "ab\xE6\x97\xA5\xE6\x9C\xAC");
		CHECK(C.ti_cursor == 8 && C.ti_anchor == 8);
		CHECK(C.ti_cause_other == 0);
		pthread_mutex_unlock(&g_lock);

		/* the text before the caret deleted, then the commit, in one done */
		compositor_do(do_ti_events, &replace);
		settle(50);
		CHECK_STR(Rtext_input_get_text(input), "ab\xE6\x97\xA5x");

		/* a done whose serial is behind: applied all the same, but its state is not sent back */
		compositor_do(do_ti_events, &stale);
		settle(50);
		CHECK_STR(Rtext_input_get_text(input), "ab\xE6\x97\xA5xy");
		pthread_mutex_lock(&g_lock);
		CHECK_STR(C.ti_surrounding, "ab\xE6\x97\xA5x");
		pthread_mutex_unlock(&g_lock);

		/* a key the input method let through: typed as before, and a change of the user's for it */
		type_key(30, 0);   /* a */
		settle(50);
		CHECK_STR(Rtext_input_get_text(input), "ab\xE6\x97\xA5xya");
		pthread_mutex_lock(&g_lock);
		CHECK_STR(C.ti_surrounding, "ab\xE6\x97\xA5xya");
		CHECK(C.ti_cause_other >= 1);
		pthread_mutex_unlock(&g_lock);

		/* the focus leaves the text: disabled; back in it: enabled again */
		Rwidget_focus(go);
		settle(50);
		pthread_mutex_lock(&g_lock);
		CHECK(!C.ti_enabled && C.ti_disables == 1);
		commits = C.ti_commits;
		pthread_mutex_unlock(&g_lock);
		Rwidget_focus(input);
		settle(50);
		pthread_mutex_lock(&g_lock);
		CHECK(C.ti_enabled && C.ti_enables == 2 && C.ti_commits > commits);
		pthread_mutex_unlock(&g_lock);

		/* the text input leaves the window while composing: the composition goes, the text stays */
		compositor_do(do_ti_events, &composing);
		settle(50);
		CHECK(Rwindow_get_text_composition(window, NULL, NULL) != NULL);
		compositor_do(do_ti_leave, NULL);
		settle(50);
		CHECK(Rwindow_get_text_composition(window, NULL, NULL) == NULL);
		CHECK_STR(Rtext_input_get_text(input), "ab\xE6\x97\xA5xya");
	}

	/* the wheel */
	center_of(label, &p);
	compositor_do(do_pointer_enter, &p);
	compositor_do(do_wheel, NULL);
	settle(20);
	CHECK(g_wheels == 1);
	CHECK_NEAR(g_wheel_y, -1.0);   /* one notch toward the user: down */

	/* two fingers on a trackpad: precise, by pixels (RVN_WHEEL_LINE of them a line), and they keep going once lifted */
	g_precise = 0;
	g_precise_x = g_precise_y = 0.0f;
	{
		int k;
		for (k = 0; k < 3; k++) {
			compositor_do(do_finger_scroll, NULL);
			settle(16);
		}
	}
	compositor_do(do_finger_lift, NULL);
	settle(20);
	CHECK(g_precise >= 3);
	CHECK(g_precise_y < -0.74f);    /* 36 pixels toward the user, and the inertia after */
	CHECK(g_precise_x > 0.37f);     /* 18 toward the left: positive, as on the other platforms */
	{
		int before = g_precise;
		settle(120);
		CHECK(g_precise > before);
	}

	/* the gestures of a trackpad, over the button (a label lets the pointer through) */
	center_of(go, &p);
	compositor_do(do_pointer_enter, &p);
	Rwidget_set_gesture_callback(go, on_gesture, NULL);
	g_backs = 0;
	compositor_do(do_trackpad_gestures, NULL);
	settle(20);
	CHECK(g_pinch_begins == 1 && g_pinch_ends == 1);
	CHECK_NEAR(g_pinch_scale * 10.0f, 20.0f);
	CHECK_NEAR(g_pinch_rotation, 30.0f);
	CHECK_NEAR(g_pinch_pan, 4.0f);
	CHECK(g_swipe_fingers == 3);
	CHECK_NEAR(g_swipe_total, 180.0f);
	CHECK(g_backs == 1);            /* three fingers toward the right: back */
	{
		/* the fingers that rested stopped what was coasting */
		int before = g_precise;
		settle(60);
		CHECK(g_precise == before);
	}
	Rwidget_set_gesture_callback(go, NULL, NULL);

	/* the compositor resizes the window, maximizes it, restores it */
	compositor_do(do_configure, &resize);
	settle(20);
	Rwindow_get_size(window, &width, &height);
	CHECK(width == 500 && height == 350);
	CHECK(C.acked_serial == C.configure_serial);
	compositor_do(do_configure, &maximize);
	settle(20);
	CHECK(Rwindow_is_maximized(window));
	compositor_do(do_configure, &restore);
	settle(20);
	CHECK(!Rwindow_is_maximized(window));

	/* a fractional scale: 1.5, the same logical size, a buffer of 750 x 525 */
	compositor_do(do_scale, &scale150);
	settle(20);
	CHECK_NEAR(Rwindow_get_scale(window), 1.5);
	Rwindow_get_size(window, &width, &height);
	CHECK(width == 500 && height == 350);
	Rwindow_get_framebuffer_size(window, &width, &height);
	CHECK(width == 750 && height == 525);
	pthread_mutex_lock(&g_lock);
	CHECK(C.viewport_width == 500 && C.viewport_height == 350);
	pthread_mutex_unlock(&g_lock);
	/* and a click lands where it should at that scale */
	center_of(go, &p);
	compositor_do(do_pointer_enter, &p);
	compositor_do(do_pointer_click, NULL);
	settle(20);
	CHECK(g_clicks == 2);

	/* the clipboard, both ways */
	Rclipboard_set_text("copi\xC3\xA9");
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.selection_source != NULL);
	CHECK(strstr(C.selection_mimes, "text/plain;charset=utf-8") != NULL);
	pthread_mutex_unlock(&g_lock);
	compositor_do(do_read_selection, NULL);
	{
		int done = 0;
		for (i = 0; i < 200 && !done; i++) {
			settle(5);
			pthread_mutex_lock(&g_lock);
			done = C.copied_done;
			pthread_mutex_unlock(&g_lock);
		}
	}
	CHECK_STR(C.copied, "copi\xC3\xA9");

	/* the same content as HTML and as plain text: each reader gets its own */
	pthread_mutex_lock(&g_lock);
	C.selection_mimes[0] = '\0';
	pthread_mutex_unlock(&g_lock);
	Rclipboard_set_html("**bold**", "<b>bold</b>");
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(strstr(C.selection_mimes, "text/html") != NULL);
	CHECK(strstr(C.selection_mimes, "text/plain;charset=utf-8") != NULL);
	pthread_mutex_unlock(&g_lock);
	{
		static const char* const mimes[2] = {"text/html", "text/plain;charset=utf-8"};
		static const char* const expected[2] = {"<b>bold</b>", "**bold**"};
		int m;
		for (m = 0; m < 2; m++) {
			int done = 0;
			C.read_mime = mimes[m];
			compositor_do(do_read_selection, NULL);
			for (i = 0; i < 200 && !done; i++) {
				settle(5);
				pthread_mutex_lock(&g_lock);
				done = C.copied_done;
				pthread_mutex_unlock(&g_lock);
			}
			CHECK_STR(C.copied, expected[m]);
		}
		C.read_mime = NULL;
	}
	C.offer_text = "from another application";
	compositor_do(do_offer_selection, NULL);
	settle(20);
	CHECK_STR(Rclipboard_get_text(), "from another application");

	/* files dropped from another application */
	C.offer_text = "# a comment\r\nfile:///tmp/a%20b.txt\r\n";
	center_of(label, &p);
	compositor_do(do_drop, &p);
	settle(20);
	compositor_do(do_drop_release, NULL);
	settle(50);
	CHECK(g_drops == 1);
	CHECK_STR(g_dropped, "/tmp/a b.txt");

	/* moving a window: the compositor gets the serial of the press */
	compositor_do(do_pointer_press, NULL);
	settle(10);
	Rwindow_begin_move(window);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.moves == 1 && C.move_serial == C.button_serial);
	pthread_mutex_unlock(&g_lock);

	/* hidden: unmapped and without its role; shown: a new window, configured again */
	Rwindow_hide(window);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.null_attached >= 1 && C.toplevel == NULL);
	pthread_mutex_unlock(&g_lock);
	Rwindow_show(window);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.toplevels_made == 2 && C.toplevel != NULL);
	CHECK(C.acked_serial == C.configure_serial);
	pthread_mutex_unlock(&g_lock);

	/* the close button of the compositor */
	compositor_do(do_close, NULL);
	settle(20);
	CHECK(g_closes == 1);
	CHECK(Rwindow_is_valid(window));

	/* created hidden: no role, so the compositor has no window to list; the first show makes one */
	hidden = Rwindow_create("hidden", 200, 100, R_WINDOW_HIDDEN);
	CHECK(hidden != R_INVALID_ID);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.toplevels_made == 2);
	pthread_mutex_unlock(&g_lock);
	Rwindow_show(hidden);
	settle(20);
	pthread_mutex_lock(&g_lock);
	CHECK(C.toplevels_made == 3 && C.toplevel != NULL);
	CHECK(C.acked_serial == C.configure_serial);
	pthread_mutex_unlock(&g_lock);
	Rwindow_destroy(hidden);

	Rshutdown();
}

int main(void) {
	pthread_t thread;
	char runtime[] = "/tmp/raven-wayland-XXXXXX";
	struct xkb_rule_names names = { NULL, NULL, "us", "intl", NULL };
	void* context;
	void* keymap;
	int ready = 0, i, result;

	if (!test_load()) {
		printf("test_wayland: skipped (libwayland-server, libwayland-client or libxkbcommon missing)\n");
		return 77;
	}
	test_impl_init(&I_compositor, &rvn_wl_compositor_interface);
	test_on(&I_compositor, "create_surface", (test_handler)compositor_create_surface);
	test_on(&I_compositor, "create_region", (test_handler)compositor_create_region);
	test_impl_init(&I_surface, &rvn_wl_surface_interface);
	test_on(&I_surface, "attach", (test_handler)surface_attach);
	test_on(&I_surface, "commit", (test_handler)surface_commit);
	test_impl_init(&I_region, &rvn_wl_region_interface);
	test_impl_init(&I_subcompositor, &rvn_wl_subcompositor_interface);
	test_on(&I_subcompositor, "get_subsurface", (test_handler)subcompositor_get_subsurface);
	test_impl_init(&I_subsurface, &rvn_wl_subsurface_interface);
	test_impl_init(&I_shm, &rvn_wl_shm_interface);
	test_impl_init(&I_seat, &rvn_wl_seat_interface);
	test_on(&I_seat, "get_pointer", (test_handler)seat_get_pointer);
	test_on(&I_seat, "get_keyboard", (test_handler)seat_get_keyboard);
	test_on(&I_seat, "get_touch", (test_handler)seat_get_touch);
	test_impl_init(&I_pointer, &rvn_wl_pointer_interface);
	test_impl_init(&I_touch, &rvn_wl_touch_interface);
	test_on(&I_touch, "release", (test_handler)test_request_destroy);
	test_impl_init(&I_keyboard, &rvn_wl_keyboard_interface);
	test_impl_init(&I_output, &rvn_wl_output_interface);
	test_impl_init(&I_wm_base, &rvn_xdg_wm_base_interface);
	test_on(&I_wm_base, "get_xdg_surface", (test_handler)wm_base_get_xdg_surface);
	test_impl_init(&I_xdg_surface, &rvn_xdg_surface_interface);
	test_on(&I_xdg_surface, "get_toplevel", (test_handler)srv_xdg_surface_get_toplevel);
	test_on(&I_xdg_surface, "ack_configure", (test_handler)xdg_surface_ack);
	test_on(&I_xdg_surface, "destroy", (test_handler)srv_xdg_surface_destroy);
	test_impl_init(&I_toplevel, &rvn_xdg_toplevel_interface);
	test_on(&I_toplevel, "set_title", (test_handler)toplevel_set_title);
	test_on(&I_toplevel, "set_app_id", (test_handler)toplevel_set_app_id);
	test_on(&I_toplevel, "move", (test_handler)toplevel_move);
	test_on(&I_toplevel, "destroy", (test_handler)toplevel_destroy);
	test_impl_init(&I_decoration_manager, &rvn_zxdg_decoration_manager_v1_interface);
	test_on(&I_decoration_manager, "get_toplevel_decoration", (test_handler)decoration_manager_get);
	test_impl_init(&I_decoration, &rvn_zxdg_toplevel_decoration_v1_interface);
	test_on(&I_decoration, "set_mode", (test_handler)decoration_set_mode);
	test_impl_init(&I_viewporter, &rvn_wp_viewporter_interface);
	test_on(&I_viewporter, "get_viewport", (test_handler)viewporter_get);
	test_impl_init(&I_viewport, &rvn_wp_viewport_interface);
	test_on(&I_viewport, "set_destination", (test_handler)viewport_set_destination);
	test_impl_init(&I_fractional_manager, &rvn_wp_fractional_scale_manager_v1_interface);
	test_on(&I_fractional_manager, "get_fractional_scale", (test_handler)fractional_get);
	test_impl_init(&I_fractional, &rvn_wp_fractional_scale_v1_interface);
	test_impl_init(&I_shape_manager, &rvn_wp_cursor_shape_manager_v1_interface);
	test_on(&I_shape_manager, "get_pointer", (test_handler)shape_get_pointer);
	test_on(&I_shape_manager, "get_tablet_tool_v2", (test_handler)shape_get_tablet_tool);
	test_impl_init(&I_tool_shape, &rvn_wp_cursor_shape_device_v1_interface);
	test_impl_init(&I_tablet_manager, &rvn_zwp_tablet_manager_v2_interface);
	test_on(&I_tablet_manager, "get_tablet_seat", (test_handler)tablet_manager_get_seat);
	test_impl_init(&I_tablet_seat, &rvn_zwp_tablet_seat_v2_interface);
	test_impl_init(&I_tablet, &rvn_zwp_tablet_v2_interface);
	test_impl_init(&I_tool, &rvn_zwp_tablet_tool_v2_interface);
	test_impl_init(&I_gestures, &rvn_zwp_pointer_gestures_v1_interface);
	test_on(&I_gestures, "get_swipe_gesture", (test_handler)gestures_get_swipe);
	test_on(&I_gestures, "get_pinch_gesture", (test_handler)gestures_get_pinch);
	test_on(&I_gestures, "get_hold_gesture", (test_handler)gestures_get_hold);
	test_impl_init(&I_swipe, &rvn_zwp_pointer_gesture_swipe_v1_interface);
	test_impl_init(&I_pinch, &rvn_zwp_pointer_gesture_pinch_v1_interface);
	test_impl_init(&I_hold, &rvn_zwp_pointer_gesture_hold_v1_interface);
	test_impl_init(&I_text_input_manager, &rvn_zwp_text_input_manager_v3_interface);
	test_on(&I_text_input_manager, "get_text_input", (test_handler)ti_manager_get_text_input);
	test_impl_init(&I_text_input, &rvn_zwp_text_input_v3_interface);
	test_on(&I_text_input, "enable", (test_handler)ti_enable);
	test_on(&I_text_input, "disable", (test_handler)ti_disable);
	test_on(&I_text_input, "set_surrounding_text", (test_handler)ti_set_surrounding_text);
	test_on(&I_text_input, "set_text_change_cause", (test_handler)ti_set_text_change_cause);
	test_on(&I_text_input, "set_content_type", (test_handler)ti_set_content_type);
	test_on(&I_text_input, "set_cursor_rectangle", (test_handler)ti_set_cursor_rectangle);
	test_on(&I_text_input, "commit", (test_handler)ti_commit);
	test_impl_init(&I_shape_device, &rvn_wp_cursor_shape_device_v1_interface);
	test_on(&I_shape_device, "set_shape", (test_handler)shape_set_shape);
	test_impl_init(&I_ddm, &rvn_wl_data_device_manager_interface);
	test_on(&I_ddm, "create_data_source", (test_handler)ddm_create_source);
	test_on(&I_ddm, "get_data_device", (test_handler)ddm_get_device);
	test_impl_init(&I_data_device, &rvn_wl_data_device_interface);
	test_on(&I_data_device, "set_selection", (test_handler)device_set_selection);
	test_impl_init(&I_data_source, &rvn_wl_data_source_interface);
	test_on(&I_data_source, "offer", (test_handler)source_offer);
	test_impl_init(&I_data_offer, &rvn_wl_data_offer_interface);
	test_on(&I_data_offer, "receive", (test_handler)offer_receive);

	/* a keymap with dead keys, as a compositor would send it */
	context = X.context_new(0);
	keymap = context ? X.keymap_new_from_names(context, &names, 0) : NULL;
	if (!keymap) {
		printf("test_wayland: skipped (no keyboard layouts: xkeyboard-config is missing)\n");
		return 77;
	}
	g_keymap = X.keymap_get_as_string(keymap, 1);
	g_shift_mask = 1u << X.keymap_mod_get_index(keymap, "Shift");
	X.keymap_unref(keymap);
	X.context_unref(context);

	/* our own session: a runtime folder, no X11, Wayland asked for */
	if (!getenv("XDG_RUNTIME_DIR") || access(getenv("XDG_RUNTIME_DIR"), W_OK) != 0) {
		if (!mkdtemp(runtime)) return 1;
		setenv("XDG_RUNTIME_DIR", runtime, 1);
	}
	setenv("LANG", "C.UTF-8", 1);
	unsetenv("LC_ALL");
	unsetenv("LC_CTYPE");
	unsetenv("DISPLAY");
	setenv("RAVEN_APP_ID", "org.raven.test", 1);
	setenv("RAVEN_WINDOW_SYSTEM", "wayland", 1);
	pthread_create(&thread, NULL, compositor_thread, NULL);
	for (i = 0; i < 1000 && !ready; i++) {
		struct timespec pause = { 0, 2000000 };
		nanosleep(&pause, NULL);
		pthread_mutex_lock(&g_lock);
		ready = C.ready;
		pthread_mutex_unlock(&g_lock);
	}
	if (!ready || !C.socket[0]) {
		printf("test_wayland: the test compositor did not start\n");
		return 1;
	}
	setenv("WAYLAND_DISPLAY", C.socket, 1);

	RUN(test_wayland);

	pthread_mutex_lock(&g_lock);
	C.stop = 1;
	pthread_mutex_unlock(&g_lock);
	pthread_join(thread, NULL);
	free(g_keymap);
	result = test_report("test_wayland");
	return result;
}
