/**
 * Raven fuzzers - Lottie: the JSON reader (core/json.c), the model of
 * render/lottie.c and its frames drawn by nanosvg's rasterizer, at three
 * frames and two sizes, with a view that stretches the composition.
 *
 * Invariant: what loads tells a size, a frame rate and frames in range.
 */

#include "fuzz.h"
#include "../../src/core/json.h"
#include "../../src/render/lottie.h"

int LLVMFuzzerInitialize(int* argc, char*** argv) {
	(void)argc;
	(void)argv;
	return 0;
}

int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
	char error[160];
	rvn_json_doc_t* doc = rvn_json_parse((const char*)data, size, error, sizeof(error));
	rvn_lottie_t* lottie;
	rvn_json_free(doc);
	lottie = rvn_lottie_load((const char*)data, size, error, sizeof(error));
	if (lottie) {
		float width, height, rate, first, end;
		float frames[3], view[6] = { 0.5f, 0.0f, 0.1f, 1.5f, 3.0f, -2.0f };
		uint8_t pixels[48 * 32 * 4];
		int i;
		rvn_lottie_info(lottie, &width, &height, &rate, &first, &end);
		FUZZ_CHECK(width > 0.0f && height > 0.0f && rate > 0.0f && end > first);
		frames[0] = first;
		frames[1] = (first + end) * 0.5f;
		frames[2] = end + 3.0f;
		for (i = 0; i < 3; i++) {
			(void)rvn_lottie_render(lottie, frames[i], pixels, 48, 32, view);
		}
		view[0] = 16.0f / width;
		view[2] = 0.0f;
		view[3] = 16.0f / height;
		view[4] = view[5] = 0.0f;
		(void)rvn_lottie_render(lottie, frames[1], pixels, 16, 16, view);
		rvn_lottie_free(lottie);
	}
	return 0;
}
