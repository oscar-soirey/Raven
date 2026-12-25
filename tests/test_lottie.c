/**
 * Raven tests - Lottie animations (LottieView, Rlottie_render).
 *
 * The JSON reader and the easing of keyframes through their internal
 * headers; then small Lottie files written here, drawn with Rlottie_render
 * and checked pixel by pixel: a rectangle that moves (linear, eased and held
 * keyframes), a trimmed stroke on a circle, gradients, masks and track
 * mattes, parents and precompositions, a repeater, a path whose vertices
 * move. Then the playback of a LottieView, headless, on the clock of
 * Rtest_set_deterministic: frames, pause, seek, progress, loop and its
 * callback, completion and the action, segments, speed (backwards too), no
 * frame while it is paused, hidden or the animations are off; XML; its
 * screen reader node. Last, damaged and hostile files (cut at every byte,
 * bytes changed, nesting, self-made precompositions, huge counts) that must
 * be refused or drawn without a crash or a hang.
 */

#include "test.h"
#if !defined(RAVEN_TEST_SHARED)
#include "../src/core/json.h"
#include "../src/core/accessibility.h"
#include "../src/render/lottie.h"
#endif

#include <stdint.h>
#include <stdlib.h>

#define W 100
#define H 100

/* A file of 100 x 100 at 10 frames per second, frames 0 to 10, with these layers (and assets). */
static char* doc(const char* layers, const char* assets) {
	static char text[16384];
	snprintf(text, sizeof(text), "{\"v\":\"5.7.4\",\"fr\":10,\"ip\":0,\"op\":10,\"w\":100,\"h\":100,\"nm\":\"test\",\"assets\":[%s],\"layers\":[%s]}",
		assets ? assets : "", layers);
	return text;
}

static uint8_t* draw(const char* json, double frame) {
	return Rlottie_render(json, strlen(json), frame, W, H);
}

static const uint8_t* at(const uint8_t* pixels, int x, int y) {
	return pixels + ((size_t)y * W + (size_t)x) * 4;
}

static int is_red(const uint8_t* pixels, int x, int y) {
	const uint8_t* p = at(pixels, x, y);
	return p[3] > 240 && p[0] > 240 && p[1] < 16 && p[2] < 16;
}

static int is_clear(const uint8_t* pixels, int x, int y) {
	return at(pixels, x, y)[3] < 8;
}

/* A shape layer with these shapes; `extra` comes first, so that a "ks" in it is the one read. */
#define SHAPE_LAYER(ind, shapes, extra) \
	"{\"ty\":4,\"ind\":" #ind extra ",\"ip\":0,\"op\":10,\"st\":0,\"sr\":1,\"ks\":{\"p\":{\"a\":0,\"k\":[0,0]}},\"shapes\":[" shapes "]}"
#define RED_FILL "{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100}}"
#define RECT(x, y, w, h) "{\"ty\":\"rc\",\"p\":{\"a\":0,\"k\":[" #x "," #y "]},\"s\":{\"a\":0,\"k\":[" #w "," #h "]},\"r\":{\"a\":0,\"k\":0}}"

/* ---------------------------------------------------------------------------
 *  The reader and the keyframes (internal)
 * ------------------------------------------------------------------------- */

#if !defined(RAVEN_TEST_SHARED)
static void test_json(void) {
	char error[160];
	const char* text = "\xEF\xBB\xBF { \"a\": [1, -2.5e2, 0.125, true, false, null], \"s\": \"x\\n\\u00e9\\ud83d\\ude00\\\"\", \"o\": {\"k\": {}} } ";
	rvn_json_doc_t* doc_json = rvn_json_parse(text, strlen(text), error, sizeof(error));
	const rvn_json_t* a;
	CHECK(doc_json != NULL);
	if (!doc_json) return;
	a = rvn_json_get(doc_json->root, "a");
	CHECK(a && a->type == RVN_JSON_ARRAY && a->length == 6);
	CHECK(rvn_json_number(rvn_json_at(a, 0), 0.0) == 1.0);
	CHECK(rvn_json_number(rvn_json_at(a, 1), 0.0) == -250.0);
	CHECK(rvn_json_number(rvn_json_at(a, 2), 0.0) == 0.125);
	CHECK(rvn_json_truthy(rvn_json_at(a, 3)) && !rvn_json_truthy(rvn_json_at(a, 4)));
	CHECK(rvn_json_at(a, 5)->type == RVN_JSON_NULL && rvn_json_at(a, 6) == NULL);
	CHECK_STR(rvn_json_string(rvn_json_get(doc_json->root, "s"), ""), "x\n\xC3\xA9\xF0\x9F\x98\x80\"");
	CHECK(rvn_json_get(rvn_json_get(doc_json->root, "o"), "k")->type == RVN_JSON_OBJECT);
	CHECK(rvn_json_get(doc_json->root, "missing") == NULL);
	rvn_json_free(doc_json);

	/* not JSON: the reason and its byte */
	CHECK(rvn_json_parse("{\"a\":1,}", 8, error, sizeof(error)) == NULL && strstr(error, "byte") != NULL);
	CHECK(rvn_json_parse("[1] x", 5, error, sizeof(error)) == NULL);
	CHECK(rvn_json_parse("\"abc", 4, error, sizeof(error)) == NULL);
	CHECK(rvn_json_parse("[01x]", 5, error, sizeof(error)) == NULL);
	CHECK(rvn_json_parse("", 0, error, sizeof(error)) == NULL);
	{
		/* nested deeper than RVN_JSON_MAX_DEPTH: refused, without recursing that deep */
		char deep[4096];
		int i;
		for (i = 0; i < 2000; i++) deep[i] = '[';
		CHECK(rvn_json_parse(deep, 2000, error, sizeof(error)) == NULL);
		for (i = 0; i < 100; i++) {
			deep[i] = '[';
			deep[200 - 1 - i] = ']';
		}
		doc_json = rvn_json_parse(deep, 200, error, sizeof(error));
		CHECK(doc_json != NULL);
		rvn_json_free(doc_json);
	}
}

static void test_easing(void) {
	/* linear handles: the progress itself */
	CHECK(fabsf(rvn_lottie_ease(0.0f, 0.0f, 1.0f, 1.0f, 0.3f) - 0.3f) < 1e-4f);
	/* ease in-out: symmetric, slow at the ends */
	CHECK(fabsf(rvn_lottie_ease(0.42f, 0.0f, 0.58f, 1.0f, 0.5f) - 0.5f) < 1e-3f);
	CHECK(rvn_lottie_ease(0.42f, 0.0f, 0.58f, 1.0f, 0.1f) < 0.05f);
	CHECK(rvn_lottie_ease(0.42f, 0.0f, 0.58f, 1.0f, 0.9f) > 0.95f);
	/* ease in: behind; ease out: ahead */
	CHECK(rvn_lottie_ease(0.42f, 0.0f, 1.0f, 1.0f, 0.5f) < 0.4f);
	CHECK(rvn_lottie_ease(0.0f, 0.0f, 0.58f, 1.0f, 0.5f) > 0.6f);
	/* a handle above 1: runs past the end and comes back */
	CHECK(rvn_lottie_ease(0.34f, 1.56f, 0.64f, 1.0f, 0.6f) > 1.0f);
	CHECK(rvn_lottie_ease(0.3f, 0.2f, 0.7f, 0.9f, 0.0f) == 0.0f && rvn_lottie_ease(0.3f, 0.2f, 0.7f, 0.9f, 1.0f) == 1.0f);
	/* handles out of [0, 1] in x are clamped: still a function of the progress */
	CHECK(rvn_lottie_ease(-3.0f, 0.0f, 9.0f, 1.0f, 0.5f) >= 0.0f);
}
#endif

/* ---------------------------------------------------------------------------
 *  Frames drawn
 * ------------------------------------------------------------------------- */

static void test_info(void) {
	const char* json = doc(SHAPE_LAYER(1, RECT(50, 50, 20, 20) "," RED_FILL, ""), NULL);
	float width = 0.0f, height = 0.0f, rate = 0.0f;
	double frames = 0.0;
	CHECK(Rlottie_get_info(json, strlen(json), &width, &height, &rate, &frames));
	CHECK(width == 100.0f && height == 100.0f && rate == 10.0f && frames == 10.0);
	CHECK(Rlottie_get_info(json, strlen(json), NULL, NULL, NULL, NULL));
	CHECK(!Rlottie_get_info("{}", 2, &width, NULL, NULL, &frames) && width == 0.0f && frames == 0.0);
	CHECK(!Rlottie_get_info("{\"w\":0,\"h\":10,\"fr\":30,\"ip\":0,\"op\":10,\"layers\":[]}", 50, NULL, NULL, NULL, NULL));
	CHECK(Rlottie_render("nope", 4, 0.0, 10, 10) == NULL);
	CHECK(Rlottie_render(json, strlen(json), 0.0, 0, 10) == NULL);
	CHECK(Rlottie_render(json, strlen(json), 0.0, 5000, 10) == NULL);
}

static void test_moving_rect(void) {
	/* a red square of 20 moving from x 20 to 80 in 10 frames, linearly */
	const char* json = doc(SHAPE_LAYER(1, "{\"ty\":\"rc\",\"p\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[20,50],\"o\":{\"x\":[0],\"y\":[0]},\"i\":{\"x\":[1],\"y\":[1]}},"
		"{\"t\":10,\"s\":[80,50]}]},\"s\":{\"a\":0,\"k\":[20,20]},\"r\":{\"a\":0,\"k\":0}}," RED_FILL, ""), NULL);
	uint8_t* pixels = draw(json, 0.0);
	CHECK(pixels != NULL);
	if (!pixels) return;
	CHECK(is_red(pixels, 20, 50) && is_red(pixels, 12, 42) && is_red(pixels, 28, 58));
	CHECK(is_clear(pixels, 50, 50) && is_clear(pixels, 20, 30) && is_clear(pixels, 5, 5));
	Rpixels_free(pixels);
	pixels = draw(json, 5.0);
	CHECK(is_red(pixels, 50, 50) && is_clear(pixels, 20, 50) && is_clear(pixels, 80, 50));
	Rpixels_free(pixels);
	/* fractions of frames: between two */
	pixels = draw(json, 2.5);
	CHECK(is_red(pixels, 35, 50) && is_red(pixels, 44, 50) && is_clear(pixels, 47, 50));
	Rpixels_free(pixels);
	/* the end: its last instant */
	pixels = draw(json, 10.0);
	CHECK(is_red(pixels, 80, 50) && is_clear(pixels, 60, 50));
	Rpixels_free(pixels);

	/* eased (ease in): behind the linear one at half time */
	json = doc(SHAPE_LAYER(1, "{\"ty\":\"rc\",\"p\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[20,50],\"o\":{\"x\":[0.42],\"y\":[0]},\"i\":{\"x\":[1],\"y\":[1]}},"
		"{\"t\":10,\"s\":[80,50]}]},\"s\":{\"a\":0,\"k\":[4,4]},\"r\":{\"a\":0,\"k\":0}}," RED_FILL, ""), NULL);
	pixels = draw(json, 5.0);
	{
		int x, found = -1;
		for (x = 0; x < W; x++)
			if (at(pixels, x, 50)[3] > 128) {
				found = x;
				break;
			}
		CHECK(found > 20 && found < 45);
	}
	Rpixels_free(pixels);

	/* held: the layer's opacity stays 100 until frame 5, then 0 at once */
	json = doc("{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{\"o\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[100],\"h\":1},{\"t\":5,\"s\":[0]}]}},"
		"\"shapes\":[" RECT(50, 50, 20, 20) "," RED_FILL "]}", NULL);
	pixels = draw(json, 4.9);
	CHECK(is_red(pixels, 50, 50));
	Rpixels_free(pixels);
	pixels = draw(json, 5.0);
	CHECK(is_clear(pixels, 50, 50));
	Rpixels_free(pixels);

	/* old files: a keyframe with its end value ("e"), colors in 0..255 */
	json = doc(SHAPE_LAYER(1, RECT(50, 50, 20, 20) ",{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[255,0,0,255]},\"o\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[0],\"e\":[100],"
		"\"o\":{\"x\":0,\"y\":0},\"i\":{\"x\":1,\"y\":1}},{\"t\":4}]}}", ""), NULL);
	pixels = draw(json, 2.0);
	CHECK(at(pixels, 50, 50)[3] > 110 && at(pixels, 50, 50)[3] < 145 && at(pixels, 50, 50)[0] > 240);
	Rpixels_free(pixels);
	pixels = draw(json, 6.0);
	CHECK(is_red(pixels, 50, 50));
	Rpixels_free(pixels);
}

static void test_trimmed_circle(void) {
	/* a circle of radius 30 stroked 10 wide, the first quarter kept: from the top, clockwise, to the right */
	const char* json = doc(SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[60,60]}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[0,0,1,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":10},\"lc\":1,\"lj\":1},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":0},\"e\":{\"a\":0,\"k\":25},\"o\":{\"a\":0,\"k\":0},\"m\":1}", ""), NULL);
	uint8_t* pixels = draw(json, 0.0);
	const uint8_t* p;
	CHECK(pixels != NULL);
	if (!pixels) return;
	p = at(pixels, 71, 29);
	CHECK(p[3] > 240 && p[2] > 240 && p[0] < 16);
	CHECK(at(pixels, 55, 21)[3] > 200 && at(pixels, 79, 45)[3] > 200);
	CHECK(is_clear(pixels, 29, 71) && is_clear(pixels, 20, 50) && is_clear(pixels, 50, 80) && is_clear(pixels, 50, 50));
	Rpixels_free(pixels);

	/* the trim after the stroke, in a group above (After Effects: it cuts every path above it), with an offset of a half turn */
	json = doc(SHAPE_LAYER(1, "{\"ty\":\"gr\",\"it\":[{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[60,60]}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[0,0,1,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":10},\"lc\":1},{\"ty\":\"tr\"}]},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":0},\"e\":{\"a\":0,\"k\":25},\"o\":{\"a\":0,\"k\":180},\"m\":1}", ""), NULL);
	pixels = draw(json, 0.0);
	CHECK(at(pixels, 29, 71)[3] > 240 && is_clear(pixels, 71, 29) && is_clear(pixels, 80, 50));
	Rpixels_free(pixels);

	/* across the start: 90% to 110% is one piece around the top */
	json = doc(SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[60,60]}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[0,0,1,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":10},\"lc\":1},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":0},\"e\":{\"a\":0,\"k\":20},\"o\":{\"a\":0,\"k\":-36},\"m\":1}", ""), NULL);
	pixels = draw(json, 0.0);
	CHECK(at(pixels, 50, 20)[3] > 240 && is_clear(pixels, 80, 50) && is_clear(pixels, 20, 50));
	Rpixels_free(pixels);

	/* nothing kept: nothing drawn */
	json = doc(SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[60,60]}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[0,0,1,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":10}},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":40},\"e\":{\"a\":0,\"k\":40},\"o\":{\"a\":0,\"k\":0}}", ""), NULL);
	pixels = draw(json, 0.0);
	{
		int x, y, any = 0;
		for (y = 0; y < H; y++)
			for (x = 0; x < W; x++) any |= at(pixels, x, y)[3];
		CHECK(any == 0);
	}
	Rpixels_free(pixels);
}

static void test_gradients(void) {
	/* black to white from left to right */
	const char* json = doc(SHAPE_LAYER(1, RECT(50, 50, 100, 100) ",{\"ty\":\"gf\",\"t\":1,\"s\":{\"a\":0,\"k\":[0,50]},\"e\":{\"a\":0,\"k\":[100,50]},"
		"\"o\":{\"a\":0,\"k\":100},\"g\":{\"p\":2,\"k\":{\"a\":0,\"k\":[0,0,0,0,1,1,1,1]}}}", ""), NULL);
	uint8_t* pixels = draw(json, 0.0);
	int x, rising = 1;
	CHECK(pixels != NULL);
	if (!pixels) return;
	CHECK(at(pixels, 5, 50)[0] < 30 && at(pixels, 95, 50)[0] > 225 && abs((int)at(pixels, 50, 50)[0] - 128) < 12);
	for (x = 1; x < W; x++) rising &= at(pixels, x, 50)[0] >= at(pixels, x - 1, 50)[0];
	CHECK(rising);
	/* the same along a column */
	CHECK(at(pixels, 50, 5)[0] == at(pixels, 50, 95)[0]);
	Rpixels_free(pixels);

	/* radial: white in the middle, black at 50, with opacity stops (opaque in the middle, clear at the edge) */
	json = doc(SHAPE_LAYER(1, RECT(50, 50, 100, 100) ",{\"ty\":\"gf\",\"t\":2,\"s\":{\"a\":0,\"k\":[50,50]},\"e\":{\"a\":0,\"k\":[100,50]},"
		"\"o\":{\"a\":0,\"k\":100},\"g\":{\"p\":2,\"k\":{\"a\":0,\"k\":[0,1,1,1,1,0,0,0,0,1,1,0]}}}", ""), NULL);
	pixels = draw(json, 0.0);
	CHECK(at(pixels, 50, 50)[0] > 240 && at(pixels, 50, 50)[3] > 240);
	CHECK(at(pixels, 75, 50)[3] > 100 && at(pixels, 75, 50)[3] < 160);
	CHECK(at(pixels, 50, 25)[3] > 100 && at(pixels, 50, 25)[3] < 160);
	CHECK(at(pixels, 2, 2)[3] < 10);
	Rpixels_free(pixels);
}

static void test_masks_and_mattes(void) {
	/* a red layer cut by a mask: a square from 40 to 60 (add), then the same subtracted */
	const char* mask = ",\"masksProperties\":[{\"mode\":\"%s\",\"inv\":%s,\"o\":{\"a\":0,\"k\":100},\"pt\":{\"a\":0,\"k\":"
		"{\"c\":true,\"v\":[[40,40],[60,40],[60,60],[40,60]],\"i\":[[0,0],[0,0],[0,0],[0,0]],\"o\":[[0,0],[0,0],[0,0],[0,0]]}}}]";
	char extra[512], layer[1024];
	uint8_t* pixels;
	snprintf(extra, sizeof(extra), mask, "a", "false");
	snprintf(layer, sizeof(layer), "{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}%s,\"shapes\":[" RECT(50, 50, 100, 100) "," RED_FILL "]}", extra);
	pixels = draw(doc(layer, NULL), 0.0);
	CHECK(pixels && is_red(pixels, 50, 50) && is_clear(pixels, 10, 10) && is_clear(pixels, 70, 50));
	Rpixels_free(pixels);
	snprintf(extra, sizeof(extra), mask, "s", "false");
	snprintf(layer, sizeof(layer), "{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}%s,\"shapes\":[" RECT(50, 50, 100, 100) "," RED_FILL "]}", extra);
	pixels = draw(doc(layer, NULL), 0.0);
	CHECK(pixels && is_clear(pixels, 50, 50) && is_red(pixels, 10, 10) && is_red(pixels, 70, 50));
	Rpixels_free(pixels);
	/* inverted add: as subtract */
	snprintf(extra, sizeof(extra), mask, "a", "true");
	snprintf(layer, sizeof(layer), "{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}%s,\"shapes\":[" RECT(50, 50, 100, 100) "," RED_FILL "]}", extra);
	pixels = draw(doc(layer, NULL), 0.0);
	CHECK(pixels && is_clear(pixels, 50, 50) && is_red(pixels, 10, 10));
	Rpixels_free(pixels);

	/* an alpha matte: the layer above (td) is a disc of radius 20; the red layer shows only through it */
	{
		const char* matte = SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[40,40]}},"
			"{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,1,1,1]},\"o\":{\"a\":0,\"k\":100}}", ",\"td\":1");
		snprintf(layer, sizeof(layer), "%s,%s", matte, SHAPE_LAYER(2, RECT(50, 50, 100, 100) "," RED_FILL, ",\"tt\":1"));
		pixels = draw(doc(layer, NULL), 0.0);
		CHECK(pixels && is_red(pixels, 50, 50) && is_red(pixels, 60, 50) && is_clear(pixels, 5, 5) && is_clear(pixels, 50, 75));
		Rpixels_free(pixels);
		/* inverted */
		snprintf(layer, sizeof(layer), "%s,%s", matte, SHAPE_LAYER(2, RECT(50, 50, 100, 100) "," RED_FILL, ",\"tt\":2"));
		pixels = draw(doc(layer, NULL), 0.0);
		CHECK(pixels && is_clear(pixels, 50, 50) && is_red(pixels, 5, 5) && is_red(pixels, 50, 75));
		Rpixels_free(pixels);
		/* luma: a black disc lets nothing through */
		snprintf(layer, sizeof(layer), "%s,%s", SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[40,40]}},"
			"{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[0,0,0,1]},\"o\":{\"a\":0,\"k\":100}}", ",\"td\":1"),
			SHAPE_LAYER(2, RECT(50, 50, 100, 100) "," RED_FILL, ",\"tt\":3"));
		pixels = draw(doc(layer, NULL), 0.0);
		CHECK(pixels && is_clear(pixels, 50, 50) && is_clear(pixels, 5, 5));
		Rpixels_free(pixels);
	}
}

static void test_layers(void) {
	char layers[2048];
	uint8_t* pixels;
	/* a null layer at (50, 50), turned 90 degrees, the parent of a square drawn at (20, 0) from it: it lands at (50, 70) */
	snprintf(layers, sizeof(layers), "%s,%s",
		"{\"ty\":4,\"ind\":2,\"parent\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{\"p\":{\"a\":0,\"k\":[20,0]}},\"shapes\":[" RECT(0, 0, 10, 10) "," RED_FILL "]}",
		"{\"ty\":3,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{\"p\":{\"a\":0,\"k\":[50,50]},\"r\":{\"a\":0,\"k\":90}}}");
	pixels = draw(doc(layers, NULL), 0.0);
	CHECK(pixels && is_red(pixels, 50, 70) && is_clear(pixels, 70, 50) && is_clear(pixels, 50, 50));
	Rpixels_free(pixels);

	/* in and out points: shown from frame 3 to 6 */
	pixels = draw(doc("{\"ty\":4,\"ind\":1,\"ip\":3,\"op\":6,\"st\":0,\"ks\":{},\"shapes\":[" RECT(50, 50, 20, 20) "," RED_FILL "]}", NULL), 2.0);
	CHECK(pixels && is_clear(pixels, 50, 50));
	Rpixels_free(pixels);
	pixels = draw(doc("{\"ty\":4,\"ind\":1,\"ip\":3,\"op\":6,\"st\":0,\"ks\":{},\"shapes\":[" RECT(50, 50, 20, 20) "," RED_FILL "]}", NULL), 4.0);
	CHECK(pixels && is_red(pixels, 50, 50));
	Rpixels_free(pixels);

	/* a solid layer, scaled by half around its corner */
	pixels = draw(doc("{\"ty\":1,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"sc\":\"#ff0000\",\"sw\":100,\"sh\":100,\"ks\":{\"s\":{\"a\":0,\"k\":[50,50]}}}", NULL), 0.0);
	CHECK(pixels && is_red(pixels, 25, 25) && is_clear(pixels, 75, 75));
	Rpixels_free(pixels);

	/* a precomposition: its square moves right from frame 0 of its own; the layer starts at frame 4 (st) and is moved down by 30 */
	{
		const char* asset = "{\"id\":\"comp_1\",\"layers\":[{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":100,\"st\":0,\"ks\":{\"p\":{\"a\":1,\"k\":["
			"{\"t\":0,\"s\":[20,20],\"o\":{\"x\":[0],\"y\":[0]},\"i\":{\"x\":[1],\"y\":[1]}},{\"t\":4,\"s\":[60,20]}]}},\"shapes\":[" RECT(0, 0, 10, 10) "," RED_FILL "]}]}";
		const char* layer = "{\"ty\":0,\"ind\":1,\"refId\":\"comp_1\",\"ip\":0,\"op\":10,\"st\":4,\"w\":100,\"h\":100,\"ks\":{\"p\":{\"a\":0,\"k\":[0,30]}}}";
		pixels = draw(doc(layer, asset), 4.0);
		CHECK(pixels && is_red(pixels, 20, 50) && is_clear(pixels, 60, 50));
		Rpixels_free(pixels);
		pixels = draw(doc(layer, asset), 8.0);
		CHECK(pixels && is_red(pixels, 60, 50) && is_clear(pixels, 20, 50));
		Rpixels_free(pixels);
		/* with its time remapped: always its frame 2 (0.2 s at 10 frames per second) */
		pixels = draw(doc("{\"ty\":0,\"ind\":1,\"refId\":\"comp_1\",\"ip\":0,\"op\":10,\"st\":0,\"tm\":{\"a\":0,\"k\":0.2},\"ks\":{}}", asset), 9.0);
		CHECK(pixels && is_red(pixels, 40, 20));
		Rpixels_free(pixels);
	}

	/* text and image layers, effects and expressions are skipped; what else the file holds is drawn */
	pixels = draw(doc("{\"ty\":5,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{},\"t\":{\"d\":{\"k\":[]}}},"
		"{\"ty\":2,\"ind\":2,\"refId\":\"image_0\",\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}},"
		"{\"ty\":4,\"ind\":3,\"ip\":0,\"op\":10,\"st\":0,\"ef\":[{\"ty\":5}],\"ks\":{\"p\":{\"a\":0,\"k\":[0,0],\"x\":\"var $bm_rt = 1;\"}},"
		"\"shapes\":[" RECT(50, 50, 20, 20) ",{\"ty\":\"mm\",\"mm\":1}," RED_FILL "]}",
		"{\"id\":\"image_0\",\"w\":10,\"h\":10,\"u\":\"\",\"p\":\"img.png\"}"), 0.0);
	CHECK(pixels && is_red(pixels, 50, 50));
	Rpixels_free(pixels);
}

static void test_shapes(void) {
	uint8_t* pixels;
	/* a repeater: three squares 30 apart */
	pixels = draw(doc(SHAPE_LAYER(1, RECT(20, 50, 10, 10) "," RED_FILL ",{\"ty\":\"rp\",\"c\":{\"a\":0,\"k\":3},\"o\":{\"a\":0,\"k\":0},\"m\":1,"
		"\"tr\":{\"ty\":\"tr\",\"p\":{\"a\":0,\"k\":[30,0]},\"a\":{\"a\":0,\"k\":[0,0]},\"s\":{\"a\":0,\"k\":[100,100]},\"r\":{\"a\":0,\"k\":0},"
		"\"so\":{\"a\":0,\"k\":100},\"eo\":{\"a\":0,\"k\":100}}}", ""), NULL), 0.0);
	CHECK(pixels && is_red(pixels, 20, 50) && is_red(pixels, 50, 50) && is_red(pixels, 80, 50));
	CHECK(pixels && is_clear(pixels, 35, 50) && is_clear(pixels, 65, 50) && is_clear(pixels, 95, 50));
	Rpixels_free(pixels);

	/* a group with its transform: moved by (30, 0), scaled twice */
	pixels = draw(doc(SHAPE_LAYER(1, "{\"ty\":\"gr\",\"it\":[" RECT(10, 50, 10, 10) "," RED_FILL ",{\"ty\":\"tr\",\"p\":{\"a\":0,\"k\":[30,0]},"
		"\"s\":{\"a\":0,\"k\":[200,100]}}]}", ""), NULL), 0.0);
	CHECK(pixels && is_red(pixels, 50, 50) && is_red(pixels, 41, 50) && is_clear(pixels, 10, 50) && is_clear(pixels, 50, 57));
	Rpixels_free(pixels);

	/* a path whose vertices move: a triangle pointing up at frame 0, down at frame 10 */
	{
		const char* json = doc(SHAPE_LAYER(1, "{\"ty\":\"sh\",\"ks\":{\"a\":1,\"k\":["
			"{\"t\":0,\"s\":[{\"c\":true,\"v\":[[50,10],[90,90],[10,90]],\"i\":[[0,0],[0,0],[0,0]],\"o\":[[0,0],[0,0],[0,0]]}],"
			"\"o\":{\"x\":[0],\"y\":[0]},\"i\":{\"x\":[1],\"y\":[1]}},"
			"{\"t\":10,\"s\":[{\"c\":true,\"v\":[[50,90],[90,10],[10,10]],\"i\":[[0,0],[0,0],[0,0]],\"o\":[[0,0],[0,0],[0,0]]}]}]}}," RED_FILL, ""), NULL);
		pixels = draw(json, 0.0);
		CHECK(pixels && is_red(pixels, 50, 80) && is_clear(pixels, 15, 15));
		Rpixels_free(pixels);
		pixels = draw(json, 9.999);
		CHECK(pixels && is_red(pixels, 50, 20) && is_clear(pixels, 15, 85));
		Rpixels_free(pixels);
	}

	/* a star of five points and a polygon; an even-odd fill */
	pixels = draw(doc(SHAPE_LAYER(1, "{\"ty\":\"sr\",\"sy\":1,\"pt\":{\"a\":0,\"k\":5},\"p\":{\"a\":0,\"k\":[50,50]},\"r\":{\"a\":0,\"k\":0},"
		"\"ir\":{\"a\":0,\"k\":15},\"or\":{\"a\":0,\"k\":40}}," RED_FILL, ""), NULL), 0.0);
	CHECK(pixels && is_red(pixels, 50, 50) && is_red(pixels, 50, 14) && is_clear(pixels, 50, 88) && is_clear(pixels, 20, 20));
	Rpixels_free(pixels);
	pixels = draw(doc(SHAPE_LAYER(1, RECT(50, 50, 80, 80) "," RECT(50, 50, 40, 40) ",{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100},\"r\":2}", ""), NULL), 0.0);
	CHECK(pixels && is_clear(pixels, 50, 50) && is_red(pixels, 20, 50));
	Rpixels_free(pixels);

	/* a dashed stroke: dashes of 10, gaps of 10 along a line */
	pixels = draw(doc(SHAPE_LAYER(1, "{\"ty\":\"sh\",\"ks\":{\"a\":0,\"k\":{\"c\":false,\"v\":[[0,50],[100,50]],\"i\":[[0,0],[0,0]],\"o\":[[0,0],[0,0]]}}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":6},\"lc\":1,"
		"\"d\":[{\"n\":\"d\",\"v\":{\"a\":0,\"k\":10}},{\"n\":\"g\",\"v\":{\"a\":0,\"k\":10}},{\"n\":\"o\",\"v\":{\"a\":0,\"k\":0}}]}", ""), NULL), 0.0);
	CHECK(pixels && is_red(pixels, 5, 50) && is_clear(pixels, 15, 50) && is_red(pixels, 25, 50) && is_clear(pixels, 35, 50));
	Rpixels_free(pixels);
}

/* ---------------------------------------------------------------------------
 *  The widget
 * ------------------------------------------------------------------------- */

static Rid g_window;
static int g_loops, g_completes, g_actions;

static void on_event(Rid view, RLottieEvent event, void* user_data) {
	(void)view;
	(void)user_data;
	if (event == R_LOTTIE_LOOP) g_loops++;
	if (event == R_LOTTIE_COMPLETE) g_completes++;
}

static void on_action(Rid sender, const char* action, void* user_data) {
	(void)sender;
	(void)action;
	(void)user_data;
	g_actions++;
}

/* 60 frames at 60 per second: a frame of the file per frame of the deterministic clock. */
static const char* sixty(void) {
	static char text[1024];
	snprintf(text, sizeof(text), "{\"fr\":60,\"ip\":0,\"op\":60,\"w\":40,\"h\":20,\"nm\":\"Loading\",\"layers\":[" SHAPE_LAYER(1, RECT(20, 10, 10, 10) "," RED_FILL, "") "]}");
	return text;
}

static Rid show_view(void) {
	Rid view = Rlottie_view_create();
	const char* json = sixty();
	CHECK(Rlottie_view_load_data(view, json, strlen(json)));
	Rwidget_set_size(view, 80.0f, 40.0f);
	Rwindow_set_content(g_window, view);
	return view;
}

static void test_view_api(void) {
	Rid view = Rlottie_view_create();
	float width = 0.0f, height = 0.0f;
	double from, to;
	uint8_t* pixels;
	CHECK(view != R_INVALID_ID && !Rlottie_view_is_loaded(view));
	CHECK(Rlottie_view_get_frame_count(view) == 0.0 && Rlottie_view_render(view, 0.0, 10, 10) == NULL);
	CHECK(!Rlottie_view_load_data(view, "{\"layers\":", 10) && !Rlottie_view_is_loaded(view));
	CHECK(strlen(Rlottie_view_get_error(view)) > 0);
	CHECK(!Rlottie_view_load_file(view, "/no/such/file.json") && strstr(Rlottie_view_get_error(view), "file.json") != NULL);
	CHECK(Rlottie_view_load_data(view, sixty(), strlen(sixty())));
	CHECK_STR(Rlottie_view_get_error(view), "");
	CHECK_STR(Rlottie_view_get_name(view), "Loading");
	CHECK(Rlottie_view_get_frame_count(view) == 60.0 && Rlottie_view_get_frame_rate(view) == 60.0f);
	CHECK(fabs(Rlottie_view_get_duration(view) - 1.0) < 1e-9);
	Rlottie_view_get_size(view, &width, &height);
	CHECK(width == 40.0f && height == 20.0f);
	CHECK(Rlottie_view_is_playing(view) && Rlottie_view_get_loop(view) && Rlottie_view_get_speed(view) == 1.0f);
	Rlottie_view_set_progress(view, 0.5);
	CHECK(Rlottie_view_get_frame(view) == 30.0 && Rlottie_view_get_progress(view) == 0.5);
	Rlottie_view_set_frame(view, 500.0);
	CHECK(Rlottie_view_get_frame(view) == 60.0);
	Rlottie_view_set_segment(view, 10.0, 20.0);
	Rlottie_view_get_segment(view, &from, &to);
	CHECK(from == 10.0 && to == 20.0 && Rlottie_view_get_frame(view) == 10.0);
	Rlottie_view_set_segment(view, 5.0, 0.0);
	Rlottie_view_get_segment(view, &from, &to);
	CHECK(from == 0.0 && to == 60.0);
	/* a frame drawn for the application, fitted in 40 x 40: the square in the middle */
	pixels = Rlottie_view_render(view, 0.0, 40, 40);
	CHECK(pixels && pixels[(20 * 40 + 20) * 4 + 3] == 255 && pixels[(5 * 40 + 20) * 4 + 3] == 0);
	Rpixels_free(pixels);
	EXPECT_ERRORS_BEGIN();
	Rlottie_view_set_speed(view, NAN);
	Rlottie_view_set_stretch(view, (RStretch)12345);
	Rlottie_view_set_frame(view, NAN);
	Rlottie_view_play(R_INVALID_ID);
	EXPECT_ERRORS_END(4);
	CHECK(Rlottie_view_get_speed(view) == 1.0f);
	/* the size it asks for: the composition's */
	Rwindow_set_content(g_window, view);
	Rtest_pump(1);
	{
		float x, y, w, h;
		Rwidget_get_rect(view, &x, &y, &w, &h);
		CHECK(w > 0.0f && h > 0.0f);
	}
	Rwindow_set_content(g_window, R_INVALID_ID);
}

static void test_view_clock(void) {
	Rid view = show_view();
	g_loops = g_completes = g_actions = 0;
	Rlottie_view_set_callback(view, on_event, NULL);
	Rwidget_set_action(view, "lottie.done");
	Raction_bind("lottie.done", on_action, NULL);

	/* the first frame shown starts the clock; then a frame of the file per 1/60 s */
	Rtest_pump(1);
	CHECK(Rlottie_view_get_frame(view) == 0.0);
	Rtest_pump(30);
	CHECK(fabs(Rlottie_view_get_frame(view) - 30.0) < 1e-6);
	CHECK(!Rtest_is_idle());

	/* pause: the frame stays and no frame is asked for */
	Rlottie_view_pause(view);
	Rtest_pump(2);
	CHECK(Rtest_is_idle());
	Rtest_pump(20);
	CHECK(fabs(Rlottie_view_get_frame(view) - 30.0) < 1e-6 && !Rlottie_view_is_playing(view));

	/* loop: past the end it goes on from the start, and says so */
	Rlottie_view_play(view);
	Rtest_pump(1);
	Rtest_pump(35);
	CHECK(fabs(Rlottie_view_get_frame(view) - 5.0) < 1e-6);
	Rtest_pump(1);
	CHECK(g_loops == 1 && g_completes == 0 && g_actions == 0);

	/* no loop: it stops on the end, then its callback and its action */
	Rlottie_view_set_loop(view, R_FALSE);
	Rtest_pump(60);
	CHECK(!Rlottie_view_is_playing(view) && Rlottie_view_get_frame(view) == 60.0);
	CHECK(g_completes == 1 && g_actions == 1 && g_loops == 1);
	CHECK(Rtest_settle(1.0));
	/* played again: from the start */
	Rlottie_view_play(view);
	CHECK(Rlottie_view_get_frame(view) == 0.0 && Rlottie_view_is_playing(view));

	/* speed 2: two frames of the file per frame; backwards */
	Rlottie_view_set_speed(view, 2.0f);
	Rtest_pump(1);
	Rtest_pump(10);
	CHECK(fabs(Rlottie_view_get_frame(view) - 20.0) < 1e-6);
	Rlottie_view_set_speed(view, -1.0f);
	Rtest_pump(5);
	CHECK(fabs(Rlottie_view_get_frame(view) - 15.0) < 1e-6);
	Rtest_pump(20);
	CHECK(!Rlottie_view_is_playing(view) && Rlottie_view_get_frame(view) == 0.0 && g_completes == 2);
	Rlottie_view_set_speed(view, 1.0f);

	/* a segment, looped */
	Rlottie_view_set_loop(view, R_TRUE);
	Rlottie_view_set_segment(view, 10.0, 20.0);
	Rlottie_view_play(view);
	Rtest_pump(1);
	Rtest_pump(25);
	CHECK(fabs(Rlottie_view_get_frame(view) - 15.0) < 1e-6);

	/* stop: back to the start of the segment, still */
	Rlottie_view_stop(view);
	CHECK(!Rlottie_view_is_playing(view) && Rlottie_view_get_frame(view) == 10.0);
	CHECK(Rtest_settle(1.0));

	/* the speed of the animations of Raven applies */
	Rlottie_view_set_segment(view, 0.0, 0.0);
	CHECK(Rlottie_view_get_frame(view) == 10.0);
	Rset_animation_speed(2.0f);
	Rlottie_view_play(view);
	Rtest_pump(1);
	Rtest_pump(3);
	CHECK(fabs(Rlottie_view_get_frame(view) - 16.0) < 1e-6);
	Rset_animation_speed(1.0f);
	Rlottie_view_pause(view);
	Rtest_settle(1.0);
	Raction_unbind("lottie.done");
	Rwindow_set_content(g_window, R_INVALID_ID);
}

static void test_view_hidden(void) {
	Rid view = show_view();
	Rtest_pump(1);
	Rtest_pump(10);
	CHECK(fabs(Rlottie_view_get_frame(view) - 10.0) < 1e-6);
	/* hidden: no frame asked for, and the time does not go on */
	Rwidget_set_visibility(view, R_HIDDEN);
	Rtest_pump(2);
	CHECK(Rtest_is_idle());
	Rtest_pump(30);
	Rwidget_set_visibility(view, R_VISIBLE);
	Rtest_pump(1);
	CHECK(Rlottie_view_get_frame(view) < 13.0);
	/* in a window that is hidden */
	Rwindow_hide(g_window);
	Rtest_pump(2);
	CHECK(Rtest_is_idle());
	Rwindow_show(g_window);
	/* the animations off (reduced motion): it stays on its frame */
	Rset_animations_enabled(R_FALSE);
	{
		double frame = Rlottie_view_get_frame(view);
		Rtest_pump(2);
		Rtest_pump(20);
		CHECK(Rlottie_view_get_frame(view) == frame && Rtest_is_idle());
	}
	Rset_animations_enabled(R_TRUE);
	Rtest_pump(3);
	CHECK(!Rtest_is_idle());
	Rlottie_view_pause(view);
	Rtest_settle(1.0);
	Rwindow_set_content(g_window, R_INVALID_ID);
}

static void test_view_xml(void) {
	const char* json = sixty();
	const char* xml = "<VBox><LottieView Name=\"anim\" Source=\"memory/loading.json\" AutoPlay=\"false\" Loop=\"false\" Speed=\"1.5\" Stretch=\"Cover\" "
		"Segment=\"5,50\" Width=\"80\" Height=\"40\"/><Lottie Name=\"other\" Source=\"memory/loading.json\" Progress=\"0.5\"/></VBox>";
	Rid root, view, other;
	CHECK(Rfile_register_memory("memory/loading.json", json, strlen(json), R_TRUE));
	Rxml_set_base_path("");
	root = Rwidget_create_from_xml(xml, strlen(xml));
	CHECK(root != R_INVALID_ID);
	view = Rwidget_find(root, "anim");
	other = Rwidget_find(root, "other");
	CHECK(Rwidget_get_type(view) == R_WIDGET_LOTTIE_VIEW && Rwidget_get_type(other) == R_WIDGET_LOTTIE_VIEW);
	CHECK(Rlottie_view_is_loaded(view) && !Rlottie_view_is_playing(view) && !Rlottie_view_get_loop(view));
	CHECK(Rlottie_view_get_speed(view) == 1.5f);
	{
		double from, to;
		Rlottie_view_get_segment(view, &from, &to);
		CHECK(from == 5.0 && to == 50.0);
	}
	CHECK(Rlottie_view_get_frame(other) == 30.0 && Rlottie_view_is_playing(other));
	Rwindow_set_content(g_window, root);
	Rtest_pump(3);
#if !defined(RAVEN_TEST_SHARED)
	{
		/* for a screen reader: an image named by the file, playing or paused */
		rvn_a11y_node_t node;
		CHECK(rvn_a11y_describe(view, &node) && node.role == R_ROLE_IMAGE);
		CHECK_STR(node.name, "Loading");
		CHECK_STR(node.value, "paused");
		Rwidget_set_accessible_name(other, "Busy");
		CHECK(rvn_a11y_describe(other, &node) && node.role == R_ROLE_IMAGE);
		CHECK_STR(node.name, "Busy");
		CHECK_STR(node.value, "playing");
	}
#endif
	Rlottie_view_pause(other);
	Rtest_settle(1.0);
	Rwindow_set_content(g_window, R_INVALID_ID);
	Rfile_unregister_memory("memory/loading.json");
}

/* ---------------------------------------------------------------------------
 *  Damaged and hostile files
 * ------------------------------------------------------------------------- */

static uint32_t g_seed = 12345u;

static uint32_t next_random(void) {
	g_seed = g_seed * 1664525u + 1013904223u;
	return g_seed >> 8;
}

static void draw_any(const char* data, size_t size) {
	uint8_t* pixels = Rlottie_render(data, size, (double)(next_random() % 12), 24, 24);
	Rpixels_free(pixels);
}

static void test_damaged(void) {
	/* a file with a bit of everything */
	char full[8192];
	size_t size, cut;
	int round;
	snprintf(full, sizeof(full), "%s", doc(
		SHAPE_LAYER(1, "{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[50,50]},\"s\":{\"a\":0,\"k\":[40,40]}},{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,1,1,1]},\"o\":{\"a\":0,\"k\":100}}", ",\"td\":1") ","
		"{\"ty\":4,\"ind\":2,\"tt\":1,\"parent\":3,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{\"r\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[0],\"o\":{\"x\":[0.3],\"y\":[0]},\"i\":{\"x\":[0.7],\"y\":[1]}},{\"t\":9,\"s\":[90]}]}},"
		"\"masksProperties\":[{\"mode\":\"a\",\"o\":{\"a\":0,\"k\":100},\"pt\":{\"a\":0,\"k\":{\"c\":true,\"v\":[[0,0],[90,0],[90,90]],\"i\":[[0,0],[0,0],[0,0]],\"o\":[[0,0],[0,0],[0,0]]}}}],"
		"\"shapes\":[{\"ty\":\"gr\",\"it\":[" RECT(50, 50, 60, 60) ",{\"ty\":\"gs\",\"t\":2,\"s\":{\"a\":0,\"k\":[50,50]},\"e\":{\"a\":0,\"k\":[90,50]},\"w\":{\"a\":0,\"k\":4},"
		"\"o\":{\"a\":0,\"k\":100},\"g\":{\"p\":2,\"k\":{\"a\":0,\"k\":[0,1,0,0,1,0,0,1,0,1,1,0.5]}},\"d\":[{\"n\":\"d\",\"v\":{\"a\":0,\"k\":3}}]},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":10},\"e\":{\"a\":0,\"k\":90},\"o\":{\"a\":0,\"k\":45},\"m\":2},{\"ty\":\"rp\",\"c\":{\"a\":0,\"k\":3},\"o\":{\"a\":0,\"k\":0},"
		"\"tr\":{\"r\":{\"a\":0,\"k\":30}}},{\"ty\":\"tr\"}]}]},"
		"{\"ty\":3,\"ind\":3,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{\"p\":{\"a\":0,\"k\":[0,0]}}},"
		"{\"ty\":0,\"ind\":4,\"refId\":\"c\",\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}}",
		"{\"id\":\"c\",\"layers\":[" SHAPE_LAYER(1, "{\"ty\":\"sr\",\"sy\":2,\"pt\":{\"a\":0,\"k\":6},\"p\":{\"a\":0,\"k\":[20,20]},\"or\":{\"a\":0,\"k\":10}}," RED_FILL, "") "]}"));
	size = strlen(full);
	{
		uint8_t* pixels = Rlottie_render(full, size, 3.0, 24, 24);
		CHECK(pixels != NULL);
		Rpixels_free(pixels);
	}
	/* cut at every byte */
	for (cut = 0; cut < size; cut++) draw_any(full, cut);
	/* bytes changed */
	for (round = 0; round < 3000; round++) {
		char changed[8192];
		int k, n = 1 + (int)(next_random() % 6);
		memcpy(changed, full, size);
		for (k = 0; k < n; k++) {
			static const char tokens[] = "{}[]\",:0123456789.-eE tfn\\xX";
			size_t where = next_random() % size;
			changed[where] = (next_random() & 1) ? tokens[next_random() % (sizeof(tokens) - 1)] : (char)(next_random() & 0xFF);
		}
		draw_any(changed, size);
	}
	CHECK(1);
}

static void test_hostile(void) {
	char* text;
	size_t size = 0, i;
	uint8_t* pixels;
	text = (char*)malloc(1 << 20);
	/* nesting a million deep */
	for (i = 0; i < 1000000; i++) text[i] = '[';
	CHECK(Rlottie_render(text, 1000000, 0.0, 16, 16) == NULL);
	/* a precomposition made of itself, a parent of itself, and a cycle of parents */
	snprintf(text, 1 << 20, "%s", doc("{\"ty\":0,\"ind\":1,\"refId\":\"self\",\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}},"
		"{\"ty\":4,\"ind\":2,\"parent\":3,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{},\"shapes\":[" RECT(50, 50, 10, 10) "," RED_FILL "]},"
		"{\"ty\":3,\"ind\":3,\"parent\":2,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}}",
		"{\"id\":\"self\",\"layers\":[{\"ty\":0,\"ind\":1,\"refId\":\"self\",\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}},{\"ty\":0,\"ind\":2,\"refId\":\"self\",\"ip\":0,\"op\":10,\"st\":0,\"ks\":{}},"
		"{\"ty\":4,\"ind\":3,\"parent\":3,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{},\"shapes\":[" RECT(50, 50, 10, 10) "," RED_FILL "]}]}"));
	pixels = Rlottie_render(text, strlen(text), 1.0, 64, 64);
	CHECK(pixels != NULL);
	Rpixels_free(pixels);
	/* repeaters of a billion copies, nested; a star of a billion points; points and strokes out of range; dashes of nothing */
	snprintf(text, 1 << 20, "%s", doc(SHAPE_LAYER(1,
		"{\"ty\":\"gr\",\"it\":[{\"ty\":\"gr\",\"it\":[" RECT(50, 50, 10, 10) "," RED_FILL ",{\"ty\":\"rp\",\"c\":{\"a\":0,\"k\":1e9},\"tr\":{\"p\":{\"a\":0,\"k\":[1,0]}}}]},"
		"{\"ty\":\"rp\",\"c\":{\"a\":0,\"k\":1e9},\"o\":{\"a\":0,\"k\":-1e9},\"tr\":{\"p\":{\"a\":0,\"k\":[0,1]}}}]},"
		"{\"ty\":\"sr\",\"sy\":1,\"pt\":{\"a\":0,\"k\":1e9},\"p\":{\"a\":0,\"k\":[50,50]},\"ir\":{\"a\":0,\"k\":1e30},\"or\":{\"a\":0,\"k\":-1e30}},"
		"{\"ty\":\"el\",\"p\":{\"a\":0,\"k\":[1e30,-1e30]},\"s\":{\"a\":0,\"k\":[1e38,1e38]}},"
		"{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100},\"w\":{\"a\":0,\"k\":1e30},"
		"\"d\":[{\"n\":\"d\",\"v\":{\"a\":0,\"k\":1e-30}},{\"n\":\"g\",\"v\":{\"a\":0,\"k\":0}}]},"
		"{\"ty\":\"tm\",\"s\":{\"a\":0,\"k\":1e999},\"e\":{\"a\":0,\"k\":-1e999},\"o\":{\"a\":0,\"k\":1e30}}",
		",\"ks\":{\"s\":{\"a\":0,\"k\":[1e20,1e-20]},\"sk\":{\"a\":0,\"k\":89.999},\"r\":{\"a\":0,\"k\":1e30}}"), NULL));
	pixels = Rlottie_render(text, strlen(text), 0.0, 64, 64);
	CHECK(pixels != NULL);
	Rpixels_free(pixels);
	/* keyframes of no time, out of order, of every size, at frames far away */
	snprintf(text, 1 << 20, "%s", doc(SHAPE_LAYER(1, "{\"ty\":\"rc\",\"p\":{\"a\":1,\"k\":[{\"t\":5,\"s\":[1,2,3,4,5]},{\"t\":5,\"s\":[9]},{\"t\":-3,\"s\":[]},"
		"{\"t\":1e30},{\"s\":\"x\"},{\"t\":7,\"s\":[50,50],\"to\":[1e30,0],\"ti\":[0,-1e30],\"o\":{\"x\":[2,-1],\"y\":[]},\"i\":{}}]},"
		"\"s\":{\"a\":1,\"k\":[]},\"r\":{\"k\":{\"k\":1}}},{\"ty\":\"gf\",\"g\":{\"p\":1e9,\"k\":{\"a\":0,\"k\":[1]}},\"s\":{},\"e\":[]},"
		"{\"ty\":\"sh\",\"ks\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[{\"v\":[[0,0],[1]],\"i\":7,\"o\":[[1,1,1,1,1]]}]},{\"t\":2,\"s\":[{\"v\":[[0,0]]}]}]}}," RED_FILL, ""), NULL));
	for (i = 0; i < 12; i++) {
		pixels = Rlottie_render(text, strlen(text), (double)i * 0.7 - 1.0, 32, 32);
		CHECK(pixels != NULL);
		Rpixels_free(pixels);
	}
	/* a path of 200 000 vertices: read, bounded */
	{
		size_t n = 0;
		n += (size_t)snprintf(text + n, (1 << 20) - n, "{\"fr\":30,\"ip\":0,\"op\":10,\"w\":100,\"h\":100,\"layers\":[{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{},"
			"\"shapes\":[{\"ty\":\"sh\",\"ks\":{\"a\":0,\"k\":{\"c\":true,\"v\":[");
		for (i = 0; i < 200000 && n < (1 << 20) - 64; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "%s[%d,%d]", i ? "," : "", (int)(i % 97), (int)(i % 89));
		n += (size_t)snprintf(text + n, (1 << 20) - n, "]}}}," RED_FILL "]}]}");
		size = n;
		pixels = Rlottie_render(text, size, 0.0, 32, 32);
		CHECK(pixels != NULL || size >= (1 << 20) - 64);
		Rpixels_free(pixels);
	}
	/* 20 000 curves whose handles reach far, stroked and dashed: the rasterizer is given a bounded number of segments */
	{
		size_t n = 0;
		n += (size_t)snprintf(text + n, (1 << 20) - n, "{\"fr\":30,\"ip\":0,\"op\":10,\"w\":100,\"h\":100,\"layers\":[{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,"
			"\"ks\":{\"s\":{\"a\":0,\"k\":[400,400]}},\"shapes\":[{\"ty\":\"sh\",\"ks\":{\"a\":0,\"k\":{\"c\":true,\"v\":[");
		for (i = 0; i < 20000; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "%s[%d,%d]", i ? "," : "", (int)(i % 100), (int)((i * 7) % 100));
		n += (size_t)snprintf(text + n, (1 << 20) - n, "],\"i\":[");
		for (i = 0; i < 20000; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "%s[9000,-9000]", i ? "," : "");
		n += (size_t)snprintf(text + n, (1 << 20) - n, "],\"o\":[");
		for (i = 0; i < 20000; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "%s[-9000,9000]", i ? "," : "");
		n += (size_t)snprintf(text + n, (1 << 20) - n, "]}}}," RED_FILL ",{\"ty\":\"st\",\"c\":{\"a\":0,\"k\":[0,0,1,1]},\"o\":{\"a\":0,\"k\":100},"
			"\"w\":{\"a\":0,\"k\":3},\"d\":[{\"n\":\"d\",\"v\":{\"a\":0,\"k\":1}},{\"n\":\"g\",\"v\":{\"a\":0,\"k\":1}}]}]}]}");
		pixels = Rlottie_render(text, n, 0.0, 256, 256);
		CHECK(pixels != NULL);
		Rpixels_free(pixels);
	}
	/* a million objects that are no shapes, and a gradient of 512 values with a hundred thousand keyframes: read in bounded memory */
	{
		size_t n = 0;
		n += (size_t)snprintf(text + n, (1 << 20) - n, "{\"fr\":30,\"ip\":0,\"op\":10,\"w\":100,\"h\":100,\"layers\":[{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":10,\"st\":0,\"ks\":{},\"shapes\":[");
		for (i = 0; i < 200000; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "{},");
		n += (size_t)snprintf(text + n, (1 << 20) - n, "{\"ty\":\"gf\",\"g\":{\"p\":2,\"k\":{\"a\":1,\"k\":[{\"t\":0,\"s\":[");
		for (i = 0; i < 512; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, "%s0.5", i ? "," : "");
		n += (size_t)snprintf(text + n, (1 << 20) - n, "]}");
		for (i = 0; n < (1 << 20) - 64; i++) n += (size_t)snprintf(text + n, (1 << 20) - n, ",{\"t\":%d,\"s\":[1]}", (int)i);
		n += (size_t)snprintf(text + n, (1 << 20) - n, "]}}}]}]}");
		pixels = Rlottie_render(text, n, 3.0, 32, 32);
		CHECK(pixels != NULL);
		Rpixels_free(pixels);
	}
	free(text);
}

int main(void) {
	if (!test_init(2)) {
		printf("cannot initialize Raven\n");
		return 1;
	}
#if !defined(RAVEN_TEST_SHARED)
	RUN(test_json);
	RUN(test_easing);
#endif
	RUN(test_info);
	RUN(test_moving_rect);
	RUN(test_trimmed_circle);
	RUN(test_gradients);
	RUN(test_masks_and_mattes);
	RUN(test_layers);
	RUN(test_shapes);

	g_window = Rwindow_create("lottie", 200, 200, R_WINDOW_DEFAULT);
	Rset_animations_enabled(R_TRUE);
	Rtest_set_deterministic(R_TRUE);
	RUN(test_view_api);
	RUN(test_view_clock);
	RUN(test_view_hidden);
	RUN(test_view_xml);

	RUN(test_damaged);
	RUN(test_hostile);

	Rdraw_frame();
	Rshutdown();
	return test_report("test_lottie");
}
