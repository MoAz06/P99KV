# Benchmarks

This file is my record of what I measured in this project, under what
conditions, and what those measurements do and do not show. I promised it in
[A Timer Is Not a Measurement](https://moaz06.com/writing/a-timer-is-not-a-measurement)
(3 October 2026), together with two other changes that are done now: batched
sampling, and a default build type in `CMakeLists.txt`.

All numbers are from one machine. They say nothing about this key-value store
in general, and you cannot compare them with numbers from another machine.

There are three data sets below. Only the first one is committed with a header.
I produced the other two on 15 November 2026 in the same working session as the
first, with two standalone harnesses outside this repository, and their raw
outputs have no header at all. So when I say "same machine" or "same day" about
them, that comes from my own record of the session, not from anything in the
files.

## Environment

This is recorded for section 1, in the header of its raw output file, which I
wrote by hand. I typed the rows over, they are not program output:
`p99kv_bench` prints none of them, and I did not commit a capture of `lscpu`,
`uname -r` or `g++ --version`.

| | |
|---|---|
| CPU | AMD Ryzen 9 8940HX, 32 logical cores, as seen from the WSL2 guest |
| OS | Ubuntu 26.04.1 LTS under WSL2, kernel 6.18.33.2-microsoft-standard-WSL2 |
| Compiler | g++ (Ubuntu 15.2.0-16ubuntu1) 15.2.0 |
| Build | `CMAKE_BUILD_TYPE=RelWithDebInfo`, whose GNU defaults are `-O2 -g -DNDEBUG`; the compile command itself was not captured |
| Pinning | `taskset -c 2`, which under WSL2 pins to a guest vCPU; the hypervisor decides which host core runs it |

For sections 2 and 3 the raw outputs record none of this. The section 3 harness
has a build line in its own header, `g++ -O2 -std=c++20`, called directly and
without CMake. The section 2 harness has none. Pinning is recorded for neither.
I read the TSC flags `constant_tsc`, `nonstop_tsc` and `rdtscp` from
`/proc/cpuinfo` during the session but did not save them to a file. The only
support in a file is that instrument D in section 3 executed `__rdtscp` in all
seven runs.

The CPU frequency is managed by the Windows host, not by anything I can read in
the guest. SMT sibling activity and vCPU placement are also outside the guest's
view. I did not fix or observe any of these for any run below.

## Reproducing section 1

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build -j
for i in 1 2 3 4 5 6 7; do taskset -c 2 ./build/p99kv_bench; done
```

This reproduces the procedure of section 1 only: seven runs in a row on one
pinned vCPU. Report the median and the min-max range of each column across the
runs, like the section 1 table does. The header and the `--- run N ---`
separators in the committed raw file came from a shell wrapper that is not in
this repository. Expect the spread, not the medians. In my runs one run differs
from another by tens of percent in some columns, so matching any single number
is not reproduction, and I define no pass/fail threshold. The source revision
of the committed runs is the commit that added the raw file.

Sections 2 and 3 cannot be reproduced from this repository. I did not commit
their harnesses.

## 1. Current benchmark, 7 consecutive runs

200,000 operations per measurement against 50,000 entries, batch size 25,
8,000 samples per measurement. Each measurement does 10,000 untimed warmup
operations, then the throughput loop, then the batched loop, over the same
fixed-seed index sequence and always in that order. The three operations always
run in the order GET hit, GET miss, SET overwrite. All seven runs started
within two seconds of each other. Raw output:
[`benchmarks/results/2026-11-15-ryzen9-8940hx-wsl2.txt`](benchmarks/results/2026-11-15-ryzen9-8940hx-wsl2.txt).

Every percentile in this table is a percentile of per-operation means over
batches of 25, not of single operations. "Median p50" is the median over the
seven runs of each run's p50, where a run's p50 is the 4,000th of its 8,000
sorted batch means. The other columns work the same way.

| operation | median ops/s | ops/s range | median p50 | p50 range | median p95 | median p99 | p99 range |
|---|---|---|---|---|---|---|---|
| GET hit | 12.50M | 8.44-13.25M | 76.6 ns | 72.2-77.3 ns | 101.0 ns | 117.0 ns | 97.0-205.2 ns |
| GET miss | 10.60M | 9.43-14.89M | 69.7 ns | 65.7-73.0 ns | 89.4 ns | 109.8 ns | 89.0-216.0 ns |
| SET overwrite | 10.32M | 7.09-10.73M | 86.2 ns | 83.8-89.0 ns | 116.2 ns | 152.3 ns | 142.7-164.3 ns |

The instrument is `std::chrono::steady_clock`. The benchmark also prints an
empty-clock diagnostic: the median interval between two `now()` calls in a row,
divided by 25. It was 1.60 ns/op in six runs and 1.64 in one, so 40 and 41 ns
per pair.

### Run-to-run spread

The fastest GET hit run was 57% faster than the slowest, measured as
(max - min) / min. Seen the other way, the slowest was 36% below the fastest.
GET hit p99 varied by a factor of 2.12. That is the picture for the throughput
and GET p99 columns. The p50 columns reproduced to within 6-11% across the same
seven runs, and SET p99 to within 15%. So in my runs a single run of the
benchmark does not reproduce its throughput or GET p99 to better than tens of
percent, while its p50 of batch means moved far less. I should not accept or
reject any change to this project because of one run.

The slow runs are not the same runs for every operation. By reciprocal
throughput, GET hit is slow in runs 4 and 5 (118.5 and 116.6 ns/op against
75.5-81.3 in the others). GET miss is slow in runs 1, 4, 5 and 7. SET overwrite
is slow in runs 1 and 7 and at its fastest in run 5. The three operations run
one after another inside each run, so the slow stretches do not line up with
run boundaries. I have not explained them.

For GET hit, reciprocal throughput is higher than the run's p50 of batch means
by 1.5 to 4.7 ns in five runs and by 41.2 and 39.3 ns in runs 4 and 5, where it
is also higher than those runs' batch p95 (107.8 and 107.0 ns). That compares
an average with percentiles, and an average can be above a p95 because of the
top 5% alone. The benchmark does not print the mean or total time of the
batched pass, so I cannot tell whether the batched pass of runs 4 and 5 escaped
the slow stretch or carried it in its tail.

The `ops/s` and percentile columns measure different things, in a fixed order,
and if they agree that validates neither. Reciprocal median GET hit throughput,
80.0 ns/op, is an average over a loop with index access, the operation, result
consumption and loop overhead, with no clock inside it. The median run p50 of
76.6 ns is the middle of a distribution of batch means from a separate, later
pass.

## 2. Exploratory batch-size sweep

Harness: `batch_sweep.cpp`, a standalone program outside this repository. Five
runs, GET hit only, 200,000 operations per measurement, 15 November 2026. The
raw output is not committed and has no header. Build flags, pinning and the TSC
calibration constant are not recorded; the README states `-O2` and `taskset`
for it. Its `__rdtsc` readings are converted to nanoseconds with a constant
that is calibrated against `steady_clock` over a 200 ms spin. So the two clocks
in this table share a time base by construction, and the harness did not print
the constant it used.

The order inside a run was fixed: an untimed warmup, then the control once,
then batch sizes 1, 5, 10, 25, 50, 100, 250, 1000 in that order, with
`std::chrono` before `__rdtsc` at each size. The control is the throughput
loop, which has no clock in it. Its five values, in run order, were 60.1, 63.2,
63.7, 70.4 and 59.8 ns/op; median 63.2.

In the batch-1 rows each sample is one timed operation, so those percentiles
are of individually timed operations with the clock pair inside the interval.
In every other row each sample is a batch mean. One label covers both below.
"Median p50" is the median over five runs of each run's p50.

| batch | clock | median p50 | p50 range | median p99 | median mean | diff of medians | median paired diff | samples/run |
|---|---|---|---|---|---|---|---|---|
| 1 | chrono | 151.0 ns | 150.0-160.0 ns | 430.0 ns | 184.6 ns | +121.4 ns | +123.1 ns | 200,000 |
| 1 | rdtsc | 60.1 ns | 60.1-80.2 ns | 350.7 ns | 95.1 ns | +31.9 ns | +31.6 ns | 200,000 |
| 5 | chrono | 76.2 ns | 72.0-84.2 ns | 162.2 ns | 87.4 ns | +24.2 ns | +24.9 ns | 40,000 |
| 5 | rdtsc | 58.1 ns | 56.1-80.2 ns | 132.3 ns | 72.5 ns | +9.3 ns | +9.3 ns | 40,000 |
| 10 | chrono | 63.1 ns | 62.1-69.1 ns | 110.2 ns | 69.3 ns | +6.1 ns | +9.0 ns | 20,000 |
| 10 | rdtsc | 58.1 ns | 55.1-68.1 ns | 104.2 ns | 61.9 ns | -1.3 ns | +1.9 ns | 20,000 |
| 25 | chrono | 57.7 ns | 57.3-59.7 ns | 99.4 ns | 66.0 ns | +2.8 ns | +1.5 ns | 8,000 |
| 25 | rdtsc | 55.7 ns | 54.9-56.5 ns | 104.2 ns | 63.4 ns | +0.2 ns | +2.0 ns | 8,000 |
| 50 | chrono | 56.7 ns | 56.1-57.5 ns | 105.0 ns | 68.2 ns | +5.0 ns | +8.0 ns | 4,000 |
| 50 | rdtsc | 54.7 ns | 53.7-57.1 ns | 95.8 ns | 58.4 ns | -4.8 ns | -2.0 ns | 4,000 |
| 100 | chrono | 55.5 ns | 54.7-56.7 ns | 108.3 ns | 62.2 ns | -1.0 ns | -1.5 ns | 2,000 |
| 100 | rdtsc | 55.1 ns | 53.4-56.4 ns | 96.8 ns | 61.5 ns | -1.7 ns | -2.9 ns | 2,000 |
| 250 | chrono | 54.1 ns | 53.7-58.7 ns | 169.9 ns | 61.1 ns | -2.1 ns | -1.4 ns | 800 |
| 250 | rdtsc | 55.5 ns | 53.2-58.1 ns | 169.8 ns | 67.5 ns | +4.3 ns | +4.9 ns | 800 |
| 1000 | chrono | 53.5 ns | 53.4-58.4 ns | 121.1 ns | 58.6 ns | -4.6 ns | -1.5 ns | 200 |
| 1000 | rdtsc | 54.5 ns | 53.2-55.8 ns | 130.9 ns | 63.0 ns | -0.2 ns | -3.2 ns | 200 |

The *difference of medians* subtracts the median control from the median run
mean. It answers "how far apart are the typical values". The *median paired
difference* takes mean minus control inside each run and reports the median of
those five. It answers "how far apart were they in a typical run". Neither is a
difference of p50s: the control is a single average and has no p50.

### Per-run paired differences

The five values behind each median, taken from the harness's own column:

| batch | clock | mean minus that run's control, runs 1-5 | min | max |
|---|---|---|---|---|
| 1 | chrono | +123.1 +124.4 +127.8 +114.3 +109.7 | +109.7 | +127.8 |
| 1 | rdtsc | +31.2 +50.4 +31.6 +14.9 +35.3 | +14.9 | +50.4 |
| 5 | chrono | +24.9 +24.0 +27.4 +24.3 +27.5 | +24.0 | +27.5 |
| 5 | rdtsc | +6.9 +9.3 +14.0 -7.9 +29.0 | -7.9 | +29.0 |
| 10 | chrono | +9.0 +20.3 +13.7 -1.1 +8.8 | -1.1 | +20.3 |
| 10 | rdtsc | -0.7 +6.0 +17.6 -8.4 +1.9 | -8.4 | +17.6 |
| 25 | chrono | +5.9 +10.4 +1.5 -4.2 +1.1 | -4.2 | +10.4 |
| 25 | rdtsc | +7.5 +2.4 -0.3 -8.5 +2.0 | -8.5 | +7.5 |
| 50 | chrono | +8.0 +11.7 -1.6 -6.8 +9.4 | -6.8 | +11.7 |
| 50 | rdtsc | -2.0 -3.8 +3.8 -12.8 -1.4 | -12.8 | +3.8 |
| 100 | chrono | -0.1 -4.2 -1.5 -4.5 +7.1 | -4.5 | +7.1 |
| 100 | rdtsc | +1.4 -7.3 -2.9 -6.3 +6.5 | -7.3 | +6.5 |
| 250 | chrono | +6.0 -6.7 +0.2 -9.2 -1.4 | -9.2 | +6.0 |
| 250 | rdtsc | +7.4 -5.4 +4.9 -12.1 +15.9 | -12.1 | +15.9 |
| 1000 | chrono | -1.5 -5.6 +3.2 +0.2 -3.8 | -5.6 | +3.2 |
| 1000 | rdtsc | +3.3 -7.6 -0.7 -4.9 -3.2 | -7.6 | +3.3 |

### What this sweep does and does not support

From batch 10 onward the five values straddle zero in every row, so for those
rows I cannot tell the sign of the difference. That boundary is not a property
of the rows. One control reading is shared by all sixteen rows of a run, and
run 4's control, 70.4 ns/op, sits 6.7 ns above every other. Run 4 holds the
minimum paired difference in 11 of the 16 rows, and for batch 5 `__rdtsc`,
batch 10 `std::chrono` and batch 25 `std::chrono` it is the only negative
value. I did not compute an uncertainty for any of these differences and I
claim none. Under the rule I fix in section 6, five runs sharing a sign would
be p = 0.0625, so nothing in this sweep counts as resolved by that rule either.

Two things in the design limit even that reading. I measured the control once,
at the start of each run, and every other row ran after it in a fixed order.
So a drift inside a run falls differently on the control and on each row, and
pairing does not cancel it. And because method and position are confounded, a
row whose differences do not straddle zero still cannot have its difference
attributed to the method.

Three rows do not straddle zero: batch 1 and batch 5 with `std::chrono`, and
batch 1 with `__rdtsc`. The batch-1 `std::chrono` setup reported a mean 109.7
to 127.8 ns above the control in each of the five runs. That is a difference I
observed between two setups that differ in method, in position, and in loop
structure. The control is one range-for over the index vector calling
`store.get(keys[i])`. Every timed row runs a counted inner loop over
`keys[idx[base + j]]` inside the timestamp pair, with a `duration_cast`, a
division and a `push_back` per sample outside it. That loop overhead is paid
once per sample and amortises with batch size exactly like the clock cost does,
so I cannot read the fall of the difference from batch 1 to batch 25 as the
clock's share alone. How much of the batch-1 difference is the clock, I have
not established here. The figure for the instrument in my October essay came
from a different measurement, two clock calls around an empty statement, and
no measurement here connects that figure to this difference.

The October essay also described the alternative. Its 59% GET-path result came
from "five interleaved runs of each build, medians", and the README, in a
section I added on 15 November 2026 (commit `6b9ca9b`), says that "interleaving
the runs matters more than the number of them". I ran the sweep and the
experiment in section 3 on that same day and followed neither.

Batch 25 stays the setting in the benchmark. The October essay specified
batching over a block of N operations and named no size. I chose 25 on
15 November 2026 from this sweep, which does not justify it. It gives four
times as many samples as batch 100, which matters for how finely the p99 of
batch means in section 1 is resolved, and for no individual-operation
percentile. Changing the batch size also changes the distribution being
sampled, and sample count alone does not determine the uncertainty of a p99.

## 3. Per-operation clock experiment

Harness: `latency_experiment.cpp`, a standalone program outside this
repository, built with `g++ -O2 -std=c++20` according to its own header. Seven
runs, GET hit only, 200,000 operations against 50,000 entries, 15 November
2026, before the sweep. The raw output is not committed and has no header;
pinning is not recorded. Each run prints its TSC calibration, 2.395 ticks/ns in
all seven.

The order was fixed in every run: an untimed warmup, the control once, then
instruments A, B, D, C. The control is the throughput loop, which has no clock
in it. Its values in run order were 61.6, 55.8, 64.9, 73.9, 85.0, 57.0 and
63.6 ns/op, median 63.6.

Rows A, B and D take one timestamp pair around each `store.get`, so their
percentiles are of 200,000 individually timed operations per run, with the
instrument inside the interval. Row C takes one `__rdtsc` pair per 100
operations, so its percentiles are of 2,000 batch means per run. One set of
column headers covers both kinds.

| instrument | samples/run | median p50 | p50 range | median p95 | median p99 | median mean | mean minus that run's control, runs 1-7 | median; range |
|---|---|---|---|---|---|---|---|---|
| A `steady_clock` per op | 200,000 ops | 150.0 ns | 150.0-151.0 | 240.0 ns | 361.0 ns | 170.3 ns | +107.5 +105.1 +103.3 +103.2 +85.5 +113.3 +112.2 | +105.1; +85.5 to +113.3 |
| B `__rdtsc` per op | 200,000 ops | 30.1 ns | 30.1-30.1 | 170.3 ns | 250.5 ns | 63.3 ns | +5.0 +3.8 +3.2 -3.4 -26.4 +6.3 -0.8 | +3.2; -26.4 to +6.3 |
| C `__rdtsc` per 100 ops | 2,000 batch means | 54.1 ns | 53.0-58.6 | 70.2 ns | 89.5 ns | 57.5 ns | -4.2 -1.0 -3.8 -1.0 -29.4 +2.0 -6.1 | -3.8; -29.4 to +2.0 |
| D `__rdtscp`+`lfence` per op | 200,000 ops | 160.3 ns | 160.3-180.3 | 240.5 ns | 350.7 ns | 182.8 ns | +137.9 +117.5 +124.9 +136.6 +90.0 +125.8 +112.8 | +124.9; +90.0 to +137.9 |

The last two columns are not like-for-like differences and they are not the
cost of the instrument. The control's timed region contains the lookup, `if (v)
checksum += v->size()` and the loop step, timed once around all 200,000
operations. A, B and D take their second timestamp right after `store.get`,
before `v->size()` and the checksum addition. So their intervals contain the
lookup and the instrument, and leave out result consumption and the loop step.
C keeps consumption and the inner loop inside its pair and indexes through
`keys[idx[base + j]]`, the shape of the sweep. A negative value in those
columns, like for B and C, fits with work being left out of the timed region.
It does not mean the instrument is free.

### What the raw values show

Every per-operation percentile from a TSC-based instrument, in every run, is an
integer multiple of 24 TSC ticks, which is 10.02 ns at this calibration. B's
p50 is 72 ticks in all seven runs, its p95 and p99 range over 360-456 and
480-696 ticks, and D's values are also multiples of 24. A's per-operation
percentiles, from `steady_clock`, are all within 1 ns of a multiple of 10 ns
(150, 151, 220, 240, 260, 281, 311, 330, 331, 361, 370, 411). In neither raw
file is there a reported per-operation percentile between grid points, and the
sweep's batch-1 `__rdtsc` p50s are 6, 8, 6, 6 and 7 times 24 ticks. The batched
rows (C here, batch 5 and up in section 2) do not sit on the grid, because each
sample is divided by its batch size. The raw files hold rounded percentiles and
means, not samples. So this is a pattern in the reported percentiles. It does
not show that values in between were absent or impossible. I make no claim here
about what produces the pattern. I record it because every reported
per-operation percentile lies on it.

A fixed p50 with a moving mean is not something only instrument B shows. A's
p50 was 150.0 ns in six runs and 151.0 in one, with its mean ranging
160.9-177.1. D's p50 was 160.3 in six runs and 180.3 in one, with its mean
ranging 173.3-210.5. The batched row C does not show it. B's upper tail did
move between runs: its p95 ranged 150.3-190.4 ns and its p99 200.4-290.5 ns
while its p50 stayed at 72 ticks. I have not explained any of this. I do not
choose between a skewed distribution whose tail varies and an artefact of the
instrument, because nothing I measured here tells those apart.

In run 5 the control, measured once at the start, was at its highest, 85.0 ns,
and the paired difference of every instrument was at its lowest in that run:
A +85.5, B -26.4, C -29.4, D +90.0. That points at that run's control block,
not at any instrument. In the other six runs B's mean and the control rank
almost alike.

## 4. The two harnesses report different p50s, and their timed regions differ in the source

Instrument B above reports a p50 of 30.1 ns in all seven runs, 72 ticks. The
sweep at batch 1 with `__rdtsc` reports run p50s of 60.1, 80.2, 60.1, 60.1 and
70.1 ns: 144, 192, 144, 144 and 168 ticks, median 144. The per-run ratio to B
is 2.0, 2.66, 2.0, 2.0 and 2.33. For the tick figures of the sweep I assume
that its unrecorded calibration was the same as the other harness's, 2.395
ticks/ns.

In the source, the two per-operation `__rdtsc` loops differ in what sits
between the two reads in program order:

- `latency_experiment.cpp`, instruments A, B and D, close the timestamp
  *before* `v->size()` and the checksum addition. In program order the region
  between the reads is `keys[i]` and the lookup. Instrument C in the same file
  does not do this. It keeps consumption inside, like the sweep.
- `batch_sweep.cpp` keeps `v->size()`, the checksum addition and the loop step
  inside the timestamps, and indexes through `keys[idx[base + j]]` instead of a
  loop variable.

Program order is all that the source fixes. `__rdtsc` is not serialising and
the closing read has no data dependence on `v`, so neither file establishes
whether the pair really brackets the lookup. Instrument D pins the same source
region as B with `__rdtscp` + `lfence`, and it reports a p50 of 160.3 ns where
B reports 30.1.

The source difference is a candidate explanation for a gap in this direction:
I would expect more work inside the timestamps to raise the reading. I have not
measured what that work costs, so I do not know how much of the 72-tick gap it
explains, if any, and the same two raw files give a reason for doubt.
Instrument A and the sweep's batch-1 `std::chrono` row differ in exactly the
same way in the source, yet their median run p50s are 150.0 and 151.0 ns and
their median means 170.3 and 184.6 ns. The same extra work giving a 1 ns p50
shift under one clock and a 30 ns shift under the other is hard to square with
the work being the main term. That is a reason for doubt, not a measurement of
either term. The readings also come from two binaries built from different
source in separate sessions, and nothing here rules out build or session
differences.

One pair of conditions in the two harnesses does time the same work in program
order: instrument C and the sweep's batch-100 `__rdtsc` row. Each is one
`__rdtsc` pair around 100 lookups with consumption inside, indexed through
`keys[idx[base + j]]`. They report median run p50s of 54.1 and 55.1 ns and
median means of 57.5 and 61.5 ns.

The current benchmark, `benchmarks/kv_benchmark.cpp`, is a different case.
There `checksum += op(...)` sits inside both the control loop and the timed
loop, so result consumption is present in both. What differs is the loop
structure: the control is a single range-for over `indices` with a runtime trip
count, and the timed pass is a nested loop that indexes `indices[base + j]`
with a compile-time inner trip count of `BATCH = 25`, which `-O2` may unroll.
I have not checked whether the compiler emits different code for the two.
Section 6 disassembles the loops of its own experiment binary, not
`p99kv_bench`. Checking these two loops is a separate step, listed under
*Open*.

## 5. What none of this establishes

- **An individual-operation latency distribution.** In section 1, and in the
  batched rows of sections 2 and 3, the percentiles are of per-operation means
  over batches: 25 in the benchmark, 5 to 1000 in the sweep, 100 for
  instrument C. A stall of S ns in one batch raises that batch mean by S/B. It
  is diluted, not erased, and can still move the batch tail. You cannot get
  individual-operation percentiles back from batch means. The batch-1 rows of
  section 2 and instruments A, B and D of section 3 do time operations one by
  one, but their intervals include the instrument, are not established to
  bracket the lookup when the clock is bare `__rdtsc`, and every reported
  percentile of them lies on a ~10 ns grid. So they do not give one either.
- **That hardware sampling is required.** To measure individual-operation
  latency I need an experiment that accounts for the instrument's own cost,
  for CPU reordering around a non-serialising read, for execution-order
  confounding, and for the error of a finite sample. No experiment here does
  all of that.
- **An optimal batch size.** See section 2.
- **That the two clocks are equivalent, or that they differ.** The medians of
  their run p50s differ by at most 2 ns from batch 25 onward. Per run, the
  `std::chrono` p50 was above the `__rdtsc` p50 in all five runs at batch 25
  (by 2.0 to 3.6 ns), in four of five at batch 50 (-0.2 to +2.8 ns), and with
  varying sign from batch 100. `std::chrono` ran before `__rdtsc` at every
  batch size, so a consistent sign also fits with position. The two also share
  a time base, because the `__rdtsc` readings are scaled by a constant
  calibrated against `steady_clock`. I keep the portable clock because it is
  portable.
- **The clock's share of the batch-1 difference, the cause of the fixed
  per-operation p50s and the 24-tick grid, the cause of the 72-versus-144-tick
  gap, or the cause of the section 1 spread.** I describe each of them above
  and explain none.
- **Anything about other hardware, other allocators, or concurrent access.**
  Every measurement is single-threaded on one laptop, pinned to a guest vCPU
  for section 1 and by unrecorded means, if at all, for sections 2 and 3.

## 6. Planned experiment

I wrote this before building the experiment, so that what I knew in advance
stays separate from what the measurements add. Everything in this section is
fixed now. If I depart from it after the data exist, I report that as a
departure.

### Questions

1. How much does reported latency differ between a per-operation clock and a
   batched clock, when execution order is not confounded with method?
2. What does each placement of result consumption, inside or outside the
   timestamps, report, under each per-operation clock? For bare `__rdtsc`
   placement only says something about program order. The serialised pair
   reports what placement gives under an instrument that orders the reads. It
   also changes instruction cost, overlap and register use, so it does not
   split the bare `__rdtsc` difference into causes.
3. Once batched, do `std::chrono::steady_clock` and `__rdtsc` differ?
4. What is the spread of the control when I measure it repeatedly inside a
   run, instead of once at the start?

### Conditions

- **Control**: the same nested-loop code as the batched conditions, with the
  clock compiled out through a policy type that emits no instructions, so that
  the only intended difference from a batched condition is the clock
  instructions. It runs once per block over all 200,000 indices and is timed
  once around the whole block.
- **Per-operation**: a `steady_clock` pair, a `__rdtsc` pair, and a
  `__rdtscp` + `lfence` pair. Each comes in two variants, result consumption
  inside the timestamps and outside them, with the placement pinned by
  `asm volatile("" : "+r"(checksum) :: "memory")` on the intended side of the
  closing read. One more `__rdtsc` variant uses the sweep's indexing,
  `keys[idx[base + j]]` with a one-iteration inner loop, so that I can separate
  placement, indexing and loop shape one factor at a time.
- **Batched**: `steady_clock` and `__rdtsc`, at batch sizes 1, 5, 10, 25, 50
  and 100, with result consumption inside the timestamps. Batch size is a
  runtime argument to one function per clock, so all sizes share one
  machine-code loop.

Every condition runs over the same 200,000 indices against the same 50,000
entries, GET hit only, as one `[[gnu::noinline, gnu::noipa]]` function per
condition, called through a function-pointer table, so no condition can be
inlined into the driver. All sample storage is allocated and touched before the
first block. Per-operation conditions store raw ticks, and the conversion to
nanoseconds happens after the run. Before each block there is an untimed warmup
of 10,000 operations over the same indices.

### Order

A run is a block list in which every non-control condition appears once, with a
control block before and after it, so each condition block has an adjacent
control on both sides. The order of the conditions is shuffled with the run
number as seed. The realised block order is printed, with each block's
condition, start and end tick, and checksum. Exactly ten runs, numbered 1 to
10, pinned with `taskset -c 2`, same binary throughout. I exclude no run and no
block for any reason. A block whose whole-block time is more than three times
the median of its condition is flagged in the output and reported as such.

A frequency-probe block, a dependent chain of integer adds timed with
`__rdtsc`, runs at the start and end of every run and once inside the shuffle.
Its value is recorded per block as adds per tick, and only as that. The
disassembly shows which instructions and dependencies were generated, not how
long they took to execute. A conversion to core cycles would need evidence this
design does not collect, so I do not attempt one.

### Machine code

Identical source does not guarantee identical machine code. Before I read any
result, the benchmark binary is disassembled with
`objdump -d -C --no-show-raw-insn`, and the body of every condition's function
is committed under `benchmarks/results/`. "Matched" means: the instruction
sequence from the index load through the checksum add is identical to the
control's, with the clock instructions and their result handling as the only
insertions. I list the clock instructions per clock in advance:
`rdtsc; shl; or` and the surrounding moves for `__rdtsc`; the same plus the
`aux` store for `__rdtscp`, and `lfence`; a `call ...now@plt` for
`steady_clock`, whose register saves and reloads count as part of that
instrument's cost and are reported, not treated as a mismatch. A condition
whose body differs in any other way is reported as *not matched* next to its
results. An inside/outside pair whose disassembly does not differ in the
placement of the `size()` load and the add is reported as *contrast void*, and
question 2 stays unanswered for that clock. `-g` does not change code
generation. `-DNDEBUG` and the distribution's default flags can, so the flags I
record are the ones the compiler reports, not the ones on the command line.

### Evidence saved

- The realised block list and per-block whole-block ticks of every run.
- Raw per-sample ticks of every block, saved outside the repository with their
  SHA-256 recorded in the committed summary, together with a per-block
  histogram of tick values committed in the repository.
- The output of `clock_probe` from the same session, extended to print the
  observed gcd of consecutive `__rdtsc` read deltas, which is a property of the
  reads and does not establish the counter's resolution, and to time an empty
  `__rdtscp` + `lfence` pair against an empty `__rdtsc` pair.
- `/sys/devices/system/clocksource/clocksource0/current_clocksource`, the
  kernel's detected TSC frequency, `/proc/cpuinfo` flags, `g++ -v`, the exact
  compile and link commands, the compiler's recorded switches via
  `-frecord-gcc-switches`, the predefined macros from `g++ -dM -E`, `ldd` of
  the binary with libstdc++ and glibc versions, the binary's build ID, and the
  git commit of the source. No LTO, no `-march=native`, `-std=c++20`,
  `RelWithDebInfo`.
- The disassembly excerpts.

### Analysis, fixed in advance

- I define two per-operation means for every block and record both. The
  *whole-block mean* is the block's elapsed time, taken once around the whole
  block, divided by 200,000. It includes everything the block does, also
  sample storage and the untimed halves of every clock call. The *reported
  mean* is the sum of the block's timed intervals divided by 200,000; the
  control has none. Primary statistics, per condition and run: the condition's
  whole-block mean minus the mean whole-block mean of its two adjacent control
  blocks, which is the total cost of instrumenting that block; and the
  condition's reported mean minus the same control reference, which is the
  inflation of the reading. Their difference reduces to the whole-block mean
  minus the reported mean, and I report it under that name. It contains loop
  administration, indexing, result consumption placed outside the timestamps,
  any interruptions there and the untimed parts of the clock calls. It does
  not isolate an instrument component. Secondary reference: the run-wide
  median of the control blocks. I report all ten values per statistic and
  condition, with median and range.
- Units. `steady_clock` in this libstdc++ counts nanoseconds; `__rdtsc` and
  `__rdtscp` count TSC ticks. A contrast within one clock is computed in that
  clock's unit. A contrast across clocks, and every whole-block statistic, is
  computed in nanoseconds, with ticks converted by one constant calibrated at
  the start of each run against `steady_clock` over a one-second spin, printed
  in the run header and applied after the run.
- Pre-registered contrasts, each as a per-run paired difference of block means
  and each under the rule below: per-operation clock X with consumption inside
  minus batch-1 clock X, and minus batch-25 clock X, for X in {`steady_clock`,
  `__rdtsc`} (question 1); inside minus outside for each of the three
  per-operation clocks, on both means, and the sweep-indexed `__rdtsc` variant
  minus the plain inside variant (question 2); `steady_clock` minus `__rdtsc`
  at each batch size (question 3).
- Per run: every control block value with its position, the within-run range
  and standard deviation, the across-run median of the within-run standard
  deviation, and the between-run standard deviation of the per-run control
  means (question 4). I report the within-run control spread as a description
  of drift. It is not a bound on any paired difference; the rule below is the
  only criterion.
- Descriptive, per condition and run: p50, p95 and p99 with the estimator
  fixed as the value at index floor((n - 1) p) of the sorted samples, no
  interpolation. Per-operation conditions give percentiles of instrumented
  single-operation intervals, batched conditions give percentiles of batch
  means. They are labelled separately, shown side by side, and never
  subtracted from each other. The observed gcd of consecutive `__rdtsc` read
  deltas from `clock_probe` is printed next to the per-operation percentiles.
  A percentile that is identical across runs is reported as identical,
  without interpretation.
- I report a difference as *resolved* only if its ten paired values share a
  sign, with a tie counted as not sharing. That is a two-sided sign test at
  p = 0.002 per contrast. About thirty contrasts are tested without
  multiplicity correction, so a single resolved row among the small-effect
  contrasts is weaker evidence than its nominal p. A difference that is not
  resolved is reported as "not resolved at n = 10, observed range [a, b]" and
  never as "no difference". The sensitivity of the rule depends on the
  distribution of each contrast's own paired differences, which includes the
  variation of the condition and its covariance with the controls; the control
  spread from question 4 does not set it. The only sensitivity statement I
  make is the reported range of the ten values. For reference, under normal
  paired differences an effect of two standard deviations shares a sign in all
  ten runs with about 79% probability; that is a reference figure, not a
  minimum detectable effect. The sign test also assumes the ten runs are
  independent, which consecutive runs on one machine need not be.
- I call the condition-minus-control difference the *reported-minus-control
  difference* throughout. Its components, the clock calls' own cost, lost
  overlap across iterations, code-generation differences, sample storage and
  residual position effects, are not separated by this design.
- I will not derive an individual-operation percentile from any batched
  condition. I will not call any batch size optimal; the batched rows are a
  reading of the trade between the reported-minus-control difference and
  sample count, under the rule above.

### Build findings, recorded before the comparative runs

The harness is `benchmarks/experiment/latency_experiment.cpp`, built as
`p99kv_experiment`. `run.sh` records the environment, disassembles the binary,
runs the clock probe and the ten runs, and hashes the raw samples. `analyze.py`
computes exactly the statistics above and applies the rule only at n = 10.
Building it changed the protocol in the following ways. I fixed all of them
here before any comparative run.

1. **Two controls, one per loop shape.** A per-operation loop is a different
   loop from the batched loop, and the disassembly showed that its body cannot
   be matched to the batched control: counter-indexed addressing instead of a
   pointer walk, and a different loop step. So there are two controls, each
   the condition's own loop with the clock compiled out: `control_batched`
   (`batched<NoClock>`, batch 25) and `control_flat` (`per_op<NoClock>`). Every
   condition block sits between two control blocks of its own shape, and the
   adjacent-control reference is taken from those. I report the whole-block
   difference between the two controls as the loop-shape cost.
2. **The sweep-indexed `__rdtsc` variant is the batch-1 row** of the batched
   family: `keys[idx[base + j]]` with a one-iteration inner loop is exactly
   `batched<TscClock>` at batch 1. It is not a separate function.
3. **Assembly check, batched family.** The inner loop body of
   `batched<NoClock>`, `batched<TscClock>` and `batched<ChronoClock>` is the
   same opcode sequence with registers renamed: index load, context move,
   shift, key address, `call get`, null test, `size` load and add, pointer
   step, compare, branch. The control keeps its sample store. Outside the
   inner loop, per batch: the `__rdtsc` version spills four registers to the
   stack before the inner loop and reloads them after it, plus two register
   moves, because `rdtsc` clobbers `rax` and `rdx`; the `steady_clock` version
   spills one and reloads it around each `call now@plt`. These are per-batch
   costs of the instrument and I report them as such; the batched conditions
   are *matched*.
4. **Assembly check, per-operation family.** The body of all six per-op
   conditions is the same opcode sequence as `control_flat`'s, with two
   differences. In every per-op condition the key base is reloaded from a
   stack slot once per operation (`add 0x10(%rsp),%rsi` against `add
   %r12,%rsi` in the control), and `per_op<ChronoClock, false>` also reloads
   the context pointer. Both are register pressure from the clock and count as
   instrument cost. `control_flat` itself carries two register moves per
   operation that the conditions do not have, forced by the barrier, which
   biases the flat control slower by that amount. Placement is as specified in
   all six: in the *inside* variants the null test, `size` load and add come
   before the closing read; in the *outside* variants they come after it. The
   two `__rdtscp` variants carry a stack-protector canary in prologue and
   epilogue only, because the address of `aux` is taken; nothing in their
   loops. I report the per-op conditions as *matched up to the reloads named
   here*.
5. **Frequency probe.** Its loop compiled to `mov, add, mov, cmp, jbe` per
   add, five instructions, not the add alone. I report it as adds per tick
   with that loop body on record.
6. **Flags the compiler actually used**, from `.GCC.command.line`:
   `-D_FORTIFY_SOURCE=3 -mtune=generic -march=x86-64 -g -O2 -std=c++20
   -fasynchronous-unwind-tables -fstack-protector-strong
   -fstack-clash-protection -fcf-protection -fzero-init-padding-bits=all`.
   `_GLIBCXX_ASSERTIONS` is not defined. glibc 2.43, libstdc++ package
   16-20260322-1ubuntu1.
7. **Evidence.** Whole-block time is taken under both clocks around every
   block. Raw samples are written outside the repository, one file per block,
   and their SHA-256 list is committed. The per-block histograms named above
   are not produced by the harness, but they can be derived from those files.
   A run is 57 blocks and takes about three seconds.
8. **Clock probe during the build**, pinned, not part of the data set: the
   observed gcd of one million consecutive `__rdtsc` read deltas was 24, with
   minimum non-zero delta 24 and p50 24; the empty `__rdtsc` pair had p50 24
   ticks, the empty `__rdtscp` + `lfence` pair p50 72 ticks, the empty
   `steady_clock` pair p50 40 ns; consecutive `steady_clock` reads had gcd
   1 ns. `run.sh` runs the probe again and that output is the committed one.
9. **Smoke runs.** I executed the harness three times with seed 1 while
   checking that it builds, runs, writes samples and that the analysis parses.
   I looked at their numbers only to see that the three primary statistics
   compute and differ from one another. They are not committed and are not
   part of the data set, which `run.sh` produces fresh.

### Not covered

Other hardware, other allocators, concurrent access, GET miss and SET. Host
frequency management, SMT sibling activity and vCPU placement under WSL2 are
not controlled by this design; the frequency-probe blocks are the only
observable of them it records. The experiment is scoped to the one operation
the earlier experiments measured.

## 7. Results of the section 6 experiment

Ten runs, seeds 1 to 10, 15 November 2026, pinned to vCPU 2, binary built from
commit `b9ca0be`. I excluded no run or block, and no block was above three
times its condition's median. Everything in this section is read from
[`benchmarks/results/experiment/analysis.md`](benchmarks/results/experiment/analysis.md),
which `analyze.py` produces from the committed per-run output. The environment,
recorded compiler switches, disassembly, clock probe and sample hashes are in
the same directory. "Resolved" means all ten paired values share a sign, as
fixed in section 6. "Not resolved" means they do not, and says nothing about
whether a difference exists. Medians are given with the range of the ten
values. I explain nothing here.

### Against the control of the same loop shape (ns per operation)

| condition | whole-block minus control | reported minus control | whole-block minus reported |
|---|---|---|---|
| per-op `steady_clock`, inside | +156 (135 to 240) resolved | +119 (98 to 195) resolved | +37.0 (36.5 to 45.0) resolved |
| per-op `steady_clock`, outside | +159 (135 to 222) resolved | +121 (97 to 184) resolved | +37.4 (37.0 to 39.6) resolved |
| per-op `__rdtscp`+`lfence`, inside | +163 (127 to 259) resolved | +122 (88 to 217) resolved | +39.6 (38.4 to 42.6) resolved |
| per-op `__rdtscp`+`lfence`, outside | +176 (151 to 226) resolved | +135 (113 to 184) resolved | +38.8 (37.9 to 42.5) resolved |
| per-op `__rdtsc`, inside | +24.9 (17.5 to 95.4) resolved | -1.1 (-8.5 to +64.3) not resolved | +26.9 (23.9 to 33.2) resolved |
| per-op `__rdtsc`, outside | +31.9 (24.9 to 49.8) resolved | +2.5 (-15.1 to +11.6) not resolved | +29.1 (25.1 to 40.2) resolved |
| batched `steady_clock` 1 | +151 (131 to 359) resolved | +113 (94 to 316) resolved | +37.7 resolved |
| batched `steady_clock` 5 | +23.5 (13.9 to 32.9) resolved | +16.1 (6.4 to 25.6) resolved | +7.4 resolved |
| batched `steady_clock` 10 | +13.2 (-8.6 to +32.0) not resolved | +9.2 (-12.3 to +28.3) not resolved | +3.7 resolved |
| batched `steady_clock` 25 | +6.2 (0.9 to 22.4) resolved | +4.7 (-0.5 to +20.9) not resolved | +1.5 resolved |
| batched `steady_clock` 50 | +0.4 (-12.3 to +45.2) not resolved | -0.3 (-13.0 to +44.3) not resolved | +0.7 resolved |
| batched `steady_clock` 100 | +0.0 (-8.3 to +3.1) not resolved | -0.3 (-8.7 to +2.8) not resolved | +0.4 resolved |
| batched `__rdtsc` 1 | +31.1 (17.3 to 36.3) resolved | +16.5 (2.7 to 21.5) resolved | +14.8 resolved |
| batched `__rdtsc` 5 | +5.0 (0.6 to 10.8) resolved | +2.1 (-2.3 to +7.8) not resolved | +2.9 resolved |
| batched `__rdtsc` 10 | +2.0 (-3.6 to +8.8) not resolved | +0.5 (-5.1 to +7.3) not resolved | +1.5 resolved |
| batched `__rdtsc` 25 | +1.6 (-62.6 to +9.1) not resolved | +1.0 (-63.2 to +8.5) not resolved | +0.6 resolved |
| batched `__rdtsc` 50 | -0.3 (-23.2 to +10.2) not resolved | -0.6 (-23.5 to +9.9) not resolved | +0.3 resolved |
| batched `__rdtsc` 100 | -1.0 (-10.5 to +1.4) not resolved | -1.1 (-10.7 to +1.3) not resolved | +0.2 resolved |

The whole-block-minus-reported column is resolved for every condition and
nearly constant inside each. For the per-operation conditions it is 27 to 40 ns
per operation, and for the batched conditions it falls with batch size (38,
7.4, 3.7, 1.5, 0.7, 0.4 ns for `steady_clock` at batch 1, 5, 10, 25, 50, 100;
14.8, 2.9, 1.5, 0.6, 0.3, 0.2 for `__rdtsc`). It is the time inside the block
that the timestamps do not cover, and section 6 lists what is in it.

### The pre-registered contrasts

- **Question 1.** Per-op `steady_clock` (inside) minus batched `steady_clock`
  at 25: reported +116 ns (93 to 195), whole-block +152 (128 to 238), both
  resolved. Per-op `__rdtsc` (inside) minus batched `__rdtsc` at 25:
  whole-block +26.5 (15.8 to 97.1) resolved; reported +0.9 (-10.3 to +66.6)
  not resolved. Per-op against batch 1 of the same clock: not resolved for
  either clock on either statistic.
- **Question 2.** Inside minus outside is not resolved for any of the three
  per-operation clocks, on the reported mean or on the whole-block mean.
  Batched `__rdtsc` at 1 minus per-op `__rdtsc` inside, the loop-shape
  contrast on the reported mean: +41 ticks (-139 to +61), not resolved.
- **Question 3.** `steady_clock` minus `__rdtsc`, reported mean, same batch
  size: +98 ns at batch 1 (84 to 398), +13.3 at batch 5 (7.1 to 24.7), +12.8
  at batch 10 (0.1 to 42.8), all resolved; +3.9 at batch 25, +4.1 at 50, +0.5
  at 100, not resolved.
- **Question 4.** `control_flat`: within-run standard deviation, median over
  runs, 7.1 ns; between-run standard deviation of the per-run means 6.3 ns.
  `control_batched`: 9.7 and 3.3 ns. In seven of ten runs the first control
  block of the run was its highest or near it (73 to 216 ns per operation
  against 54 to 65 for most blocks). These describe drift and bound nothing.

### Descriptive percentiles

Per-operation `__rdtsc` reported a median run p50 of 72 ticks with consumption
inside and 72 with it outside; batched `__rdtsc` at 1 reported 144. All three
are in one binary, one session, with the disassembly in section 6. The
candidate from section 4, placement of result consumption, does not tell them
apart: both placements report 72. The loop shape does, in the p50. The mean
contrast that goes with it is not resolved, as I say under question 2.
Per-operation `steady_clock` reported a median run p50 of 150 to 150.5 ns in
both placements, and `__rdtscp` + `lfence` 384 and 396 ticks. The clock probe
in this session again reported an observed gcd of 24 for consecutive `__rdtsc`
read deltas.

### What this does and does not settle

- Timing single operations with `steady_clock` or with `__rdtscp` + `lfence`
  makes the block 155 to 176 ns per operation slower than the same loop with
  no clock, and the readings they report are 119 to 135 ns per operation
  above the control, on an operation the control runs in about 60 ns. Those
  are resolved under the rule, with the ranges shown.
- A bare `__rdtsc` pair per operation makes the block 25 to 32 ns per
  operation slower, resolved; the readings it reports are not resolved as
  different from the control. The 27 to 29 ns per operation that the block
  pays and the reading does not show is resolved.
- Batching with `steady_clock` reduces the reported inflation from +113 ns at
  batch 1 and +16 at batch 5, both resolved, to values that ten runs do not
  resolve at batch 10 and above. The whole-block cost at batch 25 is resolved
  at +6.2 ns per operation (0.9 to 22.4). "Not resolved" is not "zero".
- Nothing here establishes an individual-operation latency distribution, a
  cause for any number above, an optimal batch size, or that the two clocks
  agree beyond batch 10; it establishes that they differ at batch 1, 5 and 10.
- One machine, one operation, one session, ten consecutive runs.

## 8. Running it again on bare Linux

I am writing this before the run, same as section 6.

Everything above was measured under WSL2. I now boot Ubuntu directly on the
same laptop, so I want to run the section 6 experiment again and see what
changes. The protocol stays exactly as it is: same code, same conditions, ten
runs with seeds 1 to 10, pinned with `taskset -c 2`, nothing thrown away, same
analysis and same rule.

### What I fix this time

Under WSL2 I could not see or control the power state. Here I can, so:

- The laptop is on mains power and the battery is not charging.
- The power profile is `performance` (driver `amd-pstate-epp`, governor and
  energy preference both `performance`).
- Boost stays on. Core 2 and its SMT sibling, CPU 18, both stay online and I do
  not isolate anything. I only record this, I do not control it.
- One session of ten runs. The results go to
  `benchmarks/results/experiment-linux`, so the WSL2 results stay untouched.

My own rule says no run gets thrown away afterwards. That means the only moment
I can say "the machine is not ready" is before the start. So I wrote a small
check, `benchmarks/doctor.py`, and `run.sh` refuses to start if it finds a
problem. It looks at mains power, whether the battery is still charging, the
governor, the energy preference, the clocksource, the load average (below 1.0)
and how busy CPU 2 and CPU 18 were over one second (below 5% each). I picked
those two limits myself, they are a first guess. The output goes into
`environment.txt`, together with the CPU temperature.

### What I changed in the scripts

- `run.sh` takes the name of the results folder as a third argument.
- `dmesg` needs root on this system, so the kernel's TSC lines now come from
  `journalctl -k`.
- `uname -srvmo` instead of `uname -a`, so my hostname is not in the output.

The experiment itself (`latency_experiment.cpp`) and the analysis
(`analyze.py`, `extract_asm.py`) are unchanged.

### What is different from the WSL2 run anyway

- Ubuntu 26.04.1 LTS on the hardware with kernel 7.0.0-31, instead of kernel
  6.18 under WSL2. The compiler is the same, g++ 15.2.0.
- A different day and a rebuilt binary. `run.sh` writes `conditions.asm` again,
  and I will compare it with the WSL2 one and report whether they match.
- Under WSL2 the CPU frequency was managed by Windows and I never recorded it.
  So I do not know what power state the first run was in.

Because of that last point I will put the two sets of results next to each
other and describe them, nothing more. If they differ, this run cannot tell me
that the hypervisor is the reason.

### What I already know

To keep this honest, these are the things I saw before the run:

- I ran `p99kv_bench` seven times on this system as a quick look. That is not a
  measurement by the rules of section 1 and I did not commit it. GET hit
  throughput had a median of 17.1 million per second, against 12.5 under WSL2,
  and the gap between the fastest and slowest run was 8% instead of 57%.
- I ran the clock probe once while preparing. It reported a gcd of 1 for
  consecutive `__rdtsc` reads, a smallest non-zero delta of 1 and a p50 of 23
  ticks. Under WSL2 all three were 24. `run.sh` runs the probe again and that
  output is the one I commit.
- I started `run.sh` a few times with a single run into a throwaway folder, to
  check that it writes its files and that it stops when `doctor.py` complains.
  I did not read those numbers and I deleted the folder.

## 9. Results of the re-run on bare Linux

Ten runs, seeds 1 to 10, 6 December 2026, pinned to core 2, binary built from
commit `155e988`. I excluded no run or block, and no block was flagged.
Everything in this section is read from
[`benchmarks/results/experiment-linux/analysis.md`](benchmarks/results/experiment-linux/analysis.md),
which `analyze.py` produces from the committed per-run output. "Resolved" and
"not resolved" mean the same as in section 7. I explain nothing here either.

`doctor.py` reported no problem at the start: mains power, battery full,
`performance`, load average 0.21, CPU 2 and CPU 18 both 0.0% busy, 61 C. That
output is in `environment.txt`.

The machine code is the same as under WSL2. `conditions.asm` from this run and
the one from section 7 are identical byte for byte, checked with `cmp`. So the
two runs executed the same instructions for every condition.

### Against the control of the same loop shape (ns per operation)

Medians with the range of the ten values, rounded to one decimal.

| condition | whole-block minus control | reported minus control | whole-block minus reported |
|---|---|---|---|
| per-op `steady_clock`, inside | +63.8 (63.3 to 79.8) resolved | +46.4 (46.0 to 62.5) resolved | +17.4 resolved |
| per-op `steady_clock`, outside | +63.1 (62.0 to 64.3) resolved | +45.6 (44.7 to 46.7) resolved | +17.4 resolved |
| per-op `__rdtscp`+`lfence`, inside | +70.3 (59.5 to 71.2) resolved | +52.0 (41.4 to 52.9) resolved | +18.2 resolved |
| per-op `__rdtscp`+`lfence`, outside | +70.3 (64.8 to 71.5) resolved | +52.3 (46.8 to 53.3) resolved | +18.1 resolved |
| per-op `__rdtsc`, inside | +11.9 (11.6 to 15.9) resolved | +0.3 (-0.5 to +2.1) not resolved | +11.6 resolved |
| per-op `__rdtsc`, outside | +11.6 (1.5 to 12.4) resolved | -0.3 (-10.0 to +0.5) not resolved | +11.8 resolved |
| batched `steady_clock` 1 | +63.8 (51.3 to 64.6) resolved | +46.5 (34.1 to 47.4) resolved | +17.2 resolved |
| batched `steady_clock` 5 | +11.1 (10.9 to 11.8) resolved | +7.6 (7.3 to 8.3) resolved | +3.5 resolved |
| batched `steady_clock` 10 | +5.4 (0.4 to 5.8) resolved | +3.6 (-1.4 to +4.0) not resolved | +1.8 resolved |
| batched `steady_clock` 25 | +2.0 (1.6 to 2.5) resolved | +1.3 (0.9 to 1.8) resolved | +0.7 resolved |
| batched `steady_clock` 50 | +0.9 (-4.0 to +1.1) not resolved | +0.6 (-4.3 to +0.8) not resolved | +0.3 resolved |
| batched `steady_clock` 100 | +0.5 (0.0 to 0.8) resolved | +0.3 (-0.2 to +0.6) not resolved | +0.2 resolved |
| batched `__rdtsc` 1 | +12.9 (12.5 to 16.3) resolved | +5.8 (5.3 to 9.1) resolved | +7.1 resolved |
| batched `__rdtsc` 5 | +3.1 (2.5 to 3.7) resolved | +1.7 (1.1 to 2.2) resolved | +1.4 resolved |
| batched `__rdtsc` 10 | +1.4 (-9.6 to +1.7) not resolved | +0.7 (-10.3 to +1.0) not resolved | +0.7 resolved |
| batched `__rdtsc` 25 | +0.5 (-7.8 to +3.9) not resolved | +0.2 (-8.1 to +3.6) not resolved | +0.3 resolved |
| batched `__rdtsc` 50 | -0.1 (-0.5 to +1.8) not resolved | -0.2 (-0.7 to +1.7) not resolved | +0.1 resolved |
| batched `__rdtsc` 100 | +0.2 (-0.1 to +0.9) not resolved | +0.1 (-0.2 to +0.8) not resolved | +0.1 resolved |

Two rows are resolved by a very small margin, and I do not want to lean on
them. For batched `steady_clock` at 100 the smallest of the ten whole-block
values is +0.003 ns per operation (run 7). The other one is under question 2
below.

### The pre-registered contrasts

- **Question 1.** Per-op `steady_clock` (inside) minus batched `steady_clock`
  at 25: reported +45.2 ns (44.6 to 63.2), whole-block +61.9 (61.4 to 79.8),
  both resolved. Per-op `__rdtsc` (inside) minus batched `__rdtsc` at 25:
  whole-block +11.7 (8.4 to 16.1) resolved; reported +0.4 (-2.8 to +2.6) not
  resolved. Per-op against batch 1 of the same clock: not resolved for
  `steady_clock` on either statistic. For `__rdtsc` the reported mean is
  resolved at -4.9 ns (-16.5 to -2.7), so the per-op reading is lower than the
  batch-1 reading, and the whole-block mean is not resolved.
- **Question 2.** Inside minus outside is not resolved for `steady_clock` or
  for `__rdtscp` + `lfence`, on either mean. For bare `__rdtsc` the reported
  mean is resolved at +1.4 ticks (0.0 to 4.8), but in run 3 the difference was
  81 ticks over all 200,000 operations, which is +0.0004 ticks per operation.
  One run that close to zero is all that keeps it resolved. Its whole-block
  mean is not resolved. Batched `__rdtsc` at 1 minus per-op `__rdtsc` inside,
  the loop-shape contrast on the reported mean: +11.8 ticks (6.5 to 39.6),
  resolved.
- **Question 3.** `steady_clock` minus `__rdtsc`, reported mean, same batch
  size: +41.1 ns at batch 1 (27.6 to 41.9), +5.8 at batch 5 (5.4 to 7.0), +3.0
  at batch 10 (0.4 to 4.0), all resolved; +1.0 at batch 25, +0.5 at 50, +0.2
  at 100, not resolved.
- **Question 4.** `control_flat`: within-run standard deviation, median over
  runs, 0.68 ns; between-run standard deviation of the per-run means 0.70 ns.
  `control_batched`: 1.92 and 0.86 ns. In all ten runs the first control block
  of the run was its highest (35.2 to 49.1 ns per operation against 25 to 28
  for almost all other blocks). Run 10 had one more slow block, 48.1 ns at
  position 48. These describe drift and bound nothing.

### Descriptive percentiles

Per-operation `__rdtsc` reported a run p50 of 47 ticks in all ten runs, with
consumption inside and with it outside. Batched `__rdtsc` at 1 reported 71 in
eight runs and 72 in two. Per-operation `steady_clock` reported 70 ns in all ten
runs in both placements, and `__rdtscp` + `lfence` a median of 192 ticks.

Section 3 saw only multiples of 24 ticks. Here every per-operation p50, p95
and p99 in ticks, 150 values over the ten runs, is a multiple of 24 or one
less than a multiple of 24: 47, 71, 168, 192, 335, 647. The clock probe in this
session reported an observed gcd of 1 for consecutive `__rdtsc` read deltas,
with a smallest non-zero delta of 1 and a p50 of 23 ticks, the same as when I
prepared. For the empty `__rdtscp` + `lfence` pair the gcd was 24 and the p50
48 ticks. I describe this pattern and do not explain it here.

The frequency probe gave 2.155 to 2.184 adds per tick at the start of each run
and 2.068 to 2.139 later in the run. Under WSL2 it ranged from 0.370 to 1.012.

### Next to the WSL2 run

Medians in ns per operation. The WSL2 column is from section 7.

| | WSL2 | bare Linux |
|---|---|---|
| control, most blocks | 54 to 65 | 25 to 28 |
| `control_flat`, within-run standard deviation | 7.1 | 0.68 |
| per-op `steady_clock`, whole-block minus control | +156 | +63.8 |
| per-op `steady_clock`, reported minus control | +119 | +46.4 |
| per-op `__rdtsc`, whole-block minus control | +24.9 | +11.9 |
| per-op `__rdtsc`, reported minus control | -1.1, not resolved | +0.3, not resolved |
| batched `steady_clock` 25, whole-block minus control | +6.2 | +2.0 |

### What this does and does not settle

- On bare Linux the same instructions ran more than twice as fast and the
  control varied about ten times less inside a run. As section 8 says, this
  run cannot tell me that the hypervisor is the reason. The power state of the
  WSL2 run is unknown and the two runs are three weeks apart.
- The picture from section 7 holds. Timing single operations with
  `steady_clock` or with `__rdtscp` + `lfence` makes the block 63 to 70 ns per
  operation slower, on an operation the control runs in about 26 ns, and the
  readings are 46 to 52 ns above the control. A bare `__rdtsc` pair makes the
  block about 12 ns per operation slower and its reading is not resolved as
  different from the control.
- With less spread, batching with `steady_clock` is now resolved at batch 25
  in the reading as well, at +1.3 ns per operation (0.9 to 1.8). The two
  clocks still differ at batch 1, 5 and 10 and not resolvably beyond that.
- The first block of every run is slow. I did not expect that and I have not
  explained it.
- One machine, one operation, one session, ten consecutive runs.

## 10. The TSC on this CPU moves in steps of 24 ticks

Sections 3, 7 and 9 all ran into the same pattern. Under WSL2 every
per-operation TSC percentile was a multiple of 24 ticks. On bare Linux they
were a multiple of 24 or one less. I described it each time and explained
nothing. This section is one small program that looks only at that.

### What the program does

[`benchmarks/tsc_step.cpp`](benchmarks/tsc_step.cpp) reads `__rdtsc` two
million times in a row and keeps every value. Between two reads it does `work`
multiply-adds, so I can make the gap between two reads bigger. It does this for
ten values of `work`. After each loop it takes every value modulo the step,
which is 24 unless I pass another number, and counts:

- `on_step`: the value is a multiple of the step.
- `plus_one`: the value is a multiple of the step plus one.
- `other`: anything else.
- `not_prev1`: a `plus_one` value that is not the read before it plus one.
- `equal`: the value is the same as the read before it.
- `gcd`: the greatest common divisor of all differences between two reads in a
  row.

The last column is a simple model. If the counter only moves once per step and
a read lands at a random moment inside a step, then a share of
`1 - gap / step` of the reads comes before the counter has moved again, where
`gap` is the mean number of ticks between two reads.

```
cmake -S . -B build
cmake --build build --target p99kv_tsc_step
taskset -c 2 ./build/p99kv_tsc_step
taskset -c 2 ./build/p99kv_tsc_step 48
```

### Result

Recorded on 6 December 2026 at 14:01 UTC on bare Linux, pinned to core 2.
`doctor.py` reported no problem: mains power, battery full, `performance`,
load average 0.69, 76 C. The output is in
[`benchmarks/results/2026-12-06-tsc-step-linux.txt`](benchmarks/results/2026-12-06-tsc-step-linux.txt).
I ran the program on top of commit `c2abd08`, before it was committed itself,
so the file also records the SHA-256 of the source file.

I ran it once before this with the shares printed only as percentages. Then I
changed the output to counts, added the last row and ran it again. I did not
keep the first output.

| work | gap in ticks | multiple of 24 | multiple of 24 plus one | other | share plus one | model |
|---|---|---|---|---|---|---|
| 0 | 16.21 | 1,332,617 | 667,382 | 0 | 33.369% | 32.451% |
| 4 | 16.38 | 1,358,916 | 641,083 | 0 | 32.054% | 31.744% |
| 8 | 16.47 | 1,364,175 | 635,824 | 0 | 31.791% | 31.379% |
| 10 | 18.87 | 1,563,128 | 436,871 | 0 | 21.844% | 21.358% |
| 12 | 22.55 | 1,868,105 | 131,894 | 0 | 6.595% | 6.037% |
| 14 | 26.25 | 1,998,749 | 1,250 | 0 | 0.063% | 0.000% |
| 16 | 30.02 | 1,999,288 | 711 | 0 | 0.036% | 0.000% |
| 24 | 44.79 | 1,999,993 | 6 | 0 | 0.000% | 0.000% |
| 32 | 59.87 | 1,999,998 | 1 | 0 | 0.000% | 0.000% |
| 64 | 118.42 | 1,999,999 | 0 | 0 | 0.000% | 0.000% |

- `other` is 0 in every row. All 19,999,990 values are a multiple of 24 or a
  multiple of 24 plus one.
- `not_prev1` is 0 in every row. Each of the 2,515,022 values that are one more
  than a multiple of 24 is exactly the read before it plus one.
- `equal` is 0 in every row. Two reads never gave the same value.
- The share of `plus_one` goes down as the gap goes up: 33.4% at a gap of
  16.21 ticks, 6.6% at 22.55, 0.06% at 26.25, and 6, 1 and 0 reads out of two
  million in the last three rows.
- The gcd is 24 only in the last row, the one row without a `plus_one` value.
- The model is 0.3 to 0.9 percentage points below what I counted in the rows
  where the gap is shorter than a step. It uses the mean gap. The gaps are not
  all the same length, and a gap longer than a step cannot count for less than
  zero, so I expect it to come out a bit low. I did not check that this is the
  whole difference.
- The first three rows have almost the same gap, 16.21 to 16.47 ticks. Up to
  8 multiply-adds hardly made the loop slower.

With a step of 48, between 1,000,298 and 1,000,606 of the 1,999,999 values in
each row are in `other`, which is half. So 48 does not fit.

### How I read this

The counter does not go up by one every tick. The value I get moves once every
24 ticks, and then by 24 at once. At 2.3955 ticks/ns that is one step every
10.02 ns. If I read again before it has moved, I do not get the same value, I
get the last one plus one. That way a later read is always bigger than an
earlier one. This is what the counts fit with. I cannot look inside the CPU,
and I did not find a document from AMD that describes it.

### What it explains above

- **Sections 3 and 7, WSL2.** Every value was a multiple of 24 and the clock
  probe gave a gcd of 24. That is what the last row of the table looks like:
  reads that are always more than one step apart. The frequency probe got
  less than half as many adds done per tick in section 7 as in section 9, so
  slower reads are plausible there, but I did not test that.
- **Section 9, bare Linux.** The loop is fast enough here that the first read
  of a pair often comes within one step after the last read of the pair
  before it. That first read is then a `plus_one` value, and the difference
  comes out one less than a multiple of 24. That fits with the p50s of 47 and
  71.
- **The raw samples of section 9.** I counted my own copy of them, which
  matches `samples.sha256`. The samples themselves are not in the repository.
  Of the 6,000,000 samples timed with a bare `__rdtsc` pair, 4,292,703 are a
  multiple of 24, 1,374,808 are one less than a multiple of 24 and 332,489 are
  exactly 1. There is no other value. All 4,000,000 `__rdtscp` + `lfence`
  samples are multiples of 24.

A sample of 1 tick does not mean the operation took 0.4 ns. It means both
reads landed in the same step. That is 5.5% of the bare `__rdtsc` samples
of section 9.

So a single `__rdtsc` interval on this CPU has a resolution of about 10 ns.
The control runs one operation in about 26 ns, which is two and a half steps.
This is one more reason why the per-operation percentiles in this file are not
an individual-operation latency distribution, as the first point of section 5
says.

### What this does not show

- Why the CPU works like this.
- Anything about another CPU. This is one AMD Ryzen 9 8940HX, family 25 model
  97, and one core of it.
- What a third read inside one step returns. The mean gap here is 16 ticks at
  best and no value was two more than a multiple of 24, so I think three reads
  never landed in one step.
- Whether the WSL2 numbers have the reason I give above. I cannot go back to
  that session.
- Anything about `steady_clock`. Section 3 saw a 10 ns pattern there too, but
  this program does not read that clock.

## Open

- Find out why the first control block of every run is slower than the rest.
- Disassemble the control loop and the timed loop of `p99kv_bench` itself and
  record whether they differ beyond the clock calls.
- Explain the run-to-run spread in section 1 before I treat any single-run
  number as a result.
