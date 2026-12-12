/**
 * Raven example - Lottie animations
 * Six small Lottie files (written for this example) played by LottieView
 * widgets (lottie.xml): a loading spinner (trim paths), a success check
 * mark that draws itself, a bouncing ball (easing, squash and stretch), a
 * gradient blob whose path changes shape, a glass of liquid (a track matte)
 * and a sun (a repeater around a star). Play / Pause and Stop act on all of
 * them; the slider scrubs the one chosen next to it and follows it while it
 * plays, with its frame; the speed (backwards too) and the loop apply to all;
 * the switch turns the animations off, as reduced motion does.
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

#define COUNT 6

static const char* const g_names[COUNT] = { "spinner", "success", "bounce", "blob", "liquid", "sun" };

static struct {
	Rid window;
	Rid views[COUNT];
	Rid infos[COUNT];
	Rid play, scrub, frame, target, loop;
	int playing;
	/* the plays of the check mark, told by its callback */
	int plays;
	/* R_TRUE while the slider is moved by the playback, not by the user */
	int following;
} app;

static Rid target(void) {
	int index = Rcombo_box_get_selected(app.target);
	return app.views[index >= 0 && index < COUNT ? index : 0];
}

/* The frames of the cards, the slider and its label. */
static void on_frame(void) {
	char text[64];
	int i;
	for (i = 0; i < COUNT; i++) {
		int length = snprintf(text, sizeof(text), "frame %d / %d", (int)Rlottie_view_get_frame(app.views[i]), (int)Rlottie_view_get_frame_count(app.views[i]));
		if (i == 1 && app.plays > 0 && length > 0) snprintf(text + length, sizeof(text) - (size_t)length, "  -  %d played", app.plays);
		Rlabel_set_text(app.infos[i], text);
	}
	snprintf(text, sizeof(text), "frame %.1f / %d", Rlottie_view_get_frame(target()), (int)Rlottie_view_get_frame_count(target()));
	Rlabel_set_text(app.frame, text);
	app.following = R_TRUE;
	Rslider_set_value(app.scrub, (float)Rlottie_view_get_progress(target()));
	app.following = R_FALSE;
}

static void set_playing(int playing) {
	int i;
	app.playing = playing;
	for (i = 0; i < COUNT; i++) {
		if (playing) Rlottie_view_play(app.views[i]);
		else Rlottie_view_pause(app.views[i]);
	}
	Rbutton_set_text(app.play, playing ? "Pause" : "Play");
}

static void on_action(Rid sender, const char* action, void* user_data) {
	int i;
	(void)user_data;
	if (strcmp(action, "lottie.play") == 0) {
		set_playing(!app.playing);
	} else if (strcmp(action, "lottie.stop") == 0) {
		for (i = 0; i < COUNT; i++) Rlottie_view_stop(app.views[i]);
		app.playing = R_FALSE;
		Rbutton_set_text(app.play, "Play");
	} else if (strcmp(action, "lottie.loop") == 0) {
		for (i = 0; i < COUNT; i++) Rlottie_view_set_loop(app.views[i], Rcheckbox_is_checked(sender));
	} else if (strcmp(action, "lottie.reduce") == 0) {
		Rset_animations_enabled(!Rcheckbox_is_checked(sender));
	}
	on_frame();
}

/* The slider shows a frame of the animation chosen next to it, which stops there. */
static void on_scrub(Rid slider, float value, void* user_data) {
	(void)slider;
	(void)user_data;
	if (app.following) return;
	Rlottie_view_pause(target());
	Rlottie_view_set_progress(target(), (double)value);
	on_frame();
}

static void on_speed(Rid combo_box, int index, void* user_data) {
	static const float speeds[] = { 0.25f, 0.5f, 1.0f, 2.0f, -1.0f };
	int i;
	(void)combo_box;
	(void)user_data;
	if (index < 0 || index >= (int)(sizeof(speeds) / sizeof(speeds[0]))) return;
	for (i = 0; i < COUNT; i++) Rlottie_view_set_speed(app.views[i], speeds[index]);
}

static void on_target(Rid combo_box, int index, void* user_data) {
	(void)combo_box;
	(void)index;
	(void)user_data;
	on_frame();
}

/* Before each frame of the window. */
static void on_tick(double delta_seconds, void* user_data) {
	(void)delta_seconds;
	(void)user_data;
	on_frame();
}

/* Each loop of the check mark, and its end when it does not loop. */
static void on_event(Rid view, RLottieEvent event, void* user_data) {
	(void)view;
	(void)event;
	(void)user_data;
	app.plays++;
	on_frame();
}

int main(void) {
	int i;
	if (!example_init("Raven Lottie")) return 1;
	Rtheme_apply(R_THEME_DARK);
	app.window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/lottie.xml");
	if (app.window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	for (i = 0; i < COUNT; i++) {
		char name[32];
		app.views[i] = Rwidget_find(app.window, g_names[i]);
		snprintf(name, sizeof(name), "%s.info", g_names[i]);
		app.infos[i] = Rwidget_find(app.window, name);
		if (!Rlottie_view_is_loaded(app.views[i])) fprintf(stderr, "%s: %s\n", g_names[i], Rlottie_view_get_error(app.views[i]));
	}
	app.play = Rwidget_find(app.window, "play");
	app.scrub = Rwidget_find(app.window, "scrub");
	app.frame = Rwidget_find(app.window, "frame");
	app.target = Rwidget_find(app.window, "target");
	app.playing = R_TRUE;
	Rslider_set_changed_callback(app.scrub, on_scrub, NULL);
	Rcombo_box_set_changed_callback(Rwidget_find(app.window, "speed"), on_speed, NULL);
	Rcombo_box_set_changed_callback(app.target, on_target, NULL);
	Rlottie_view_set_callback(app.views[1], on_event, NULL);
	Raction_bind("lottie.play", on_action, NULL);
	Raction_bind("lottie.stop", on_action, NULL);
	Raction_bind("lottie.loop", on_action, NULL);
	Raction_bind("lottie.reduce", on_action, NULL);
	Rset_frame_callback(on_tick, NULL);
	on_frame();

	example_run(app.window, NULL, NULL);
	return 0;
}
