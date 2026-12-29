/**
 * Raven example - Mermaid diagrams
 * On the left, a Markdown document (document.md) whose ```mermaid blocks are
 * drawn as diagrams: a flowchart with subgraphs and decisions, a sequence
 * diagram with a loop, alternatives and notes, a state diagram with a
 * composite state, a pie. On the right, a live editor: the MermaidView
 * under the text is drawn again as the text is typed, and the line below
 * says what the diagram is, or where its error is. The switches turn the
 * diagrams of the document back into code and change the theme; the
 * buttons save the diagram of the editor as SVG or PNG.
 *
 * RAVEN_MERMAID_THEME=light starts in the light look.
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

typedef struct {
	const char* name;
	const char* source;
} preset_t;

static const preset_t presets[] = {
	{
		"Flowchart (v11 shapes + linkStyle + subgraph style)",
		"flowchart LR\n"
		"    req@{ shape: stadium, label: \"HTTP Request\" } --> gw[\"API Gateway\n"
		"(Rate Limit)\"] %% inline comment\n"
		"    subgraph backend [Backend Cluster]\n"
		"        gw --> auth@{ shape: diam, label: \"Valid JWT?\" }\n"
		"        auth -->|yes| db@{ shape: cyl, label: \"Postgres DB\" }\n"
		"        auth -->|no| err@{ shape: doc, label: \"401 Error\" }\n"
		"    end\n"
		"    style backend fill:#1e293b,stroke:#38bdf8,stroke-width:2px\n"
		"    linkStyle 0 stroke:#38bdf8,stroke-width:2.5px\n"
		"    linkStyle 3 stroke:#f87171,stroke-dasharray:4 3\n"
	},
	{
		"Sequence (create / destroy / database / half-arrows)",
		"sequenceDiagram\n"
		"    autonumber\n"
		"    actor U as Client\n"
		"    participant API\n"
		"    participant DB@{ \"type\": \"database\" }\n"
		"    U->>API: POST /jobs\n"
		"    API->>DB: insert job %% inline comment\n"
		"    create participant W as Worker\n"
		"    API-\\W: dispatch async\n"
		"    W--/API: job complete\n"
		"    destroy W\n"
		"    API-->>U: 200 OK\n"
	},
	{
		"State (multi-line description + concurrent regions)",
		"stateDiagram-v2\n"
		"    [*] --> Idle\n"
		"    Idle : Waiting for task\n"
		"    Idle : Heartbeat every 5s\n"
		"    Idle --> Active : start\n"
		"    state Active {\n"
		"        [*] --> Fetch\n"
		"        Fetch --> Compute\n"
		"        --\n"
		"        [*] --> Telemetry\n"
		"        Telemetry --> Flush\n"
		"    }\n"
		"    Active --> [*]\n"
	},
	{
		"Class diagram (UML)",
		"classDiagram\n"
		"    namespace Billing {\n"
		"        class Entity {\n"
		"            <<abstract>>\n"
		"            +UUID id\n"
		"            +createdAt() Date\n"
		"        }\n"
		"        class Invoice {\n"
		"            +String number\n"
		"            +Money total\n"
		"            +markPaid() void\n"
		"        }\n"
		"    }\n"
		"    class LineItem {\n"
		"        +String sku\n"
		"        +int quantity\n"
		"        +subtotal() Money\n"
		"    }\n"
		"    <<interface>> Payable\n"
		"    Payable : +charge(token) Receipt\n"
		"    Entity <|-- Invoice\n"
		"    Payable <|.. Invoice : implements\n"
		"    Invoice \"1\" *-- \"1..*\" LineItem : contains\n"
	},
	{
		"Entity-Relationship (ER diagram)",
		"erDiagram\n"
		"    CUSTOMER[\"Customer Account\"] {\n"
		"        uuid id PK \"unique account\"\n"
		"        varchar email UK\n"
		"        text full_name\n"
		"    }\n"
		"    ORDER {\n"
		"        uuid id PK\n"
		"        uuid customer_id FK\n"
		"        decimal total\n"
		"        timestamp created_at\n"
		"    }\n"
		"    LINE_ITEM {\n"
		"        uuid order_id PK,FK\n"
		"        uuid product_id FK\n"
		"        int quantity\n"
		"    }\n"
		"    PRODUCT {\n"
		"        uuid id PK\n"
		"        varchar sku UK\n"
		"        decimal price\n"
		"    }\n"
		"    CUSTOMER ||--o{ ORDER : places\n"
		"    ORDER ||--|{ LINE_ITEM : contains\n"
		"    PRODUCT ||..o{ LINE_ITEM : referenced_by\n"
	},
	{
		"Gantt chart (Roadmap & Milestones)",
		"gantt\n"
		"    title Release 2.0 Roadmap\n"
		"    dateFormat YYYY-MM-DD\n"
		"    axisFormat %b %d\n"
		"    excludes weekends\n"
		"    section Planning\n"
		"    Architecture spec   :done, spec, 2025-03-03, 5d\n"
		"    Design sign-off     :milestone, m1, after spec, 0d\n"
		"    section Engineering\n"
		"    Core parser         :active, parse, after m1, 7d\n"
		"    Layout & rendering  :crit, layout, after parse, 6d\n"
		"    Bindings & docs     :after parse, 5d\n"
		"    section Launch\n"
		"    QA regression       :crit, qa, after layout, 4d\n"
		"    Public release      :milestone, after qa, 0d\n"
	},
	{
		"XYChart (Bar + Line metrics)",
		"xychart-beta\n"
		"    title \"Monthly Requests vs Latency Target\"\n"
		"    x-axis [Jan, Feb, Mar, Apr, May, Jun]\n"
		"    y-axis \"Requests (k)\" 0 --> 120\n"
		"    bar \"Throughput\" [48, 62, 74, 88, 96, 114]\n"
		"    line \"Forecast\" [50, 60, 72, 84, 98, 110]\n"
	},
	{
		"XYChart (Horizontal bars)",
		"xychart-beta horizontal\n"
		"    title \"Build Time by Target (seconds)\"\n"
		"    x-axis [Windows, Linux, macOS, WASM]\n"
		"    y-axis \"Seconds\" 0 --> 60\n"
		"    bar [34, 22, 29, 18]\n"
	},
	{
		"Timeline (Product history)",
		"timeline\n"
		"    title Platform Milestones\n"
		"    section Core Engine\n"
		"        2023 : C11 Core : Direct3D & Vulkan\n"
		"        2024 : Declarative XML\n"
		"             : Rich Markdown Engine\n"
		"    section Visualization\n"
		"        2025 : Native Mermaid\n"
		"             : UML, ER & Gantt\n"
		"        2026 : XYChart & Timelines\n"
		"             : GitGraph & Mindmaps\n"
	},
	{
		"GitGraph (Branch, Merge & Cherry-pick)",
		"gitGraph\n"
		"    commit id: \"init\" tag: \"v0.1\"\n"
		"    branch develop\n"
		"    commit id: \"parser\"\n"
		"    commit id: \"layout\" type: HIGHLIGHT\n"
		"    checkout main\n"
		"    commit id: \"hotfix\" type: REVERSE\n"
		"    merge develop id: \"merge-dev\" tag: \"v1.0\"\n"
		"    branch release\n"
		"    cherry-pick id: \"hotfix\" tag: \"v1.0.1\"\n"
		"    commit id: \"docs\"\n"
	},
	{
		"Mindmap (Balanced topic hierarchy)",
		"mindmap\n"
		"  root((Raven UI))\n"
		"    Rendering\n"
		"      Vulkan\n"
		"      Direct3D 12\n"
		"      Metal\n"
		"    Widgets\n"
		"      (Markdown)\n"
		"      [Mermaid]\n"
		"      {{Charts}}\n"
		"    Bindings\n"
		"      Zig\n"
		"      Rust\n"
		"      Python\n"
		"    Export\n"
		"      SVG Vector\n"
		"      PNG Snapshot\n"
	},
	{
		"Pie chart",
		"pie showData\n"
		"    title Hours in a sprint\n"
		"    \"Features\" : 42\n"
		"    \"Bugs\" : 21\n"
		"    \"Reviews\" : 12\n"
		"    \"Meetings\" : 9\n"
	}
};

static struct {
	Rid window;
	Rid document, source, view, status, light, diagrams, preset;
} app;

static char* read_text(const char* path) {
	FILE* file = fopen(path, "rb");
	char* text;
	long size;
	if (!file) return NULL;
	fseek(file, 0, SEEK_END);
	size = ftell(file);
	fseek(file, 0, SEEK_SET);
	text = (char*)malloc((size_t)(size > 0 ? size : 0) + 1);
	if (text && size > 0 && fread(text, 1, (size_t)size, file) != (size_t)size) size = 0;
	if (text) text[size > 0 ? size : 0] = '\0';
	fclose(file);
	return text;
}

/* What the diagram of the editor is, or where its error is. */
static void show_status(void) {
	char text[300];
	int line = Rmermaid_view_get_error_line(app.view);
	if (line > 0) snprintf(text, sizeof(text), "Line %d: %s", line, Rmermaid_view_get_error(app.view));
	else snprintf(text, sizeof(text), "%s", Rmermaid_view_get_summary(app.view));
	Rlabel_set_text(app.status, text);
}

static void on_typed(Rid editor, void* user_data) {
	(void)user_data;
	Rmermaid_view_set_source(app.view, Rtext_editor_get_text(editor));
	show_status();
}

static void load_preset(int index) {
	int count = (int)(sizeof(presets) / sizeof(presets[0]));
	if (index < 0 || index >= count) return;
	Rtext_editor_set_text(app.source, presets[index].source);
	Rmermaid_view_set_source(app.view, presets[index].source);
	show_status();
}

static void on_action(Rid sender, const char* action, void* user_data) {
	(void)user_data;
	if (strcmp(action, "mermaid.theme") == 0) {
		Rlook_set(Rcheckbox_is_checked(sender) ? R_LOOK_RAVEN_LIGHT : R_LOOK_RAVEN_DARK);
	} else if (strcmp(action, "mermaid.diagrams") == 0) {
		Rlabel_set_mermaid(app.document, Rcheckbox_is_checked(sender));
	} else if (strcmp(action, "mermaid.preset") == 0) {
		load_preset(Rcombo_box_get_selected(sender));
	} else if (strcmp(action, "mermaid.svg") == 0) {
		Rlabel_set_text(app.status, Rmermaid_view_save_svg(app.view, "diagram.svg") ? "Saved diagram.svg" : "Could not save diagram.svg");
	} else if (strcmp(action, "mermaid.png") == 0) {
		Rlabel_set_text(app.status, Rmermaid_view_save_png(app.view, "diagram.png") ? "Saved diagram.png" : "Could not save diagram.png");
	}
}

int main(void) {
	const char* theme = getenv("RAVEN_MERMAID_THEME");
	char* document;
	size_t i;
	if (!example_init("Raven Mermaid")) return 1;
	if (theme && strcmp(theme, "light") == 0) Rlook_set(R_LOOK_RAVEN_LIGHT);
	app.window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/mermaid.xml");
	if (app.window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	app.document = Rwidget_find(app.window, "document");
	app.source = Rwidget_find(app.window, "source");
	app.view = Rwidget_find(app.window, "view");
	app.status = Rwidget_find(app.window, "status");
	app.light = Rwidget_find(app.window, "light");
	app.diagrams = Rwidget_find(app.window, "diagrams");
	app.preset = Rwidget_find(app.window, "preset");
	Rcheckbox_set_checked(app.light, theme && strcmp(theme, "light") == 0);

	document = read_text(RAVEN_EXAMPLE_DIR "/document.md");
	Rlabel_set_text(app.document, document ? document : "*document.md was not found.*");
	free(document);

	for (i = 0; i < sizeof(presets) / sizeof(presets[0]); i++) {
		Rcombo_box_add_item(app.preset, presets[i].name);
	}
	Rcombo_box_set_selected(app.preset, 0);
	load_preset(0);
	Rtext_editor_set_changed_callback(app.source, on_typed, NULL);

	Raction_bind("mermaid.theme", on_action, NULL);
	Raction_bind("mermaid.diagrams", on_action, NULL);
	Raction_bind("mermaid.preset", on_action, NULL);
	Raction_bind("mermaid.svg", on_action, NULL);
	Raction_bind("mermaid.png", on_action, NULL);

	example_run(app.window, NULL, NULL);
	return 0;
}
