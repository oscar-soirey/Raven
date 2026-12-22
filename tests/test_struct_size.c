/*
 * Structures that start with their size: a program built with another version
 * of Raven gives shorter or longer ones than the library knows.
 */
#include "test.h"
#include "../src/core/base.h"
#include "raven/raven_accessibility.h"
#include "raven/raven_dialogs.h"
#include "raven/raven_testing.h"
#include "raven/raven_text_editor.h"
#include "raven/raven_touch.h"

/* a structure as it was first (up to `second`), and as it is after a field was added */
typedef struct first_t { Ruint size; int first; const char* second; } first_t;
typedef struct now_t { Ruint size; int first; const char* second; int added; } now_t;
typedef struct later_t { Ruint size; int first; const char* second; int added; double later[4]; } later_t;

static void test_read(void) {
	now_t out;
	later_t from;
	memset(&from, 0x5A, sizeof(from));
	from.first = 1; from.second = "two"; from.added = 3;

	/* the same version */
	from.size = (Ruint)sizeof(now_t);
	RVN_STRUCT_READ(out, &from, second);
	CHECK(out.size == sizeof(now_t) && out.first == 1 && out.added == 3);
	CHECK_STR(out.second, "two");
	/* an older program: what follows its structure is not read */
	from.size = (Ruint)sizeof(first_t);
	RVN_STRUCT_READ(out, &from, second);
	CHECK(out.size == sizeof(now_t) && out.first == 1 && out.added == 0);
	CHECK_STR(out.second, "two");
	/* no size: the first version */
	from.size = 0;
	RVN_STRUCT_READ(out, &from, second);
	CHECK(out.first == 1 && out.added == 0);
	/* a newer program: the fields this Raven does not know are left out */
	from.size = (Ruint)sizeof(later_t);
	RVN_STRUCT_READ(out, &from, second);
	CHECK(out.size == sizeof(now_t) && out.first == 1 && out.added == 3);
	/* what was in memory, never set, is not a size */
	from.size = 0xCCCCCCCCu;
	RVN_STRUCT_READ(out, &from, second);
	CHECK(out.first == 1 && out.added == 0);
	RVN_STRUCT_READ(out, NULL, second);
	CHECK(out.size == sizeof(now_t) && out.first == 0 && out.second == NULL && out.added == 0);
}

static void test_write(void) {
	now_t value;
	struct { later_t s; unsigned char guard[8]; } to;
	value.size = 0; value.first = 1; value.second = "two"; value.added = 3;

	memset(&to, 0x5A, sizeof(to));
	to.s.size = (Ruint)sizeof(first_t);
	RVN_STRUCT_WRITE(&to.s, value, second);
	CHECK(to.s.size == sizeof(first_t) && to.s.first == 1);
	CHECK(to.s.added == 0x5A5A5A5A);   /* not its memory */
	/* never set (0x5A5A5A5A is no size): the first version, and a size that is right from then on */
	memset(&to, 0x5A, sizeof(to));
	RVN_STRUCT_WRITE(&to.s, value, second);
	CHECK(to.s.size == RVN_STRUCT_UP_TO(value, second) && to.s.first == 1 && to.s.added == 0x5A5A5A5A);
	/* a newer program is told how much was filled */
	memset(&to, 0x5A, sizeof(to));
	to.s.size = (Ruint)sizeof(later_t);
	RVN_STRUCT_WRITE(&to.s, value, second);
	CHECK(to.s.size == sizeof(now_t) && to.s.added == 3);
	CHECK(((unsigned char*)&to.s.later[0])[0] == 0x5A && to.guard[0] == 0x5A);
}

/* The functions of the API, with the size given, zero, and larger. */
#define CHECK_OUT(type, call, last) do { \
	struct { type s; unsigned char guard[64]; } zero_, given_, larger_; int i_, kept_ = 1; \
	memset(&zero_, 0, sizeof(zero_)); memset(&given_, 0, sizeof(given_)); memset(&larger_, 0, sizeof(larger_)); \
	memset(larger_.guard, 0x5A, sizeof(larger_.guard)); \
	given_.s.size = (Ruint)sizeof(type); larger_.s.size = (Ruint)sizeof(larger_); \
	{ type* out_ = &zero_.s; call; } { type* out_ = &given_.s; call; } { type* out_ = &larger_.s; call; } \
	CHECK(zero_.s.size == RVN_STRUCT_UP_TO(zero_.s, last)); \
	CHECK(given_.s.size == sizeof(type) && larger_.s.size == sizeof(type)); \
	CHECK(!memcmp(&zero_.s.last, &given_.s.last, sizeof(given_.s.last)) && !memcmp(&larger_.s.last, &given_.s.last, sizeof(given_.s.last))); \
	for (i_ = 0; i_ < 64; i_++) kept_ &= larger_.guard[i_] == 0x5A; \
	CHECK(kept_); \
} while (0)

static void test_api(Rid window) {
	RTouchSettings touch = { 0 };
	RLanguageDesc language = { 0 }, read = { 0 };
	RGoldenOptions options = { 0 };
	RGoldenResult result = { 0 };
	RInitDesc init = { 0 };

	Rwidget_focus(Rwidget_find(window, "field"));
	Rdraw_frame();
	CHECK_OUT(RFrameStats, Rwindow_get_frame_stats(window, out_), frame_index);
	CHECK_OUT(RMemoryStats, Rmemory_get_stats(out_), total_allocations);
	CHECK_OUT(RAccessibilitySettings, Raccessibility_get_system_settings(out_), screen_reader);
	CHECK_OUT(RTextInputInfo, CHECK(Rwindow_get_text_input_info(window, out_)), max_length);
	CHECK_OUT(RTouchSettings, Rtouch_get_settings(out_), min_touch_size);
	CHECK_OUT(RTouchSettings, Rtouch_get_default_settings(out_), min_touch_size);
	CHECK_OUT(RTouchSettings, Rwindow_get_touch_settings(window, out_), min_touch_size);
	CHECK_OUT(RLanguageDesc, CHECK(Rlanguage_get("C", out_)), script_language);

	/* read, changed, given back */
	Rtouch_get_settings(&touch);
	touch.slop = 21;
	touch.min_touch_size = 33;
	Rtouch_set_settings(&touch);
	memset(&touch, 0, sizeof(touch));
	Rtouch_get_settings(&touch);
	CHECK(touch.slop == 21 && touch.min_touch_size == 33);
	Rtouch_set_settings(NULL);

	language.name = "Sized";
	language.keywords = "one two";
	CHECK(Rlanguage_register(&language));
	CHECK(Rlanguage_get("Sized", &read));
	CHECK_STR(read.keywords, "one two");

	EXPECT_ERRORS_BEGIN();
	CHECK(!Rtest_expect_golden(window, "", &options, &result));
	EXPECT_ERRORS_END(1);
	CHECK(result.status == R_GOLDEN_FAILED);
	CHECK_STR(result.message, "no path");
	/* (already started: only that the structure is accepted by the compiler and refused by Raven) */
	EXPECT_ERRORS_BEGIN();
	CHECK(!Rinit_ex(&init));
	EXPECT_ERRORS_END(1);
}

int main(void) {
	static const char xml[] = "<Window Width='300' Height='200'><TextInput Name='field' MaxLength='12'/></Window>";
	Rid window;
	if (!test_init(0)) return 1;
	RUN(test_read);
	RUN(test_write);
	window = Rwindow_create_from_xml(xml, sizeof(xml) - 1);
	Rdraw_frame();
	test_api(window);
	Rshutdown();
	return test_report("test_struct_size");
}
