# Release process

Every change goes through the same steps. The diagrams below are written in
Mermaid inside this Markdown text, and drawn by Raven itself.

```mermaid
flowchart LR
    start([Pull request]) --> ci{CI green?}
    ci -->|no| fix[Fix the build]
    fix --> ci
    ci -->|yes| review{Approved?}
    subgraph checks [Checks]
        direction TB
        build[[Build]] --> tests[(Test results)]
        tests --> lint[/Lint/]
    end
    start -.-> build
    review -->|changes asked| fix
    review ==>|yes| merge((Merge))
    merge --> release{{Tag a release}}
    classDef done fill:#1e9e6a,stroke:#15784f,color:#ffffff
    class merge done
```

## Signing in

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant A as App
    participant S as Server
    U->>A: Opens the app
    A->>+S: POST /session
    alt valid password
        S-->>A: token
        Note right of S: kept 30 days
    else wrong password
        S-->>-A: 401
        A->>U: Try again
    end
    loop every 5 minutes
        A->>S: refresh
    end
    Note over U,A: the user stays signed in
```

## The life of a ticket

```mermaid
stateDiagram-v2
    [*] --> Open
    Open --> Working : assigned
    state Working {
        [*] --> Coding
        Coding --> Review : pushed
        Review --> Coding : changes
        Review --> [*] : approved
    }
    Working --> Done
    Open --> Closed : duplicate
    Done --> [*]
    Closed --> [*]
    note right of Closed : never reopened
```

## Concurrent worker state & resilience showcase

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle : Waiting for work
    Idle : Heartbeat active
    Idle --> Active : dispatch
    state Active {
        [*] --> Fetch
        Fetch --> Process
        --
        [*] --> Metrics
        Metrics --> Flush
    }
    Active --> [*]
```

## Dynamic lifecycle & database participant

```mermaid
sequenceDiagram
    participant API
    participant DB@{ "type": "database" }
    API->>DB: INSERT job %% inline comment
    create participant Worker
    API-\Worker: run async
    Worker--/API: done
    destroy Worker
```

## Domain model (Class diagram)

```mermaid
classDiagram
    namespace Billing {
        class Entity {
            <<abstract>>
            +UUID id
            +createdAt() Date
        }
        class Invoice {
            +String number
            +Money total
            +markPaid() void
        }
    }
    class LineItem {
        +String sku
        +int quantity
        +subtotal() Money
    }
    <<interface>> Payable
    Payable : +charge(token) Receipt
    Entity <|-- Invoice
    Payable <|.. Invoice : implements
    Invoice "1" *-- "1..*" LineItem : contains
```

## Schema (Entity-Relationship diagram)

```mermaid
erDiagram
    CUSTOMER["Customer Account"] {
        uuid id PK "unique id"
        varchar email UK
    }
    ORDER {
        uuid id PK
        uuid customer_id FK
        decimal total
    }
    LINE_ITEM {
        uuid order_id PK,FK
        int quantity
    }
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ LINE_ITEM : contains
```

## Release roadmap (Gantt chart)

```mermaid
gantt
    title Release 2.0 Roadmap
    dateFormat YYYY-MM-DD
    axisFormat %b %d
    excludes weekends
    section Planning
    Architecture spec   :done, spec, 2025-03-03, 5d
    Design sign-off     :milestone, m1, after spec, 0d
    section Engineering
    Core parser         :active, parse, after m1, 7d
    Layout & rendering  :crit, layout, after parse, 6d
    Bindings & docs     :after parse, 5d
    section Launch
    QA regression       :crit, qa, after layout, 4d
    Public release      :milestone, after qa, 0d
```

## Monthly metrics (XYChart)

```mermaid
xychart-beta
    title "Monthly Requests vs Forecast"
    x-axis [Jan, Feb, Mar, Apr, May, Jun]
    y-axis "Requests (k)" 0 --> 120
    bar "Throughput" [48, 62, 74, 88, 96, 114]
    line "Forecast" [50, 60, 72, 84, 98, 110]
```

## Platform history (Timeline)

```mermaid
timeline
    title Platform Milestones
    section Core Engine
        2023 : C11 Core : Direct3D & Vulkan
        2024 : Declarative XML
             : Rich Markdown Engine
    section Visualization
        2025 : Native Mermaid
             : UML, ER & Gantt
        2026 : XYChart & Timelines
```

## Branching workflow (GitGraph)

```mermaid
gitGraph
    commit id: "init" tag: "v0.1"
    branch develop
    commit id: "parser"
    commit id: "layout" type: HIGHLIGHT
    checkout main
    commit id: "hotfix" type: REVERSE
    merge develop id: "merge-dev" tag: "v1.0"
    branch release
    cherry-pick id: "hotfix" tag: "v1.0.1"
```

## Architecture overview (Mindmap)

```mermaid
mindmap
  root((Raven UI))
    Rendering
      Vulkan
      Direct3D 12
      Metal
    Widgets
      (Markdown)
      [Mermaid]
      {{Charts}}
    Bindings
      Zig
      Rust
      Python
    Export
      SVG Vector
      PNG Snapshot
```

## Where the time goes

```mermaid
pie showData
    title Hours in a sprint
    "Features" : 42
    "Bugs" : 21
    "Reviews" : 12
    "Meetings" : 9
```
