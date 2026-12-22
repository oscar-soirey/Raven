/**
 * Raven - core/regex.c
 * Regular expressions (regex.h): the pattern is read into a tree, the tree
 * into a program, and the program is run by threads that all advance by one
 * character together. Two threads at the same instruction are the same from
 * then on: only the one with the higher priority stays, so there are never
 * more threads than instructions.
 */

#include "regex.h"

#include <string.h>

/** The longest pattern, how deep its groups go, the largest count of {n,m}, the longest program. */
#define RVN_RX_MAX_PATTERN 4096
#define RVN_RX_MAX_DEPTH   100
#define RVN_RX_MAX_REPEAT  1000
#define RVN_RX_MAX_PROGRAM 10000
/** What writing the program may take: "(?:(?:(?:){1000}){1000}){1000}" writes nothing, a billion times. */
#define RVN_RX_MAX_WORK    200000

/* ---------------------------------------------------------------------------
 *  Characters
 * ------------------------------------------------------------------------- */

typedef enum rvn_rx_set_t { RVN_RX_RANGE = 0, RVN_RX_DIGIT, RVN_RX_WORD, RVN_RX_SPACE } rvn_rx_set_t;

/** A part of a class: a range of characters, or a set (\d, \w, \s), or all but that set. */
typedef struct rvn_rx_item_t {
	uint32_t low, high;
	uint8_t set;
	uint8_t negated;
} rvn_rx_item_t;

typedef struct rvn_rx_class_t {
	uint32_t first, count;
	int negated;
} rvn_rx_class_t;

/* (a letter outside ASCII is a character of a word, as for the double click and the whole words of the editor) */
static int rvn_rx_is_word(uint32_t c) {
	return c >= 0x80u || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
}

static int rvn_rx_in_set(rvn_rx_set_t set, uint32_t c) {
	switch (set) {
		case RVN_RX_DIGIT: return c >= '0' && c <= '9';
		case RVN_RX_WORD: return rvn_rx_is_word(c);
		case RVN_RX_SPACE: return c == ' ' || (c >= '\t' && c <= '\r') || c == 0xA0u || c == 0x202Fu || c == 0x3000u || (c >= 0x2000u && c <= 0x200Au);
		default: return R_FALSE;
	}
}

/* ---------------------------------------------------------------------------
 *  The tree
 * ------------------------------------------------------------------------- */

typedef enum rvn_rx_kind_t {
	RVN_RX_CHAR,     /* value: the character (in lower case when the case is ignored) */
	RVN_RX_ANY,
	RVN_RX_CLASS,    /* value: the class */
	RVN_RX_ASSERT,   /* value: rvn_rx_assert_t */
	RVN_RX_SEQUENCE, /* its children one after the other */
	RVN_RX_CHOICE,   /* one of its children */
	RVN_RX_REPEAT,   /* its child, min to max times (-1: no end) */
	RVN_RX_GROUP     /* its child; value: the number of the group, 0 when it is not kept */
} rvn_rx_kind_t;

typedef enum rvn_rx_assert_t {
	RVN_RX_LINE_START, RVN_RX_LINE_END, RVN_RX_EDGE, RVN_RX_NOT_EDGE,
	/** Not between two characters of a word (whole words). */
	RVN_RX_NOT_INSIDE
} rvn_rx_assert_t;

typedef struct rvn_rx_node_t {
	uint8_t kind;
	uint8_t lazy;
	uint32_t value;
	int min, max;
	int child, next;
} rvn_rx_node_t;

typedef enum rvn_rx_op_t { RVN_RX_OP_CHAR, RVN_RX_OP_ANY, RVN_RX_OP_CLASS, RVN_RX_OP_ASSERT, RVN_RX_OP_SPLIT, RVN_RX_OP_JUMP, RVN_RX_OP_SAVE, RVN_RX_OP_MATCH } rvn_rx_op_t;

/** SPLIT goes on at x first, then at y; the others at x (JUMP) or at the next one. */
typedef struct rvn_rx_inst_t {
	uint8_t op;
	uint32_t value;
	int x, y;
} rvn_rx_inst_t;

/** The threads that wait for a character: their instructions by priority, and where each saved its groups. */
typedef struct rvn_rx_list_t {
	int* pcs;
	int* saved;
	int count;
	/** mark[pc] == stamp: the instruction was reached at this place. */
	uint32_t* mark;
	uint32_t stamp;
} rvn_rx_list_t;

/** What is left to follow: an instruction, or (pc < 0) a slot to put back as it was. */
typedef struct rvn_rx_todo_t {
	int pc, slot, old;
} rvn_rx_todo_t;

struct rvn_regex_t {
	rvn_rx_inst_t* program;
	uint32_t program_count, program_cap;
	rvn_rx_class_t* classes;
	uint32_t class_count, class_cap;
	rvn_rx_item_t* items;
	uint32_t item_count, item_cap;
	uint32_t (*fold)(uint32_t);
	int groups;
	int slots;
	/** The bytes a match can start with: the others are passed over at once. */
	uint8_t first[256];
	rvn_rx_list_t lists[2];
	rvn_rx_todo_t* todo;
	uint32_t todo_cap;
};

typedef struct rvn_rx_parser_t {
	rvn_regex_t* regex;
	const char* at;
	const char* end;
	rvn_rx_node_t* nodes;
	uint32_t node_count, node_cap;
	int depth;
	int work;
	const char* error;
} rvn_rx_parser_t;

static int rvn_rx_fail(rvn_rx_parser_t* p, const char* error) {
	if (!p->error) p->error = error;
	return -1;
}

static int rvn_rx_node(rvn_rx_parser_t* p, rvn_rx_kind_t kind, uint32_t value) {
	rvn_rx_node_t* node;
	RVN_ARRAY_RESERVE(p->nodes, p->node_cap, p->node_count + 1);
	node = &p->nodes[p->node_count];
	memset(node, 0, sizeof(*node));
	node->kind = (uint8_t)kind;
	node->value = value;
	node->child = node->next = -1;
	return (int)p->node_count++;
}

static void rvn_rx_item(rvn_regex_t* regex, uint32_t low, uint32_t high, rvn_rx_set_t set, int negated) {
	rvn_rx_item_t* item;
	RVN_ARRAY_RESERVE(regex->items, regex->item_cap, regex->item_count + 1);
	item = &regex->items[regex->item_count++];
	item->low = low;
	item->high = high;
	item->set = (uint8_t)set;
	item->negated = (uint8_t)(negated != 0);
}

static uint32_t rvn_rx_class_begin(rvn_regex_t* regex, int negated) {
	rvn_rx_class_t* cls;
	RVN_ARRAY_RESERVE(regex->classes, regex->class_cap, regex->class_count + 1);
	cls = &regex->classes[regex->class_count];
	cls->first = regex->item_count;
	cls->count = 0;
	cls->negated = negated;
	return regex->class_count++;
}

static void rvn_rx_class_end(rvn_regex_t* regex, uint32_t index) {
	regex->classes[index].count = regex->item_count - regex->classes[index].first;
}

/* `digits` hexadecimal digits; R_FALSE when they are not there. */
static int rvn_rx_hex(rvn_rx_parser_t* p, int digits, uint32_t* out) {
	uint32_t value = 0;
	int i;
	if (p->end - p->at < digits) return R_FALSE;
	for (i = 0; i < digits; i++) {
		char c = p->at[i];
		uint32_t digit;
		if (c >= '0' && c <= '9') digit = (uint32_t)(c - '0');
		else if (c >= 'a' && c <= 'f') digit = (uint32_t)(c - 'a') + 10u;
		else if (c >= 'A' && c <= 'F') digit = (uint32_t)(c - 'A') + 10u;
		else return R_FALSE;
		value = value * 16u + digit;
	}
	p->at += digits;
	*out = value;
	return R_TRUE;
}

/*
 * What follows a backslash, inside a class or not: a set (returns it, with
 * `negated`), or a character (returns RVN_RX_RANGE, in `c`). -1: an error.
 */
static int rvn_rx_escape(rvn_rx_parser_t* p, uint32_t* c, int* negated) {
	*negated = R_FALSE;
	if (p->at >= p->end) return rvn_rx_fail(p, "Nothing after \\");
	*c = rvn_utf8_decode(&p->at, p->end);
	switch (*c) {
		case 'D': *negated = R_TRUE; return RVN_RX_DIGIT;
		case 'd': return RVN_RX_DIGIT;
		case 'W': *negated = R_TRUE; return RVN_RX_WORD;
		case 'w': return RVN_RX_WORD;
		case 'S': *negated = R_TRUE; return RVN_RX_SPACE;
		case 's': return RVN_RX_SPACE;
		case 't': *c = '\t'; return RVN_RX_RANGE;
		case 'n': *c = '\n'; return RVN_RX_RANGE;
		case 'r': *c = '\r'; return RVN_RX_RANGE;
		case 'f': *c = '\f'; return RVN_RX_RANGE;
		case 'v': *c = '\v'; return RVN_RX_RANGE;
		case 'x': return rvn_rx_hex(p, 2, c) ? RVN_RX_RANGE : rvn_rx_fail(p, "\\x needs two hexadecimal digits");
		case 'u': return rvn_rx_hex(p, 4, c) ? RVN_RX_RANGE : rvn_rx_fail(p, "\\u needs four hexadecimal digits");
		default:
			if (*c >= '0' && *c <= '9') return rvn_rx_fail(p, "Back references are not supported");
			/* (a letter that means nothing is a mistake; anything else stands for itself) */
			if ((*c >= 'a' && *c <= 'z') || (*c >= 'A' && *c <= 'Z')) return rvn_rx_fail(p, "Unknown escape");
			return RVN_RX_RANGE;
	}
}

static int rvn_rx_parse_class(rvn_rx_parser_t* p) {
	rvn_regex_t* regex = p->regex;
	uint32_t cls;
	int first = R_TRUE, negated = R_FALSE;
	if (p->at < p->end && *p->at == '^') {
		negated = R_TRUE;
		p->at++;
	}
	cls = rvn_rx_class_begin(regex, negated);
	for (;; first = R_FALSE) {
		uint32_t low, high;
		int set = RVN_RX_RANGE, minus = R_FALSE;
		if (p->at >= p->end) return rvn_rx_fail(p, "Missing ]");
		/* (a ] that comes first is a character) */
		if (*p->at == ']' && !first) break;
		low = rvn_utf8_decode(&p->at, p->end);
		if (low == '\\') {
			if (p->at < p->end && *p->at == 'b') {
				p->at++;
				low = '\b';
			} else {
				set = rvn_rx_escape(p, &low, &minus);
				if (set < 0) return -1;
			}
		}
		if (set != RVN_RX_RANGE) {
			rvn_rx_item(regex, 0, 0, (rvn_rx_set_t)set, minus);
			continue;
		}
		high = low;
		if (p->end - p->at >= 2 && p->at[0] == '-' && p->at[1] != ']') {
			p->at++;
			high = rvn_utf8_decode(&p->at, p->end);
			if (high == '\\') {
				set = rvn_rx_escape(p, &high, &minus);
				if (set < 0) return -1;
				if (set != RVN_RX_RANGE) return rvn_rx_fail(p, "A range needs two characters");
			}
			if (high < low) return rvn_rx_fail(p, "The range is in the wrong order");
		}
		rvn_rx_item(regex, low, high, RVN_RX_RANGE, R_FALSE);
	}
	p->at++;
	rvn_rx_class_end(regex, cls);
	return rvn_rx_node(p, RVN_RX_CLASS, cls);
}

/* {n}, {n,} or {n,m} at the reader: R_FALSE when it is not one (the brace is then a character). */
static int rvn_rx_parse_count(rvn_rx_parser_t* p, int* min, int* max) {
	const char* at = p->at + 1;
	int value[2] = { 0, -1 }, i, digits;
	for (i = 0; i < 2; i++) {
		int number = 0;
		for (digits = 0; at < p->end && *at >= '0' && *at <= '9'; at++, digits++) {
			if (number <= RVN_RX_MAX_REPEAT) number = number * 10 + (*at - '0');
		}
		if (digits) value[i] = number;
		else if (i == 0) return R_FALSE;
		if (i == 0) {
			if (at < p->end && *at == ',') {
				at++;
				continue;
			}
			value[1] = value[0];
			break;
		}
	}
	if (at >= p->end || *at != '}') return R_FALSE;
	p->at = at + 1;
	*min = value[0];
	*max = value[1];
	return R_TRUE;
}

static int rvn_rx_parse_choice(rvn_rx_parser_t* p);

/* One thing: a character, a class, a group... without what repeats it. */
static int rvn_rx_parse_atom(rvn_rx_parser_t* p) {
	uint32_t c = rvn_utf8_decode(&p->at, p->end);
	int node, child, set, negated;
	switch (c) {
		case '.': return rvn_rx_node(p, RVN_RX_ANY, 0);
		case '^': return rvn_rx_node(p, RVN_RX_ASSERT, RVN_RX_LINE_START);
		case '$': return rvn_rx_node(p, RVN_RX_ASSERT, RVN_RX_LINE_END);
		case '[': return rvn_rx_parse_class(p);
		case '*':
		case '+':
		case '?': return rvn_rx_fail(p, "Nothing to repeat");
		case '(': {
			uint32_t number = 0;
			if (p->at < p->end && *p->at == '?') {
				if (p->end - p->at < 2 || p->at[1] != ':') return rvn_rx_fail(p, "Unknown kind of group");
				p->at += 2;
			} else if (p->regex->groups + 1 < RVN_REGEX_GROUPS) {
				/* (past the ninth, a group groups, and is not kept) */
				number = (uint32_t)++p->regex->groups;
			}
			if (++p->depth > RVN_RX_MAX_DEPTH) return rvn_rx_fail(p, "Too many groups inside each other");
			child = rvn_rx_parse_choice(p);
			p->depth--;
			if (child < 0) return -1;
			if (p->at >= p->end) return rvn_rx_fail(p, "Missing )");
			p->at++;
			node = rvn_rx_node(p, RVN_RX_GROUP, number);
			p->nodes[node].child = child;
			return node;
		}
		case '\\':
			if (p->at < p->end && (*p->at == 'b' || *p->at == 'B')) {
				return rvn_rx_node(p, RVN_RX_ASSERT, *p->at++ == 'b' ? RVN_RX_EDGE : RVN_RX_NOT_EDGE);
			}
			set = rvn_rx_escape(p, &c, &negated);
			if (set < 0) return -1;
			if (set != RVN_RX_RANGE) {
				uint32_t cls = rvn_rx_class_begin(p->regex, R_FALSE);
				rvn_rx_item(p->regex, 0, 0, (rvn_rx_set_t)set, negated);
				rvn_rx_class_end(p->regex, cls);
				return rvn_rx_node(p, RVN_RX_CLASS, cls);
			}
			break;
		default:
			break;
	}
	return rvn_rx_node(p, RVN_RX_CHAR, p->regex->fold ? p->regex->fold(c) : c);
}

static int rvn_rx_parse_sequence(rvn_rx_parser_t* p) {
	int sequence = rvn_rx_node(p, RVN_RX_SEQUENCE, 0), last = -1;
	while (p->at < p->end && *p->at != '|' && *p->at != ')') {
		int node = rvn_rx_parse_atom(p), repeated = R_FALSE;
		if (node < 0) return -1;
		while (p->at < p->end) {
			int min, max, outer;
			char c = *p->at;
			if (c == '{') {
				if (!rvn_rx_parse_count(p, &min, &max)) break;
				if (min > RVN_RX_MAX_REPEAT || max > RVN_RX_MAX_REPEAT) return rvn_rx_fail(p, "Repeated too many times");
				if (max >= 0 && max < min) return rvn_rx_fail(p, "The counts are in the wrong order");
			} else if (c == '*' || c == '+' || c == '?') {
				p->at++;
				min = c == '+' ? 1 : 0;
				max = c == '?' ? 1 : -1;
			} else {
				break;
			}
			if (repeated) return rvn_rx_fail(p, "Nothing to repeat");
			repeated = R_TRUE;
			outer = rvn_rx_node(p, RVN_RX_REPEAT, 0);
			p->nodes[outer].child = node;
			p->nodes[outer].min = min;
			p->nodes[outer].max = max;
			if (p->at < p->end && *p->at == '?') {
				p->nodes[outer].lazy = R_TRUE;
				p->at++;
			}
			node = outer;
		}
		if (last < 0) p->nodes[sequence].child = node;
		else p->nodes[last].next = node;
		last = node;
	}
	return sequence;
}

static int rvn_rx_parse_choice(rvn_rx_parser_t* p) {
	int first = rvn_rx_parse_sequence(p), last = first, choice;
	if (first < 0 || p->at >= p->end || *p->at != '|') return first;
	choice = rvn_rx_node(p, RVN_RX_CHOICE, 0);
	p->nodes[choice].child = first;
	while (p->at < p->end && *p->at == '|') {
		int node;
		p->at++;
		node = rvn_rx_parse_sequence(p);
		if (node < 0) return -1;
		p->nodes[last].next = node;
		last = node;
	}
	return choice;
}

/* ---------------------------------------------------------------------------
 *  The program
 * ------------------------------------------------------------------------- */

static int rvn_rx_emit(rvn_rx_parser_t* p, rvn_rx_op_t op, uint32_t value) {
	rvn_regex_t* regex = p->regex;
	rvn_rx_inst_t* inst;
	if (regex->program_count >= RVN_RX_MAX_PROGRAM) {
		rvn_rx_fail(p, "The expression is too large");
		return 0;
	}
	RVN_ARRAY_RESERVE(regex->program, regex->program_cap, regex->program_count + 1);
	inst = &regex->program[regex->program_count];
	inst->op = (uint8_t)op;
	inst->value = value;
	inst->x = inst->y = 0;
	return (int)regex->program_count++;
}

/* The two ways of a SPLIT, the one that repeats first unless it is lazy. */
static void rvn_rx_split(rvn_regex_t* regex, int split, int again, int leave, int lazy) {
	regex->program[split].x = lazy ? leave : again;
	regex->program[split].y = lazy ? again : leave;
}

static void rvn_rx_write(rvn_rx_parser_t* p, int index) {
	rvn_regex_t* regex = p->regex;
	rvn_rx_node_t node = p->nodes[index];
	int i, child;
	if (++p->work > RVN_RX_MAX_WORK) rvn_rx_fail(p, "The expression is too large");
	if (p->error) return;
	switch ((rvn_rx_kind_t)node.kind) {
		case RVN_RX_CHAR: rvn_rx_emit(p, RVN_RX_OP_CHAR, node.value); break;
		case RVN_RX_ANY: rvn_rx_emit(p, RVN_RX_OP_ANY, 0); break;
		case RVN_RX_CLASS: rvn_rx_emit(p, RVN_RX_OP_CLASS, node.value); break;
		case RVN_RX_ASSERT: rvn_rx_emit(p, RVN_RX_OP_ASSERT, node.value); break;
		case RVN_RX_SEQUENCE:
			for (child = node.child; child >= 0 && !p->error; child = p->nodes[child].next) rvn_rx_write(p, child);
			break;
		case RVN_RX_CHOICE: {
			/* split A, B ... each jumps to the end; the jumps are chained by their x until the end is known */
			int jumps = -1;
			for (child = node.child; child >= 0 && !p->error; child = p->nodes[child].next) {
				int split = -1, jump;
				if (p->nodes[child].next >= 0) split = rvn_rx_emit(p, RVN_RX_OP_SPLIT, 0);
				rvn_rx_write(p, child);
				if (split < 0) break;
				jump = rvn_rx_emit(p, RVN_RX_OP_JUMP, 0);
				if (p->error) return;
				regex->program[jump].x = jumps;
				jumps = jump;
				rvn_rx_split(regex, split, split + 1, (int)regex->program_count, R_FALSE);
			}
			while (jumps >= 0 && !p->error) {
				int next = regex->program[jumps].x;
				regex->program[jumps].x = (int)regex->program_count;
				jumps = next;
			}
			break;
		}
		case RVN_RX_REPEAT:
			for (i = 0; i < node.min && !p->error; i++) rvn_rx_write(p, node.child);
			if (node.max < 0) {
				int split = rvn_rx_emit(p, RVN_RX_OP_SPLIT, 0), jump;
				rvn_rx_write(p, node.child);
				jump = rvn_rx_emit(p, RVN_RX_OP_JUMP, 0);
				if (p->error) return;
				regex->program[jump].x = split;
				rvn_rx_split(regex, split, split + 1, (int)regex->program_count, node.lazy);
			} else {
				/* each time more is optional, inside the one before: they all leave to the end */
				int splits = -1;
				for (i = node.min; i < node.max && !p->error; i++) {
					int split = rvn_rx_emit(p, RVN_RX_OP_SPLIT, 0);
					if (p->error) return;
					regex->program[split].x = splits;
					splits = split;
					rvn_rx_write(p, node.child);
				}
				while (splits >= 0 && !p->error) {
					int next = regex->program[splits].x;
					rvn_rx_split(regex, splits, splits + 1, (int)regex->program_count, node.lazy);
					splits = next;
				}
			}
			break;
		case RVN_RX_GROUP:
			if (node.value) rvn_rx_emit(p, RVN_RX_OP_SAVE, node.value * 2u);
			rvn_rx_write(p, node.child);
			if (node.value) rvn_rx_emit(p, RVN_RX_OP_SAVE, node.value * 2u + 1u);
			break;
	}
}

static int rvn_rx_in_items(const rvn_regex_t* regex, const rvn_rx_class_t* cls, uint32_t c) {
	uint32_t i;
	for (i = 0; i < cls->count; i++) {
		const rvn_rx_item_t* item = &regex->items[cls->first + i];
		if (item->set == RVN_RX_RANGE) {
			if (c >= item->low && c <= item->high) return R_TRUE;
		} else if (rvn_rx_in_set((rvn_rx_set_t)item->set, c) != item->negated) {
			return R_TRUE;
		}
	}
	return R_FALSE;
}

static int rvn_rx_in_class(const rvn_regex_t* regex, uint32_t index, uint32_t c) {
	const rvn_rx_class_t* cls = &regex->classes[index];
	int in = rvn_rx_in_items(regex, cls, c);
	if (!in && regex->fold) {
		/* the case is ignored: its lower case, and the upper cases that have it (how far they are, in Unicode) */
		static const uint32_t away[] = { 1u, 32u, 37u, 48u, 63u, 80u };
		uint32_t lower = regex->fold(c);
		size_t i;
		in = rvn_rx_in_items(regex, cls, lower);
		for (i = 0; i < RVN_COUNT_OF(away) && !in; i++) {
			if (lower > away[i] && regex->fold(lower - away[i]) == lower) in = rvn_rx_in_items(regex, cls, lower - away[i]);
		}
	}
	return in != (cls->negated != 0);
}

static int rvn_rx_accepts(const rvn_regex_t* regex, const rvn_rx_inst_t* inst, uint32_t c) {
	switch ((rvn_rx_op_t)inst->op) {
		case RVN_RX_OP_CHAR: return (regex->fold ? regex->fold(c) : c) == inst->value;
		case RVN_RX_OP_ANY: return R_TRUE;
		case RVN_RX_OP_CLASS: return rvn_rx_in_class(regex, inst->value, c);
		default: return R_FALSE;
	}
}

/* The bytes a match can start with. */
static void rvn_rx_find_first(rvn_regex_t* regex) {
	rvn_rx_list_t* list = &regex->lists[0];
	uint32_t c;
	int count = 0;
	list->stamp++;
	regex->todo[count++].pc = 0;
	while (count > 0) {
		int pc = regex->todo[--count].pc;
		const rvn_rx_inst_t* inst = &regex->program[pc];
		if (list->mark[pc] == list->stamp) continue;
		list->mark[pc] = list->stamp;
		switch ((rvn_rx_op_t)inst->op) {
			case RVN_RX_OP_SPLIT:
				regex->todo[count++].pc = inst->x;
				regex->todo[count++].pc = inst->y;
				break;
			case RVN_RX_OP_JUMP: regex->todo[count++].pc = inst->x; break;
			case RVN_RX_OP_ASSERT:
			case RVN_RX_OP_SAVE: regex->todo[count++].pc = pc + 1; break;
			case RVN_RX_OP_MATCH: break;
			default:
				for (c = 0; c < 0x80u; c++) regex->first[c] |= (uint8_t)(rvn_rx_accepts(regex, inst, c) != 0);
				if (inst->op != RVN_RX_OP_CHAR || inst->value >= 0x80u) memset(regex->first + 0x80, 1, 0x80);
				break;
		}
	}
}

rvn_regex_t* rvn_regex_compile(const char* pattern, int length, uint32_t (*fold)(uint32_t), int whole_words, const char** error) {
	rvn_rx_parser_t p;
	rvn_regex_t* regex;
	int root, i;
	memset(&p, 0, sizeof(p));
	if (error) *error = NULL;
	regex = (rvn_regex_t*)rvn_alloc(sizeof(*regex));
	memset(regex, 0, sizeof(*regex));
	regex->fold = fold;
	p.regex = regex;
	p.at = pattern;
	p.end = pattern + length;
	if (length > RVN_RX_MAX_PATTERN) {
		rvn_rx_fail(&p, "The expression is too long");
	} else {
		root = rvn_rx_parse_choice(&p);
		if (root >= 0 && p.at < p.end) rvn_rx_fail(&p, "Missing (");
		if (!p.error) {
			if (whole_words) rvn_rx_emit(&p, RVN_RX_OP_ASSERT, RVN_RX_NOT_INSIDE);
			rvn_rx_write(&p, root);
			if (whole_words) rvn_rx_emit(&p, RVN_RX_OP_ASSERT, RVN_RX_NOT_INSIDE);
			rvn_rx_emit(&p, RVN_RX_OP_MATCH, 0);
		}
	}
	rvn_free(p.nodes);
	if (p.error) {
		if (error) *error = p.error;
		rvn_regex_free(regex);
		return NULL;
	}
	regex->slots = (regex->groups + 1) * 2;
	for (i = 0; i < 2; i++) {
		rvn_rx_list_t* list = &regex->lists[i];
		list->pcs = (int*)rvn_alloc(sizeof(int) * regex->program_count);
		list->saved = (int*)rvn_alloc(sizeof(int) * regex->program_count * (size_t)regex->slots);
		list->mark = (uint32_t*)rvn_alloc(sizeof(uint32_t) * regex->program_count);
		memset(list->mark, 0, sizeof(uint32_t) * regex->program_count);
	}
	/* (each instruction is followed once, and leaves at most two behind it) */
	regex->todo_cap = regex->program_count * 2u + 2u;
	regex->todo = (rvn_rx_todo_t*)rvn_alloc(sizeof(rvn_rx_todo_t) * regex->todo_cap);
	rvn_rx_find_first(regex);
	return regex;
}

void rvn_regex_free(rvn_regex_t* regex) {
	int i;
	if (!regex) return;
	for (i = 0; i < 2; i++) {
		rvn_free(regex->lists[i].pcs);
		rvn_free(regex->lists[i].saved);
		rvn_free(regex->lists[i].mark);
	}
	rvn_free(regex->todo);
	rvn_free(regex->program);
	rvn_free(regex->classes);
	rvn_free(regex->items);
	rvn_free(regex);
}

/* ---------------------------------------------------------------------------
 *  Running it
 * ------------------------------------------------------------------------- */

static int rvn_rx_holds(rvn_rx_assert_t what, const char* text, int length, int at) {
	/* (a byte past ASCII is part of a letter of a word, whichever byte of it) */
	int before = at > 0 && rvn_rx_is_word((unsigned char)text[at - 1]);
	int after = at < length && rvn_rx_is_word((unsigned char)text[at]);
	switch (what) {
		case RVN_RX_LINE_START: return at == 0;
		case RVN_RX_LINE_END: return at == length;
		case RVN_RX_EDGE: return before != after;
		case RVN_RX_NOT_EDGE: return before == after;
		case RVN_RX_NOT_INSIDE: return !(before && after);
	}
	return R_FALSE;
}

/* Follows what takes no character from `pc` at a place of the text: the instructions that wait for one join the list. */
static void rvn_rx_follow(rvn_regex_t* regex, rvn_rx_list_t* list, int pc, int* saved, const char* text, int length, int at) {
	rvn_rx_todo_t* todo = regex->todo;
	int count = 0;
	todo[count].pc = pc;
	count++;
	while (count > 0) {
		rvn_rx_todo_t next = todo[--count];
		const rvn_rx_inst_t* inst;
		if (next.pc < 0) {
			saved[next.slot] = next.old;
			continue;
		}
		if (list->mark[next.pc] == list->stamp) continue;
		list->mark[next.pc] = list->stamp;
		inst = &regex->program[next.pc];
		switch ((rvn_rx_op_t)inst->op) {
			case RVN_RX_OP_JUMP:
				todo[count++].pc = inst->x;
				break;
			case RVN_RX_OP_SPLIT:
				todo[count++].pc = inst->y;
				todo[count++].pc = inst->x;
				break;
			case RVN_RX_OP_ASSERT:
				if (rvn_rx_holds((rvn_rx_assert_t)inst->value, text, length, at)) todo[count++].pc = next.pc + 1;
				break;
			case RVN_RX_OP_SAVE:
				/* the slot is as it was again for the ways of lower priority */
				todo[count].pc = -1;
				todo[count].slot = (int)inst->value;
				todo[count].old = saved[inst->value];
				count++;
				saved[inst->value] = at;
				todo[count++].pc = next.pc + 1;
				break;
			default:
				list->pcs[list->count] = next.pc;
				memcpy(list->saved + (size_t)list->count * (size_t)regex->slots, saved, sizeof(int) * (size_t)regex->slots);
				list->count++;
				break;
		}
	}
}

static void rvn_rx_clear(const rvn_regex_t* regex, rvn_rx_list_t* list) {
	list->count = 0;
	if (++list->stamp == 0) {
		memset(list->mark, 0, sizeof(uint32_t) * regex->program_count);
		list->stamp = 1;
	}
}

int rvn_regex_search(rvn_regex_t* regex, const char* text, int length, int from, rvn_regex_match_t* match) {
	rvn_rx_list_t* now = &regex->lists[0];
	rvn_rx_list_t* then = &regex->lists[1];
	int saved[RVN_REGEX_GROUPS * 2];
	int at = from, matched = R_FALSE, i;

	rvn_rx_clear(regex, now);
	for (;;) {
		const char* read;
		uint32_t c;
		int next;
		rvn_rx_list_t* swap;
		if (!matched) {
			if (now->count == 0) {
				while (at < length && !regex->first[(unsigned char)text[at]]) at++;
			}
			/* a match can start here too, after those that started before */
			if (at < length) {
				for (i = 0; i < regex->slots; i++) saved[i] = -1;
				saved[0] = at;
				rvn_rx_follow(regex, now, 0, saved, text, length, at);
			}
		}
		if (now->count == 0) {
			if (matched || at >= length) break;
		}
		read = text + at;
		c = at < length ? rvn_utf8_decode(&read, text + length) : 0;
		next = (int)(read - text);
		rvn_rx_clear(regex, then);
		for (i = 0; i < now->count; i++) {
			const rvn_rx_inst_t* inst = &regex->program[now->pcs[i]];
			int* slots = now->saved + (size_t)i * (size_t)regex->slots;
			if (inst->op == RVN_RX_OP_MATCH) {
				int g;
				/* (an empty match is none: this way ends, the others go on) */
				if (at == slots[0]) continue;
				for (g = 0; g < RVN_REGEX_GROUPS; g++) {
					int kept = g <= regex->groups && slots[g * 2] >= 0 && (g == 0 || slots[g * 2 + 1] >= 0);
					match->start[g] = kept ? slots[g * 2] : -1;
					match->end[g] = kept ? (g == 0 ? at : slots[g * 2 + 1]) : -1;
				}
				matched = R_TRUE;
				/* those after it have a lower priority */
				break;
			}
			if (at < length && rvn_rx_accepts(regex, inst, c)) rvn_rx_follow(regex, then, now->pcs[i] + 1, slots, text, length, next);
		}
		if (at >= length) break;
		at = next;
		swap = now;
		now = then;
		then = swap;
	}
	return matched;
}

char* rvn_regex_expand(const char* replacement, const char* text, const rvn_regex_match_t* match, int* length) {
	char* out = NULL;
	int count = 0, pass;
	/* counted, then written */
	for (pass = 0; pass < 2; pass++) {
		const char* at = replacement;
		int used = 0;
		while (*at) {
			const char* from = at;
			int size = 1, group = -1;
			char c = *at++;
			if (c == '$' && *at >= '0' && *at <= '9') group = *at++ - '0';
			else if (c == '$' && *at == '&') group = 0, at++;
			else if (c == '$' && *at == '$') at++;
			else if (c == '\\' && (*at == 'n' || *at == 't' || *at == '\\')) {
				from = *at == 'n' ? "\n" : *at == 't' ? "\t" : "\\";
				at++;
			}
			if (group >= 0) {
				size = match->start[group] >= 0 ? match->end[group] - match->start[group] : 0;
				from = size > 0 ? text + match->start[group] : "";
			}
			if (out && size > 0) memcpy(out + used, from, (size_t)size);
			used += size;
		}
		if (!out) {
			count = used;
			out = (char*)rvn_alloc((size_t)count + 1u);
		}
	}
	out[count] = '\0';
	if (length) *length = count;
	return out;
}
