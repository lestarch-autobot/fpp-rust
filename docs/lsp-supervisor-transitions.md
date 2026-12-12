# The transitions of the language server's supervisor

The supervisor (`fpp_lsp_server/src/supervisor.rs`) has one transition
function, `next` in `fpp_lsp_server/src/supervisor/state.rs`:

```text
next(state, event) -> (state, actions)
```

Its state changes nowhere else. `supervisor.rs` turns what happens (a
message of the client, a message or the end of the worker, a clock) into an
event, and carries out the actions in order; the requests, documents and
queues are data that the actions use, not state.

## State

| Part | Values | Changed by |
| --- | --- | --- |
| Session | `Fresh`, `Initializing`, `Serving`, `ShuttingDown`, `Leaving { clean }`, `Draining { clean }` | `next` |
| Work | `Absent`, `Behind`, `Starting`, `Answering` | `next` |
| Analysis | `On`, `Off` | `next` |
| Failed starts | 0 to 3: workers in a row that were stopped while `Starting` | `next` |
| Client | `Reading`, `Stalled` | read each time: something waits for the client and it took nothing for the edit limit |
| Flow | `Free`, `Held` | read each time: the queues or the allocator are at their budget |

The source has what each value, event and action means.

## Events that follow from actions

`StopWorker(why)` stops the worker if there is one and gives the event
`Stopped`; `StartWorker` gives `Started`, or `StartFailed` if the system
starts none. Their actions are carried out before the next action of the
event that led to them.

## What is reachable

`fpp_lsp_server/tests/supervisor_transitions.rs` finds every state that is
reachable from the first one (`Fresh`, `Absent`, `On`, no failed start) by
the events that can occur in a state, with every reading of the client and
the flow. It checks rules that hold of every transition (in the test), and
it generates the table below, which is all of them: a state or event that
is not in the table is not reachable. This is the reachability of the
function; the test of the states (`tests/supervisor_states.rs`) puts a real
server into the states.

Limits of the model: the readings of client and flow are taken as free, so
some rows cannot occur in a run (a flow that is held while nothing was ever
sent); and whether a stopped worker owed the client's `initialize` is taken
as free while the session is `Initializing`.

## The table

A `*` stands for every value of the part that is reachable with the others
of the row. `-` is no change, or no action. The actions are in the order in
which they are carried out.

<!-- generated: start -->

### Answer

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | Free | * | - | PassAnswer |
| * | * | * | * | Held | * | - | StopWorker(Held) |

### Begin

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | StartWorker |

### Cancel

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | Held | * | - | AnswerCancel |
| Fresh | * | * | * | Free | * | - | - |
| Initializing | * | * | * | Free | * | - | - |
| Serving | * | * | * | Free | * | - | Tell |
| ShuttingDown | * | * | * | Free | * | - | Tell |

### Edit

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | - |
| * | * | * | * | Free | * | - | CountEdit, StartWorker |
| * | * | * | * | Held | * | - | CountEdit, StopWorker(Held) |
| * | Absent | * | * | Free | * | - | CountEdit, Tell |
| * | Answering | * | * | Free | * | - | CountEdit, Tell, Sync |
| * | Answering | Off | * | Free | * | analysis On | CountEdit, Hurry, Tell, EnableAnalysis, Sync |
| * | Answering | On | * | Free | * | - | CountEdit, Hurry, Tell, Sync |
| * | Behind | * | * | Free | * | - | CountEdit, Tell |
| * | Starting | * | * | Free | * | - | CountEdit, Tell, Sync |
| * | Starting | Off | * | Free | * | analysis On | CountEdit, Tell, EnableAnalysis, Sync |
| * | Starting | On | * | Free | * | - | CountEdit, Tell, Sync |

### Idle

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Draining { clean: false } | * | * | * | * | * | - | Sync |
| Draining { clean: true } | * | * | * | * | * | - | Sync |
| Fresh | * | * | * | * | * | - | - |
| Initializing | * | * | * | * | * | - | - |
| Leaving { clean: false } | * | * | * | * | * | - | Sync |
| Leaving { clean: true } | * | * | * | * | * | - | Sync |
| Serving | * | * | * | * | * | - | Sync |
| ShuttingDown | * | * | * | * | * | - | Sync |

### Initialize

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | session Initializing, failed starts 2 | KeepInitialize, StartWorker |
| * | * | * | * | * | 1 | session Initializing, failed starts 2 | KeepInitialize, StartWorker |
| * | * | * | * | * | 2 | session Initializing | KeepInitialize, StartWorker |
| * | * | * | * | Held | * | - | Refuse(Held) |
| * | Absent | * | * | Free | * | session Initializing, failed starts 2 | KeepInitialize, StartWorker |
| * | Starting | * | * | Free | * | session Initializing | KeepInitialize, Forward |
| Fresh | * | * | * | * | * | - | Refuse(Held) |
| Initializing | * | * | * | * | * | - | Refuse(InitializedBefore) |
| Serving | * | * | * | * | * | - | Refuse(InitializedBefore) |
| ShuttingDown | * | * | * | * | * | - | Refuse(InitializedBefore) |

### Initialized

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | - |
| * | * | * | * | Free | * | session Serving | Serve |
| * | * | * | * | Held | * | session Serving | StopWorker(Held) |

### InputEnded

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Fresh | * | * | * | * | * | session Leaving { clean: false } | LeaveBy(Requests) |
| Initializing | * | * | * | * | * | session Leaving { clean: false } | LeaveBy(Requests) |
| Serving | * | * | * | * | * | session Leaving { clean: false } | LeaveBy(Requests) |
| ShuttingDown | * | * | * | * | * | session Leaving { clean: true } | LeaveBy(Requests) |

### Leave { answered: false, late: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | Reading | * | * | - | - |
| * | * | * | Stalled | * | * | - | End |

### Leave { answered: false, late: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | End |
| * | * | * | Stalled | * | * | - | End |
| Leaving { clean: false } | * | * | Reading | * | * | session Draining { clean: false } | LeaveBy(Answers), StopWorker(Time) |
| Leaving { clean: true } | * | * | Reading | * | * | session Draining { clean: true } | LeaveBy(Answers), StopWorker(Time) |

### Leave { answered: true, late: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Draining { clean: false } | * | * | Reading | * | * | - | - |
| Draining { clean: false } | * | * | Stalled | * | * | - | End |
| Draining { clean: true } | * | * | Reading | * | * | - | - |
| Draining { clean: true } | * | * | Stalled | * | * | - | End |
| Leaving { clean: false } | * | * | Reading | * | * | session Draining { clean: false } | LeaveBy(Answers) |
| Leaving { clean: false } | * | * | Stalled | * | * | session Draining { clean: false } | LeaveBy(Answers), End |
| Leaving { clean: true } | * | * | Reading | * | * | session Draining { clean: true } | LeaveBy(Answers) |
| Leaving { clean: true } | * | * | Stalled | * | * | session Draining { clean: true } | LeaveBy(Answers), End |

### Leave { answered: true, late: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | End |
| Leaving { clean: false } | * | * | Reading | * | * | session Draining { clean: false } | LeaveBy(Answers) |
| Leaving { clean: false } | * | * | Stalled | * | * | session Draining { clean: false } | LeaveBy(Answers), End |
| Leaving { clean: true } | * | * | Reading | * | * | session Draining { clean: true } | LeaveBy(Answers) |
| Leaving { clean: true } | * | * | Stalled | * | * | session Draining { clean: true } | LeaveBy(Answers), End |

### Notification

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | - |
| * | * | * | * | Held | * | - | StopWorker(Held) |
| * | Absent | * | * | Free | * | - | Tell |
| * | Answering | * | * | Free | * | - | Tell, Sync |
| * | Behind | * | * | Free | * | - | Tell |
| * | Starting | * | * | Free | * | - | Tell, Sync |

### OverMemory

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | StopWorker(Memory) |

### Overdue { outdated: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Draining { clean: false } | * | * | * | * | * | - | StopWorker(Time) |
| Draining { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Fresh | * | * | * | * | * | - | StopWorker(Time) |
| Initializing | * | * | * | * | * | - | StopWorker(Time) |
| Leaving { clean: false } | * | * | * | * | * | - | StopWorker(Time) |
| Leaving { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Serving | * | * | * | * | * | - | StopWorker(Time) |
| ShuttingDown | * | * | * | * | * | - | StopWorker(Shutdown) |

### Overdue { outdated: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Draining { clean: false } | * | * | * | * | * | - | StopWorker(Edit) |
| Draining { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Fresh | * | * | * | * | * | - | StopWorker(Edit) |
| Initializing | * | * | * | * | * | - | StopWorker(Edit) |
| Leaving { clean: false } | * | * | * | * | * | - | StopWorker(Edit) |
| Leaving { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Serving | * | * | * | * | * | - | StopWorker(Edit) |
| ShuttingDown | * | * | * | * | * | - | StopWorker(Shutdown) |

### Request

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | Held | * | - | Refuse(Held) |
| * | Absent | * | * | Free | * | - | Refuse(NoWorker) |
| * | Answering | * | * | Free | * | - | Forward |
| * | Behind | * | * | Free | * | - | Refuse(NoWorker) |
| * | Starting | * | * | Free | * | - | Forward |
| Fresh | * | * | * | * | * | - | Refuse(NotInitialized) |
| Initializing | * | * | * | * | * | - | Refuse(NotServing) |
| ShuttingDown | * | * | * | * | * | - | Refuse(ShuttingDown) |

### Shutdown

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | Free | * | session ShuttingDown | ShutdownBy, Forward, Hurry |
| * | * | * | * | Held | * | session ShuttingDown | AnswerShutdown, StopWorker(Shutdown) |
| * | Absent | * | * | * | * | session ShuttingDown | AnswerShutdown |
| * | Answering | * | * | * | * | session ShuttingDown | AnswerShutdown, StopWorker(Shutdown) |
| * | Behind | * | * | * | * | session ShuttingDown | AnswerShutdown |
| * | Starting | * | * | * | * | session ShuttingDown | AnswerShutdown, StopWorker(Shutdown) |
| Fresh | * | * | * | * | * | - | Refuse(NotInitialized) |
| ShuttingDown | * | * | * | * | * | - | AnswerShutdown |

### ShutdownLate

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | StopWorker(Shutdown) |

### StartFailed { for_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | failed starts 3 | - |
| * | * | * | * | * | 0 | work Absent, failed starts 3 | - |
| * | * | * | * | * | 1 | work Absent, failed starts 3 | - |
| * | * | * | * | * | 2 | work Absent, failed starts 3 | - |
| * | * | * | * | * | 3 | work Absent | - |
| * | Absent | * | * | * | * | failed starts 3 | - |
| * | Absent | * | * | * | 0 | failed starts 3 | - |
| * | Absent | * | * | * | 1 | failed starts 3 | - |
| * | Absent | * | * | * | 2 | failed starts 3 | - |
| * | Absent | * | * | * | 3 | - | - |
| * | Behind | * | * | * | * | work Absent, failed starts 3 | - |
| * | Behind | * | * | * | 0 | work Absent, failed starts 3 | - |
| * | Behind | * | * | * | 1 | work Absent, failed starts 3 | - |
| * | Behind | * | * | * | 2 | work Absent, failed starts 3 | - |
| * | Behind | * | * | * | 3 | work Absent | - |

### StartFailed { for_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | Absent | * | * | * | * | session Fresh, failed starts 3 | ForgetInitialize, Refuse(NoWorker) |
| * | Behind | * | * | * | * | session Fresh, work Absent, failed starts 3 | ForgetInitialize, Refuse(NoWorker) |

### Started

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Fresh | * | * | * | * | * | work Starting | Initialize |
| Initializing | * | * | * | * | * | work Starting | Initialize |
| Leaving { clean: false } | * | * | * | * | * | work Starting | Initialize, Serve |
| Serving | * | * | * | * | * | work Starting | Initialize, Serve |

### Stopped { why: Edit, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |
| * | * | * | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |
| Draining { clean: false } | * | * | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |
| Draining { clean: false } | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |
| Draining { clean: false } | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |
| Fresh | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Fresh | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Initializing | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Initializing | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Leaving { clean: false } | * | * | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Leaving { clean: false } | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Leaving { clean: false } | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Serving | * | * | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Serving | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| Serving | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |

### Stopped { why: Edit, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| * | * | * | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, StartWorker, AskAgain |
| * | * | * | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, SayWaiting, AskAgain |

### Stopped { why: Ended, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | Off | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 2 | work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 3 | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Fresh | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Fresh | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |

### Stopped { why: Ended, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | On | * | * | 2 | session Fresh, work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: Held, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | work Behind | AnswerOpen { restart: false }, ClearDiagnostics |

### Stopped { why: Held, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | session Fresh, work Behind | AnswerOpen { restart: false }, ClearDiagnostics |

### Stopped { why: Memory, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | Off | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 2 | work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 3 | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Fresh | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Fresh | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: true } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Serving | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| ShuttingDown | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: Memory, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | On | * | * | 2 | session Fresh, work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: OutOfMemory, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | Off | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 2 | work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 3 | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Fresh | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Fresh | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |

### Stopped { why: OutOfMemory, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | On | * | * | 2 | session Fresh, work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: Output, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | Off | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 2 | work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 3 | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Fresh | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Fresh | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: true } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Leaving { clean: true } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Serving | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| ShuttingDown | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| ShuttingDown | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: Output, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | On | * | * | 2 | session Fresh, work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Stopped { why: Shutdown, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics |

### Stopped { why: Time, owed_initialize: false }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | Off | * | * | 3 | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 2 | work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 3 | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | * | work Absent | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Draining { clean: true } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| Fresh | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Fresh | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Initializing | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Leaving { clean: false } | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | * | work Absent | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 0 | work Absent, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | * | work Absent, analysis Off | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| Serving | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |

### Stopped { why: Time, owed_initialize: true }

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | 0 | work Absent, analysis Off, failed starts 1 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 1 | work Absent, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | Off | * | * | 2 | session Fresh, work Absent, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |
| * | * | On | * | * | 1 | work Absent, analysis Off, failed starts 2 | AnswerOpen { restart: true }, ClearDiagnostics, Warn, StartWorker, AskAgain |
| * | * | On | * | * | 2 | session Fresh, work Absent, analysis Off, failed starts 3 | AnswerOpen { restart: false }, ClearDiagnostics, Warn, SayWaiting, AskAgain |

### Turn

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | - |
| * | * | * | * | Free | * | - | StartWorker |
| * | * | * | * | Held | * | - | - |

### WorkerAnswered

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | - |
| * | * | * | * | * | 0 | work Answering | - |
| * | * | * | * | * | 1 | work Answering, failed starts 0 | - |
| * | * | * | * | * | 2 | work Answering, failed starts 0 | - |
| * | * | * | * | * | 3 | work Answering, failed starts 0 | - |

### WorkerEnded

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Draining { clean: false } | * | * | * | * | * | - | StopWorker(Ended) |
| Draining { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Fresh | * | * | * | * | * | - | StopWorker(Ended) |
| Initializing | * | * | * | * | * | - | StopWorker(Ended) |
| Leaving { clean: false } | * | * | * | * | * | - | StopWorker(Ended) |
| Leaving { clean: true } | * | * | * | * | * | - | StopWorker(Shutdown) |
| Serving | * | * | * | * | * | - | StopWorker(Ended) |
| ShuttingDown | * | * | * | * | * | - | StopWorker(Shutdown) |

### WorkerProblem

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | StopWorker(Output) |

### Written

| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| * | * | * | * | * | * | - | End |

<!-- generated: end -->
