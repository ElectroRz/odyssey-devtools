# Advanced module contracts

Use the [executable example](../examples/advanced.luau) with `lune run examples/advanced.luau` and the negative cases with `lune run tests/advanced.luau`. Each file is independent. Require it by relative path in Lune or as a ModuleScript in a disposable Studio project. All examples use invented inputs. Invalid arguments raise errors. Call returned functions with dot syntax.

## PerformanceBudget

`PerformanceBudget.summarize(samples, fps)` accepts a nonempty dense array of positive finite frame durations in milliseconds and a positive finite target. It sorts a copy and returns count, targetMs, overTarget, worst, p50, p95 and p99. Percentiles use nearest rank. A frame exactly on budget passes.

`PerformanceBudget.summarize({12, 24, 20}, 50).overTarget` returns 1. Compute offline or between trials because sorting costs O(n log n) time and O(n) additional storage. This helper does not collect frames or infer CPU versus GPU causes.

## DistanceBudget

`DistanceBudget.new({{through = 10, period = 1}, {through = 50, period = 4}})` snapshots a nonempty dense list of increasing, finite, nonnegative distance limits. Periods are positive integer ticks. `budget.due(30, 5, 1)` is true because tick and stable slot have the same remainder modulo four. Assign slots evenly. Use a fixed simulation tick and consistent distance units. Tick and slot are nonnegative safe integers.

The first inclusive band wins. Outside the last band the result is false. This partitions work without enforcing a global quota or fairness when actors cross bands. Cap the caller's queue, track oldest deferred work and keep required attacks, deadlines and safety checks independent.

## PerceptionController

`PerceptionController.check(8, 0.9, 10, 90, clear)` tests nonnegative distance, normalized facing dot in [-1, 1], nonnegative radius, full horizontal or spatial cone in degrees (0, 360] and a synchronous boolean probe. Use the same projection for both direction vectors. At zero distance pass a valid placeholder dot. The cone is skipped and visibility is still required.

Returns `range`, `cone`, `occluded` or `visible`. The cone tolerates 1e-12 dot-product error at the boundary. The caller supplies a server-side line-of-sight function, called at most once after cheaper gates pass. Probe failures propagate. Do not authorize damage on a probe error. No pathfinding, history or group policy is implied.

## RateLimiter

`RateLimiter.new(4, 2)` creates a full bucket of four tokens replenished at two tokens per second. `bucket.allow(10, 3)` checks a cost of three at server time ten. Supply positive finite capacity and refill, a positive cost up to capacity, and monotonic nonnegative seconds. A refused request advances refill time without spending tokens. The clock starts with the first request.

Use small, practical token units to avoid floating-point precision loss. Keep one bucket per trusted caller and action, release it on departure and separately enforce ability cooldowns, permissions and server-wide budgets. The bucket is in-memory and cannot coordinate servers.

## ResourceCleaner

`local scope = ResourceCleaner.new()` creates one lifetime. Register a short non-yielding callback with `scope.add(function() connection:Disconnect() end)`. `scope.close()` runs callbacks once in reverse order and returns the 1-based registration indexes of failed callbacks. Other callbacks still run. Repeated or recursive close returns an empty list. Adding after close raises an error.

The caller owns diagnostics, retries and cancellation of asynchronous work. Register each resource once. A yielding callback can delay the remaining cleanup. No automatic garbage collection or destruction is promised.
