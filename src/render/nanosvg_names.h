/**
 * Raven - render/nanosvg_names.h
 * The public names of nanosvg (third_party/nanosvg), renamed so that they
 * never clash with another copy of nanosvg linked into the application.
 * Included before nanosvg.h / nanosvgrast.h by svg_decode.c (which holds
 * the implementation) and by lottie.c (which only calls the rasterizer).
 */

#ifndef RVN_NANOSVG_NAMES_H
#define RVN_NANOSVG_NAMES_H

#define nsvgParse rvn_nsvg_parse
#define nsvgParseFromFile rvn_nsvg_parse_from_file
#define nsvgDuplicatePath rvn_nsvg_duplicate_path
#define nsvgDelete rvn_nsvg_delete
#define nsvgCreateRasterizer rvn_nsvg_create_rasterizer
#define nsvgRasterize rvn_nsvg_rasterize
#define nsvgDeleteRasterizer rvn_nsvg_delete_rasterizer
#define nsvg__parseXML rvn_nsvg_parse_xml
#define nsvg__colors rvn_nsvg_colors

#endif
