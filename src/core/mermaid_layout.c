/**
 * Raven - core/mermaid_layout.c
 * The layouts of the Mermaid diagrams (see core/mermaid.h): the model is
 * given places, and the scene (shapes, paths, texts) is made from them.
 *
 * Graphs (flowcharts, state diagrams) are laid out in layers, in the manner
 * of Sugiyama, top to bottom; the other directions are the same layout
 * turned. The steps:
 *   1. cycles broken: a depth-first search turns back the links that close
 *      a cycle (they are drawn the right way round in the end);
 *   2. layers: the longest path from the sources, then the sources moved
 *      down next to what they lead to; a graph with texts on its links has
 *      every link twice as long, and the text takes the place in the middle;
 *   3. links longer than one layer go through points of their own (dummy
 *      nodes), one per layer they cross;
 *   4. order in each layer: sweeps down and up that sort the nodes by the
 *      mean place of their neighbours (barycenters), keeping the order with
 *      the fewest crossings (counted with a Fenwick tree); the nodes of a
 *      subgraph are kept next to each other, the subgraph sorted as one;
 *   5. places across: each layer in turn pulls its nodes toward their
 *      neighbours (a weighted mean that the long links pull hardest, so they
 *      come out straight), and the nearest places that keep the order and
 *      the gaps are found exactly (isotonic regression, pool adjacent
 *      violators); then the nodes that would fall inside a subgraph they are
 *      not in are pushed out;
 *   6. places along: each layer as thick as its thickest node, the gaps
 *      wider where subgraphs begin and end;
 *   7. the links: smooth curves through their points, leaving and reaching
 *      the nodes along the flow.
 * Everything is in a fixed order: the same text always gives the same
 * picture. A text of any size is laid out in a bounded time: the points of
 * the long links are capped, the sweeps fewer on very large graphs.
 *
 * Sequence diagrams are laid out in columns (one per participant, as far
 * apart as their messages need) and rows (one per message, note, block);
 * pies are a disc and a legend.
 */

#include "mermaid.h"

/* ---------------------------------------------------------------------------
 *  Texts
 * ------------------------------------------------------------------------- */

typedef struct rvn_mm_block_t {
	float w, h;
	int lines;
} rvn_mm_block_t;

static float rvn_mm_width(const rvn_mm_measure_t* m, const char* text, int length, int bold) {
	if (length <= 0 || !m->width) return 0.0f;
	return m->width(m->user, text, length, m->size, bold);
}

/*
 * A label laid out as a block of lines: its own line breaks, and the words
 * wrapped at `max_width` (0: never). The lines are written in `out`
 * separated by '\n'.
 */
static rvn_mm_block_t rvn_mm_text_block(const rvn_mm_measure_t* m, const char* label, float max_width, int bold, float scale, rvn_text_t* out) {
	rvn_mm_block_t block = { 0.0f, 0.0f, 0 };
	const char* p = label ? label : "";
	const char* end = p + strlen(p);
	float space = rvn_mm_width(m, " ", 1, bold) * scale;
	out->length = 0;
	if (out->data) out->data[0] = '\0';
	if (p == end) {
		rvn_text_append(out, "", 0);
		return block;
	}
	while (p <= end) {
		const char* line_end = memchr(p, '\n', (size_t)(end - p));
		const char* word = p;
		float line_width = 0.0f;
		int words_on_line = 0;
		if (!line_end) line_end = end;
		if (block.lines > 0) rvn_text_append(out, "\n", 1);
		block.lines++;
		while (word < line_end) {
			const char* word_end = word;
			float width;
			while (word < line_end && *word == ' ') word++;
			if (word >= line_end) break;
			word_end = word;
			while (word_end < line_end && *word_end != ' ') word_end++;
			width = rvn_mm_width(m, word, (int)(word_end - word), bold) * scale;
			if (words_on_line > 0 && max_width > 0.0f && line_width + space + width > max_width) {
				rvn_text_append(out, "\n", 1);
				block.w = rvn_maxf(block.w, line_width);
				block.lines++;
				line_width = 0.0f;
				words_on_line = 0;
			}
			if (words_on_line > 0) {
				rvn_text_append(out, " ", 1);
				line_width += space;
			}
			rvn_text_append(out, word, (size_t)(word_end - word));
			line_width += width;
			words_on_line++;
			word = word_end;
		}
		block.w = rvn_maxf(block.w, line_width);
		if (line_end >= end) break;
		p = line_end + 1;
	}
	if (!out->data) rvn_text_append(out, "", 0);
	block.h = m->line_height * scale * (float)block.lines;
	return block;
}

/* A text item: lines placed from (x, y) in a width, by `align`. */
static rvn_mm_item_t* rvn_mm_add_text(rvn_mm_t* mm, const char* text, float x, float y, float w, float h, float align, uint8_t color) {
	rvn_mm_item_t* item = rvn_mm_add_item(mm, RVN_MM_ITEM_TEXT);
	item->x = x;
	item->y = y;
	item->w = w;
	item->h = h;
	item->align = align;
	item->text = color;
	rvn_mm_item_set_text(mm, item, text, -1);
	return item;
}

static rvn_mm_item_t* rvn_mm_add_shape(rvn_mm_t* mm, int shape, float x, float y, float w, float h, uint8_t fill, uint8_t stroke) {
	rvn_mm_item_t* item = rvn_mm_add_item(mm, RVN_MM_ITEM_SHAPE);
	item->shape = (uint8_t)shape;
	item->x = x;
	item->y = y;
	item->w = w;
	item->h = h;
	item->fill = fill;
	item->stroke = stroke;
	return item;
}

static rvn_mm_item_t* rvn_mm_add_line(rvn_mm_t* mm, float x0, float y0, float x1, float y1, uint8_t line, uint8_t color) {
	rvn_mm_item_t* item = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
	item->first_point = rvn_mm_add_point(mm, x0, y0);
	rvn_mm_add_point(mm, x1, y1);
	item->point_count = 2;
	item->line = line;
	item->stroke = color;
	return item;
}

/* The colors of a node from its style: written ones, else the slots. */
static void rvn_mm_apply_style(rvn_mm_item_t* item, const rvn_mm_style_t* style) {
	if (rvn_color_a(style->fill)) {
		item->fill = RVN_MM_C_EXPLICIT;
		item->fill_color = style->fill;
	}
	if (rvn_color_a(style->stroke)) {
		item->stroke = RVN_MM_C_EXPLICIT;
		item->stroke_color = style->stroke;
	}
	if (rvn_color_a(style->color)) {
		item->text = RVN_MM_C_EXPLICIT;
		item->text_color = style->color;
	}
	if (style->stroke_width > 0.0f) item->stroke_width = style->stroke_width;
	if (style->dashed) item->line = RVN_MM_LINE_DOTTED;
}

/* ---------------------------------------------------------------------------
 *  Paths
 * ------------------------------------------------------------------------- */

/* A cubic curve from (x0, y0) to (x3, y3) added to the points (its first point left out). */
static void rvn_mm_add_cubic(rvn_mm_t* mm, float x0, float y0, float x1, float y1, float x2, float y2, float x3, float y3) {
	int steps, i;
	float span = fabsf(x3 - x0) + fabsf(y3 - y0);
	/* straight: one segment */
	if (fabsf(x1 - x0) + fabsf(x2 - x3) + fabsf(x3 - x0) < 0.5f || fabsf(y1 - y0) + fabsf(y2 - y3) + fabsf(y3 - y0) < 0.5f) {
		rvn_mm_add_point(mm, x3, y3);
		return;
	}
	steps = rvn_clampi((int)(span / 6.0f), 4, 16);
	for (i = 1; i <= steps; i++) {
		float t = (float)i / (float)steps, u = 1.0f - t;
		float a = u * u * u, b = 3.0f * u * u * t, c = 3.0f * u * t * t, d = t * t * t;
		rvn_mm_add_point(mm, a * x0 + b * x1 + c * x2 + d * x3, a * y0 + b * y1 + c * y2 + d * y3);
	}
}

/* ---------------------------------------------------------------------------
 *  Shapes
 * ------------------------------------------------------------------------- */

/* The size of a shape around a block of text. */
static void rvn_mm_shape_size(int shape, float tw, float th, float k, float* w, float* h) {
	float px = 15.0f * k, py = 9.0f * k;
	switch (shape) {
		case RVN_MM_CIRCLE:
		case RVN_MM_DOUBLE_CIRCLE: {
			float d = rvn_maxf(sqrtf(tw * tw + th * th) + 12.0f * k, 30.0f * k);
			if (shape == RVN_MM_DOUBLE_CIRCLE) d += 10.0f * k;
			*w = *h = d;
			return;
		}
		case RVN_MM_RHOMBUS: {
			/* a diamond that holds the text: half diagonals a across, b down, with tw/2a + th/2b <= 1 */
			float tx = tw * 0.5f + 6.0f * k, ty = th * 0.5f + 4.0f * k;
			float a = tx + ty * 1.6f, b = a / 1.6f;
			b = rvn_maxf(b, ty * a / rvn_maxf(a - tx, 1.0f));
			*w = a * 2.0f;
			*h = b * 2.0f;
			return;
		}
		case RVN_MM_HEXAGON:
			*h = th + py * 2.0f;
			*w = tw + px * 2.0f + *h * 0.5f;
			return;
		case RVN_MM_PARALLELOGRAM:
		case RVN_MM_PARALLELOGRAM_ALT:
		case RVN_MM_TRAPEZOID:
		case RVN_MM_TRAPEZOID_ALT:
			*h = th + py * 2.0f;
			*w = tw + px * 2.0f + *h * 0.6f;
			return;
		case RVN_MM_ASYMMETRIC:
			*h = th + py * 2.0f;
			*w = tw + px * 2.0f + *h * 0.35f;
			return;
		case RVN_MM_STADIUM:
			*h = th + py * 2.0f;
			*w = tw + px * 2.0f + *h * 0.3f;
			return;
		case RVN_MM_SUBROUTINE:
			*h = th + py * 2.0f;
			*w = tw + px * 2.0f + 14.0f * k;
			return;
		case RVN_MM_CYLINDER: {
			float rx = (tw + px * 2.0f) * 0.5f, ry = rx * 0.1f + 3.0f * k;
			*w = rx * 2.0f;
			*h = th + py * 2.0f + ry * 2.0f;
			return;
		}
		case RVN_MM_START:
			*w = *h = 14.0f * k;
			return;
		case RVN_MM_END:
			*w = *h = 16.0f * k;
			return;
		case RVN_MM_BAR:
			*w = 70.0f * k;
			*h = 7.0f * k;
			return;
		case RVN_MM_NOTE:
			*w = tw + 20.0f * k;
			*h = th + 14.0f * k;
			return;
		default:
			*w = tw + px * 2.0f;
			*h = th + py * 2.0f;
			if (shape == RVN_MM_ROUND) *w += 4.0f * k;
			return;
	}
}

/* ---------------------------------------------------------------------------
 *  Graphs: the layered layout
 * ------------------------------------------------------------------------- */

typedef struct rvn_gl_node_t {
	/* size across the layers and along the flow (w and h when going down) */
	float cross, along;
	/* room kept on both sides (a link that loops back to its node) */
	float extra;
	int layer;
	float pos;
	float bary;
	int order;
	/* a node of the model, or -1 for a point of a link */
	int real;
	/* the cluster it is in, -1 for none */
	int cluster;
	/* a note beside a state: the state, and the side (-1 left, +1 right) */
	int host;
	int side;
	uint8_t label;
} rvn_gl_node_t;

/* A link between two adjacent layers: `up` in the layer above `down`. */
typedef struct rvn_gl_edge_t {
	int up, down;
	float weight;
} rvn_gl_edge_t;

typedef struct rvn_gl_t {
	rvn_mm_t* mm;
	float k;
	rvn_gl_node_t* nodes;
	uint32_t count, cap;
	rvn_gl_edge_t* edges;
	uint32_t edge_count, edge_cap;
	/* the chain of nodes of each link of the model (from its upper end), in `chain` */
	uint32_t* chain_start;
	uint32_t* chain_length;
	uint32_t* chain;
	uint32_t chain_count, chain_cap;
	uint8_t* reversed;
	/* the layers: their nodes in order */
	int layer_count;
	uint32_t* layer_start;
	uint32_t* layer_nodes;
	/* neighbours above and below each node (indices of nodes), with weights */
	uint32_t* up_start;
	uint32_t* down_start;
	int* up_list;
	int* down_list;
	float* up_weight;
	float* down_weight;
	/* the clusters: the chain of clusters of each cluster from the outermost, depth */
	int* cluster_depth;
	int* cluster_chain;
	float* cluster_sum;
	int* cluster_hits;
	/* sort scratch */
	int* scratch;
	float node_gap, dummy_gap, rank_gap, cluster_pad, title_h;
} rvn_gl_t;

static int rvn_gl_add_node(rvn_gl_t* g) {
	rvn_gl_node_t* n;
	RVN_ARRAY_RESERVE(g->nodes, g->cap, g->count + 1);
	n = &g->nodes[g->count];
	memset(n, 0, sizeof(*n));
	n->real = -1;
	n->cluster = -1;
	n->host = -1;
	return (int)g->count++;
}

static void rvn_gl_add_edge(rvn_gl_t* g, int up, int down, float weight) {
	RVN_ARRAY_RESERVE(g->edges, g->edge_cap, g->edge_count + 1);
	g->edges[g->edge_count].up = up;
	g->edges[g->edge_count].down = down;
	g->edges[g->edge_count].weight = weight;
	g->edge_count++;
}

/* The innermost cluster that holds both (-1: none). */
static int rvn_gl_common_cluster(const rvn_mm_t* mm, int a, int b) {
	int guard = 0;
	while (a >= 0 && guard++ < 200) {
		int c = b, inner = 0;
		while (c >= 0 && inner++ < 200) {
			if (c == a) return a;
			c = mm->clusters[c].parent;
		}
		a = mm->clusters[a].parent;
	}
	return -1;
}

static int rvn_gl_depth(const rvn_gl_t* g, int cluster) {
	return cluster >= 0 ? g->cluster_depth[cluster] : 0;
}

/* The cluster at `level` (0: outermost) of the chain of a node's cluster, or -1 past its depth. */
static int rvn_gl_chain_at(const rvn_gl_t* g, int cluster, int level) {
	if (cluster < 0 || level >= g->cluster_depth[cluster]) return -1;
	return g->cluster_chain[cluster * 64 + level];
}

/*
 * Order of two nodes of a layer: the groups they are in compared at the
 * first level where they differ (a cluster by the mean barycenter of its
 * nodes in the layer, a node by its own), so a cluster stays together.
 */
static int rvn_gl_before(const rvn_gl_t* g, int a, int b) {
	const rvn_gl_node_t* na = &g->nodes[a];
	const rvn_gl_node_t* nb = &g->nodes[b];
	int level = 0, ga, gb;
	float ka, kb;
	if (na->cluster != nb->cluster) {
		while (rvn_gl_chain_at(g, na->cluster, level) >= 0 && rvn_gl_chain_at(g, na->cluster, level) == rvn_gl_chain_at(g, nb->cluster, level)) level++;
		ga = rvn_gl_chain_at(g, na->cluster, level);
		gb = rvn_gl_chain_at(g, nb->cluster, level);
	} else {
		ga = gb = -1;
	}
	ka = ga >= 0 ? g->cluster_sum[ga] / (float)rvn_maxi(g->cluster_hits[ga], 1) : na->bary;
	kb = gb >= 0 ? g->cluster_sum[gb] / (float)rvn_maxi(g->cluster_hits[gb], 1) : nb->bary;
	if (ka != kb) return ka < kb;
	/* (a cluster before a node at the same place, then by index: a total order) */
	if ((ga >= 0) != (gb >= 0)) return ga >= 0;
	if (ga >= 0) return ga < gb;
	return a < b;
}

/* Sorts the nodes of a layer (a stable merge sort). */
static void rvn_gl_sort(rvn_gl_t* g, uint32_t* items, uint32_t count) {
	uint32_t width, i;
	uint32_t* a = items;
	uint32_t* b = (uint32_t*)g->scratch;
	if (count < 2) return;
	/* insertion sort on small runs, then merges */
	for (i = 0; i < count; i += 8) {
		uint32_t stop = rvn_minu(i + 8, count), j;
		for (j = i + 1; j < stop; j++) {
			uint32_t v = a[j], k = j;
			while (k > i && rvn_gl_before(g, (int)v, (int)a[k - 1])) {
				a[k] = a[k - 1];
				k--;
			}
			a[k] = v;
		}
	}
	for (width = 8; width < count; width *= 2) {
		for (i = 0; i < count; i += width * 2) {
			uint32_t mid = rvn_minu(i + width, count), stop = rvn_minu(i + width * 2, count);
			uint32_t l = i, r = mid, o = i;
			while (l < mid && r < stop) b[o++] = rvn_gl_before(g, (int)a[r], (int)a[l]) ? a[r++] : a[l++];
			while (l < mid) b[o++] = a[l++];
			while (r < stop) b[o++] = a[r++];
		}
		{
			uint32_t* t = a;
			a = b;
			b = t;
		}
	}
	if (a != items) memcpy(items, a, sizeof(uint32_t) * count);
}

/* Crossings between a layer and the next (the links sorted by their upper end, inversions of the lower ends). */
static long rvn_gl_crossings(rvn_gl_t* g, int layer, int* tree, int* pairs) {
	uint32_t from = g->layer_start[layer], to = g->layer_start[layer + 1], next_count = g->layer_start[layer + 2] - to;
	uint32_t i, n = 0;
	long crossings = 0;
	for (i = from; i < to; i++) {
		int v = (int)g->layer_nodes[i];
		uint32_t e;
		uint32_t first = n;
		for (e = g->down_start[v]; e < g->down_start[v + 1]; e++) pairs[n++] = g->nodes[g->down_list[e]].order;
		/* sorted lower ends of the links of this node (insertion: few each) */
		{
			uint32_t j;
			for (j = first + 1; j < n; j++) {
				int value = pairs[j];
				uint32_t k = j;
				while (k > first && pairs[k - 1] > value) {
					pairs[k] = pairs[k - 1];
					k--;
				}
				pairs[k] = value;
			}
		}
	}
	memset(tree, 0, sizeof(int) * (next_count + 1));
	for (i = 0; i < n; i++) {
		/* the links already seen that end further right cross this one */
		int position = pairs[i] + 1, seen = 0, p;
		for (p = position; p > 0; p -= p & -p) seen += tree[p];
		crossings += (long)i - seen;
		for (p = position; p <= (int)next_count; p += p & -p) tree[p]++;
	}
	return crossings;
}

static long rvn_gl_all_crossings(rvn_gl_t* g, int* tree, int* pairs) {
	long total = 0;
	int l;
	for (l = 0; l + 1 < g->layer_count; l++) total += rvn_gl_crossings(g, l, tree, pairs);
	return total;
}

static void rvn_gl_number(rvn_gl_t* g, int layer) {
	uint32_t i;
	for (i = g->layer_start[layer]; i < g->layer_start[layer + 1]; i++) g->nodes[g->layer_nodes[i]].order = (int)(i - g->layer_start[layer]);
}

/* One layer sorted by the barycenters of its neighbours above (down = 1) or below. */
static void rvn_gl_sweep_layer(rvn_gl_t* g, int layer, int down) {
	uint32_t from = g->layer_start[layer], to = g->layer_start[layer + 1], i;
	for (i = from; i < to; i++) {
		int v = (int)g->layer_nodes[i];
		rvn_gl_node_t* n = &g->nodes[v];
		uint32_t start = down ? g->up_start[v] : g->down_start[v], stop = down ? g->up_start[v + 1] : g->down_start[v + 1], e;
		float sum = 0.0f, weight = 0.0f;
		for (e = start; e < stop; e++) {
			int w = down ? g->up_list[e] : g->down_list[e];
			sum += (float)g->nodes[w].order;
			weight += 1.0f;
		}
		n->bary = weight > 0.0f ? sum / weight : (float)n->order;
	}
	/* a note goes beside its state */
	for (i = from; i < to; i++) {
		rvn_gl_node_t* n = &g->nodes[g->layer_nodes[i]];
		if (n->host >= 0) n->bary = g->nodes[n->host].bary + 0.01f * (float)n->side;
	}
	/* the clusters: the mean barycenter of their nodes in the layer */
	for (i = from; i < to; i++) {
		int c = g->nodes[g->layer_nodes[i]].cluster, guard = 0;
		while (c >= 0 && guard++ < 64) {
			g->cluster_sum[c] = 0.0f;
			g->cluster_hits[c] = 0;
			c = g->mm->clusters[c].parent;
		}
	}
	for (i = from; i < to; i++) {
		rvn_gl_node_t* n = &g->nodes[g->layer_nodes[i]];
		int c = n->cluster, guard = 0;
		while (c >= 0 && guard++ < 64) {
			g->cluster_sum[c] += n->bary;
			g->cluster_hits[c]++;
			c = g->mm->clusters[c].parent;
		}
	}
	rvn_gl_sort(g, g->layer_nodes + from, to - from);
	rvn_gl_number(g, layer);
}

/*
 * The places of a layer given what each node wants (`want`, with a weight):
 * the nearest in the weighted least squares that keep the order and the
 * gaps (`gap[i]` between node i and i + 1). Pool adjacent violators.
 */
static void rvn_gl_isotonic(const float* want, const float* weight, const float* gap, uint32_t n, float* out, float* block_sum, float* block_weight, uint32_t* block_end) {
	uint32_t blocks = 0, i, j;
	float offset = 0.0f;
	for (i = 0; i < n; i++) {
		float target = want[i] - offset;
		block_sum[blocks] = target * weight[i];
		block_weight[blocks] = weight[i];
		block_end[blocks] = i + 1;
		blocks++;
		while (blocks >= 2 && block_sum[blocks - 2] / block_weight[blocks - 2] > block_sum[blocks - 1] / block_weight[blocks - 1]) {
			block_sum[blocks - 2] += block_sum[blocks - 1];
			block_weight[blocks - 2] += block_weight[blocks - 1];
			block_end[blocks - 2] = block_end[blocks - 1];
			blocks--;
		}
		if (i + 1 < n) offset += gap[i];
	}
	offset = 0.0f;
	for (i = 0, j = 0; j < blocks; j++) {
		float value = block_sum[j] / block_weight[j];
		for (; i < block_end[j]; i++) {
			out[i] = value + offset;
			if (i + 1 < n) offset += gap[i];
		}
	}
}

/* The gap kept between two nodes next to each other in a layer. */
static float rvn_gl_gap(const rvn_gl_t* g, int a, int b) {
	const rvn_gl_node_t* na = &g->nodes[a];
	const rvn_gl_node_t* nb = &g->nodes[b];
	float gap = (na->real >= 0 && nb->real >= 0) || na->label || nb->label ? g->node_gap : g->dummy_gap;
	int common = na->cluster == nb->cluster ? na->cluster : rvn_gl_common_cluster(g->mm, na->cluster, nb->cluster);
	int borders = rvn_gl_depth(g, na->cluster) + rvn_gl_depth(g, nb->cluster) - 2 * rvn_gl_depth(g, common);
	if (na->host == b || nb->host == a) gap = g->dummy_gap * 2.0f;
	return (na->cross + nb->cross) * 0.5f + na->extra + nb->extra + gap + (float)borders * g->cluster_pad;
}

/* One layer pulled toward its neighbours above (dir 1), below (dir -1) or both (0). */
static void rvn_gl_place_layer(rvn_gl_t* g, int layer, int dir, float* want, float* weight, float* gap, float* out, float* bs, float* bw, uint32_t* be) {
	uint32_t from = g->layer_start[layer], to = g->layer_start[layer + 1], n = to - from, i;
	if (n == 0) return;
	for (i = 0; i < n; i++) {
		int v = (int)g->layer_nodes[from + i];
		rvn_gl_node_t* node = &g->nodes[v];
		float sum = 0.0f, total = 0.0f;
		uint32_t e;
		if (dir >= 0) {
			for (e = g->up_start[v]; e < g->up_start[v + 1]; e++) {
				sum += g->nodes[g->up_list[e]].pos * g->up_weight[e];
				total += g->up_weight[e];
			}
		}
		if (dir <= 0) {
			for (e = g->down_start[v]; e < g->down_start[v + 1]; e++) {
				sum += g->nodes[g->down_list[e]].pos * g->down_weight[e];
				total += g->down_weight[e];
			}
		}
		if (node->host >= 0) {
			const rvn_gl_node_t* host = &g->nodes[node->host];
			want[i] = host->pos + (float)node->side * (host->cross * 0.5f + node->cross * 0.5f + g->dummy_gap * 2.0f);
			weight[i] = 20.0f;
		} else if (total > 0.0f) {
			want[i] = sum / total;
			weight[i] = total;
		} else {
			want[i] = node->pos;
			weight[i] = 0.05f;
		}
		if (i + 1 < n) gap[i] = rvn_gl_gap(g, v, (int)g->layer_nodes[from + i + 1]);
	}
	rvn_gl_isotonic(want, weight, gap, n, out, bs, bw, be);
	for (i = 0; i < n; i++) g->nodes[g->layer_nodes[from + i]].pos = out[i];
}

/* Cluster boxes across: the nodes of a cluster, over the layers it spans. */
typedef struct rvn_gl_box_t {
	float x0, x1;
	int l0, l1;
	int used;
} rvn_gl_box_t;

static void rvn_gl_cluster_boxes(rvn_gl_t* g, rvn_gl_box_t* boxes) {
	uint32_t i;
	for (i = 0; i < g->mm->cluster_count; i++) {
		boxes[i].x0 = 1e30f;
		boxes[i].x1 = -1e30f;
		boxes[i].l0 = 1 << 30;
		boxes[i].l1 = -1;
		boxes[i].used = 0;
	}
	for (i = 0; i < g->count; i++) {
		const rvn_gl_node_t* n = &g->nodes[i];
		int c = n->cluster, guard = 0, level = 0;
		while (c >= 0 && guard++ < 64) {
			/* inner clusters are inside: the outer box is wider by a padding for each level */
			float pad = g->cluster_pad * (float)(level + 1);
			rvn_gl_box_t* b = &boxes[c];
			b->x0 = rvn_minf(b->x0, n->pos - n->cross * 0.5f - n->extra - pad);
			b->x1 = rvn_maxf(b->x1, n->pos + n->cross * 0.5f + n->extra + pad);
			b->l0 = rvn_mini(b->l0, n->layer);
			b->l1 = rvn_maxi(b->l1, n->layer);
			b->used = 1;
			c = g->mm->clusters[c].parent;
			level++;
		}
	}
}

/* Pushes out of each cluster's box the nodes of its layers that are not in it. */
static void rvn_gl_clear_clusters(rvn_gl_t* g, rvn_gl_box_t* boxes) {
	int pass;
	for (pass = 0; pass < 3; pass++) {
		uint32_t c;
		int moved = 0;
		rvn_gl_cluster_boxes(g, boxes);
		/* innermost first */
		for (c = g->mm->cluster_count; c-- > 0;) {
			const rvn_gl_box_t* b = &boxes[c];
			int l;
			if (!b->used) continue;
			for (l = b->l0; l <= b->l1; l++) {
				uint32_t from = g->layer_start[l], to = g->layer_start[l + 1], i;
				/* the members of the cluster in the layer are next to each other: what is before goes left, after goes right */
				int first = -1, last = -1;
				for (i = from; i < to; i++) {
					if (rvn_gl_common_cluster(g->mm, g->nodes[g->layer_nodes[i]].cluster, (int)c) == (int)c) {
						if (first < 0) first = (int)i;
						last = (int)i;
					}
				}
				for (i = from; i < to; i++) {
					rvn_gl_node_t* n = &g->nodes[g->layer_nodes[i]];
					int left;
					float shift;
					if ((int)i >= first && (int)i <= last && first >= 0) continue;
					left = first >= 0 ? (int)i < first : n->pos < (b->x0 + b->x1) * 0.5f;
					if (left) {
						shift = (n->pos + n->cross * 0.5f + n->extra + g->dummy_gap) - b->x0;
						if (shift > 0.01f) {
							uint32_t j;
							for (j = from; j <= i; j++) g->nodes[g->layer_nodes[j]].pos -= shift;
							moved = 1;
						}
					} else {
						shift = b->x1 - (n->pos - n->cross * 0.5f - n->extra - g->dummy_gap);
						if (shift > 0.01f) {
							uint32_t j;
							for (j = i; j < to; j++) g->nodes[g->layer_nodes[j]].pos += shift;
							moved = 1;
						}
						break;
					}
				}
			}
		}
		if (!moved) break;
	}
}

/* The point of a node's outline where a link leaves or arrives along the flow (TB: below or above its center). */
static float rvn_gl_port(const rvn_gl_node_t* n, int below) {
	return below ? n->along * 0.5f : -n->along * 0.5f;
}

/* Measures a UML class box (header + optional stereotype + fields + methods). */
static void rvn_mm_class_measure(const rvn_mm_node_t* node, const rvn_mm_measure_t* m, float k,
	float* out_w, float* out_h, float* out_hdr_h, float* out_fld_h, float* out_mth_h) {
	rvn_text_t tmp = { NULL, 0, 0 };
	rvn_mm_block_t title = rvn_mm_text_block(m, node->label, 260.0f * k, R_TRUE, 1.0f, &tmp);
	rvn_mm_block_t stereo = { 0, 0, 0 }, flds = { 0, 0, 0 }, mths = { 0, 0, 0 };
	float px = 14.0f * k, py = 7.0f * k;
	float w = title.w;
	float hdr_h = rvn_maxf(title.h, m->line_height) + py * 2.0f;
	float fld_h = 0.0f, mth_h = 0.0f;
	if (node->stereotype && node->stereotype[0]) {
		stereo = rvn_mm_text_block(m, node->stereotype, 260.0f * k, R_FALSE, 0.85f, &tmp);
		w = rvn_maxf(w, stereo.w);
		hdr_h += stereo.h + 2.0f * k;
	}
	if (node->fields && node->fields[0]) {
		flds = rvn_mm_text_block(m, node->fields, 300.0f * k, R_FALSE, 0.90f, &tmp);
		w = rvn_maxf(w, flds.w);
		fld_h = flds.h + py * 1.6f;
	}
	if (node->methods && node->methods[0]) {
		mths = rvn_mm_text_block(m, node->methods, 300.0f * k, R_FALSE, 0.90f, &tmp);
		w = rvn_maxf(w, mths.w);
		mth_h = mths.h + py * 1.6f;
	}
	rvn_free(tmp.data);
	*out_w = rvn_maxf(w + px * 2.0f, 110.0f * k);
	*out_h = hdr_h + fld_h + mth_h;
	if (out_hdr_h) *out_hdr_h = hdr_h;
	if (out_fld_h) *out_fld_h = fld_h;
	if (out_mth_h) *out_mth_h = mth_h;
}

/* Measures an ER entity table (bold header + tab-separated attribute columns). */
static void rvn_mm_er_measure(const rvn_mm_node_t* node, const rvn_mm_measure_t* m, float k,
	float* out_w, float* out_h, float* out_hdr_h, float col_w[4], int* out_rows) {
	rvn_text_t tmp = { NULL, 0, 0 };
	rvn_mm_block_t title = rvn_mm_text_block(m, node->label, 260.0f * k, R_TRUE, 1.0f, &tmp);
	float px = 12.0f * k, py = 7.0f * k, col_gap = 12.0f * k;
	float row_h = m->line_height * 0.92f + 6.0f * k;
	float hdr_h = rvn_maxf(title.h, m->line_height) + py * 2.0f;
	float table_w = 0.0f;
	int rows = 0, c, active_cols = 0;
	col_w[0] = col_w[1] = col_w[2] = col_w[3] = 0.0f;
	if (node->fields && node->fields[0]) {
		const char* p = node->fields;
		const char* end = p + strlen(p);
		while (p < end) {
			const char* nl = memchr(p, '\n', (size_t)(end - p));
			const char* line_end = nl ? nl : end;
			const char* seg = p;
			for (c = 0; c < 4 && seg <= line_end; c++) {
				const char* tab = c < 3 ? memchr(seg, '\t', (size_t)(line_end - seg)) : NULL;
				const char* seg_end = tab ? tab : line_end;
				if (seg_end > seg) {
					float w = rvn_mm_width(m, seg, (int)(seg_end - seg), c == 2 ? R_TRUE : R_FALSE) * 0.88f;
					col_w[c] = rvn_maxf(col_w[c], w);
				}
				if (!tab) break;
				seg = tab + 1;
			}
			rows++;
			if (!nl) break;
			p = nl + 1;
		}
		for (c = 0; c < 4; c++) {
			if (col_w[c] > 0.0f) {
				if (active_cols > 0) table_w += col_gap;
				table_w += col_w[c];
				active_cols++;
			}
		}
	}
	rvn_free(tmp.data);
	*out_w = rvn_maxf(rvn_maxf(title.w, table_w) + px * 2.0f, 110.0f * k);
	*out_h = hdr_h + (rows > 0 ? (float)rows * row_h + 4.0f * k : 0.0f);
	if (out_hdr_h) *out_hdr_h = hdr_h;
	if (out_rows) *out_rows = rows;
}

void rvn_mm_layout_graph(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	rvn_gl_t g;
	float k = m->size / 14.0f;
	int vertical = mm->direction == 'T' || mm->direction == 'B';
	uint32_t n_real = mm->node_count, i, e;
	int any_label = 0;
	int* layer;
	int* topo;
	int* indegree;
	uint32_t* out_start;
	uint32_t* out_list;
	int* state;
	int* stack;
	uint32_t* stack_edge;
	rvn_text_t* wrapped;
	rvn_mm_block_t* blocks;
	float* layer_y;
	float* layer_thick;
	float total_w = 0.0f, total_h = 0.0f, min_x, max_x;
	int max_layer = 0;
	uint32_t dummy_budget = 120000u, dummies = 0;
	rvn_gl_box_t* boxes;
	float* cbox;

	memset(&g, 0, sizeof(g));
	g.mm = mm;
	g.k = k;
	g.node_gap = (mm->kind == R_MERMAID_STATE ? 36.0f : 40.0f) * k;
	g.dummy_gap = 10.0f * k;
	g.cluster_pad = 14.0f * k;
	g.title_h = m->line_height + 8.0f * k;
	g.rank_gap = 46.0f * k;
	if (n_real == 0) {
		mm->width = mm->height = 0.0f;
		return;
	}

	/* 1. sizes of the nodes and of the texts of the links */
	wrapped = (rvn_text_t*)rvn_calloc(sizeof(rvn_text_t) * (n_real + mm->edge_count));
	blocks = (rvn_mm_block_t*)rvn_calloc(sizeof(rvn_mm_block_t) * (n_real + mm->edge_count));
	for (i = 0; i < n_real; i++) {
		rvn_mm_node_t* node = &mm->nodes[i];
		int shape = node->shape;
		int has_text = shape != RVN_MM_START && shape != RVN_MM_END && shape != RVN_MM_BAR;
		float max_width = shape == RVN_MM_NOTE ? 220.0f * k : 200.0f * k;
		if (mm->kind == R_MERMAID_CLASS && shape != RVN_MM_NOTE) {
			rvn_mm_class_measure(node, m, k, &node->w, &node->h, NULL, NULL, NULL);
			rvn_text_append(&wrapped[i], "", 0);
			continue;
		}
		if (mm->kind == R_MERMAID_ER && shape != RVN_MM_NOTE) {
			float cols[4];
			rvn_mm_er_measure(node, m, k, &node->w, &node->h, NULL, cols, NULL);
			rvn_text_append(&wrapped[i], "", 0);
			continue;
		}
		if (shape == RVN_MM_RHOMBUS || shape == RVN_MM_CIRCLE || shape == RVN_MM_DOUBLE_CIRCLE) max_width = 150.0f * k;
		blocks[i] = has_text ? rvn_mm_text_block(m, node->label, max_width, R_FALSE, 1.0f, &wrapped[i]) : blocks[i];
		if (!has_text) rvn_text_append(&wrapped[i], "", 0);
		rvn_mm_shape_size(shape, blocks[i].w, rvn_maxf(blocks[i].h, m->line_height), k, &node->w, &node->h);
		if (shape == RVN_MM_BAR && !vertical) {
			float t = node->w;
			node->w = node->h;
			node->h = t;
		}
	}
	for (e = 0; e < mm->edge_count; e++) {
		rvn_mm_edge_t* edge = &mm->edges[e];
		if (edge->label && edge->label[0] && edge->length > 0 && edge->from != edge->to) {
			blocks[n_real + e] = rvn_mm_text_block(m, edge->label, 160.0f * k, R_FALSE, 1.0f, &wrapped[n_real + e]);
			any_label = 1;
		} else if (edge->label && edge->label[0]) {
			blocks[n_real + e] = rvn_mm_text_block(m, edge->label, 160.0f * k, R_FALSE, 1.0f, &wrapped[n_real + e]);
		}
	}
	if (any_label) g.rank_gap = 22.0f * k;

	/* the clusters: depth and chain from the outermost */
	if (mm->cluster_count) {
		g.cluster_depth = (int*)rvn_calloc(sizeof(int) * mm->cluster_count);
		g.cluster_chain = (int*)rvn_calloc(sizeof(int) * mm->cluster_count * 64u);
		g.cluster_sum = (float*)rvn_calloc(sizeof(float) * mm->cluster_count);
		g.cluster_hits = (int*)rvn_calloc(sizeof(int) * mm->cluster_count);
		for (i = 0; i < mm->cluster_count; i++) {
			int chain[64], depth = 0, c = (int)i, d;
			while (c >= 0 && depth < 64) {
				chain[depth++] = c;
				c = mm->clusters[c].parent;
			}
			g.cluster_depth[i] = depth;
			for (d = 0; d < depth; d++) g.cluster_chain[i * 64u + (uint32_t)d] = chain[depth - 1 - d];
		}
	}

	/* the real nodes come first in the layout */
	for (i = 0; i < n_real; i++) {
		int v = rvn_gl_add_node(&g);
		rvn_gl_node_t* n = &g.nodes[v];
		n->real = (int)i;
		n->cluster = mm->nodes[i].cluster;
		n->cross = vertical ? mm->nodes[i].w : mm->nodes[i].h;
		n->along = vertical ? mm->nodes[i].h : mm->nodes[i].w;
	}
	for (e = 0; e < mm->edge_count; e++) {
		const rvn_mm_edge_t* edge = &mm->edges[e];
		if (edge->from == edge->to && edge->from >= 0) {
			float room = 28.0f * k;
			if (edge->label && edge->label[0]) room += (vertical ? blocks[n_real + e].w : blocks[n_real + e].h) + 6.0f * k;
			g.nodes[edge->from].extra = rvn_maxf(g.nodes[edge->from].extra, room * 0.5f);
		} else if (edge->length == 0 && edge->from >= 0 && edge->to >= 0) {
			/* a note: beside its state */
			int note = mm->nodes[edge->from].shape == RVN_MM_NOTE ? edge->from : edge->to;
			int host = note == edge->from ? edge->to : edge->from;
			if (g.nodes[note].host < 0 && mm->nodes[host].shape != RVN_MM_NOTE) {
				g.nodes[note].host = host;
				g.nodes[note].side = note == edge->from ? -1 : 1;
			}
		}
	}

	/* 2. cycles broken: a depth-first search, the links back to a node on the path are turned */
	out_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (n_real + 1));
	out_list = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (mm->edge_count + 1));
	g.reversed = (uint8_t*)rvn_calloc(mm->edge_count + 1);
	for (e = 0; e < mm->edge_count; e++) {
		const rvn_mm_edge_t* edge = &mm->edges[e];
		if (edge->from != edge->to && edge->length > 0) out_start[edge->from + 1]++;
	}
	for (i = 0; i < n_real; i++) out_start[i + 1] += out_start[i];
	{
		uint32_t* fill = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (n_real + 1));
		memcpy(fill, out_start, sizeof(uint32_t) * (n_real + 1));
		for (e = 0; e < mm->edge_count; e++) {
			const rvn_mm_edge_t* edge = &mm->edges[e];
			if (edge->from != edge->to && edge->length > 0) out_list[fill[edge->from]++] = e;
		}
		rvn_free(fill);
	}
	state = (int*)rvn_calloc(sizeof(int) * n_real);
	stack = (int*)rvn_alloc(sizeof(int) * (n_real + 1));
	stack_edge = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (n_real + 1));
	for (i = 0; i < n_real; i++) {
		int top = 0;
		if (state[i]) continue;
		stack[0] = (int)i;
		stack_edge[0] = out_start[i];
		state[i] = 1;
		top = 1;
		while (top > 0) {
			int v = stack[top - 1];
			if (stack_edge[top - 1] < out_start[v + 1]) {
				uint32_t edge_index = out_list[stack_edge[top - 1]++];
				int w = mm->edges[edge_index].to;
				if (state[w] == 1) g.reversed[edge_index] = 1;
				else if (state[w] == 0) {
					state[w] = 1;
					stack[top] = w;
					stack_edge[top] = out_start[w];
					top++;
				}
			} else {
				state[v] = 2;
				top--;
			}
		}
	}

	/* 3. layers: longest path from the sources (Kahn's order), the links that close a cycle turned */
	layer = (int*)rvn_calloc(sizeof(int) * n_real);
	topo = (int*)rvn_alloc(sizeof(int) * n_real);
	indegree = (int*)rvn_calloc(sizeof(int) * n_real);
	{
		/* the links as they go down, after turning */
		uint32_t* down_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (n_real + 1));
		uint32_t* down_list = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (mm->edge_count + 1));
		uint32_t* fill = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (n_real + 1));
		uint32_t head = 0, tail = 0;
		for (e = 0; e < mm->edge_count; e++) {
			const rvn_mm_edge_t* edge = &mm->edges[e];
			int up;
			if (edge->from == edge->to || edge->length == 0) continue;
			up = g.reversed[e] ? edge->to : edge->from;
			down_start[up + 1]++;
			indegree[g.reversed[e] ? edge->from : edge->to]++;
		}
		for (i = 0; i < n_real; i++) down_start[i + 1] += down_start[i];
		memcpy(fill, down_start, sizeof(uint32_t) * (n_real + 1));
		for (e = 0; e < mm->edge_count; e++) {
			const rvn_mm_edge_t* edge = &mm->edges[e];
			if (edge->from == edge->to || edge->length == 0) continue;
			down_list[fill[g.reversed[e] ? edge->to : edge->from]++] = e;
		}
		for (i = 0; i < n_real; i++) {
			if (indegree[i] == 0) topo[tail++] = (int)i;
		}
		while (head < tail) {
			int v = topo[head++];
			uint32_t j;
			for (j = down_start[v]; j < down_start[v + 1]; j++) {
				const rvn_mm_edge_t* edge = &mm->edges[down_list[j]];
				int w = g.reversed[down_list[j]] ? edge->from : edge->to;
				int span = (int)edge->length * (any_label ? 2 : 1);
				layer[w] = rvn_maxi(layer[w], layer[v] + span);
				if (--indegree[w] == 0) topo[tail++] = w;
			}
		}
		/* (a cycle left by a bug would leave nodes out of the order: they keep layer 0) */
		/* the sources down next to what they lead to */
		{
			/* which nodes have a link coming in */
			uint8_t* has_incoming = (uint8_t*)rvn_calloc(n_real);
			for (e = 0; e < mm->edge_count; e++) {
				const rvn_mm_edge_t* edge = &mm->edges[e];
				if (edge->from == edge->to || edge->length == 0) continue;
				has_incoming[g.reversed[e] ? edge->from : edge->to] = 1;
			}
			for (i = tail; i-- > 0;) {
				int v = topo[i];
				uint32_t j;
				int best = 1 << 30;
				if (has_incoming[v]) continue;
				for (j = down_start[v]; j < down_start[v + 1]; j++) {
					const rvn_mm_edge_t* edge = &mm->edges[down_list[j]];
					int w = g.reversed[down_list[j]] ? edge->from : edge->to;
					best = rvn_mini(best, layer[w] - (int)edge->length * (any_label ? 2 : 1));
				}
				if (best < (1 << 30) && best > layer[v]) layer[v] = best;
			}
			rvn_free(has_incoming);
		}
		rvn_free(down_start);
		rvn_free(down_list);
		rvn_free(fill);
	}
	/* notes take the layer of their state */
	for (i = 0; i < n_real; i++) {
		if (g.nodes[i].host >= 0) layer[i] = layer[g.nodes[i].host];
	}
	for (i = 0; i < n_real; i++) {
		g.nodes[i].layer = layer[i];
		max_layer = rvn_maxi(max_layer, layer[i]);
	}

	/* 4. the chains of the links: points for each layer they cross, the text in the middle */
	g.chain_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (mm->edge_count + 1));
	g.chain_length = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (mm->edge_count + 1));
	for (e = 0; e < mm->edge_count; e++) {
		const rvn_mm_edge_t* edge = &mm->edges[e];
		int up, down, span, l, prev;
		float weight_base;
		if (edge->from == edge->to || edge->length == 0 || edge->from < 0 || edge->to < 0) continue;
		up = g.reversed[e] ? edge->to : edge->from;
		down = g.reversed[e] ? edge->from : edge->to;
		span = layer[down] - layer[up];
		if (span < 1) continue;
		g.chain_start[e] = g.chain_count;
		RVN_ARRAY_RESERVE(g.chain, g.chain_cap, g.chain_count + (uint32_t)span + 1u);
		g.chain[g.chain_count++] = (uint32_t)up;
		prev = up;
		weight_base = edge->line == RVN_MM_LINE_INVISIBLE ? 0.5f : 1.0f;
		if (dummies + (uint32_t)span > dummy_budget) {
			/* too many points already: this link goes straight, outside of the order */
			g.chain[g.chain_count++] = (uint32_t)down;
			g.chain_length[e] = 2;
			continue;
		}
		for (l = layer[up] + 1; l < layer[down]; l++) {
			int d = rvn_gl_add_node(&g);
			rvn_gl_node_t* dn = &g.nodes[d];
			dn->layer = l;
			dn->cluster = rvn_gl_common_cluster(mm, mm->nodes[up].cluster, mm->nodes[down].cluster);
			if (blocks[n_real + e].lines > 0 && l == layer[up] + span / 2) {
				dn->label = 1;
				dn->cross = (vertical ? blocks[n_real + e].w : blocks[n_real + e].h) + 8.0f * k;
				dn->along = (vertical ? blocks[n_real + e].h : blocks[n_real + e].w) + 4.0f * k;
			}
			rvn_gl_add_edge(&g, prev, d, weight_base * (prev >= (int)n_real ? 8.0f : 2.0f));
			RVN_ARRAY_RESERVE(g.chain, g.chain_cap, g.chain_count + 1);
			g.chain[g.chain_count++] = (uint32_t)d;
			prev = d;
			dummies++;
		}
		rvn_gl_add_edge(&g, prev, down, weight_base * (prev >= (int)n_real ? 2.0f : 1.0f));
		RVN_ARRAY_RESERVE(g.chain, g.chain_cap, g.chain_count + 1);
		g.chain[g.chain_count++] = (uint32_t)down;
		g.chain_length[e] = g.chain_count - g.chain_start[e];
	}

	/* the layers, and the neighbours of each node */
	g.layer_count = max_layer + 1;
	g.layer_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * ((size_t)g.layer_count + 2));
	g.layer_nodes = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (g.count + 1));
	g.up_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (g.count + 1));
	g.down_start = (uint32_t*)rvn_calloc(sizeof(uint32_t) * (g.count + 1));
	g.up_list = (int*)rvn_alloc(sizeof(int) * (g.edge_count + 1));
	g.down_list = (int*)rvn_alloc(sizeof(int) * (g.edge_count + 1));
	g.up_weight = (float*)rvn_alloc(sizeof(float) * (g.edge_count + 1));
	g.down_weight = (float*)rvn_alloc(sizeof(float) * (g.edge_count + 1));
	g.scratch = (int*)rvn_alloc(sizeof(int) * (g.count + 1));
	for (i = 0; i < g.edge_count; i++) {
		g.up_start[g.edges[i].down + 1]++;
		g.down_start[g.edges[i].up + 1]++;
	}
	for (i = 0; i < g.count; i++) {
		g.up_start[i + 1] += g.up_start[i];
		g.down_start[i + 1] += g.down_start[i];
	}
	{
		uint32_t* up_fill = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (g.count + 1));
		uint32_t* down_fill = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (g.count + 1));
		memcpy(up_fill, g.up_start, sizeof(uint32_t) * (g.count + 1));
		memcpy(down_fill, g.down_start, sizeof(uint32_t) * (g.count + 1));
		for (i = 0; i < g.edge_count; i++) {
			const rvn_gl_edge_t* edge = &g.edges[i];
			g.up_list[up_fill[edge->down]] = edge->up;
			g.up_weight[up_fill[edge->down]++] = edge->weight;
			g.down_list[down_fill[edge->up]] = edge->down;
			g.down_weight[down_fill[edge->up]++] = edge->weight;
		}
		rvn_free(up_fill);
		rvn_free(down_fill);
	}

	/* 5. first order: depth first from the sources, in the order of the text */
	{
		uint32_t* count = (uint32_t*)rvn_calloc(sizeof(uint32_t) * ((size_t)g.layer_count + 1));
		uint8_t* seen = (uint8_t*)rvn_calloc(g.count + 1);
		int* dfs = (int*)rvn_alloc(sizeof(int) * (g.count + 1));
		uint32_t* dfs_edge = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (g.count + 1));
		uint32_t* fill = (uint32_t*)rvn_alloc(sizeof(uint32_t) * ((size_t)g.layer_count + 1));
		int pass;
		for (i = 0; i < g.count; i++) count[g.nodes[i].layer + 1]++;
		for (i = 0; i < (uint32_t)g.layer_count; i++) count[i + 1] += count[i];
		memcpy(g.layer_start, count, sizeof(uint32_t) * ((size_t)g.layer_count + 1));
		g.layer_start[g.layer_count + 1] = g.layer_start[g.layer_count];
		memcpy(fill, count, sizeof(uint32_t) * ((size_t)g.layer_count + 1));
		/* the sources first, then whatever is left (nodes inside cycles) */
		for (pass = 0; pass < 2; pass++) {
			for (i = 0; i < g.count; i++) {
				int top;
				if (seen[i] || g.nodes[i].host >= 0) continue;
				if (pass == 0 && g.up_start[i + 1] > g.up_start[i]) continue;
				dfs[0] = (int)i;
				dfs_edge[0] = g.down_start[i];
				top = 1;
				seen[i] = 1;
				g.layer_nodes[fill[g.nodes[i].layer]++] = i;
				while (top > 0) {
					int v = dfs[top - 1];
					if (dfs_edge[top - 1] < g.down_start[v + 1]) {
						int w = g.down_list[dfs_edge[top - 1]++];
						if (!seen[w] && g.nodes[w].host < 0) {
							seen[w] = 1;
							g.layer_nodes[fill[g.nodes[w].layer]++] = (uint32_t)w;
							dfs[top] = w;
							dfs_edge[top] = g.down_start[w];
							top++;
						}
					} else {
						top--;
					}
				}
			}
		}
		for (i = 0; i < g.count; i++) {
			if (!seen[i]) g.layer_nodes[fill[g.nodes[i].layer]++] = i;
		}
		for (i = 0; i < (uint32_t)g.layer_count; i++) rvn_gl_number(&g, (int)i);
		rvn_free(count);
		rvn_free(seen);
		rvn_free(dfs);
		rvn_free(dfs_edge);
		rvn_free(fill);
	}

	/* 6. fewer crossings: sweeps down and up, the best order kept */
	{
		int* tree = (int*)rvn_alloc(sizeof(int) * (g.count + 2));
		int* pairs = (int*)rvn_alloc(sizeof(int) * (g.edge_count + 1));
		uint32_t* best = (uint32_t*)rvn_alloc(sizeof(uint32_t) * (g.count + 1));
		long best_crossings, crossings;
		int sweep, sweeps = g.count > 20000u ? 4 : (g.count > 3000u ? 8 : 24), stale = 0, l;
		/* (the clusters are sorted as a whole from the start) */
		for (l = 0; l < g.layer_count; l++) {
			uint32_t j;
			for (j = g.layer_start[l]; j < g.layer_start[l + 1]; j++) g.nodes[g.layer_nodes[j]].bary = (float)g.nodes[g.layer_nodes[j]].order;
			rvn_gl_sweep_layer(&g, l, 1);
		}
		best_crossings = rvn_gl_all_crossings(&g, tree, pairs);
		memcpy(best, g.layer_nodes, sizeof(uint32_t) * g.count);
		for (sweep = 0; sweep < sweeps && best_crossings > 0; sweep++) {
			if (sweep % 2 == 0) {
				for (l = 1; l < g.layer_count; l++) rvn_gl_sweep_layer(&g, l, 1);
			} else {
				for (l = g.layer_count - 2; l >= 0; l--) rvn_gl_sweep_layer(&g, l, 0);
			}
			crossings = rvn_gl_all_crossings(&g, tree, pairs);
			if (crossings < best_crossings) {
				best_crossings = crossings;
				memcpy(best, g.layer_nodes, sizeof(uint32_t) * g.count);
				stale = 0;
			} else if (++stale >= 4) {
				break;
			}
		}
		memcpy(g.layer_nodes, best, sizeof(uint32_t) * g.count);
		for (l = 0; l < g.layer_count; l++) rvn_gl_number(&g, l);
		rvn_free(tree);
		rvn_free(pairs);
		rvn_free(best);
	}

	/* 7. places across: packed, then pulled toward the neighbours */
	{
		uint32_t widest = 1;
		float* want;
		float* weight;
		float* gap;
		float* out;
		float* bs;
		float* bw;
		uint32_t* be;
		int l, pass, passes = g.count > 20000u ? 2 : 8;
		for (l = 0; l < g.layer_count; l++) widest = rvn_maxu(widest, g.layer_start[l + 1] - g.layer_start[l]);
		want = (float*)rvn_alloc(sizeof(float) * widest);
		weight = (float*)rvn_alloc(sizeof(float) * widest);
		gap = (float*)rvn_alloc(sizeof(float) * widest);
		out = (float*)rvn_alloc(sizeof(float) * widest);
		bs = (float*)rvn_alloc(sizeof(float) * widest);
		bw = (float*)rvn_alloc(sizeof(float) * widest);
		be = (uint32_t*)rvn_alloc(sizeof(uint32_t) * widest);
		for (l = 0; l < g.layer_count; l++) {
			uint32_t j;
			float x = 0.0f;
			for (j = g.layer_start[l]; j < g.layer_start[l + 1]; j++) {
				if (j > g.layer_start[l]) x += rvn_gl_gap(&g, (int)g.layer_nodes[j - 1], (int)g.layer_nodes[j]);
				g.nodes[g.layer_nodes[j]].pos = x;
			}
			/* centered on 0 */
			for (j = g.layer_start[l]; j < g.layer_start[l + 1]; j++) g.nodes[g.layer_nodes[j]].pos -= x * 0.5f;
		}
		for (pass = 0; pass < passes; pass++) {
			for (l = 1; l < g.layer_count; l++) rvn_gl_place_layer(&g, l, 1, want, weight, gap, out, bs, bw, be);
			for (l = g.layer_count - 2; l >= 0; l--) rvn_gl_place_layer(&g, l, -1, want, weight, gap, out, bs, bw, be);
		}
		for (l = 0; l < g.layer_count; l++) rvn_gl_place_layer(&g, l, 0, want, weight, gap, out, bs, bw, be);
		rvn_free(want);
		rvn_free(weight);
		rvn_free(gap);
		rvn_free(out);
		rvn_free(bs);
		rvn_free(bw);
		rvn_free(be);
	}
	boxes = (rvn_gl_box_t*)rvn_calloc(sizeof(rvn_gl_box_t) * (mm->cluster_count + 1));
	if (mm->cluster_count) rvn_gl_clear_clusters(&g, boxes);

	/* 8. places along: layers as thick as their thickest node, gaps for the titles of the clusters */
	layer_y = (float*)rvn_calloc(sizeof(float) * ((size_t)g.layer_count + 1));
	layer_thick = (float*)rvn_calloc(sizeof(float) * ((size_t)g.layer_count + 1));
	{
		float* above = (float*)rvn_calloc(sizeof(float) * ((size_t)g.layer_count + 1));
		float* below = (float*)rvn_calloc(sizeof(float) * ((size_t)g.layer_count + 1));
		float y = 0.0f;
		int l;
		for (i = 0; i < g.count; i++) layer_thick[g.nodes[i].layer] = rvn_maxf(layer_thick[g.nodes[i].layer], g.nodes[i].along);
		if (mm->cluster_count) {
			rvn_gl_cluster_boxes(&g, boxes);
			for (i = 0; i < mm->cluster_count; i++) {
				if (!boxes[i].used) continue;
				above[boxes[i].l0] += g.cluster_pad + (vertical ? g.title_h : 0.0f);
				below[boxes[i].l1] += g.cluster_pad;
			}
		}
		for (l = 0; l < g.layer_count; l++) {
			if (l > 0) y += g.rank_gap + below[l - 1] + above[l];
			else y += above[0];
			layer_y[l] = y;
			y += layer_thick[l];
		}
		total_h = y + below[g.layer_count - 1];
		rvn_free(above);
		rvn_free(below);
	}

	/* 9. the places of the model, turned to the direction; the bounds */
	min_x = 1e30f;
	max_x = -1e30f;
	for (i = 0; i < g.count; i++) {
		const rvn_gl_node_t* n = &g.nodes[i];
		min_x = rvn_minf(min_x, n->pos - n->cross * 0.5f - n->extra);
		max_x = rvn_maxf(max_x, n->pos + n->cross * 0.5f + n->extra);
	}
	if (mm->cluster_count) {
		for (i = 0; i < mm->cluster_count; i++) {
			if (!boxes[i].used) continue;
			min_x = rvn_minf(min_x, boxes[i].x0);
			max_x = rvn_maxf(max_x, boxes[i].x1);
		}
	}
	total_w = max_x - min_x;
	{
		float margin = 8.0f * k;
		/* (x across, y along) to the diagram */
#define RVN_GL_X(c, a) (mm->direction == 'T' || mm->direction == 'B' ? (c) - min_x + margin : (mm->direction == 'L' ? (a) + margin : total_h - (a) + margin))
#define RVN_GL_Y(c, a) (mm->direction == 'T' ? (a) + margin : (mm->direction == 'B' ? total_h - (a) + margin : (c) - min_x + margin))
		cbox = (float*)rvn_calloc(sizeof(float) * 4u * (mm->cluster_count + 1));
		for (i = 0; i < n_real; i++) {
			const rvn_gl_node_t* n = &g.nodes[i];
			float along = layer_y[n->layer] + layer_thick[n->layer] * 0.5f;
			mm->nodes[i].x = RVN_GL_X(n->pos, along);
			mm->nodes[i].y = RVN_GL_Y(n->pos, along);
			mm->nodes[i].layer = n->layer;
			mm->nodes[i].order = n->order;
		}
		mm->width = (vertical ? total_w : total_h) + margin * 2.0f;
		mm->height = (vertical ? total_h : total_w) + margin * 2.0f;

		/* the boxes of the clusters, from the innermost: their nodes, the clusters inside, a title on top */
		if (mm->cluster_count) {
			int* order = (int*)rvn_alloc(sizeof(int) * mm->cluster_count);
			uint32_t a, b;
			for (a = 0; a < mm->cluster_count; a++) {
				cbox[a * 4] = 1e30f;
				cbox[a * 4 + 1] = 1e30f;
				cbox[a * 4 + 2] = -1e30f;
				cbox[a * 4 + 3] = -1e30f;
				order[a] = (int)a;
			}
			/* deepest first */
			for (a = 1; a < mm->cluster_count; a++) {
				int v = order[a];
				b = a;
				while (b > 0 && g.cluster_depth[order[b - 1]] < g.cluster_depth[v]) {
					order[b] = order[b - 1];
					b--;
				}
				order[b] = v;
			}
			for (i = 0; i < g.count; i++) {
				const rvn_gl_node_t* n = &g.nodes[i];
				float along = layer_y[n->layer] + layer_thick[n->layer] * 0.5f;
				float cx = RVN_GL_X(n->pos, along), cy = RVN_GL_Y(n->pos, along);
				float hw = (vertical ? n->cross : n->along) * 0.5f + (vertical ? n->extra : 0.0f);
				float hh = (vertical ? n->along : n->cross) * 0.5f + (vertical ? 0.0f : n->extra);
				int c = n->cluster;
				if (c < 0) continue;
				if (n->real < 0 && !n->label) {
					/* a point of a link counts across only */
					hw = vertical ? hw : 0.0f;
					hh = vertical ? 0.0f : hh;
				}
				cbox[c * 4] = rvn_minf(cbox[c * 4], cx - hw);
				cbox[c * 4 + 1] = rvn_minf(cbox[c * 4 + 1], cy - hh);
				cbox[c * 4 + 2] = rvn_maxf(cbox[c * 4 + 2], cx + hw);
				cbox[c * 4 + 3] = rvn_maxf(cbox[c * 4 + 3], cy + hh);
			}
			for (a = 0; a < mm->cluster_count; a++) {
				int c = order[a];
				int parent = mm->clusters[c].parent;
				rvn_mm_block_t title;
				rvn_text_t scratch = { NULL, 0, 0 };
				float* box = &cbox[c * 4];
				if (box[0] > box[2]) continue;
				box[0] -= g.cluster_pad;
				box[1] -= g.cluster_pad;
				box[2] += g.cluster_pad;
				box[3] += g.cluster_pad;
				title = rvn_mm_text_block(m, mm->clusters[c].title, 0.0f, R_FALSE, 1.0f, &scratch);
				rvn_free(scratch.data);
				if (title.lines > 0 && mm->clusters[c].title[0]) {
					float need = title.w + g.cluster_pad * 2.0f - (box[2] - box[0]);
					if (vertical) box[1] -= rvn_maxf(title.h, m->line_height) + 6.0f * k - g.cluster_pad * 0.5f;
					else box[1] -= title.h + 4.0f * k;
					if (need > 0.0f) {
						box[0] -= need * 0.5f;
						box[2] += need * 0.5f;
					}
				}
				if (parent >= 0) {
					cbox[parent * 4] = rvn_minf(cbox[parent * 4], box[0]);
					cbox[parent * 4 + 1] = rvn_minf(cbox[parent * 4 + 1], box[1]);
					cbox[parent * 4 + 2] = rvn_maxf(cbox[parent * 4 + 2], box[2]);
					cbox[parent * 4 + 3] = rvn_maxf(cbox[parent * 4 + 3], box[3]);
				}
			}
			/* the scene: outer clusters first */
			for (a = mm->cluster_count; a-- > 0;) {
				int c = order[a];
				float* box = &cbox[c * 4];
				rvn_mm_item_t* item;
				rvn_mm_cluster_t* cl = &mm->clusters[c];
				if (box[0] > box[2]) continue;
				cl->x = box[0];
				cl->y = box[1];
				cl->w = box[2] - box[0];
				cl->h = box[3] - box[1];
				item = rvn_mm_add_shape(mm, RVN_MM_CLUSTER, cl->x, cl->y, cl->w, cl->h, RVN_MM_C_CLUSTER, RVN_MM_C_CLUSTER_BORDER);
				if (mm->kind == R_MERMAID_STATE) {
					item->shape = RVN_MM_ROUND;
					item->fill = cl->is_region ? RVN_MM_C_NONE : RVN_MM_C_BACKGROUND;
					item->stroke = cl->is_region ? RVN_MM_C_CLUSTER_BORDER : RVN_MM_C_NODE_BORDER;
					if (cl->is_region) item->line = RVN_MM_LINE_DOTTED;
				}
				rvn_mm_apply_style(item, &cl->style);
				if (cl->title && cl->title[0]) {
					rvn_text_t t = { NULL, 0, 0 };
					rvn_mm_block_t title = rvn_mm_text_block(m, cl->title, 0.0f, R_FALSE, 1.0f, &t);
					rvn_mm_item_t* text = rvn_mm_add_text(mm, t.data, cl->x, cl->y + 4.0f * k, cl->w, title.h, 0.5f, RVN_MM_C_TEXT);
					if (rvn_color_a(cl->style.color)) {
						text->text = RVN_MM_C_EXPLICIT;
						text->text_color = cl->style.color;
					}
					rvn_free(t.data);
				}
				/* the bounds grow with the boxes */
				if (cl->x < 0.0f || cl->y < 0.0f || cl->x + cl->w > mm->width || cl->y + cl->h > mm->height) {
					mm->width = rvn_maxf(mm->width, cl->x + cl->w + margin);
					mm->height = rvn_maxf(mm->height, cl->y + cl->h + margin);
				}
			}
			rvn_free(order);
		}

		/* 10. the links: curves through their points, leaving and reaching along the flow */
		for (e = 0; e < mm->edge_count; e++) {
			rvn_mm_edge_t* edge = &mm->edges[e];
			rvn_mm_item_t* item;
			uint32_t start = mm->point_count;
			edge->first_point = start;
			edge->point_count = 0;
			if (edge->from < 0 || edge->to < 0) continue;
			if (edge->from == edge->to) {
				/* a loop on the side of the node (the right, going down) */
				const rvn_gl_node_t* n = &g.nodes[edge->from];
				float along = layer_y[n->layer] + layer_thick[n->layer] * 0.5f;
				float side = n->pos + n->cross * 0.5f;
				float reach = side + 26.0f * k;
				float a0 = along - n->along * 0.25f, a1 = along + n->along * 0.25f;
				float c0 = RVN_GL_X(side, a0), d0 = RVN_GL_Y(side, a0);
				rvn_mm_add_point(mm, c0, d0);
				rvn_mm_add_cubic(mm, c0, d0, RVN_GL_X(reach, a0 - n->along * 0.35f), RVN_GL_Y(reach, a0 - n->along * 0.35f),
					RVN_GL_X(reach, a1 + n->along * 0.35f), RVN_GL_Y(reach, a1 + n->along * 0.35f), RVN_GL_X(side, a1), RVN_GL_Y(side, a1));
				edge->label_x = RVN_GL_X(reach + (vertical ? blocks[n_real + e].w * 0.5f : blocks[n_real + e].h * 0.5f) + 2.0f * k, along);
				edge->label_y = RVN_GL_Y(reach + (vertical ? blocks[n_real + e].w * 0.5f : blocks[n_real + e].h * 0.5f) + 2.0f * k, along);
			} else if (edge->length == 0) {
				/* a note and its state: a straight line between their sides */
				const rvn_gl_node_t* a = &g.nodes[edge->from];
				const rvn_gl_node_t* b = &g.nodes[edge->to];
				float along_a = layer_y[a->layer] + layer_thick[a->layer] * 0.5f;
				float along_b = layer_y[b->layer] + layer_thick[b->layer] * 0.5f;
				float sa = a->pos < b->pos ? 1.0f : -1.0f;
				rvn_mm_add_point(mm, RVN_GL_X(a->pos + sa * a->cross * 0.5f, along_a), RVN_GL_Y(a->pos + sa * a->cross * 0.5f, along_a));
				rvn_mm_add_point(mm, RVN_GL_X(b->pos - sa * b->cross * 0.5f, along_b), RVN_GL_Y(b->pos - sa * b->cross * 0.5f, along_b));
			} else if (g.chain_length[e] >= 2) {
				uint32_t c, count = g.chain_length[e];
				const uint32_t* chain = &g.chain[g.chain_start[e]];
				float px = 0.0f, pa = 0.0f;
				int label_set = 0;
				for (c = 0; c < count; c++) {
					const rvn_gl_node_t* n = &g.nodes[chain[c]];
					float top = layer_y[n->layer], bottom = layer_y[n->layer] + layer_thick[n->layer];
					float center = (top + bottom) * 0.5f;
					float in_a, out_a;
					if (c == 0) {
						in_a = out_a = center + rvn_gl_port(n, 1);
					} else if (c + 1 == count) {
						in_a = out_a = center + rvn_gl_port(n, 0);
					} else {
						/* a point of the link: straight through its layer */
						in_a = top;
						out_a = bottom;
					}
					if (c == 0) {
						rvn_mm_add_point(mm, RVN_GL_X(n->pos, out_a), RVN_GL_Y(n->pos, out_a));
					} else {
						float mid = (pa + in_a) * 0.5f;
						rvn_mm_add_cubic(mm, RVN_GL_X(px, pa), RVN_GL_Y(px, pa), RVN_GL_X(px, mid), RVN_GL_Y(px, mid), RVN_GL_X(n->pos, mid), RVN_GL_Y(n->pos, mid),
							RVN_GL_X(n->pos, in_a), RVN_GL_Y(n->pos, in_a));
						if (out_a > in_a) rvn_mm_add_point(mm, RVN_GL_X(n->pos, out_a), RVN_GL_Y(n->pos, out_a));
					}
					if (n->label && !label_set) {
						edge->label_x = RVN_GL_X(n->pos, center);
						edge->label_y = RVN_GL_Y(n->pos, center);
						label_set = 1;
					}
					px = n->pos;
					pa = out_a;
				}
				if (!label_set) {
					/* in the middle of the path */
					uint32_t mid = start + (mm->point_count - start) / 2u;
					edge->label_x = mm->points[mid * 2u];
					edge->label_y = mm->points[mid * 2u + 1u];
				}
				if (g.reversed[e]) {
					/* drawn from its first node to its second */
					uint32_t a = start, b = mm->point_count - 1u;
					while (a < b) {
						float tx = mm->points[a * 2u], ty = mm->points[a * 2u + 1u];
						mm->points[a * 2u] = mm->points[b * 2u];
						mm->points[a * 2u + 1u] = mm->points[b * 2u + 1u];
						mm->points[b * 2u] = tx;
						mm->points[b * 2u + 1u] = ty;
						a++;
						b--;
					}
				}
			} else {
				continue;
			}
			edge->point_count = mm->point_count - start;
			if (edge->line == RVN_MM_LINE_INVISIBLE || edge->point_count < 2) continue;
			item = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
			item->first_point = start;
			item->point_count = edge->point_count;
			item->line = edge->line == RVN_MM_LINE_THICK ? RVN_MM_LINE_SOLID : edge->line;
			item->stroke_width = (edge->line == RVN_MM_LINE_THICK ? 3.0f : 1.4f) * rvn_maxf(k, 0.5f);
			item->stroke = RVN_MM_C_LINE;
			item->head_start = edge->head_start;
			item->head_end = edge->head_end;
			if (rvn_color_a(edge->style.stroke)) {
				item->stroke = RVN_MM_C_EXPLICIT;
				item->stroke_color = edge->style.stroke;
			}
			if (edge->style.stroke_width > 0.0f) item->stroke_width = edge->style.stroke_width * rvn_maxf(k, 0.5f);
			if (edge->style.dashed) item->line = RVN_MM_LINE_DOTTED;
		}
		/* the texts of the links, over the lines */
		for (e = 0; e < mm->edge_count; e++) {
			rvn_mm_edge_t* edge = &mm->edges[e];
			const rvn_mm_block_t* block = &blocks[n_real + e];
			rvn_mm_item_t* item;
			if (!edge->label || !edge->label[0] || block->lines == 0 || edge->point_count < 2 || edge->line == RVN_MM_LINE_INVISIBLE) continue;
			item = rvn_mm_add_shape(mm, RVN_MM_RECT, edge->label_x - block->w * 0.5f - 4.0f * k, edge->label_y - block->h * 0.5f - 2.0f * k,
				block->w + 8.0f * k, block->h + 4.0f * k, RVN_MM_C_LABEL, RVN_MM_C_NONE);
			item->stroke_width = 0.0f;
			if (rvn_color_a(edge->style.color)) {
				item->text = RVN_MM_C_EXPLICIT;
				item->text_color = edge->style.color;
			}
			rvn_mm_item_set_text(mm, item, wrapped[n_real + e].data, -1);
		}
		/* optional endpoint cardinality labels (classDiagram) */
		for (e = 0; e < mm->edge_count; e++) {
			rvn_mm_edge_t* edge = &mm->edges[e];
			int end_i;
			if (edge->point_count < 2 || edge->line == RVN_MM_LINE_INVISIBLE) continue;
			for (end_i = 0; end_i < 2; end_i++) {
				const char* card = end_i == 0 ? edge->label_start : edge->label_end;
				const float* a;
				const float* b;
				float dx, dy, len, lw, lh, px, py;
				rvn_mm_item_t* t;
				if (!card || !card[0]) continue;
				a = &mm->points[(edge->first_point + (end_i == 0 ? 0u : edge->point_count - 1u)) * 2u];
				b = &mm->points[(edge->first_point + (end_i == 0 ? 1u : edge->point_count - 2u)) * 2u];
				dx = b[0] - a[0];
				dy = b[1] - a[1];
				len = sqrtf(dx * dx + dy * dy);
				if (len < 0.001f) { dx = 0.0f; dy = 1.0f; } else { dx /= len; dy /= len; }
				lw = rvn_mm_width(m, card, (int)strlen(card), R_FALSE) * 0.85f + 6.0f * k;
				lh = m->line_height * 0.85f;
				px = a[0] + dx * 18.0f * k - dy * 12.0f * k;
				py = a[1] + dy * 18.0f * k + dx * 12.0f * k;
				t = rvn_mm_add_text(mm, card, px - lw * 0.5f, py - lh * 0.5f, lw, lh, 0.5f, RVN_MM_C_TEXT);
				t->text_scale = 0.85f;
			}
		}

		/* 11. the nodes, over everything */
		for (i = 0; i < n_real; i++) {
			rvn_mm_node_t* node = &mm->nodes[i];
			if (mm->kind == R_MERMAID_CLASS && node->shape != RVN_MM_NOTE) {
				float x0 = node->x - node->w * 0.5f, y0 = node->y - node->h * 0.5f;
				float bw, bh, hdr_h, fld_h, mth_h, cy;
				float px = 14.0f * k, py = 7.0f * k;
				rvn_text_t tmp = { NULL, 0, 0 };
				rvn_mm_item_t* box = rvn_mm_add_shape(mm, RVN_MM_RECT, x0, y0, node->w, node->h, RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
				rvn_mm_apply_style(box, &node->style);
				rvn_mm_class_measure(node, m, k, &bw, &bh, &hdr_h, &fld_h, &mth_h);
				cy = y0 + py;
				if (node->stereotype && node->stereotype[0]) {
					rvn_mm_block_t st = rvn_mm_text_block(m, node->stereotype, 260.0f * k, R_FALSE, 0.85f, &tmp);
					rvn_mm_item_t* t = rvn_mm_add_text(mm, tmp.data, x0 + px, cy, node->w - px * 2.0f, st.h, 0.5f, RVN_MM_C_TEXT);
					t->text_scale = 0.85f;
					if (rvn_color_a(node->style.color)) { t->text = RVN_MM_C_EXPLICIT; t->text_color = node->style.color; }
					cy += st.h + 2.0f * k;
				}
				{
					rvn_mm_block_t tt = rvn_mm_text_block(m, node->label, 260.0f * k, R_TRUE, 1.0f, &tmp);
					rvn_mm_item_t* t = rvn_mm_add_text(mm, tmp.data, x0 + px, cy, node->w - px * 2.0f, tt.h, 0.5f, RVN_MM_C_TEXT);
					t->bold = 1;
					if (rvn_color_a(node->style.color)) { t->text = RVN_MM_C_EXPLICIT; t->text_color = node->style.color; }
				}
				cy = y0 + hdr_h;
				if (fld_h > 0.0f) {
					rvn_mm_block_t fb = rvn_mm_text_block(m, node->fields, 300.0f * k, R_FALSE, 0.90f, &tmp);
					rvn_mm_item_t* div = rvn_mm_add_line(mm, x0, cy, x0 + node->w, cy, RVN_MM_LINE_SOLID, box->stroke);
					rvn_mm_item_t* t = rvn_mm_add_text(mm, tmp.data, x0 + px, cy + py * 0.8f, node->w - px * 2.0f, fb.h, 0.0f, RVN_MM_C_TEXT);
					div->stroke_color = box->stroke_color;
					div->stroke_width = 1.0f * k;
					t->text_scale = 0.90f;
					if (rvn_color_a(node->style.color)) { t->text = RVN_MM_C_EXPLICIT; t->text_color = node->style.color; }
					cy += fld_h;
				}
				if (mth_h > 0.0f) {
					rvn_mm_block_t mb = rvn_mm_text_block(m, node->methods, 300.0f * k, R_FALSE, 0.90f, &tmp);
					rvn_mm_item_t* div = rvn_mm_add_line(mm, x0, cy, x0 + node->w, cy, RVN_MM_LINE_SOLID, box->stroke);
					rvn_mm_item_t* t = rvn_mm_add_text(mm, tmp.data, x0 + px, cy + py * 0.8f, node->w - px * 2.0f, mb.h, 0.0f, RVN_MM_C_TEXT);
					div->stroke_color = box->stroke_color;
					div->stroke_width = 1.0f * k;
					t->text_scale = 0.90f;
					if (rvn_color_a(node->style.color)) { t->text = RVN_MM_C_EXPLICIT; t->text_color = node->style.color; }
				}
				rvn_free(tmp.data);
				continue;
			}
			if (mm->kind == R_MERMAID_ER && node->shape != RVN_MM_NOTE) {
				float x0 = node->x - node->w * 0.5f, y0 = node->y - node->h * 0.5f;
				float bw, bh, hdr_h, cols[4];
				float px = 12.0f * k, col_gap = 12.0f * k;
				float row_h = m->line_height * 0.92f + 6.0f * k;
				int rows = 0;
				rvn_text_t tmp = { NULL, 0, 0 };
				rvn_mm_item_t* box;
				rvn_mm_item_t* hdr_bg;
				rvn_mm_item_t* t;
				rvn_mm_block_t tt;
				rvn_mm_er_measure(node, m, k, &bw, &bh, &hdr_h, cols, &rows);
				box = rvn_mm_add_shape(mm, RVN_MM_RECT, x0, y0, node->w, node->h, RVN_MM_C_BACKGROUND, RVN_MM_C_NODE_BORDER);
				rvn_mm_apply_style(box, &node->style);
				hdr_bg = rvn_mm_add_shape(mm, RVN_MM_RECT, x0, y0, node->w, hdr_h, RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
				rvn_mm_apply_style(hdr_bg, &node->style);
				tt = rvn_mm_text_block(m, node->label, 260.0f * k, R_TRUE, 1.0f, &tmp);
				t = rvn_mm_add_text(mm, tmp.data, x0 + px, y0 + (hdr_h - tt.h) * 0.5f, node->w - px * 2.0f, tt.h, 0.5f, RVN_MM_C_TEXT);
				t->bold = 1;
				if (rvn_color_a(node->style.color)) { t->text = RVN_MM_C_EXPLICIT; t->text_color = node->style.color; }
				if (rows > 0 && node->fields) {
					const char* p = node->fields;
					const char* end = p + strlen(p);
					float ry = y0 + hdr_h + 2.0f * k;
					int r_idx = 0;
					while (p < end) {
						const char* nl = memchr(p, '\n', (size_t)(end - p));
						const char* line_end = nl ? nl : end;
						const char* seg = p;
						float cx = x0 + px;
						int c;
						if (r_idx > 0) {
							rvn_mm_item_t* sep = rvn_mm_add_line(mm, x0 + 1.0f, ry, x0 + node->w - 1.0f, ry, RVN_MM_LINE_SOLID, RVN_MM_C_CLUSTER_BORDER);
							sep->stroke_width = 0.7f * k;
						}
						for (c = 0; c < 4 && seg <= line_end; c++) {
							const char* tab = c < 3 ? memchr(seg, '\t', (size_t)(line_end - seg)) : NULL;
							const char* seg_end = tab ? tab : line_end;
							if (cols[c] > 0.0f) {
								if (seg_end > seg) {
									char* cell = rvn_strndup(seg, (size_t)(seg_end - seg));
									rvn_mm_item_t* ct = rvn_mm_add_text(mm, cell, cx, ry + (row_h - m->line_height * 0.88f) * 0.5f,
										cols[c] + 4.0f * k, m->line_height * 0.88f, 0.0f, c == 2 ? RVN_MM_C_ACCENT : RVN_MM_C_TEXT);
									ct->text_scale = 0.88f;
									if (c == 2) ct->bold = 1;
									rvn_free(cell);
								}
								cx += cols[c] + col_gap;
							}
							if (!tab) break;
							seg = tab + 1;
						}
						ry += row_h;
						r_idx++;
						if (!nl) break;
						p = nl + 1;
					}
				}
				rvn_free(tmp.data);
				continue;
			}
			{
				rvn_mm_item_t* item = rvn_mm_add_shape(mm, node->shape, node->x - node->w * 0.5f, node->y - node->h * 0.5f, node->w, node->h,
					RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
				if (node->shape == RVN_MM_NOTE) {
					item->fill = RVN_MM_C_NOTE;
					item->stroke = RVN_MM_C_NOTE_BORDER;
					item->text = RVN_MM_C_NOTE_TEXT;
				} else if (node->shape == RVN_MM_START || node->shape == RVN_MM_BAR) {
					item->fill = RVN_MM_C_LINE;
					item->stroke = RVN_MM_C_NONE;
				} else if (node->shape == RVN_MM_END) {
					item->fill = RVN_MM_C_BACKGROUND;
					item->stroke = RVN_MM_C_LINE;
				}
				rvn_mm_apply_style(item, &node->style);
				if (wrapped[i].data && wrapped[i].data[0]) rvn_mm_item_set_text(mm, item, wrapped[i].data, -1);
			}
		}
#undef RVN_GL_X
#undef RVN_GL_Y
	}

	for (i = 0; i < n_real + mm->edge_count; i++) rvn_free(wrapped[i].data);
	rvn_free(wrapped);
	rvn_free(blocks);
	rvn_free(out_start);
	rvn_free(out_list);
	rvn_free(state);
	rvn_free(stack);
	rvn_free(stack_edge);
	rvn_free(layer);
	rvn_free(topo);
	rvn_free(indegree);
	rvn_free(layer_y);
	rvn_free(layer_thick);
	rvn_free(boxes);
	rvn_free(cbox);
	rvn_free(g.nodes);
	rvn_free(g.edges);
	rvn_free(g.chain_start);
	rvn_free(g.chain_length);
	rvn_free(g.chain);
	rvn_free(g.reversed);
	rvn_free(g.layer_start);
	rvn_free(g.layer_nodes);
	rvn_free(g.up_start);
	rvn_free(g.down_start);
	rvn_free(g.up_list);
	rvn_free(g.down_list);
	rvn_free(g.up_weight);
	rvn_free(g.down_weight);
	rvn_free(g.scratch);
	rvn_free(g.cluster_depth);
	rvn_free(g.cluster_chain);
	rvn_free(g.cluster_sum);
	rvn_free(g.cluster_hits);
}

/* ---------------------------------------------------------------------------
 *  The scene moved and measured
 * ------------------------------------------------------------------------- */

/* Moves every item by (dx, dy). */
static void rvn_mm_translate(rvn_mm_t* mm, uint32_t first_item, uint32_t first_point, float dx, float dy) {
	uint32_t i;
	for (i = first_item; i < mm->item_count; i++) {
		mm->items[i].x += dx;
		mm->items[i].y += dy;
	}
	for (i = first_point; i < mm->point_count; i++) {
		mm->points[i * 2u] += dx;
		mm->points[i * 2u + 1u] += dy;
	}
}

/* The bounds of the items: x0, y0, x1, y1. */
static void rvn_mm_bounds(const rvn_mm_t* mm, float* b) {
	uint32_t i;
	b[0] = b[1] = 1e30f;
	b[2] = b[3] = -1e30f;
	for (i = 0; i < mm->item_count; i++) {
		const rvn_mm_item_t* item = &mm->items[i];
		if (item->kind == RVN_MM_ITEM_PATH) {
			uint32_t p;
			for (p = 0; p < item->point_count; p++) {
				const float* pt = &mm->points[(item->first_point + p) * 2u];
				b[0] = rvn_minf(b[0], pt[0] - 6.0f);
				b[1] = rvn_minf(b[1], pt[1] - 6.0f);
				b[2] = rvn_maxf(b[2], pt[0] + 6.0f);
				b[3] = rvn_maxf(b[3], pt[1] + 6.0f);
			}
		} else if (item->kind == RVN_MM_ITEM_WEDGE) {
			b[0] = rvn_minf(b[0], item->x - item->w);
			b[1] = rvn_minf(b[1], item->y - item->w);
			b[2] = rvn_maxf(b[2], item->x + item->w);
			b[3] = rvn_maxf(b[3], item->y + item->w);
		} else {
			b[0] = rvn_minf(b[0], item->x);
			b[1] = rvn_minf(b[1], item->y);
			b[2] = rvn_maxf(b[2], item->x + item->w);
			b[3] = rvn_maxf(b[3], item->y + item->h);
		}
	}
	if (b[0] > b[2]) b[0] = b[1] = b[2] = b[3] = 0.0f;
}

/* Puts the scene at a margin from the corner and takes its size. */
static void rvn_mm_fit(rvn_mm_t* mm, float margin) {
	float b[4];
	rvn_mm_bounds(mm, b);
	rvn_mm_translate(mm, 0, 0, margin - b[0], margin - b[1]);
	mm->width = b[2] - b[0] + margin * 2.0f;
	mm->height = b[3] - b[1] + margin * 2.0f;
}

/* Moves the items from `from` on so that they come first (drawn under the others). */
static void rvn_mm_move_under(rvn_mm_t* mm, uint32_t at, uint32_t from) {
	uint32_t count = mm->item_count - from;
	rvn_mm_item_t* moved;
	if (count == 0 || from <= at) return;
	moved = (rvn_mm_item_t*)rvn_alloc(sizeof(rvn_mm_item_t) * count);
	memcpy(moved, mm->items + from, sizeof(rvn_mm_item_t) * count);
	memmove(mm->items + at + count, mm->items + at, sizeof(rvn_mm_item_t) * (from - at));
	memcpy(mm->items + at, moved, sizeof(rvn_mm_item_t) * count);
	rvn_free(moved);
}

/* ---------------------------------------------------------------------------
 *  Sequence diagrams
 * ------------------------------------------------------------------------- */

#define RVN_SQ_MAX_DEPTH 8

typedef struct rvn_sq_block_t {
	float top;
	float x0, x1;
	uint32_t first_item;
	const rvn_mm_event_t* event;
	/* the dividers of its sections: their y */
	float dividers[32];
	const rvn_mm_event_t* sections[32];
	int section_count;
} rvn_sq_block_t;

typedef struct rvn_sq_t {
	rvn_mm_t* mm;
	const rvn_mm_measure_t* m;
	float k;
	float* center;
	float* box_w;
	float* box_h;
	/* activations open: their top, for each participant */
	float* active_top;
	int* depth;
	rvn_sq_block_t blocks[64];
	int block_depth;
	rvn_text_t text;
} rvn_sq_t;

/* The participants touched widen the blocks open. */
static void rvn_sq_extend(rvn_sq_t* s, float x0, float x1) {
	int b;
	for (b = 0; b < s->block_depth; b++) {
		s->blocks[b].x0 = rvn_minf(s->blocks[b].x0, x0);
		s->blocks[b].x1 = rvn_maxf(s->blocks[b].x1, x1);
	}
}

/* The x where a message leaves or reaches a participant, on the side `toward` (+1 right): the edge of its activation. */
static float rvn_sq_edge(const rvn_sq_t* s, int p, float toward) {
	int d = s->depth[p];
	float c = s->center[p];
	if (d <= 0) return c;
	d = rvn_mini(d, RVN_SQ_MAX_DEPTH);
	return c + (float)(d - 1) * 5.0f * s->k + toward * 5.0f * s->k;
}

static void rvn_sq_close_activation(rvn_sq_t* s, int p, float y) {
	rvn_mm_item_t* item;
	int d = s->depth[p];
	float top;
	if (d <= 0) return;
	s->depth[p]--;
	if (d > RVN_SQ_MAX_DEPTH) return;
	top = s->active_top[p * RVN_SQ_MAX_DEPTH + d - 1];
	item = rvn_mm_add_shape(s->mm, RVN_MM_RECT, s->center[p] - 5.0f * s->k + (float)(d - 1) * 5.0f * s->k, top, 10.0f * s->k,
		rvn_maxf(y - top, 6.0f * s->k), RVN_MM_C_ACTIVATION, RVN_MM_C_NODE_BORDER);
	(void)item;
}

static void rvn_sq_participant(rvn_sq_t* s, int p, float top, const char* label) {
	rvn_mm_t* mm = s->mm;
	const rvn_mm_node_t* node = &mm->nodes[p];
	float k = s->k, c = s->center[p], w = s->box_w[p], h = s->box_h[p];
	rvn_mm_block_t block = rvn_mm_text_block(s->m, label, 0.0f, R_FALSE, 1.0f, &s->text);
	if (node->shape == RVN_MM_ACTOR) {
		/* a figure, its name under it */
		rvn_mm_item_t* head = rvn_mm_add_shape(mm, RVN_MM_CIRCLE, c - 6.0f * k, top, 12.0f * k, 12.0f * k, RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
		head->stroke_width = 1.4f * k;
		rvn_mm_add_line(mm, c, top + 12.0f * k, c, top + 25.0f * k, RVN_MM_LINE_SOLID, RVN_MM_C_NODE_BORDER)->stroke_width = 1.4f * k;
		rvn_mm_add_line(mm, c - 10.0f * k, top + 16.0f * k, c + 10.0f * k, top + 16.0f * k, RVN_MM_LINE_SOLID, RVN_MM_C_NODE_BORDER)->stroke_width = 1.4f * k;
		rvn_mm_add_line(mm, c, top + 25.0f * k, c - 9.0f * k, top + 34.0f * k, RVN_MM_LINE_SOLID, RVN_MM_C_NODE_BORDER)->stroke_width = 1.4f * k;
		rvn_mm_add_line(mm, c, top + 25.0f * k, c + 9.0f * k, top + 34.0f * k, RVN_MM_LINE_SOLID, RVN_MM_C_NODE_BORDER)->stroke_width = 1.4f * k;
		rvn_mm_add_text(mm, s->text.data, c - w * 0.5f, top + 36.0f * k, w, block.h, 0.5f, RVN_MM_C_TEXT);
	} else if (node->shape == RVN_MM_CYLINDER) {
		rvn_mm_item_t* item = rvn_mm_add_shape(mm, RVN_MM_CYLINDER, c - w * 0.5f, top, w, h, RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
		rvn_mm_apply_style(item, &node->style);
		rvn_mm_item_set_text(mm, item, s->text.data, -1);
	} else {
		rvn_mm_item_t* item = rvn_mm_add_shape(mm, RVN_MM_ROUND, c - w * 0.5f, top, w, h, RVN_MM_C_NODE, RVN_MM_C_NODE_BORDER);
		rvn_mm_apply_style(item, &node->style);
		rvn_mm_item_set_text(mm, item, s->text.data, -1);
	}
}

/* An arrow head, and the line of a message. */
static void rvn_sq_message_line(rvn_sq_t* s, float x0, float x1, float y, const rvn_mm_event_t* ev) {
	rvn_mm_item_t* item = rvn_mm_add_line(s->mm, x0, y, x1, y, ev->line, RVN_MM_C_LINE);
	item->stroke_width = 1.4f * s->k;
	item->head_end = ev->head == 2 ? (uint8_t)RVN_MM_HEAD_ARROW : ev->head;
	item->head_start = ev->head == 2 ? (uint8_t)RVN_MM_HEAD_ARROW : (uint8_t)RVN_MM_HEAD_NONE;
}

void rvn_mm_layout_sequence(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	rvn_sq_t s;
	float k = m->size / 14.0f, margin = 8.0f * k;
	uint32_t n = mm->node_count, i, e;
	float* gaps;
	float* need_left;
	float* need_right;
	uint8_t* deferred;
	uint8_t* destroyed;
	float* life_start;
	float* life_end;
	float top = 0.0f, y, header_h = 0.0f;
	uint32_t lifeline_first, box_first;
	int numbering = 0, number = 1, step = 1;
	typedef struct { int a, b; float width; } req_t;
	req_t* reqs;
	uint32_t req_count = 0;

	memset(&s, 0, sizeof(s));
	s.mm = mm;
	s.m = m;
	s.k = k;
	if (n == 0) {
		mm->width = mm->height = 0.0f;
		return;
	}
	s.center = (float*)rvn_calloc(sizeof(float) * n);
	s.box_w = (float*)rvn_calloc(sizeof(float) * n);
	s.box_h = (float*)rvn_calloc(sizeof(float) * n);
	s.active_top = (float*)rvn_calloc(sizeof(float) * n * RVN_SQ_MAX_DEPTH);
	s.depth = (int*)rvn_calloc(sizeof(int) * n);
	gaps = (float*)rvn_calloc(sizeof(float) * (n + 1));
	need_left = (float*)rvn_calloc(sizeof(float) * (n + 1));
	need_right = (float*)rvn_calloc(sizeof(float) * (n + 1));
	deferred = (uint8_t*)rvn_calloc(n);
	destroyed = (uint8_t*)rvn_calloc(n);
	life_start = (float*)rvn_calloc(sizeof(float) * n);
	life_end = (float*)rvn_calloc(sizeof(float) * n);
	reqs = (req_t*)rvn_alloc(sizeof(req_t) * (mm->event_count + 1));
	for (e = 0; e < mm->event_count; e++) {
		if (mm->events[e].kind == RVN_MM_EV_CREATE && mm->events[e].from >= 0 && (uint32_t)mm->events[e].from < n) {
			deferred[mm->events[e].from] = 1;
		}
	}

	/* the boxes of the participants */
	for (i = 0; i < n; i++) {
		const rvn_mm_node_t* node = &mm->nodes[i];
		rvn_mm_block_t block = rvn_mm_text_block(m, node->label, 0.0f, R_FALSE, 1.0f, &s.text);
		if (node->shape == RVN_MM_ACTOR) {
			s.box_w[i] = rvn_maxf(block.w + 10.0f * k, 50.0f * k);
			s.box_h[i] = 36.0f * k + block.h;
		} else if (node->shape == RVN_MM_CYLINDER) {
			s.box_w[i] = rvn_maxf(block.w + 28.0f * k, 72.0f * k);
			s.box_h[i] = rvn_maxf(block.h + 26.0f * k, 44.0f * k);
		} else {
			s.box_w[i] = rvn_maxf(block.w + 28.0f * k, 72.0f * k);
			s.box_h[i] = rvn_maxf(block.h + 20.0f * k, 36.0f * k);
		}
		header_h = rvn_maxf(header_h, s.box_h[i]);
	}
	for (i = 0; i + 1 < n; i++) gaps[i] = (s.box_w[i] + s.box_w[i + 1]) * 0.5f + 24.0f * k;

	/* what the messages and the notes need between the columns */
	for (e = 0; e < mm->event_count; e++) {
		const rvn_mm_event_t* ev = &mm->events[e];
		rvn_mm_block_t block;
		if (ev->kind != RVN_MM_EV_MESSAGE && ev->kind != RVN_MM_EV_NOTE) continue;
		if (ev->from < 0 || ev->to < 0) continue;
		block = rvn_mm_text_block(m, ev->text, 0.0f, R_FALSE, 1.0f, &s.text);
		if (ev->kind == RVN_MM_EV_MESSAGE) {
			if (ev->from == ev->to) {
				float width = 36.0f * k + block.w + 10.0f * k;
				if ((uint32_t)ev->from + 1u < n) {
					reqs[req_count].a = ev->from;
					reqs[req_count].b = ev->from + 1;
					reqs[req_count++].width = width + s.box_w[ev->from + 1] * 0.25f;
				} else {
					need_right[ev->from] = rvn_maxf(need_right[ev->from], width);
				}
			} else {
				reqs[req_count].a = rvn_mini(ev->from, ev->to);
				reqs[req_count].b = rvn_maxi(ev->from, ev->to);
				reqs[req_count++].width = block.w + 40.0f * k;
			}
		} else {
			float width = block.w + 20.0f * k + 24.0f * k;
			if (ev->line == RVN_MM_NOTE_RIGHT) {
				if ((uint32_t)ev->from + 1u < n) {
					reqs[req_count].a = ev->from;
					reqs[req_count].b = ev->from + 1;
					reqs[req_count++].width = width;
				} else {
					need_right[ev->from] = rvn_maxf(need_right[ev->from], width);
				}
			} else if (ev->line == RVN_MM_NOTE_LEFT) {
				if (ev->from > 0) {
					reqs[req_count].a = ev->from - 1;
					reqs[req_count].b = ev->from;
					reqs[req_count++].width = width;
				} else {
					need_left[0] = rvn_maxf(need_left[0], width);
				}
			}
		}
	}
	/* the shortest spans first, then the longer ones take what is still missing */
	for (i = 1; i < req_count; i++) {
		req_t v = reqs[i];
		uint32_t j = i;
		while (j > 0 && reqs[j - 1].b - reqs[j - 1].a > v.b - v.a) {
			reqs[j] = reqs[j - 1];
			j--;
		}
		reqs[j] = v;
	}
	for (i = 0; i < req_count; i++) {
		float have = 0.0f;
		int g;
		for (g = reqs[i].a; g < reqs[i].b; g++) have += gaps[g];
		if (have < reqs[i].width) {
			float add = (reqs[i].width - have) / (float)(reqs[i].b - reqs[i].a);
			for (g = reqs[i].a; g < reqs[i].b; g++) gaps[g] += add;
		}
	}
	s.center[0] = need_left[0] + s.box_w[0] * 0.5f;
	for (i = 1; i < n; i++) s.center[i] = s.center[i - 1] + gaps[i - 1];

	/* the title */
	if (mm->title && mm->title[0]) {
		rvn_mm_block_t block = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &s.text);
		float span = s.center[n - 1] - s.center[0];
		rvn_mm_item_t* item = rvn_mm_add_text(mm, s.text.data, s.center[0] - 200.0f * k, 0.0f, span + 400.0f * k, block.h, 0.5f, RVN_MM_C_TEXT);
		item->bold = 1;
		item->text_scale = 1.15f;
		top = block.h + 12.0f * k;
	}

	/* the boxes that group participants, under everything (their height is set at the end) */
	box_first = mm->item_count;
	for (i = 0; i < mm->cluster_count; i++) {
		float x0 = 1e30f, x1 = -1e30f;
		uint32_t p;
		rvn_mm_item_t* item;
		for (p = 0; p < n; p++) {
			if (mm->nodes[p].cluster == (int)i) {
				x0 = rvn_minf(x0, s.center[p] - s.box_w[p] * 0.5f);
				x1 = rvn_maxf(x1, s.center[p] + s.box_w[p] * 0.5f);
			}
		}
		if (x0 > x1) continue;
		item = rvn_mm_add_shape(mm, RVN_MM_RECT, x0 - 10.0f * k, top, x1 - x0 + 20.0f * k, 0.0f, RVN_MM_C_CLUSTER, RVN_MM_C_CLUSTER_BORDER);
		if (rvn_color_a(mm->clusters[i].style.fill)) {
			item->fill = RVN_MM_C_EXPLICIT;
			item->fill_color = mm->clusters[i].style.fill;
		}
		if (mm->clusters[i].title && mm->clusters[i].title[0]) {
			rvn_mm_block_t block = rvn_mm_text_block(m, mm->clusters[i].title, 0.0f, R_TRUE, 1.0f, &s.text);
			rvn_mm_item_t* text = rvn_mm_add_text(mm, s.text.data, x0 - 10.0f * k, top + 4.0f * k, x1 - x0 + 20.0f * k, block.h, 0.5f, RVN_MM_C_TEXT);
			text->bold = 1;
		}
	}
	if (mm->cluster_count) top += m->line_height + 10.0f * k;

	/* the lifelines (their start/end are finalized after events) */
	lifeline_first = mm->item_count;
	for (i = 0; i < n; i++) {
		rvn_mm_item_t* item = rvn_mm_add_line(mm, s.center[i], top + header_h, s.center[i], top + header_h, RVN_MM_LINE_DOTTED, RVN_MM_C_NODE_BORDER);
		item->stroke_width = 1.0f * k;
		life_start[i] = top + header_h;
		life_end[i] = -1.0f;
	}
	for (i = 0; i < n; i++) {
		if (!deferred[i]) rvn_sq_participant(&s, (int)i, top + header_h - s.box_h[i], mm->nodes[i].label);
	}
	y = top + header_h + 18.0f * k;

	for (e = 0; e < mm->event_count; e++) {
		const rvn_mm_event_t* ev = &mm->events[e];
		switch (ev->kind) {
			case RVN_MM_EV_CREATE:
				if (ev->from >= 0 && (uint32_t)ev->from < n && deferred[ev->from]) {
					float box_top = y;
					rvn_sq_participant(&s, ev->from, box_top, mm->nodes[ev->from].label);
					life_start[ev->from] = box_top + s.box_h[ev->from];
					deferred[ev->from] = 0;
					rvn_sq_extend(&s, s.center[ev->from] - s.box_w[ev->from] * 0.5f, s.center[ev->from] + s.box_w[ev->from] * 0.5f);
					y = box_top + s.box_h[ev->from] + 12.0f * k;
				}
				break;
			case RVN_MM_EV_DESTROY:
				if (ev->from >= 0 && (uint32_t)ev->from < n && !destroyed[ev->from]) {
					float cx = s.center[ev->from], r = 8.0f * k;
					while (s.depth[ev->from] > 0) rvn_sq_close_activation(&s, ev->from, y);
					rvn_mm_add_line(mm, cx - r, y - r, cx + r, y + r, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 2.0f * k;
					rvn_mm_add_line(mm, cx - r, y + r, cx + r, y - r, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 2.0f * k;
					destroyed[ev->from] = 1;
					life_end[ev->from] = y;
					rvn_sq_extend(&s, cx - r, cx + r);
					y += 16.0f * k;
				}
				break;
			case RVN_MM_EV_AUTONUMBER:
				numbering = ev->from > 0;
				if (numbering) {
					number = ev->from;
					step = ev->to;
				}
				break;
			case RVN_MM_EV_ACTIVATE:
				if (ev->from >= 0) {
					int d = s.depth[ev->from];
					if (d < RVN_SQ_MAX_DEPTH) s.active_top[ev->from * RVN_SQ_MAX_DEPTH + d] = y - 6.0f * k;
					s.depth[ev->from]++;
				}
				break;
			case RVN_MM_EV_DEACTIVATE:
				if (ev->from >= 0) rvn_sq_close_activation(&s, ev->from, y - 6.0f * k);
				break;
			case RVN_MM_EV_MESSAGE: {
				rvn_mm_block_t block;
				float arrow_y;
				if (ev->from < 0 || ev->to < 0) break;
				block = rvn_mm_text_block(m, ev->text, 0.0f, R_FALSE, 1.0f, &s.text);
				if (ev->from == ev->to) {
					float x0 = rvn_sq_edge(&s, ev->from, 1.0f);
					float loop_top = y + block.h + 2.0f * k, loop_h = 18.0f * k;
					rvn_mm_item_t* item;
					if (block.lines && s.text.data[0]) rvn_mm_add_text(mm, s.text.data, x0 + 8.0f * k, y, block.w, block.h, 0.0f, RVN_MM_C_TEXT);
					item = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
					item->first_point = rvn_mm_add_point(mm, x0, loop_top);
					rvn_mm_add_point(mm, x0 + 30.0f * k, loop_top);
					rvn_mm_add_point(mm, x0 + 30.0f * k, loop_top + loop_h);
					rvn_mm_add_point(mm, x0, loop_top + loop_h);
					item->point_count = 4;
					item->line = ev->line;
					item->stroke = RVN_MM_C_LINE;
					item->stroke_width = 1.4f * k;
					item->head_end = ev->head == 2 ? (uint8_t)RVN_MM_HEAD_ARROW : ev->head;
					rvn_sq_extend(&s, s.center[ev->from] - 10.0f * k, x0 + rvn_maxf(36.0f * k, block.w + 12.0f * k));
					arrow_y = loop_top;
					if (numbering) {
						char digits[16];
						rvn_mm_item_t* dot = rvn_mm_add_shape(mm, RVN_MM_CIRCLE, x0 - 8.0f * k, arrow_y - 8.0f * k, 16.0f * k, 16.0f * k, RVN_MM_C_ACCENT, RVN_MM_C_NONE);
						snprintf(digits, sizeof(digits), "%d", number);
						dot->text = RVN_MM_C_ACCENT_TEXT;
						dot->text_scale = 0.72f;
						dot->bold = 1;
						rvn_mm_item_set_text(mm, dot, digits, -1);
						number += step;
					}
					if (ev->activation > 0) {
						int d = s.depth[ev->to];
						if (d < RVN_SQ_MAX_DEPTH) s.active_top[ev->to * RVN_SQ_MAX_DEPTH + d] = loop_top + loop_h;
						s.depth[ev->to]++;
					} else if (ev->activation < 0) {
						rvn_sq_close_activation(&s, ev->from, loop_top + loop_h);
					}
					y = loop_top + loop_h + 14.0f * k;
				} else {
					float dir = s.center[ev->to] > s.center[ev->from] ? 1.0f : -1.0f;
					float x0 = rvn_sq_edge(&s, ev->from, dir), x1;
					arrow_y = y + block.h + 5.0f * k;
					if (ev->activation > 0) {
						int d = s.depth[ev->to];
						if (d < RVN_SQ_MAX_DEPTH) s.active_top[ev->to * RVN_SQ_MAX_DEPTH + d] = arrow_y;
						s.depth[ev->to]++;
					}
					x1 = rvn_sq_edge(&s, ev->to, -dir);
					if (block.lines && s.text.data[0]) {
						float mid = (s.center[ev->from] + s.center[ev->to]) * 0.5f;
						rvn_mm_add_text(mm, s.text.data, mid - block.w * 0.5f - 4.0f * k, y, block.w + 8.0f * k, block.h, 0.5f, RVN_MM_C_TEXT);
					}
					rvn_sq_message_line(&s, x0, x1, arrow_y, ev);
					rvn_sq_extend(&s, rvn_minf(s.center[ev->from], s.center[ev->to]), rvn_maxf(s.center[ev->from], s.center[ev->to]));
					if (numbering) {
						char digits[16];
						rvn_mm_item_t* dot = rvn_mm_add_shape(mm, RVN_MM_CIRCLE, x0 - 8.0f * k, arrow_y - 8.0f * k, 16.0f * k, 16.0f * k, RVN_MM_C_ACCENT, RVN_MM_C_NONE);
						snprintf(digits, sizeof(digits), "%d", number);
						dot->text = RVN_MM_C_ACCENT_TEXT;
						dot->text_scale = 0.72f;
						dot->bold = 1;
						rvn_mm_item_set_text(mm, dot, digits, -1);
						number += step;
					}
					if (ev->activation < 0) rvn_sq_close_activation(&s, ev->from, arrow_y);
					y = arrow_y + 16.0f * k;
				}
				break;
			}
			case RVN_MM_EV_NOTE: {
				rvn_mm_block_t block;
				float w, h, x;
				rvn_mm_item_t* item;
				if (ev->from < 0 || ev->to < 0) break;
				block = rvn_mm_text_block(m, ev->text, 0.0f, R_FALSE, 1.0f, &s.text);
				w = block.w + 20.0f * k;
				h = rvn_maxf(block.h, m->line_height) + 14.0f * k;
				if (ev->line == RVN_MM_NOTE_RIGHT) x = rvn_sq_edge(&s, ev->from, 1.0f) + 10.0f * k;
				else if (ev->line == RVN_MM_NOTE_LEFT) x = rvn_sq_edge(&s, ev->from, -1.0f) - 10.0f * k - w;
				else {
					float c0 = rvn_minf(s.center[ev->from], s.center[ev->to]), c1 = rvn_maxf(s.center[ev->from], s.center[ev->to]);
					if (ev->from != ev->to) w = rvn_maxf(w, c1 - c0 + 50.0f * k);
					else w = rvn_maxf(w, 60.0f * k);
					x = (c0 + c1) * 0.5f - w * 0.5f;
				}
				y += 4.0f * k;
				item = rvn_mm_add_shape(mm, RVN_MM_NOTE, x, y, w, h, RVN_MM_C_NOTE, RVN_MM_C_NOTE_BORDER);
				item->text = RVN_MM_C_NOTE_TEXT;
				rvn_mm_item_set_text(mm, item, s.text.data, -1);
				rvn_sq_extend(&s, x, x + w);
				y += h + 12.0f * k;
				break;
			}
			case RVN_MM_EV_BLOCK: {
				rvn_sq_block_t* b;
				rvn_mm_block_t block;
				if (s.block_depth >= (int)RVN_COUNT_OF(s.blocks)) break;
				b = &s.blocks[s.block_depth++];
				memset(b, 0, sizeof(*b));
				b->top = y;
				b->x0 = 1e30f;
				b->x1 = -1e30f;
				b->event = ev;
				b->first_item = mm->item_count;
				block = rvn_mm_text_block(m, ev->text ? ev->text : "", 0.0f, R_FALSE, 1.0f, &s.text);
				y += (strcmp(ev->extra, "rect") == 0 ? 10.0f * k : rvn_maxf(block.h, m->line_height) + 16.0f * k);
				break;
			}
			case RVN_MM_EV_SECTION: {
				rvn_sq_block_t* b;
				rvn_mm_block_t block;
				if (s.block_depth <= 0) break;
				b = &s.blocks[s.block_depth - 1];
				block = rvn_mm_text_block(m, ev->text ? ev->text : "", 0.0f, R_FALSE, 1.0f, &s.text);
				if (b->section_count < 32) {
					b->dividers[b->section_count] = y;
					b->sections[b->section_count++] = ev;
				}
				y += rvn_maxf(block.h, m->line_height) + 12.0f * k;
				break;
			}
			case RVN_MM_EV_END: {
				rvn_sq_block_t* b;
				float x0, x1, pad = 12.0f * k;
				int is_rect, d;
				rvn_mm_item_t* item;
				rvn_mm_block_t block;
				if (s.block_depth <= 0) break;
				b = &s.blocks[--s.block_depth];
				is_rect = strcmp(b->event->extra, "rect") == 0;
				if (b->x0 > b->x1) {
					b->x0 = s.center[0] - 40.0f * k;
					b->x1 = s.center[0] + 40.0f * k;
				}
				x0 = b->x0 - pad;
				x1 = b->x1 + pad;
				y += 4.0f * k;
				if (is_rect) {
					uint32_t at = b->first_item;
					item = rvn_mm_add_shape(mm, RVN_MM_RECT, x0, b->top, x1 - x0, y - b->top, RVN_MM_C_CLUSTER, RVN_MM_C_NONE);
					item->stroke_width = 0.0f;
					if (rvn_color_a(b->event->color)) {
						item->fill = RVN_MM_C_EXPLICIT;
						item->fill_color = b->event->color;
					}
					/* under what it holds */
					rvn_mm_move_under(mm, at, mm->item_count - 1u);
				} else {
					char tag[16];
					float tag_w;
					rvn_mm_item_t* label;
					item = rvn_mm_add_shape(mm, RVN_MM_RECT, x0, b->top, x1 - x0, y - b->top, RVN_MM_C_NONE, RVN_MM_C_BLOCK_BORDER);
					item->stroke_width = 1.2f * k;
					/* the keyword in a tab at the corner, the text beside it */
					snprintf(tag, sizeof(tag), "%s", b->event->extra);
					tag_w = rvn_mm_width(m, tag, (int)strlen(tag), R_TRUE) * 0.92f + 16.0f * k;
					label = rvn_mm_add_shape(mm, RVN_MM_TAG, x0, b->top, tag_w, m->line_height + 6.0f * k, RVN_MM_C_BLOCK_BORDER, RVN_MM_C_NONE);
					label->text = RVN_MM_C_ACCENT_TEXT;
					label->bold = 1;
					label->text_scale = 0.92f;
					label->stroke_width = 0.0f;
					rvn_mm_item_set_text(mm, label, tag, -1);
					if (b->event->text && b->event->text[0]) {
						rvn_text_t bracket = { NULL, 0, 0 };
						rvn_text_printf(&bracket, "[%s]", b->event->text);
						block = rvn_mm_text_block(m, bracket.data, 0.0f, R_TRUE, 1.0f, &s.text);
						rvn_free(bracket.data);
						label = rvn_mm_add_text(mm, s.text.data, x0 + tag_w, b->top + 3.0f * k, rvn_maxf(x1 - x0 - tag_w * 2.0f, block.w), block.h, 0.5f, RVN_MM_C_TEXT);
						label->bold = 1;
					}
					for (d = 0; d < b->section_count; d++) {
						rvn_mm_item_t* line = rvn_mm_add_line(mm, x0, b->dividers[d], x1, b->dividers[d], RVN_MM_LINE_DOTTED, RVN_MM_C_BLOCK_BORDER);
						line->stroke_width = 1.2f * k;
						if (b->sections[d]->text && b->sections[d]->text[0]) {
							rvn_text_t bracket = { NULL, 0, 0 };
							rvn_text_printf(&bracket, "[%s]", b->sections[d]->text);
							block = rvn_mm_text_block(m, bracket.data, 0.0f, R_TRUE, 1.0f, &s.text);
							rvn_free(bracket.data);
							label = rvn_mm_add_text(mm, s.text.data, x0, b->dividers[d] + 4.0f * k, x1 - x0, block.h, 0.5f, RVN_MM_C_TEXT);
							label->bold = 1;
						}
					}
				}
				/* the block open around it holds it */
				if (s.block_depth > 0) rvn_sq_extend(&s, x0 - 2.0f * k, x1 + 2.0f * k);
				y += 10.0f * k;
				break;
			}
			default:
				break;
		}
	}
	y += 8.0f * k;
	/* the activations left open end here */
	for (i = 0; i < n; i++) {
		while (s.depth[i] > 0) rvn_sq_close_activation(&s, (int)i, y);
	}
	/* the participants again at the bottom (unless destroyed), the lifelines down to them */
	for (i = 0; i < n; i++) {
		rvn_mm_item_t* line = &mm->items[lifeline_first + i];
		float end_y = destroyed[i] && life_end[i] >= life_start[i] ? life_end[i] : y;
		if (deferred[i]) {
			rvn_sq_participant(&s, (int)i, top + header_h - s.box_h[i], mm->nodes[i].label);
			life_start[i] = top + header_h;
		}
		mm->points[line->first_point * 2u + 1u] = life_start[i];
		mm->points[(line->first_point + 1u) * 2u + 1u] = rvn_maxf(end_y, life_start[i]);
		if (!destroyed[i]) rvn_sq_participant(&s, (int)i, y, mm->nodes[i].label);
		mm->nodes[i].x = s.center[i];
		mm->nodes[i].y = life_start[i] - s.box_h[i] * 0.5f;
		mm->nodes[i].w = s.box_w[i];
		mm->nodes[i].h = s.box_h[i];
	}
	for (i = box_first; i < lifeline_first; i++) {
		if (mm->items[i].kind == RVN_MM_ITEM_SHAPE) mm->items[i].h = y + header_h + 10.0f * k - mm->items[i].y;
	}
	rvn_mm_fit(mm, margin);

	rvn_free(s.center);
	rvn_free(s.box_w);
	rvn_free(s.box_h);
	rvn_free(s.active_top);
	rvn_free(s.depth);
	rvn_free(s.text.data);
	rvn_free(gaps);
	rvn_free(need_left);
	rvn_free(need_right);
	rvn_free(deferred);
	rvn_free(destroyed);
	rvn_free(life_start);
	rvn_free(life_end);
	rvn_free(reqs);
}

/* ---------------------------------------------------------------------------
 *  Pies
 * ------------------------------------------------------------------------- */

void rvn_mm_layout_pie(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 8.0f * k, r = 105.0f * k;
	float top = 0.0f, cx, cy, angle = 0.0f, legend_x, legend_y, row;
	double total = 0.0;
	uint32_t i;
	rvn_text_t text = { NULL, 0, 0 };
	if (mm->title && mm->title[0]) {
		rvn_mm_block_t block = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
		rvn_mm_item_t* item = rvn_mm_add_text(mm, text.data, 0.0f, 0.0f, r * 2.0f, block.h, 0.5f, RVN_MM_C_TEXT);
		item->bold = 1;
		item->text_scale = 1.15f;
		top = block.h + 14.0f * k;
	}
	cx = r;
	cy = top + r;
	for (i = 0; i < mm->slice_count; i++) total += mm->slices[i].value;
	if (total <= 0.0) {
		rvn_mm_item_t* item = rvn_mm_add_shape(mm, RVN_MM_CIRCLE, cx - r, cy - r, r * 2.0f, r * 2.0f, RVN_MM_C_NONE, RVN_MM_C_NODE_BORDER);
		(void)item;
	} else {
		for (i = 0; i < mm->slice_count; i++) {
			float sweep = (float)(mm->slices[i].value / total) * 6.2831853f;
			rvn_mm_item_t* item;
			if (sweep <= 0.0f) continue;
			item = rvn_mm_add_item(mm, RVN_MM_ITEM_WEDGE);
			item->x = cx;
			item->y = cy;
			item->w = r;
			item->a0 = angle;
			item->a1 = angle + sweep;
			item->fill = (uint8_t)(RVN_MM_C_SLICE + (i % 12u));
			item->stroke = RVN_MM_C_BACKGROUND;
			item->stroke_width = 2.0f * k;
			angle += sweep;
		}
		/* the shares written on the slices big enough */
		angle = 0.0f;
		for (i = 0; i < mm->slice_count; i++) {
			float share = (float)(mm->slices[i].value / total), mid, tx, ty;
			char percent[16];
			rvn_mm_item_t* item;
			mid = angle + share * 3.14159265f;
			angle += share * 6.2831853f;
			if (share < 0.04f) continue;
			snprintf(percent, sizeof(percent), "%.0f%%", (double)share * 100.0);
			tx = cx + sinf(mid) * r * 0.66f;
			ty = cy - cosf(mid) * r * 0.66f;
			item = rvn_mm_add_text(mm, percent, tx - 30.0f * k, ty - m->line_height * 0.5f, 60.0f * k, m->line_height, 0.5f, RVN_MM_C_TEXT);
			item->bold = 1;
			item->text_scale = 0.92f;
		}
	}
	/* the legend */
	row = m->line_height + 8.0f * k;
	legend_x = cx + r + 28.0f * k;
	legend_y = cy - row * (float)mm->slice_count * 0.5f;
	for (i = 0; i < mm->slice_count; i++) {
		rvn_text_t label = { NULL, 0, 0 };
		rvn_mm_block_t block;
		float y = legend_y + row * (float)i;
		rvn_mm_item_t* swatch = rvn_mm_add_shape(mm, RVN_MM_RECT, legend_x, y + (row - 14.0f * k) * 0.5f, 14.0f * k, 14.0f * k,
			(uint8_t)(RVN_MM_C_SLICE + (i % 12u)), RVN_MM_C_NONE);
		swatch->stroke_width = 0.0f;
		if (mm->show_data) rvn_text_printf(&label, "%s [%g]", mm->slices[i].label, mm->slices[i].value);
		else rvn_text_add(&label, mm->slices[i].label);
		block = rvn_mm_text_block(m, label.data, 0.0f, R_FALSE, 1.0f, &text);
		rvn_mm_add_text(mm, text.data, legend_x + 22.0f * k, y + (row - m->line_height) * 0.5f, block.w, block.h, 0.0f, RVN_MM_C_TEXT);
		rvn_free(label.data);
	}
	rvn_free(text.data);
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  Gantt charts
 * ------------------------------------------------------------------------- */

static void rvn_mm_jdn_to_ymd(int jdn, int* y, int* m, int* d) {
	int a = jdn + 32044;
	int b = (4 * a + 3) / 146097;
	int c = a - (146097 * b) / 4;
	int dd = (4 * c + 3) / 1461;
	int e = c - (1461 * dd) / 4;
	int mm = (5 * e + 2) / 153;
	*d = e - (153 * mm + 2) / 5 + 1;
	*m = mm + 3 - 12 * (mm / 10);
	*y = 100 * b + dd - 4800 + (mm / 10);
}

static void rvn_mm_gantt_format_date(int jdn, const char* axis_fmt, double span_days, char* out, size_t cap) {
	static const char* const months_short[12] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };
	static const char* const months_full[12] = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" };
	int y = 2025, m = 1, d = 1;
	const char* fmt = (axis_fmt && axis_fmt[0]) ? axis_fmt : (span_days > 180.0 ? "%Y-%m" : "%b %d");
	size_t pos = 0;
	rvn_mm_jdn_to_ymd(jdn, &y, &m, &d);
	if (m < 1 || m > 12) m = 1;
	while (*fmt && pos + 1 < cap) {
		if (*fmt == '%' && fmt[1]) {
			char piece[32];
			size_t n;
			fmt++;
			switch (*fmt) {
				case 'Y': snprintf(piece, sizeof(piece), "%04d", y); break;
				case 'y': snprintf(piece, sizeof(piece), "%02d", y % 100); break;
				case 'm': snprintf(piece, sizeof(piece), "%02d", m); break;
				case 'd': snprintf(piece, sizeof(piece), "%02d", d); break;
				case 'b': snprintf(piece, sizeof(piece), "%s", months_short[m - 1]); break;
				case 'B': snprintf(piece, sizeof(piece), "%s", months_full[m - 1]); break;
				case '%': piece[0] = '%'; piece[1] = '\0'; break;
				default: piece[0] = *fmt; piece[1] = '\0'; break;
			}
			n = strlen(piece);
			if (pos + n >= cap) n = cap - 1 - pos;
			memcpy(out + pos, piece, n);
			pos += n;
			fmt++;
		} else {
			out[pos++] = *fmt++;
		}
	}
	out[pos] = '\0';
}

void rvn_mm_layout_gantt(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 12.0f * k;
	float top = 0.0f, left_w = 0.0f, chart_w, axis_h = m->line_height + 12.0f * k;
	float row_h = rvn_maxf(m->line_height + 14.0f * k, 28.0f * k);
	float bar_h = row_h - 8.0f * k;
	float body_top, body_h;
	double min_day = 1e18, max_day = -1e18, span, tick_step, tick;
	uint32_t i, s;
	float* bar_x0 = NULL;
	float* bar_x1 = NULL;
	float* bar_cy = NULL;
	int* task_row = NULL;
	rvn_text_t text = { NULL, 0, 0 };

	/* Left gutter width for section labels */
	if (mm->cluster_count > 0) {
		left_w = 96.0f * k;
		for (s = 0; s < mm->cluster_count; s++) {
			rvn_mm_block_t b = rvn_mm_text_block(m, mm->clusters[s].title, 150.0f * k, R_TRUE, 0.92f, &text);
			left_w = rvn_maxf(left_w, b.w + 24.0f * k);
		}
		left_w = rvn_minf(left_w, 180.0f * k);
	}

	if (mm->task_count == 0) {
		chart_w = 420.0f * k;
		if (mm->title && mm->title[0]) {
			rvn_mm_block_t b = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
			rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, 0.0f, 0.0f, rvn_maxf(chart_w, b.w), b.h, 0.5f, RVN_MM_C_TEXT);
			ti->bold = 1;
			ti->text_scale = 1.15f;
			top = b.h + 12.0f * k;
		}
		rvn_mm_add_shape(mm, RVN_MM_RECT, 0.0f, top, chart_w, 60.0f * k, RVN_MM_C_CLUSTER, RVN_MM_C_CLUSTER_BORDER);
		rvn_free(text.data);
		rvn_mm_fit(mm, margin);
		return;
	}

	/* Compute time domain across all tasks */
	for (i = 0; i < mm->task_count; i++) {
		if (mm->tasks[i].start_day < min_day) min_day = mm->tasks[i].start_day;
		if (mm->tasks[i].end_day > max_day) max_day = mm->tasks[i].end_day;
	}
	if (!(min_day < 1e17) || !(max_day > -1e17)) {
		min_day = 2460677.0;
		max_day = min_day + 7.0;
	}
	span = max_day - min_day;
	if (span < 1.0) {
		max_day = min_day + 1.0;
		span = 1.0;
	}
	/* Add subtle right breathing room so end milestones don't collide with chart border */
	max_day += rvn_maxf((float)(span * 0.04), 0.5f);
	span = max_day - min_day;
	chart_w = rvn_clampf((float)(span * 24.0 * k), 520.0f * k, 860.0f * k);

	if (mm->title && mm->title[0]) {
		rvn_mm_block_t b = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
		rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, left_w, 0.0f, rvn_maxf(chart_w, b.w), b.h, 0.5f, RVN_MM_C_TEXT);
		ti->bold = 1;
		ti->text_scale = 1.15f;
		top = b.h + 14.0f * k;
	}
	body_top = top + axis_h;
	body_h = (float)mm->task_count * row_h + 8.0f * k;

	/* 1. Section background bands and left section titles */
	if (mm->cluster_count > 0) {
		uint32_t row_cursor = 0;
		int band_index = 0;
		while (row_cursor < mm->task_count) {
			int sec = mm->tasks[row_cursor].section;
			uint32_t run = row_cursor;
			float y0, y1;
			while (run < mm->task_count && mm->tasks[run].section == sec) run++;
			y0 = body_top + (float)row_cursor * row_h;
			y1 = body_top + (float)run * row_h;
			if (band_index % 2 == 0) {
				rvn_mm_item_t* band = rvn_mm_add_shape(mm, RVN_MM_RECT, 0.0f, y0, left_w + chart_w, y1 - y0, RVN_MM_C_CLUSTER, RVN_MM_C_NONE);
				band->stroke_width = 0.0f;
			}
			if (row_cursor > 0) {
				rvn_mm_item_t* sep = rvn_mm_add_line(mm, 0.0f, y0, left_w + chart_w, y0, RVN_MM_LINE_SOLID, RVN_MM_C_CLUSTER_BORDER);
				sep->stroke_width = 0.8f * k;
			}
			if (sec >= 0 && (uint32_t)sec < mm->cluster_count) {
				rvn_mm_cluster_t* cl = &mm->clusters[sec];
				rvn_mm_block_t sb = rvn_mm_text_block(m, cl->title, left_w - 16.0f * k, R_TRUE, 0.92f, &text);
				rvn_mm_item_t* st = rvn_mm_add_text(mm, text.data, 8.0f * k, y0 + (y1 - y0 - sb.h) * 0.5f, left_w - 16.0f * k, sb.h, 0.0f, RVN_MM_C_TEXT);
				st->bold = 1;
				st->text_scale = 0.92f;
				cl->x = 0.0f;
				cl->y = y0;
				cl->w = left_w + chart_w;
				cl->h = y1 - y0;
			}
			row_cursor = run;
			band_index++;
		}
	}

	/* 2. Time axis & vertical gridlines */
	{
		rvn_mm_item_t* axis_top = rvn_mm_add_line(mm, left_w, body_top, left_w + chart_w, body_top, RVN_MM_LINE_SOLID, RVN_MM_C_CLUSTER_BORDER);
		rvn_mm_item_t* axis_bot = rvn_mm_add_line(mm, left_w, body_top + body_h, left_w + chart_w, body_top + body_h, RVN_MM_LINE_SOLID, RVN_MM_C_CLUSTER_BORDER);
		rvn_mm_item_t* axis_left = rvn_mm_add_line(mm, left_w, body_top, left_w, body_top + body_h, RVN_MM_LINE_SOLID, RVN_MM_C_CLUSTER_BORDER);
		int ticks_drawn = 0;
		float last_label_right = -1e9f;
		axis_top->stroke_width = 1.0f * k;
		axis_bot->stroke_width = 1.0f * k;
		axis_left->stroke_width = 1.0f * k;

		if (span <= 10.0) tick_step = 1.0;
		else if (span <= 21.0) tick_step = 2.0;
		else if (span <= 60.0) tick_step = 7.0;
		else if (span <= 140.0) tick_step = 14.0;
		else if (span <= 380.0) tick_step = 30.0;
		else tick_step = ceil(span / 8.0);
		if (tick_step < 1.0) tick_step = 1.0;

		tick = floor(min_day);
		while (tick <= max_day + 0.001 && ticks_drawn < 80) {
			float tx = left_w + (float)((tick - min_day) / span) * chart_w;
			if (tx >= left_w - 0.5f && tx <= left_w + chart_w + 0.5f) {
				char buf[48];
				float lw;
				rvn_mm_item_t* gl = rvn_mm_add_line(mm, tx, body_top, tx, body_top + body_h, RVN_MM_LINE_DOTTED, RVN_MM_C_CLUSTER_BORDER);
				gl->stroke_width = 0.7f * k;
				rvn_mm_gantt_format_date((int)floor(tick + 0.0001), mm->axis_format, span, buf, sizeof(buf));
				lw = rvn_mm_width(m, buf, (int)strlen(buf), R_FALSE) * 0.82f + 4.0f * k;
				if (tx - lw * 0.5f >= last_label_right + 6.0f * k) {
					rvn_mm_item_t* tl = rvn_mm_add_text(mm, buf, tx - lw * 0.5f, top + 2.0f * k, lw, m->line_height * 0.85f, 0.5f, RVN_MM_C_TEXT);
					tl->text_scale = 0.82f;
					last_label_right = tx + lw * 0.5f;
				}
			}
			tick += tick_step;
			ticks_drawn++;
		}
	}

	/* 3. Compute bar geometry for each task */
	bar_x0 = (float*)rvn_alloc(sizeof(float) * mm->task_count);
	bar_x1 = (float*)rvn_alloc(sizeof(float) * mm->task_count);
	bar_cy = (float*)rvn_alloc(sizeof(float) * mm->task_count);
	task_row = (int*)rvn_alloc(sizeof(int) * mm->task_count);
	for (i = 0; i < mm->task_count; i++) {
		const rvn_mm_gantt_task_t* t = &mm->tasks[i];
		float x0 = left_w + (float)((t->start_day - min_day) / span) * chart_w;
		float x1 = left_w + (float)((t->end_day - min_day) / span) * chart_w;
		float cy = body_top + 4.0f * k + ((float)i + 0.5f) * row_h;
		if ((t->flags & RVN_MM_GANTT_MILESTONE) == 0 && x1 - x0 < 6.0f * k) x1 = x0 + 6.0f * k;
		bar_x0[i] = x0;
		bar_x1[i] = x1;
		bar_cy[i] = cy;
		task_row[i] = (int)i;
	}

	/* 4. Dependency connectors (drawn behind task bars) */
	for (i = 0; i < mm->edge_count; i++) {
		const rvn_mm_edge_t* e = &mm->edges[i];
		if (e->from < 0 || e->to < 0 || (uint32_t)e->from >= mm->task_count || (uint32_t)e->to >= mm->task_count) continue;
		{
			float sx = bar_x1[e->from];
			float sy = bar_cy[e->from];
			float tx = bar_x0[e->to];
			float ty = bar_cy[e->to];
			float jog = 8.0f * k;
			uint32_t start = mm->point_count;
			rvn_mm_item_t* path;
			if (mm->tasks[e->from].flags & RVN_MM_GANTT_MILESTONE) sx += bar_h * 0.42f;
			if (mm->tasks[e->to].flags & RVN_MM_GANTT_MILESTONE) tx -= bar_h * 0.42f;
			rvn_mm_add_point(mm, sx, sy);
			if (tx >= sx + jog) {
				float midx = sx + (tx - sx) * 0.5f;
				rvn_mm_add_point(mm, midx, sy);
				rvn_mm_add_point(mm, midx, ty);
			} else {
				float midy = sy + (ty >= sy ? row_h * 0.5f : -row_h * 0.5f);
				rvn_mm_add_point(mm, sx + jog, sy);
				rvn_mm_add_point(mm, sx + jog, midy);
				rvn_mm_add_point(mm, tx - jog, midy);
				rvn_mm_add_point(mm, tx - jog, ty);
			}
			rvn_mm_add_point(mm, tx, ty);
			path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
			path->first_point = start;
			path->point_count = mm->point_count - start;
			path->line = RVN_MM_LINE_SOLID;
			path->stroke = RVN_MM_C_LINE;
			path->stroke_width = 1.0f * k;
			path->head_end = RVN_MM_HEAD_ARROW;
			mm->edges[i].first_point = start;
			mm->edges[i].point_count = path->point_count;
		}
	}

	/* 5. Task bars, milestones, and labels */
	{
		int has_done = 0, has_active = 0, has_crit = 0, has_mile = 0;
		for (i = 0; i < mm->task_count; i++) {
			const rvn_mm_gantt_task_t* t = &mm->tasks[i];
			float x0 = bar_x0[i], x1 = bar_x1[i], cy = bar_cy[i];
			float bw = x1 - x0;
			float lw = rvn_mm_width(m, t->label, (int)strlen(t->label), R_FALSE) * 0.88f;
			uint8_t fill = RVN_MM_C_NODE, stroke = RVN_MM_C_NODE_BORDER, text_c = RVN_MM_C_TEXT;
			float sw = 1.1f * k;
			if (t->flags & RVN_MM_GANTT_DONE) {
				has_done = 1;
				fill = RVN_MM_C_CLUSTER;
				stroke = RVN_MM_C_CLUSTER_BORDER;
			}
			if (t->flags & RVN_MM_GANTT_ACTIVE) {
				has_active = 1;
				fill = RVN_MM_C_ACCENT;
				stroke = RVN_MM_C_ACCENT;
				text_c = RVN_MM_C_ACCENT_TEXT;
			}
			if (t->flags & RVN_MM_GANTT_CRIT) {
				has_crit = 1;
				fill = RVN_MM_C_ERROR;
				stroke = RVN_MM_C_ERROR_BORDER;
				text_c = RVN_MM_C_ERROR_TEXT;
				sw = 1.8f * k;
			}
			if (t->flags & RVN_MM_GANTT_MILESTONE) {
				float ms = bar_h * 0.86f;
				rvn_mm_item_t* dia;
				rvn_mm_item_t* lbl;
				has_mile = 1;
				dia = rvn_mm_add_shape(mm, RVN_MM_RHOMBUS, x0 - ms * 0.5f, cy - ms * 0.5f, ms, ms,
					(t->flags & RVN_MM_GANTT_CRIT) ? RVN_MM_C_ERROR_BORDER : RVN_MM_C_ACCENT,
					(t->flags & RVN_MM_GANTT_CRIT) ? RVN_MM_C_ERROR_BORDER : RVN_MM_C_NODE_BORDER);
				dia->stroke_width = 1.4f * k;
				lbl = rvn_mm_add_text(mm, t->label, x0 + ms * 0.5f + 8.0f * k, cy - m->line_height * 0.44f, lw + 6.0f * k, m->line_height * 0.88f, 0.0f, RVN_MM_C_TEXT);
				lbl->text_scale = 0.88f;
				lbl->bold = 1;
				if (i < mm->node_count) {
					mm->nodes[i].x = x0;
					mm->nodes[i].y = cy;
					mm->nodes[i].w = ms;
					mm->nodes[i].h = ms;
				}
			} else {
				rvn_mm_item_t* bar = rvn_mm_add_shape(mm, RVN_MM_ROUND, x0, cy - bar_h * 0.5f, bw, bar_h, fill, stroke);
				bar->stroke_width = sw;
				if (bw >= lw + 16.0f * k) {
					rvn_mm_item_t* lbl = rvn_mm_add_text(mm, t->label, x0 + 6.0f * k, cy - m->line_height * 0.44f, bw - 12.0f * k, m->line_height * 0.88f, 0.5f, text_c);
					lbl->text_scale = 0.88f;
				} else {
					rvn_mm_item_t* lbl = rvn_mm_add_text(mm, t->label, x1 + 8.0f * k, cy - m->line_height * 0.44f, lw + 6.0f * k, m->line_height * 0.88f, 0.0f, RVN_MM_C_TEXT);
					lbl->text_scale = 0.88f;
				}
				if (i < mm->node_count) {
					mm->nodes[i].x = (x0 + x1) * 0.5f;
					mm->nodes[i].y = cy;
					mm->nodes[i].w = bw;
					mm->nodes[i].h = bar_h;
				}
			}
		}

		/* 6. Compact legend below chart when status tags are present */
		if (has_done || has_active || has_crit || has_mile) {
			float ly = body_top + body_h + 12.0f * k;
			float lx = left_w;
			float sw_sz = 11.0f * k;
			struct { int show; const char* name; uint8_t shape; uint8_t fill; uint8_t stroke; } keys[4] = {
				{ has_done, "Done", RVN_MM_ROUND, RVN_MM_C_CLUSTER, RVN_MM_C_CLUSTER_BORDER },
				{ has_active, "Active", RVN_MM_ROUND, RVN_MM_C_ACCENT, RVN_MM_C_ACCENT },
				{ has_crit, "Critical", RVN_MM_ROUND, RVN_MM_C_ERROR, RVN_MM_C_ERROR_BORDER },
				{ has_mile, "Milestone", RVN_MM_RHOMBUS, RVN_MM_C_ACCENT, RVN_MM_C_NODE_BORDER }
			};
			int ki;
			for (ki = 0; ki < 4; ki++) {
				float kw;
				rvn_mm_item_t* sym;
				rvn_mm_item_t* kt;
				if (!keys[ki].show) continue;
				sym = rvn_mm_add_shape(mm, keys[ki].shape, lx, ly + (m->line_height * 0.82f - sw_sz) * 0.5f, sw_sz, sw_sz, keys[ki].fill, keys[ki].stroke);
				sym->stroke_width = 1.2f * k;
				kw = rvn_mm_width(m, keys[ki].name, (int)strlen(keys[ki].name), R_FALSE) * 0.82f + 4.0f * k;
				kt = rvn_mm_add_text(mm, keys[ki].name, lx + sw_sz + 5.0f * k, ly, kw, m->line_height * 0.82f, 0.0f, RVN_MM_C_TEXT);
				kt->text_scale = 0.82f;
				lx += sw_sz + kw + 18.0f * k;
			}
		}
	}

	rvn_free(bar_x0);
	rvn_free(bar_x1);
	rvn_free(bar_cy);
	rvn_free(task_row);
	rvn_free(text.data);
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  XY charts (xychart-beta / xychart)
 * ------------------------------------------------------------------------- */

static double rvn_mm_nice_step(double range, int target_ticks) {
	double raw, mag, norm, nice;
	if (!(range > 0.0) || target_ticks <= 0) return 1.0;
	raw = range / (double)target_ticks;
	mag = pow(10.0, floor(log10(raw)));
	if (!(mag > 0.0)) mag = 1.0;
	norm = raw / mag;
	if (norm <= 1.0) nice = 1.0;
	else if (norm <= 2.0) nice = 2.0;
	else if (norm <= 2.5) nice = 2.5;
	else if (norm <= 5.0) nice = 5.0;
	else nice = 10.0;
	return nice * mag;
}

static void rvn_mm_xy_format_num(double v, char* out, size_t cap) {
	double a = fabs(v);
	if (a < 1e-9) { snprintf(out, cap, "0"); return; }
	if (a >= 1e6) snprintf(out, cap, "%.3gM", v / 1e6);
	else if (a >= 1e4 && fabs(v - floor(v + 0.5)) < 1e-6) snprintf(out, cap, "%.4gk", v / 1e3);
	else snprintf(out, cap, "%.5g", v);
}

void rvn_mm_layout_xychart(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 12.0f * k;
	float top = 0.0f, left_w = 56.0f * k, plot_w, plot_h;
	uint32_t i, s, num_pts = mm->xy_x_cat_count, bar_series = 0;
	double vmin = 1e30, vmax = -1e30, step, v;
	int has_bar = 0, ticks = 0;
	rvn_text_t text = { NULL, 0, 0 };

	for (s = 0; s < mm->xy_series_count; s++) {
		if (mm->xy_series[s].count > num_pts) num_pts = mm->xy_series[s].count;
		if (mm->xy_series[s].kind == RVN_MM_XY_BAR) { has_bar = 1; bar_series++; }
		for (i = 0; i < mm->xy_series[s].count; i++) {
			double val = mm->xy_series[s].values[i];
			if (val < vmin) vmin = val;
			if (val > vmax) vmax = val;
		}
	}
	if (mm->xy_y_has_range) {
		vmin = mm->xy_y_min;
		vmax = mm->xy_y_max;
		if (vmin > vmax) { double tmp = vmin; vmin = vmax; vmax = tmp; }
	} else {
		if (!(vmin < 1e29) || !(vmax > -1e29)) { vmin = 0.0; vmax = 100.0; }
		if (has_bar && vmin > 0.0) vmin = 0.0;
		if (has_bar && vmax < 0.0) vmax = 0.0;
		if (vmax - vmin < 1e-9) { vmax = vmin + 1.0; }
		step = rvn_mm_nice_step(vmax - vmin, 5);
		vmin = floor(vmin / step) * step;
		vmax = ceil(vmax / step) * step;
	}
	if (vmax - vmin < 1e-9) vmax = vmin + 1.0;
	step = rvn_mm_nice_step(vmax - vmin, 5);
	if (step <= 0.0) step = (vmax - vmin) / 5.0;

	if (!mm->xy_horizontal) {
		/* Vertical orientation (standard): categories on X, values on Y */
		float plot_x, plot_y, y_zero, slot_w;
		uint32_t bar_idx = 0;
		/* Measure widest Y tick label for left gutter */
		for (v = vmin; v <= vmax + step * 0.01 && ticks < 20; v += step, ticks++) {
			char buf[32];
			float lw;
			rvn_mm_xy_format_num(v, buf, sizeof(buf));
			lw = rvn_mm_width(m, buf, (int)strlen(buf), R_FALSE) * 0.85f + 16.0f * k;
			left_w = rvn_maxf(left_w, lw);
		}
		if (mm->xy_y_title && mm->xy_y_title[0]) left_w += m->line_height * 0.95f + 8.0f * k;
		plot_w = rvn_clampf((float)(num_pts > 0 ? num_pts : 5u) * 56.0f * k, 460.0f * k, 760.0f * k);
		plot_h = 260.0f * k;
		plot_x = left_w;

		if (mm->title && mm->title[0]) {
			rvn_mm_block_t tb = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
			rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, plot_x, 0.0f, rvn_maxf(plot_w, tb.w), tb.h, 0.5f, RVN_MM_C_TEXT);
			ti->bold = 1;
			ti->text_scale = 1.15f;
			top = tb.h + 14.0f * k;
		}
		/* Optional Y-axis subtitle placed neatly above the Y axis */
		if (mm->xy_y_title && mm->xy_y_title[0]) {
			rvn_mm_block_t yb = rvn_mm_text_block(m, mm->xy_y_title, 220.0f * k, R_FALSE, 0.85f, &text);
			rvn_mm_item_t* yi = rvn_mm_add_text(mm, text.data, 0.0f, top, left_w + 80.0f * k, yb.h, 0.0f, RVN_MM_C_TEXT);
			yi->text_scale = 0.85f;
			top += yb.h + 6.0f * k;
		}
		plot_y = top;

		/* Plot frame background */
		{
			rvn_mm_item_t* bg = rvn_mm_add_shape(mm, RVN_MM_RECT, plot_x, plot_y, plot_w, plot_h, RVN_MM_C_CLUSTER, RVN_MM_C_NONE);
			bg->stroke_width = 0.0f;
		}

		/* Horizontal gridlines + Y tick labels */
		ticks = 0;
		for (v = ceil(vmin / step - 1e-9) * step; v <= vmax + step * 0.01 && ticks < 20; v += step, ticks++) {
			float frac = (float)((v - vmin) / (vmax - vmin));
			float py = plot_y + plot_h * (1.0f - frac);
			char buf[32];
			rvn_mm_item_t* gl;
			rvn_mm_item_t* tl;
			if (py < plot_y - 1.0f || py > plot_y + plot_h + 1.0f) continue;
			gl = rvn_mm_add_line(mm, plot_x, py, plot_x + plot_w, py, RVN_MM_LINE_DOTTED, RVN_MM_C_CLUSTER_BORDER);
			gl->stroke_width = 0.8f * k;
			rvn_mm_xy_format_num(v, buf, sizeof(buf));
			tl = rvn_mm_add_text(mm, buf, 0.0f, py - m->line_height * 0.42f, plot_x - 8.0f * k, m->line_height * 0.85f, 1.0f, RVN_MM_C_TEXT);
			tl->text_scale = 0.84f;
		}

		/* Solid axes */
		rvn_mm_add_line(mm, plot_x, plot_y, plot_x, plot_y + plot_h, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 1.2f * k;
		rvn_mm_add_line(mm, plot_x, plot_y + plot_h, plot_x + plot_w, plot_y + plot_h, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 1.2f * k;

		y_zero = plot_y + plot_h * (1.0f - rvn_clampf((float)((0.0 - vmin) / (vmax - vmin)), 0.0f, 1.0f));
		slot_w = num_pts > 0 ? plot_w / (float)num_pts : plot_w;

		/* Bar series first (behind lines) */
		for (s = 0; s < mm->xy_series_count; s++) {
			const rvn_mm_xy_series_t* ser = &mm->xy_series[s];
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (s % 12u));
			float group_w, bw;
			if (ser->kind != RVN_MM_XY_BAR) continue;
			group_w = slot_w * 0.68f;
			bw = bar_series > 0 ? rvn_maxf(group_w / (float)bar_series - 2.0f * k, 4.0f * k) : group_w;
			for (i = 0; i < ser->count; i++) {
				float cx = plot_x + ((float)i + 0.5f) * slot_w;
				float bx = cx - group_w * 0.5f + (float)bar_idx * (group_w / (float)bar_series) + 1.0f * k;
				float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
				float py = plot_y + plot_h * (1.0f - frac);
				float ry = rvn_minf(py, y_zero);
				float rh = rvn_maxf(fabsf(y_zero - py), 2.0f * k);
				rvn_mm_item_t* bar = rvn_mm_add_shape(mm, RVN_MM_ROUND, bx, ry, bw, rh, col, RVN_MM_C_BACKGROUND);
				bar->stroke_width = 0.8f * k;
			}
			bar_idx++;
		}

		/* Line series on top of bars */
		for (s = 0; s < mm->xy_series_count; s++) {
			const rvn_mm_xy_series_t* ser = &mm->xy_series[s];
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (s % 12u));
			uint32_t start;
			rvn_mm_item_t* path;
			if (ser->kind != RVN_MM_XY_LINE || ser->count == 0) continue;
			start = mm->point_count;
			for (i = 0; i < ser->count; i++) {
				float cx = plot_x + ((float)i + 0.5f) * slot_w;
				float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
				float py = plot_y + plot_h * (1.0f - frac);
				rvn_mm_add_point(mm, cx, py);
			}
			if (ser->count >= 2) {
				path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
				path->first_point = start;
				path->point_count = ser->count;
				path->line = RVN_MM_LINE_SOLID;
				path->stroke = col;
				path->stroke_width = 2.4f * k;
			}
			for (i = 0; i < ser->count; i++) {
				float cx = plot_x + ((float)i + 0.5f) * slot_w;
				float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
				float py = plot_y + plot_h * (1.0f - frac);
				float d = 8.0f * k;
				rvn_mm_item_t* dot = rvn_mm_add_shape(mm, RVN_MM_CIRCLE, cx - d * 0.5f, py - d * 0.5f, d, d, col, RVN_MM_C_BACKGROUND);
				dot->stroke_width = 1.5f * k;
			}
		}

		/* X-axis ticks & labels */
		{
			float last_right = -1e9f;
			float label_y = plot_y + plot_h + 7.0f * k;
			for (i = 0; i < num_pts; i++) {
				float cx = plot_x + ((float)i + 0.5f) * slot_w;
				char num_buf[32];
				const char* lbl = NULL;
				float lw;
				rvn_mm_add_line(mm, cx, plot_y + plot_h, cx, plot_y + plot_h + 4.0f * k, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 1.0f * k;
				if (i < mm->xy_x_cat_count && mm->xy_x_cats[i]) {
					lbl = mm->xy_x_cats[i];
				} else if (mm->xy_x_has_range && num_pts > 1) {
					double xv = mm->xy_x_min + (mm->xy_x_max - mm->xy_x_min) * (double)i / (double)(num_pts - 1);
					rvn_mm_xy_format_num(xv, num_buf, sizeof(num_buf));
					lbl = num_buf;
				} else {
					snprintf(num_buf, sizeof(num_buf), "%u", i + 1u);
					lbl = num_buf;
				}
				lw = rvn_mm_width(m, lbl, (int)strlen(lbl), R_FALSE) * 0.84f + 4.0f * k;
				if (cx - lw * 0.5f >= last_right + 4.0f * k) {
					rvn_mm_item_t* xl = rvn_mm_add_text(mm, lbl, cx - lw * 0.5f, label_y, lw, m->line_height * 0.84f, 0.5f, RVN_MM_C_TEXT);
					xl->text_scale = 0.84f;
					last_right = cx + lw * 0.5f;
				}
			}
			label_y += m->line_height * 0.9f + 6.0f * k;
			if (mm->xy_x_title && mm->xy_x_title[0]) {
				rvn_mm_block_t xb = rvn_mm_text_block(m, mm->xy_x_title, 0.0f, R_TRUE, 0.90f, &text);
				rvn_mm_item_t* xt = rvn_mm_add_text(mm, text.data, plot_x, label_y, plot_w, xb.h, 0.5f, RVN_MM_C_TEXT);
				xt->bold = 1;
				xt->text_scale = 0.90f;
				label_y += xb.h + 8.0f * k;
			}
			/* Legend when >1 series or custom labels exist */
			if (mm->xy_series_count > 1 || (mm->xy_series_count == 1 && mm->xy_series[0].label)) {
				float lx = plot_x;
				for (s = 0; s < mm->xy_series_count; s++) {
					char def[32];
					const char* sname = (mm->xy_series[s].label && mm->xy_series[s].label[0]) ? mm->xy_series[s].label :
						(snprintf(def, sizeof(def), "%s %u", mm->xy_series[s].kind == RVN_MM_XY_LINE ? "Line" : "Bar", s + 1u), def);
					uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (s % 12u));
					float lw = rvn_mm_width(m, sname, (int)strlen(sname), R_FALSE) * 0.82f + 4.0f * k;
					if (mm->xy_series[s].kind == RVN_MM_XY_LINE) {
						float cy = label_y + m->line_height * 0.41f;
						rvn_mm_add_line(mm, lx, cy, lx + 14.0f * k, cy, RVN_MM_LINE_SOLID, col)->stroke_width = 2.2f * k;
						rvn_mm_add_shape(mm, RVN_MM_CIRCLE, lx + 4.0f * k, cy - 3.0f * k, 6.0f * k, 6.0f * k, col, RVN_MM_C_BACKGROUND)->stroke_width = 1.0f * k;
					} else {
						rvn_mm_add_shape(mm, RVN_MM_ROUND, lx, label_y + 2.0f * k, 12.0f * k, 11.0f * k, col, RVN_MM_C_NONE)->stroke_width = 0.0f;
					}
					rvn_mm_add_text(mm, sname, lx + 18.0f * k, label_y, lw, m->line_height * 0.82f, 0.0f, RVN_MM_C_TEXT)->text_scale = 0.82f;
					lx += 18.0f * k + lw + 16.0f * k;
				}
			}
		}
		for (s = 0; s < mm->xy_series_count && s < mm->node_count; s++) {
			mm->nodes[s].x = plot_x + plot_w * 0.5f;
			mm->nodes[s].y = plot_y + plot_h * 0.5f;
			mm->nodes[s].w = plot_w;
			mm->nodes[s].h = plot_h;
		}
	} else {
		/* Horizontal orientation: categories top-to-bottom on Y, values left-to-right on X */
		float plot_x, plot_y, x_zero, slot_h;
		uint32_t bar_idx = 0;
		left_w = 72.0f * k;
		for (i = 0; i < mm->xy_x_cat_count; i++) {
			float lw = rvn_mm_width(m, mm->xy_x_cats[i], (int)strlen(mm->xy_x_cats[i]), R_FALSE) * 0.86f + 16.0f * k;
			left_w = rvn_maxf(left_w, lw);
		}
		left_w = rvn_minf(left_w, 160.0f * k);
		plot_w = 500.0f * k;
		plot_h = rvn_clampf((float)(num_pts > 0 ? num_pts : 5u) * 38.0f * k, 200.0f * k, 520.0f * k);
		plot_x = left_w;

		if (mm->title && mm->title[0]) {
			rvn_mm_block_t tb = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
			rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, plot_x, 0.0f, rvn_maxf(plot_w, tb.w), tb.h, 0.5f, RVN_MM_C_TEXT);
			ti->bold = 1;
			ti->text_scale = 1.15f;
			top = tb.h + 14.0f * k;
		}
		plot_y = top;
		rvn_mm_add_shape(mm, RVN_MM_RECT, plot_x, plot_y, plot_w, plot_h, RVN_MM_C_CLUSTER, RVN_MM_C_NONE)->stroke_width = 0.0f;

		ticks = 0;
		for (v = ceil(vmin / step - 1e-9) * step; v <= vmax + step * 0.01 && ticks < 20; v += step, ticks++) {
			float frac = (float)((v - vmin) / (vmax - vmin));
			float px = plot_x + plot_w * frac;
			char buf[32];
			float lw;
			if (px < plot_x - 1.0f || px > plot_x + plot_w + 1.0f) continue;
			rvn_mm_add_line(mm, px, plot_y, px, plot_y + plot_h, RVN_MM_LINE_DOTTED, RVN_MM_C_CLUSTER_BORDER)->stroke_width = 0.8f * k;
			rvn_mm_xy_format_num(v, buf, sizeof(buf));
			lw = rvn_mm_width(m, buf, (int)strlen(buf), R_FALSE) * 0.84f + 4.0f * k;
			rvn_mm_add_text(mm, buf, px - lw * 0.5f, plot_y + plot_h + 6.0f * k, lw, m->line_height * 0.84f, 0.5f, RVN_MM_C_TEXT)->text_scale = 0.84f;
		}
		rvn_mm_add_line(mm, plot_x, plot_y, plot_x, plot_y + plot_h, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 1.2f * k;
		rvn_mm_add_line(mm, plot_x, plot_y + plot_h, plot_x + plot_w, plot_y + plot_h, RVN_MM_LINE_SOLID, RVN_MM_C_LINE)->stroke_width = 1.2f * k;

		x_zero = plot_x + plot_w * rvn_clampf((float)((0.0 - vmin) / (vmax - vmin)), 0.0f, 1.0f);
		slot_h = num_pts > 0 ? plot_h / (float)num_pts : plot_h;
		for (i = 0; i < num_pts; i++) {
			float cy = plot_y + ((float)i + 0.5f) * slot_h;
			char num_buf[32];
			const char* lbl = (i < mm->xy_x_cat_count && mm->xy_x_cats[i]) ? mm->xy_x_cats[i] : (snprintf(num_buf, sizeof(num_buf), "%u", i + 1u), num_buf);
			rvn_mm_add_text(mm, lbl, 0.0f, cy - m->line_height * 0.42f, plot_x - 8.0f * k, m->line_height * 0.85f, 1.0f, RVN_MM_C_TEXT)->text_scale = 0.85f;
		}
		for (s = 0; s < mm->xy_series_count; s++) {
			const rvn_mm_xy_series_t* ser = &mm->xy_series[s];
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (s % 12u));
			if (ser->kind == RVN_MM_XY_BAR) {
				float group_h = slot_h * 0.68f;
				float bh = bar_series > 0 ? rvn_maxf(group_h / (float)bar_series - 2.0f * k, 4.0f * k) : group_h;
				for (i = 0; i < ser->count; i++) {
					float cy = plot_y + ((float)i + 0.5f) * slot_h;
					float by = cy - group_h * 0.5f + (float)bar_idx * (group_h / (float)bar_series) + 1.0f * k;
					float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
					float px = plot_x + plot_w * frac;
					float rx = rvn_minf(px, x_zero);
					float rw = rvn_maxf(fabsf(px - x_zero), 2.0f * k);
					rvn_mm_add_shape(mm, RVN_MM_ROUND, rx, by, rw, bh, col, RVN_MM_C_BACKGROUND)->stroke_width = 0.8f * k;
				}
				bar_idx++;
			} else if (ser->count > 0) {
				uint32_t start = mm->point_count;
				for (i = 0; i < ser->count; i++) {
					float cy = plot_y + ((float)i + 0.5f) * slot_h;
					float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
					rvn_mm_add_point(mm, plot_x + plot_w * frac, cy);
				}
				if (ser->count >= 2) {
					rvn_mm_item_t* path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
					path->first_point = start;
					path->point_count = ser->count;
					path->line = RVN_MM_LINE_SOLID;
					path->stroke = col;
					path->stroke_width = 2.4f * k;
				}
				for (i = 0; i < ser->count; i++) {
					float cy = plot_y + ((float)i + 0.5f) * slot_h;
					float frac = rvn_clampf((float)((ser->values[i] - vmin) / (vmax - vmin)), 0.0f, 1.0f);
					float d = 8.0f * k;
					rvn_mm_add_shape(mm, RVN_MM_CIRCLE, plot_x + plot_w * frac - d * 0.5f, cy - d * 0.5f, d, d, col, RVN_MM_C_BACKGROUND)->stroke_width = 1.5f * k;
				}
			}
		}
		if (mm->xy_y_title && mm->xy_y_title[0]) {
			rvn_mm_block_t yb = rvn_mm_text_block(m, mm->xy_y_title, 0.0f, R_TRUE, 0.90f, &text);
			rvn_mm_item_t* yt = rvn_mm_add_text(mm, text.data, plot_x, plot_y + plot_h + m->line_height + 12.0f * k, plot_w, yb.h, 0.5f, RVN_MM_C_TEXT);
			yt->bold = 1;
			yt->text_scale = 0.90f;
		}
	}

	rvn_free(text.data);
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  Timelines
 * ------------------------------------------------------------------------- */

void rvn_mm_layout_timeline(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 12.0f * k;
	float top = 0.0f, gap = 18.0f * k, col_x = 0.0f;
	float spine_y, period_y, events_top;
	float* col_w = NULL;
	float* col_left = NULL;
	float* period_h = NULL;
	float max_period_h = m->line_height + 18.0f * k;
	int has_sections = mm->cluster_count > 0;
	uint32_t i, j;
	rvn_text_t text = { NULL, 0, 0 };

	if (mm->tl_period_count == 0) {
		if (mm->title && mm->title[0]) {
			rvn_mm_block_t b = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
			rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, 0.0f, 0.0f, rvn_maxf(320.0f * k, b.w), b.h, 0.5f, RVN_MM_C_TEXT);
			ti->bold = 1;
			ti->text_scale = 1.15f;
		}
		rvn_free(text.data);
		rvn_mm_fit(mm, margin);
		return;
	}

	col_w = (float*)rvn_alloc(sizeof(float) * mm->tl_period_count);
	col_left = (float*)rvn_alloc(sizeof(float) * mm->tl_period_count);
	period_h = (float*)rvn_alloc(sizeof(float) * mm->tl_period_count);

	/* Measure each column width & period box height */
	for (i = 0; i < mm->tl_period_count; i++) {
		const rvn_mm_tl_period_t* p = &mm->tl_periods[i];
		rvn_mm_block_t pb = rvn_mm_text_block(m, p->label, 180.0f * k, R_TRUE, 0.96f, &text);
		float w = rvn_maxf(pb.w + 28.0f * k, 130.0f * k);
		for (j = 0; j < p->event_count; j++) {
			rvn_mm_block_t eb = rvn_mm_text_block(m, p->events[j], 180.0f * k, R_FALSE, 0.88f, &text);
			w = rvn_maxf(w, eb.w + 24.0f * k);
		}
		col_w[i] = rvn_minf(w, 210.0f * k);
		col_left[i] = col_x;
		col_x += col_w[i] + gap;
		period_h[i] = pb.h + 16.0f * k;
		max_period_h = rvn_maxf(max_period_h, period_h[i]);
	}
	col_x -= gap;

	/* Title */
	if (mm->title && mm->title[0]) {
		rvn_mm_block_t tb = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
		rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, 0.0f, 0.0f, rvn_maxf(col_x, tb.w), tb.h, 0.5f, RVN_MM_C_TEXT);
		ti->bold = 1;
		ti->text_scale = 1.15f;
		top = tb.h + 16.0f * k;
	}

	/* Section header banners spanning consecutive periods in the same section */
	if (has_sections) {
		float sec_h = m->line_height + 14.0f * k;
		uint32_t cur = 0;
		while (cur < mm->tl_period_count) {
			int sec = mm->tl_periods[cur].section;
			uint32_t run = cur;
			while (run < mm->tl_period_count && mm->tl_periods[run].section == sec) run++;
			if (sec >= 0 && (uint32_t)sec < mm->cluster_count) {
				float sx = col_left[cur];
				float sw = (col_left[run - 1] + col_w[run - 1]) - sx;
				uint8_t accent = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)sec % 12u));
				rvn_mm_item_t* banner = rvn_mm_add_shape(mm, RVN_MM_ROUND, sx, top, sw, sec_h, RVN_MM_C_CLUSTER, accent);
				rvn_mm_item_t* st;
				rvn_mm_block_t sb;
				banner->stroke_width = 1.8f * k;
				sb = rvn_mm_text_block(m, mm->clusters[sec].title, sw - 16.0f * k, R_TRUE, 0.94f, &text);
				st = rvn_mm_add_text(mm, text.data, sx + 8.0f * k, top + (sec_h - sb.h) * 0.5f, sw - 16.0f * k, sb.h, 0.5f, RVN_MM_C_TEXT);
				st->bold = 1;
				st->text_scale = 0.94f;
				mm->clusters[sec].x = sx;
				mm->clusters[sec].y = top;
				mm->clusters[sec].w = sw;
				mm->clusters[sec].h = sec_h;
			}
			cur = run;
		}
		top += sec_h + 18.0f * k;
	}

	spine_y = top + 8.0f * k;
	period_y = spine_y + 16.0f * k;
	events_top = period_y + max_period_h + 16.0f * k;

	/* Horizontal timeline spine with arrow */
	{
		float sx0 = col_left[0] + col_w[0] * 0.5f - 16.0f * k;
		float sx1 = col_left[mm->tl_period_count - 1] + col_w[mm->tl_period_count - 1] * 0.5f + 28.0f * k;
		rvn_mm_item_t* spine = rvn_mm_add_line(mm, sx0, spine_y, sx1, spine_y, RVN_MM_LINE_SOLID, RVN_MM_C_LINE);
		spine->stroke_width = 2.4f * k;
		spine->head_end = RVN_MM_HEAD_ARROW;
	}

	/* Period cards, spine dots, and stacked event cards */
	for (i = 0; i < mm->tl_period_count; i++) {
		const rvn_mm_tl_period_t* p = &mm->tl_periods[i];
		float x0 = col_left[i];
		float w = col_w[i];
		float cx = x0 + w * 0.5f;
		uint8_t accent = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)(p->section >= 0 ? p->section : (int)i) % 12u));
		float dot_d = 12.0f * k;
		rvn_mm_item_t* card;
		rvn_mm_item_t* ptext;
		rvn_mm_block_t pb;
		float ey = events_top;

		/* Vertical connector from spine to period card */
		rvn_mm_add_line(mm, cx, spine_y + dot_d * 0.5f, cx, period_y, RVN_MM_LINE_SOLID, accent)->stroke_width = 1.6f * k;
		/* Dot on the spine */
		rvn_mm_add_shape(mm, RVN_MM_CIRCLE, cx - dot_d * 0.5f, spine_y - dot_d * 0.5f, dot_d, dot_d, accent, RVN_MM_C_BACKGROUND)->stroke_width = 2.0f * k;

		/* Period card */
		card = rvn_mm_add_shape(mm, RVN_MM_ROUND, x0, period_y, w, max_period_h, RVN_MM_C_NODE, accent);
		card->stroke_width = 1.8f * k;
		pb = rvn_mm_text_block(m, p->label, w - 16.0f * k, R_TRUE, 0.96f, &text);
		ptext = rvn_mm_add_text(mm, text.data, x0 + 8.0f * k, period_y + (max_period_h - pb.h) * 0.5f, w - 16.0f * k, pb.h, 0.5f, RVN_MM_C_TEXT);
		ptext->bold = 1;
		ptext->text_scale = 0.96f;

		if (i < mm->node_count) {
			mm->nodes[i].x = cx;
			mm->nodes[i].y = period_y + max_period_h * 0.5f;
			mm->nodes[i].w = w;
			mm->nodes[i].h = max_period_h;
		}

		/* Vertical stem & stacked event cards */
		if (p->event_count > 0) {
			float last_y = period_y + max_period_h;
			for (j = 0; j < p->event_count; j++) {
				rvn_mm_block_t eb = rvn_mm_text_block(m, p->events[j], w - 20.0f * k, R_FALSE, 0.88f, &text);
				float eh = eb.h + 14.0f * k;
				rvn_mm_item_t* stem = rvn_mm_add_line(mm, cx, last_y, cx, ey, RVN_MM_LINE_DOTTED, RVN_MM_C_LINE);
				rvn_mm_item_t* ev = rvn_mm_add_shape(mm, RVN_MM_ROUND, x0, ey, w, eh, RVN_MM_C_CLUSTER, accent);
				rvn_mm_item_t* et = rvn_mm_add_text(mm, text.data, x0 + 10.0f * k, ey + 7.0f * k, w - 20.0f * k, eb.h, 0.5f, RVN_MM_C_TEXT);
				stem->stroke_width = 1.2f * k;
				ev->stroke_width = 1.1f * k;
				et->text_scale = 0.88f;
				last_y = ey + eh;
				ey = last_y + 10.0f * k;
			}
		}
	}

	rvn_free(col_w);
	rvn_free(col_left);
	rvn_free(period_h);
	rvn_free(text.data);
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  Git graphs
 * ------------------------------------------------------------------------- */

void rvn_mm_layout_gitgraph(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 14.0f * k;
	float top = 0.0f;
	uint32_t bcount = mm->git_branch_count, ccount = mm->git_commit_count;
	uint32_t i, j;
	int vertical = mm->direction == 'T' || mm->direction == 'B';
	int reverse_axis = mm->direction == 'B';
	int* sorted = NULL;
	int* lane_of = NULL;
	float* cx = NULL;
	float* cy = NULL;
	float* lane_pos = NULL;
	float pill_max_w = 72.0f * k;
	float commit_d = 16.0f * k;
	float lane_step = 66.0f * k;
	float commit_step = 68.0f * k;
	rvn_text_t text = { NULL, 0, 0 };

	if (bcount == 0) {
		rvn_mm_fit(mm, margin);
		return;
	}

	sorted = (int*)rvn_alloc(sizeof(int) * bcount);
	lane_of = (int*)rvn_alloc(sizeof(int) * bcount);
	lane_pos = (float*)rvn_alloc(sizeof(float) * bcount);
	for (i = 0; i < bcount; i++) sorted[i] = (int)i;
	/* Stable insertion sort by branch order */
	for (i = 1; i < bcount; i++) {
		int cur = sorted[i];
		int pos = (int)i - 1;
		while (pos >= 0 && mm->git_branches[sorted[pos]].order > mm->git_branches[cur].order) {
			sorted[pos + 1] = sorted[pos];
			pos--;
		}
		sorted[pos + 1] = cur;
	}
	for (i = 0; i < bcount; i++) {
		lane_of[sorted[i]] = (int)i;
		{
			float lw = rvn_mm_width(m, mm->git_branches[i].name, (int)strlen(mm->git_branches[i].name), R_TRUE) * 0.90f + 26.0f * k;
			pill_max_w = rvn_maxf(pill_max_w, lw);
		}
	}
	pill_max_w = rvn_minf(pill_max_w, 160.0f * k);

	if (mm->title && mm->title[0]) {
		rvn_mm_block_t tb = rvn_mm_text_block(m, mm->title, 0.0f, R_TRUE, 1.15f, &text);
		float span_w = vertical ? (float)bcount * rvn_maxf(pill_max_w + 18.0f * k, 110.0f * k) : pill_max_w + (float)(ccount > 0 ? ccount : 2u) * commit_step;
		rvn_mm_item_t* ti = rvn_mm_add_text(mm, text.data, 0.0f, 0.0f, rvn_maxf(span_w, tb.w), tb.h, 0.5f, RVN_MM_C_TEXT);
		ti->bold = 1;
		ti->text_scale = 1.15f;
		top = tb.h + 18.0f * k;
	}

	if (ccount > 0) {
		cx = (float*)rvn_alloc(sizeof(float) * ccount);
		cy = (float*)rvn_alloc(sizeof(float) * ccount);
	}

	if (!vertical) {
		/* Horizontal left-to-right git graph */
		float start_x = pill_max_w + 38.0f * k;
		float rail_end_x = start_x + (float)(ccount > 0 ? ccount - 1u : 0u) * commit_step + 24.0f * k;
		float pill_h = m->line_height + 10.0f * k;

		for (i = 0; i < bcount; i++) lane_pos[i] = top + 24.0f * k + (float)i * lane_step;
		for (i = 0; i < ccount; i++) {
			int lane = lane_of[mm->git_commits[i].branch];
			cx[i] = start_x + (float)i * commit_step;
			cy[i] = lane_pos[lane];
		}

		/* Branch pills & subtle lane guide rails */
		for (i = 0; i < bcount; i++) {
			int bidx = sorted[i];
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (i % 12u));
			float ly = lane_pos[i];
			rvn_mm_item_t* guide = rvn_mm_add_line(mm, pill_max_w + 6.0f * k, ly, rail_end_x, ly, RVN_MM_LINE_DOTTED, RVN_MM_C_CLUSTER_BORDER);
			rvn_mm_item_t* pill = rvn_mm_add_shape(mm, RVN_MM_ROUND, 0.0f, ly - pill_h * 0.5f, pill_max_w, pill_h, RVN_MM_C_NODE, col);
			rvn_mm_item_t* bt;
			guide->stroke_width = 0.8f * k;
			pill->stroke_width = 2.0f * k;
			rvn_mm_add_shape(mm, RVN_MM_CIRCLE, 8.0f * k, ly - 4.0f * k, 8.0f * k, 8.0f * k, col, RVN_MM_C_NONE)->stroke_width = 0.0f;
			bt = rvn_mm_add_text(mm, mm->git_branches[bidx].name, 20.0f * k, ly - m->line_height * 0.45f, pill_max_w - 24.0f * k, m->line_height * 0.90f, 0.0f, RVN_MM_C_TEXT);
			bt->bold = 1;
			bt->text_scale = 0.90f;
		}

		/* Commit parent & merge/cherry-pick connections */
		for (i = 0; i < ccount; i++) {
			const rvn_mm_git_commit_t* c = &mm->git_commits[i];
			uint8_t bcol = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)lane_of[c->branch] % 12u));
			if (c->parent1 >= 0 && (uint32_t)c->parent1 < ccount) {
				float x0 = cx[c->parent1], y0 = cy[c->parent1], x1 = cx[i], y1 = cy[i];
				uint32_t pstart = mm->point_count;
				rvn_mm_item_t* path;
				rvn_mm_add_point(mm, x0, y0);
				if (fabsf(y1 - y0) < 0.5f) {
					rvn_mm_add_point(mm, x1, y1);
				} else {
					float midx = x0 + (x1 - x0) * 0.5f;
					rvn_mm_add_cubic(mm, x0, y0, midx, y0, midx, y1, x1, y1);
				}
				path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
				path->first_point = pstart;
				path->point_count = mm->point_count - pstart;
				path->line = RVN_MM_LINE_SOLID;
				path->stroke = bcol;
				path->stroke_width = 2.8f * k;
			}
			if (c->parent2 >= 0 && (uint32_t)c->parent2 < ccount) {
				float x0 = cx[c->parent2], y0 = cy[c->parent2], x1 = cx[i], y1 = cy[i];
				uint8_t mcol = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)lane_of[mm->git_commits[c->parent2].branch] % 12u));
				uint32_t pstart = mm->point_count;
				rvn_mm_item_t* path;
				rvn_mm_add_point(mm, x0, y0);
				if (fabsf(y1 - y0) < 0.5f) {
					float arc_y = y0 - 20.0f * k;
					rvn_mm_add_cubic(mm, x0, y0, x0 + (x1 - x0) * 0.3f, arc_y, x0 + (x1 - x0) * 0.7f, arc_y, x1, y1);
				} else {
					float midx = x0 + (x1 - x0) * 0.5f;
					rvn_mm_add_cubic(mm, x0, y0, midx, y0, midx, y1, x1, y1);
				}
				path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
				path->first_point = pstart;
				path->point_count = mm->point_count - pstart;
				path->line = c->op == RVN_MM_GIT_OP_CHERRY_PICK ? RVN_MM_LINE_DOTTED : RVN_MM_LINE_SOLID;
				path->stroke = mcol;
				path->stroke_width = c->op == RVN_MM_GIT_OP_CHERRY_PICK ? 2.0f * k : 2.6f * k;
				if (c->op == RVN_MM_GIT_OP_CHERRY_PICK) path->head_end = RVN_MM_HEAD_ARROW;
			}
		}
	} else {
		/* Vertical top-to-bottom / bottom-to-top git graph */
		float col_step = rvn_maxf(pill_max_w + 18.0f * k, 110.0f * k);
		float pill_h = m->line_height + 10.0f * k;
		float start_y = top + pill_h + 34.0f * k;
		float rail_end_y = start_y + (float)(ccount > 0 ? ccount - 1u : 0u) * commit_step + 24.0f * k;

		for (i = 0; i < bcount; i++) lane_pos[i] = pill_max_w * 0.5f + (float)i * col_step;
		for (i = 0; i < ccount; i++) {
			int lane = lane_of[mm->git_commits[i].branch];
			uint32_t row = reverse_axis ? (ccount - 1u - i) : i;
			cx[i] = lane_pos[lane];
			cy[i] = start_y + (float)row * commit_step;
		}
		for (i = 0; i < bcount; i++) {
			int bidx = sorted[i];
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + (i % 12u));
			float lx = lane_pos[i];
			rvn_mm_item_t* guide = rvn_mm_add_line(mm, lx, top + pill_h + 4.0f * k, lx, rail_end_y, RVN_MM_LINE_DOTTED, RVN_MM_C_CLUSTER_BORDER);
			rvn_mm_item_t* pill = rvn_mm_add_shape(mm, RVN_MM_ROUND, lx - pill_max_w * 0.5f, top, pill_max_w, pill_h, RVN_MM_C_NODE, col);
			rvn_mm_item_t* bt;
			guide->stroke_width = 0.8f * k;
			pill->stroke_width = 2.0f * k;
			bt = rvn_mm_add_text(mm, mm->git_branches[bidx].name, lx - pill_max_w * 0.5f + 8.0f * k, top + (pill_h - m->line_height * 0.90f) * 0.5f,
				pill_max_w - 16.0f * k, m->line_height * 0.90f, 0.5f, RVN_MM_C_TEXT);
			bt->bold = 1;
			bt->text_scale = 0.90f;
		}
		for (i = 0; i < ccount; i++) {
			const rvn_mm_git_commit_t* c = &mm->git_commits[i];
			uint8_t bcol = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)lane_of[c->branch] % 12u));
			if (c->parent1 >= 0 && (uint32_t)c->parent1 < ccount) {
				float x0 = cx[c->parent1], y0 = cy[c->parent1], x1 = cx[i], y1 = cy[i];
				uint32_t pstart = mm->point_count;
				rvn_mm_item_t* path;
				rvn_mm_add_point(mm, x0, y0);
				if (fabsf(x1 - x0) < 0.5f) rvn_mm_add_point(mm, x1, y1);
				else {
					float midy = y0 + (y1 - y0) * 0.5f;
					rvn_mm_add_cubic(mm, x0, y0, x0, midy, x1, midy, x1, y1);
				}
				path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
				path->first_point = pstart;
				path->point_count = mm->point_count - pstart;
				path->line = RVN_MM_LINE_SOLID;
				path->stroke = bcol;
				path->stroke_width = 2.8f * k;
			}
			if (c->parent2 >= 0 && (uint32_t)c->parent2 < ccount) {
				float x0 = cx[c->parent2], y0 = cy[c->parent2], x1 = cx[i], y1 = cy[i];
				uint8_t mcol = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)lane_of[mm->git_commits[c->parent2].branch] % 12u));
				uint32_t pstart = mm->point_count;
				rvn_mm_item_t* path;
				float midy = y0 + (y1 - y0) * 0.5f;
				rvn_mm_add_point(mm, x0, y0);
				rvn_mm_add_cubic(mm, x0, y0, x0, midy, x1, midy, x1, y1);
				path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
				path->first_point = pstart;
				path->point_count = mm->point_count - pstart;
				path->line = c->op == RVN_MM_GIT_OP_CHERRY_PICK ? RVN_MM_LINE_DOTTED : RVN_MM_LINE_SOLID;
				path->stroke = mcol;
				path->stroke_width = c->op == RVN_MM_GIT_OP_CHERRY_PICK ? 2.0f * k : 2.6f * k;
				if (c->op == RVN_MM_GIT_OP_CHERRY_PICK) path->head_end = RVN_MM_HEAD_ARROW;
			}
		}
	}

	/* Commit dots, special commit markers, ID labels, and tag badges */
	for (i = 0; i < ccount; i++) {
		const rvn_mm_git_commit_t* c = &mm->git_commits[i];
		uint8_t bcol = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)lane_of[c->branch] % 12u));
		float x = cx[i], y = cy[i];
		float r = commit_d * 0.5f;
		if (c->type == RVN_MM_GIT_HIGHLIGHT) {
			rvn_mm_add_shape(mm, RVN_MM_RECT, x - r - 2.0f * k, y - r - 2.0f * k, commit_d + 4.0f * k, commit_d + 4.0f * k, RVN_MM_C_BACKGROUND, bcol)->stroke_width = 2.4f * k;
			rvn_mm_add_shape(mm, RVN_MM_RECT, x - r * 0.58f, y - r * 0.58f, r * 1.16f, r * 1.16f, bcol, RVN_MM_C_NONE)->stroke_width = 0.0f;
		} else if (c->op == RVN_MM_GIT_OP_MERGE) {
			rvn_mm_add_shape(mm, RVN_MM_CIRCLE, x - r - 1.5f * k, y - r - 1.5f * k, commit_d + 3.0f * k, commit_d + 3.0f * k, RVN_MM_C_BACKGROUND, bcol)->stroke_width = 2.4f * k;
			rvn_mm_add_shape(mm, RVN_MM_CIRCLE, x - r * 0.45f, y - r * 0.45f, r * 0.9f, r * 0.9f, bcol, RVN_MM_C_NONE)->stroke_width = 0.0f;
		} else {
			rvn_mm_add_shape(mm, RVN_MM_CIRCLE, x - r, y - r, commit_d, commit_d, bcol, RVN_MM_C_BACKGROUND)->stroke_width = 2.0f * k;
			if (c->type == RVN_MM_GIT_REVERSE) {
				float cr = r * 0.48f;
				rvn_mm_add_line(mm, x - cr, y - cr, x + cr, y + cr, RVN_MM_LINE_SOLID, RVN_MM_C_BACKGROUND)->stroke_width = 2.0f * k;
				rvn_mm_add_line(mm, x - cr, y + cr, x + cr, y - cr, RVN_MM_LINE_SOLID, RVN_MM_C_BACKGROUND)->stroke_width = 2.0f * k;
			}
		}

		/* Commit ID label */
		if (c->id && c->id[0]) {
			float lw = rvn_mm_width(m, c->id, (int)strlen(c->id), R_FALSE) * 0.78f + 6.0f * k;
			float lh = m->line_height * 0.78f;
			float lx = vertical ? x + r + 8.0f * k : x - lw * 0.5f;
			float ly = vertical ? y - lh * 0.5f : y + r + 6.0f * k;
			rvn_mm_item_t* id_lbl = rvn_mm_add_text(mm, c->id, lx, ly, lw, lh, vertical ? 0.0f : 0.5f, RVN_MM_C_TEXT);
			id_lbl->text_scale = 0.78f;
		}

		/* Tag pill badge */
		if (c->tag && c->tag[0]) {
			float tw = rvn_mm_width(m, c->tag, (int)strlen(c->tag), R_TRUE) * 0.76f + 12.0f * k;
			float th = m->line_height * 0.78f + 4.0f * k;
			float tx = vertical ? x - r - tw - 8.0f * k : x - tw * 0.5f;
			float ty = vertical ? y - th * 0.5f : y - r - th - 7.0f * k;
			rvn_mm_item_t* tag_box = rvn_mm_add_shape(mm, RVN_MM_ROUND, tx, ty, tw, th, RVN_MM_C_NOTE, RVN_MM_C_NOTE_BORDER);
			rvn_mm_item_t* tag_txt = rvn_mm_add_text(mm, c->tag, tx + 4.0f * k, ty + 2.0f * k, tw - 8.0f * k, th - 4.0f * k, 0.5f, RVN_MM_C_NOTE_TEXT);
			tag_box->stroke_width = 1.2f * k;
			tag_txt->bold = 1;
			tag_txt->text_scale = 0.76f;
		}

		if (i < mm->node_count) {
			mm->nodes[i].x = x;
			mm->nodes[i].y = y;
			mm->nodes[i].w = commit_d;
			mm->nodes[i].h = commit_d;
		}
	}

	rvn_free(sorted);
	rvn_free(lane_of);
	rvn_free(lane_pos);
	rvn_free(cx);
	rvn_free(cy);
	rvn_free(text.data);
	(void)j;
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  Mindmaps (iterative balanced two-sided radial-horizontal tree)
 * ------------------------------------------------------------------------- */

void rvn_mm_layout_mindmap(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f, margin = 16.0f * k;
	float gap_x = 38.0f * k, gap_y = 12.0f * k;
	uint32_t n = mm->mind_node_count, i;
	uint32_t* first_child = NULL;
	uint32_t* child_count = NULL;
	uint32_t* cursor = NULL;
	uint32_t* children = NULL;
	int* depth = NULL;
	int* side = NULL;
	float* nw = NULL;
	float* nh = NULL;
	float* sub_h = NULL;
	float* nx = NULL;
	float* ny = NULL;
	rvn_text_t* wrapped = NULL;

	if (n == 0) {
		rvn_mm_fit(mm, margin);
		return;
	}

	first_child = (uint32_t*)rvn_calloc(sizeof(uint32_t) * n);
	child_count = (uint32_t*)rvn_calloc(sizeof(uint32_t) * n);
	cursor = (uint32_t*)rvn_calloc(sizeof(uint32_t) * n);
	children = (uint32_t*)rvn_calloc(sizeof(uint32_t) * n);
	depth = (int*)rvn_calloc(sizeof(int) * n);
	side = (int*)rvn_calloc(sizeof(int) * n);
	nw = (float*)rvn_calloc(sizeof(float) * n);
	nh = (float*)rvn_calloc(sizeof(float) * n);
	sub_h = (float*)rvn_calloc(sizeof(float) * n);
	nx = (float*)rvn_calloc(sizeof(float) * n);
	ny = (float*)rvn_calloc(sizeof(float) * n);
	wrapped = (rvn_text_t*)rvn_calloc(sizeof(rvn_text_t) * n);

	/* 1. Build CSR child lists and depths (parent < i is invariant) */
	for (i = 1; i < n; i++) {
		int p = mm->mind_nodes[i].parent;
		if (p >= 0 && (uint32_t)p < i) {
			child_count[p]++;
			depth[i] = depth[p] + 1;
		}
	}
	{
		uint32_t total = 0;
		for (i = 0; i < n; i++) {
			first_child[i] = total;
			cursor[i] = total;
			total += child_count[i];
		}
		for (i = 1; i < n; i++) {
			int p = mm->mind_nodes[i].parent;
			if (p >= 0 && (uint32_t)p < i) children[cursor[p]++] = i;
		}
	}

	/* 2. Assign left (-1) and right (+1) sides evenly at depth 1 */
	{
		uint32_t root_kids = child_count[0];
		uint32_t right_half = root_kids <= 1 ? root_kids : (root_kids + 1u) / 2u;
		uint32_t c;
		for (c = 0; c < root_kids; c++) {
			uint32_t ch = children[first_child[0] + c];
			side[ch] = c < right_half ? 1 : -1;
		}
		for (i = 1; i < n; i++) {
			int p = mm->mind_nodes[i].parent;
			if (p > 0 && (uint32_t)p < i) side[i] = side[p];
		}
	}

	/* 3. Measure every node box */
	for (i = 0; i < n; i++) {
		float scale = depth[i] == 0 ? 1.12f : (depth[i] == 1 ? 0.98f : 0.90f);
		int bold = depth[i] <= 1 ? R_TRUE : R_FALSE;
		rvn_mm_block_t b = rvn_mm_text_block(m, mm->mind_nodes[i].label, 190.0f * k, bold, scale, &wrapped[i]);
		rvn_mm_shape_size(mm->mind_nodes[i].shape, rvn_maxf(b.w, 28.0f * k), rvn_maxf(b.h, m->line_height * scale), k, &nw[i], &nh[i]);
	}

	/* 4. Bottom-up subtree heights (iterative reverse pass: zero recursion!) */
	for (i = n; i-- > 0;) {
		float sum = 0.0f;
		uint32_t c;
		for (c = 0; c < child_count[i]; c++) {
			uint32_t ch = children[first_child[i] + c];
			if (c > 0) sum += gap_y;
			sum += sub_h[ch];
		}
		sub_h[i] = rvn_maxf(nh[i], sum);
	}

	/* 5. Top-down placement */
	nx[0] = 0.0f;
	ny[0] = 0.0f;
	/* Place root's right side and left side independently, each centered vertically around y = 0 */
	{
		int pass_side;
		for (pass_side = 1; pass_side >= -1; pass_side -= 2) {
			float total_h = 0.0f, cur_y;
			int count = 0;
			uint32_t c;
			for (c = 0; c < child_count[0]; c++) {
				uint32_t ch = children[first_child[0] + c];
				if (side[ch] != pass_side) continue;
				if (count > 0) total_h += gap_y * 1.4f;
				total_h += sub_h[ch];
				count++;
			}
			cur_y = -total_h * 0.5f;
			for (c = 0; c < child_count[0]; c++) {
				uint32_t ch = children[first_child[0] + c];
				if (side[ch] != pass_side) continue;
				nx[ch] = (float)pass_side * (nw[0] * 0.5f + gap_x * 1.25f + nw[ch] * 0.5f);
				ny[ch] = cur_y + sub_h[ch] * 0.5f;
				cur_y += sub_h[ch] + gap_y * 1.4f;
			}
		}
	}
	/* Place all descendants depth >= 2 */
	for (i = 1; i < n; i++) {
		float total_h = 0.0f, cur_y;
		uint32_t c;
		if (child_count[i] == 0) continue;
		for (c = 0; c < child_count[i]; c++) {
			uint32_t ch = children[first_child[i] + c];
			if (c > 0) total_h += gap_y;
			total_h += sub_h[ch];
		}
		cur_y = ny[i] - total_h * 0.5f;
		for (c = 0; c < child_count[i]; c++) {
			uint32_t ch = children[first_child[i] + c];
			nx[ch] = nx[i] + (float)side[i] * (nw[i] * 0.5f + gap_x + nw[ch] * 0.5f);
			ny[ch] = cur_y + sub_h[ch] * 0.5f;
			cur_y += sub_h[ch] + gap_y;
		}
	}

	/* 6. Draw smooth branch connectors first */
	for (i = 1; i < n; i++) {
		int p = mm->mind_nodes[i].parent;
		if (p < 0 || (uint32_t)p >= n) continue;
		{
			float s = (float)(side[i] != 0 ? side[i] : 1);
			float x0 = nx[p] + s * nw[p] * 0.5f;
			float y0 = ny[p];
			float x1 = nx[i] - s * nw[i] * 0.5f;
			float y1 = ny[i];
			float midx = (x0 + x1) * 0.5f;
			uint8_t col = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)(mm->mind_nodes[i].color_idx >= 0 ? mm->mind_nodes[i].color_idx : 0) % 12u));
			uint32_t pstart = mm->point_count;
			rvn_mm_item_t* path;
			rvn_mm_add_point(mm, x0, y0);
			rvn_mm_add_cubic(mm, x0, y0, midx, y0, midx, y1, x1, y1);
			path = rvn_mm_add_item(mm, RVN_MM_ITEM_PATH);
			path->first_point = pstart;
			path->point_count = mm->point_count - pstart;
			path->line = RVN_MM_LINE_SOLID;
			path->stroke = col;
			path->stroke_width = (depth[i] == 1 ? 2.6f : 1.8f) * k;
			if (i - 1u < mm->edge_count) {
				mm->edges[i - 1u].first_point = pstart;
				mm->edges[i - 1u].point_count = path->point_count;
			}
		}
	}

	/* 7. Draw nodes on top of connectors */
	for (i = 0; i < n; i++) {
		const rvn_mm_mind_node_t* mn = &mm->mind_nodes[i];
		float scale = depth[i] == 0 ? 1.12f : (depth[i] == 1 ? 0.98f : 0.90f);
		uint8_t branch_col = (uint8_t)(RVN_MM_C_SLICE + ((uint32_t)(mn->color_idx >= 0 ? mn->color_idx : 0) % 12u));
		uint8_t fill = depth[i] == 0 ? RVN_MM_C_ACCENT : (depth[i] == 1 ? RVN_MM_C_NODE : RVN_MM_C_CLUSTER);
		uint8_t stroke = depth[i] == 0 ? RVN_MM_C_ACCENT : branch_col;
		uint8_t text_c = depth[i] == 0 ? RVN_MM_C_ACCENT_TEXT : RVN_MM_C_TEXT;
		rvn_mm_item_t* item = rvn_mm_add_shape(mm, mn->shape, nx[i] - nw[i] * 0.5f, ny[i] - nh[i] * 0.5f, nw[i], nh[i], fill, stroke);
		item->text = text_c;
		item->bold = depth[i] <= 1 ? 1 : 0;
		item->text_scale = scale;
		item->stroke_width = (depth[i] <= 1 ? 2.2f : 1.4f) * k;
		rvn_mm_item_set_text(mm, item, wrapped[i].data, -1);
		if (i < mm->node_count) {
			mm->nodes[i].x = nx[i];
			mm->nodes[i].y = ny[i];
			mm->nodes[i].w = nw[i];
			mm->nodes[i].h = nh[i];
		}
	}

	for (i = 0; i < n; i++) rvn_free(wrapped[i].data);
	rvn_free(wrapped);
	rvn_free(first_child);
	rvn_free(child_count);
	rvn_free(cursor);
	rvn_free(children);
	rvn_free(depth);
	rvn_free(side);
	rvn_free(nw);
	rvn_free(nh);
	rvn_free(sub_h);
	rvn_free(nx);
	rvn_free(ny);
	rvn_mm_fit(mm, margin);
}

/* ---------------------------------------------------------------------------
 *  Errors
 * ------------------------------------------------------------------------- */

void rvn_mm_layout_error(rvn_mm_t* mm, const rvn_mm_measure_t* m) {
	float k = m->size / 14.0f;
	rvn_text_t message = { NULL, 0, 0 };
	rvn_text_t wrapped = { NULL, 0, 0 };
	rvn_mm_block_t block;
	rvn_mm_item_t* item;
	rvn_text_printf(&message, "Syntax error in the Mermaid diagram\nLine %d: %s", mm->error_line, mm->error ? mm->error : "");
	if (mm->error_text && mm->error_text[0]) rvn_text_printf(&message, "\n%d | %s", mm->error_line, mm->error_text);
	block = rvn_mm_text_block(m, message.data, 520.0f * k, R_FALSE, 1.0f, &wrapped);
	item = rvn_mm_add_shape(mm, RVN_MM_ERROR, 0.0f, 0.0f, block.w + 28.0f * k, block.h + 20.0f * k, RVN_MM_C_ERROR, RVN_MM_C_ERROR_BORDER);
	item->text = RVN_MM_C_ERROR_TEXT;
	item->align = 0.0f;
	rvn_mm_item_set_text(mm, item, wrapped.data, -1);
	rvn_free(message.data);
	rvn_free(wrapped.data);
	rvn_mm_fit(mm, 2.0f * k);
}
