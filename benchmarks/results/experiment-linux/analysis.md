# Analysis of the section 6 experiment

10 runs. Values per run are listed in run order; median; range; rule outcome.

Flags (whole-block time above three times the median of its condition across runs):

- none

## Primary statistics, per condition (ns/op)

| condition | control | statistic | per run | median | range | rule |
|---|---|---|---|---|---|---|
| batched_chrono@10 | control_batched | whole-block minus control | +0.4 +5.6 +5.8 +5.1 +1.2 +5.6 +5.4 +5.4 +5.2 +5.3 | +5.38 | +0.40 to +5.85 | resolved |
| batched_chrono@10 | control_batched | reported minus control | -1.4 +3.8 +4.1 +3.4 -0.5 +3.8 +3.7 +3.7 +3.4 +3.6 | +3.61 | -1.35 to +4.05 | not resolved at n=10 |
| batched_chrono@10 | control_batched | whole-block minus reported | +1.7 +1.7 +1.8 +1.7 +1.7 +1.8 +1.7 +1.7 +1.7 +1.8 | +1.75 | +1.73 to +1.79 | resolved |
| batched_rdtsc@10 | control_batched | whole-block minus control | +1.7 +1.5 +1.4 +1.2 +1.2 +1.5 +1.7 +1.4 -9.6 +0.2 | +1.36 | -9.64 to +1.68 | not resolved at n=10 |
| batched_rdtsc@10 | control_batched | reported minus control | +1.0 +0.8 +0.7 +0.4 +0.5 +0.8 +0.9 +0.6 -10.3 -0.5 | +0.65 | -10.34 to +0.98 | not resolved at n=10 |
| batched_rdtsc@10 | control_batched | whole-block minus reported | +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 | +0.71 | +0.70 to +0.73 | resolved |
| batched_rdtsc@100 | control_batched | whole-block minus control | -0.0 +0.5 -0.1 -0.1 +0.7 +0.5 +0.9 +0.2 +0.1 +0.2 | +0.21 | -0.13 to +0.90 | not resolved at n=10 |
| batched_rdtsc@100 | control_batched | reported minus control | -0.1 +0.4 -0.1 -0.2 +0.6 +0.5 +0.8 +0.1 +0.1 +0.1 | +0.14 | -0.20 to +0.82 | not resolved at n=10 |
| batched_rdtsc@100 | control_batched | whole-block minus reported | +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 | +0.07 | +0.07 to +0.07 | resolved |
| batched_chrono@50 | control_batched | whole-block minus control | +0.9 +0.6 +0.9 -4.0 +1.0 +1.1 +1.0 +1.0 +1.1 +0.0 | +0.95 | -3.95 to +1.15 | not resolved at n=10 |
| batched_chrono@50 | control_batched | reported minus control | +0.6 +0.2 +0.6 -4.3 +0.6 +0.8 +0.6 +0.7 +0.7 -0.3 | +0.60 | -4.31 to +0.80 | not resolved at n=10 |
| batched_chrono@50 | control_batched | whole-block minus reported | +0.3 +0.3 +0.3 +0.4 +0.4 +0.3 +0.3 +0.4 +0.4 +0.4 | +0.35 | +0.35 to +0.35 | resolved |
| batched_rdtsc@25 | control_batched | whole-block minus control | +0.6 +0.5 +0.4 +0.3 +0.3 -7.8 +0.6 +3.9 +2.9 +0.3 | +0.47 | -7.80 to +3.90 | not resolved at n=10 |
| batched_rdtsc@25 | control_batched | reported minus control | +0.3 +0.2 +0.2 -0.0 +0.0 -8.1 +0.3 +3.6 +2.7 +0.1 | +0.19 | -8.08 to +3.60 | not resolved at n=10 |
| batched_rdtsc@25 | control_batched | whole-block minus reported | +0.3 +0.3 +0.3 +0.3 +0.3 +0.3 +0.3 +0.3 +0.3 +0.3 | +0.28 | +0.28 to +0.29 | resolved |
| per_op_rdtscp_lfence_inside | control_flat | whole-block minus control | +70.4 +70.8 +70.0 +71.2 +70.5 +70.2 +68.4 +59.5 +71.0 +69.4 | +70.28 | +59.49 to +71.22 | resolved |
| per_op_rdtscp_lfence_inside | control_flat | reported minus control | +52.2 +52.5 +51.8 +52.9 +52.0 +52.1 +50.1 +41.4 +52.7 +51.2 | +52.05 | +41.41 to +52.92 | resolved |
| per_op_rdtscp_lfence_inside | control_flat | whole-block minus reported | +18.2 +18.3 +18.2 +18.3 +18.5 +18.1 +18.3 +18.1 +18.3 +18.1 | +18.25 | +18.07 to +18.52 | resolved |
| batched_chrono@25 | control_batched | whole-block minus control | +1.9 +2.0 +1.9 +1.9 +2.5 +2.0 +1.9 +2.1 +2.4 +1.6 | +1.97 | +1.56 to +2.47 | resolved |
| batched_chrono@25 | control_batched | reported minus control | +1.2 +1.3 +1.2 +1.2 +1.8 +1.3 +1.2 +1.4 +1.7 +0.9 | +1.27 | +0.86 to +1.77 | resolved |
| batched_chrono@25 | control_batched | whole-block minus reported | +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 +0.7 | +0.70 | +0.69 to +0.71 | resolved |
| batched_rdtsc@1 | control_batched | whole-block minus control | +12.5 +12.7 +13.1 +13.1 +13.0 +12.5 +12.5 +16.3 +12.7 +13.7 | +12.87 | +12.46 to +16.34 | resolved |
| batched_rdtsc@1 | control_batched | reported minus control | +5.4 +5.6 +5.9 +6.0 +5.9 +5.4 +5.3 +9.1 +5.6 +6.4 | +5.75 | +5.33 to +9.08 | resolved |
| batched_rdtsc@1 | control_batched | whole-block minus reported | +7.1 +7.1 +7.1 +7.1 +7.1 +7.1 +7.1 +7.3 +7.1 +7.2 | +7.13 | +7.10 to +7.26 | resolved |
| per_op_rdtscp_lfence_outside | control_flat | whole-block minus control | +70.1 +64.8 +70.5 +71.5 +69.8 +70.5 +70.2 +70.4 +70.5 +70.2 | +70.34 | +64.76 to +71.49 | resolved |
| per_op_rdtscp_lfence_outside | control_flat | reported minus control | +52.0 +46.8 +52.5 +53.3 +51.6 +52.6 +52.2 +52.4 +52.4 +52.1 | +52.30 | +46.77 to +53.32 | resolved |
| per_op_rdtscp_lfence_outside | control_flat | whole-block minus reported | +18.0 +18.0 +18.1 +18.2 +18.2 +17.9 +18.0 +18.1 +18.1 +18.1 | +18.06 | +17.93 to +18.20 | resolved |
| per_op_chrono_outside | control_flat | whole-block minus control | +63.1 +63.5 +63.5 +62.3 +62.5 +63.1 +62.6 +63.1 +64.3 +62.0 | +63.08 | +62.04 to +64.30 | resolved |
| per_op_chrono_outside | control_flat | reported minus control | +45.8 +45.9 +46.2 +45.0 +45.0 +45.7 +45.3 +45.6 +46.7 +44.7 | +45.62 | +44.70 to +46.70 | resolved |
| per_op_chrono_outside | control_flat | whole-block minus reported | +17.3 +17.5 +17.3 +17.3 +17.4 +17.4 +17.3 +17.5 +17.6 +17.3 | +17.37 | +17.26 to +17.59 | resolved |
| batched_rdtsc@5 | control_batched | whole-block minus control | +3.2 +3.2 +3.1 +2.9 +3.1 +3.7 +3.1 +3.4 +3.2 +2.5 | +3.14 | +2.49 to +3.67 | resolved |
| batched_rdtsc@5 | control_batched | reported minus control | +1.8 +1.8 +1.7 +1.5 +1.7 +2.2 +1.7 +2.0 +1.7 +1.1 | +1.71 | +1.09 to +2.24 | resolved |
| batched_rdtsc@5 | control_batched | whole-block minus reported | +1.4 +1.4 +1.4 +1.5 +1.4 +1.4 +1.4 +1.4 +1.4 +1.4 | +1.42 | +1.41 to +1.45 | resolved |
| per_op_chrono_inside | control_flat | whole-block minus control | +63.3 +63.5 +68.5 +63.7 +63.6 +63.8 +64.2 +63.8 +63.5 +79.8 | +63.75 | +63.32 to +79.85 | resolved |
| per_op_chrono_inside | control_flat | reported minus control | +45.9 +46.1 +51.1 +46.4 +46.1 +46.4 +46.8 +46.4 +46.1 +62.6 | +46.37 | +45.95 to +62.55 | resolved |
| per_op_chrono_inside | control_flat | whole-block minus reported | +17.4 +17.5 +17.4 +17.3 +17.5 +17.5 +17.4 +17.4 +17.4 +17.3 | +17.39 | +17.30 to +17.52 | resolved |
| batched_chrono@5 | control_batched | whole-block minus control | +11.0 +11.8 +11.2 +10.9 +10.9 +11.0 +11.3 +11.1 +11.0 +11.2 | +11.09 | +10.86 to +11.76 | resolved |
| batched_chrono@5 | control_batched | reported minus control | +7.6 +8.3 +7.7 +7.3 +7.3 +7.6 +7.8 +7.6 +7.4 +7.6 | +7.59 | +7.30 to +8.28 | resolved |
| batched_chrono@5 | control_batched | whole-block minus reported | +3.5 +3.5 +3.5 +3.6 +3.5 +3.5 +3.5 +3.5 +3.6 +3.5 | +3.49 | +3.48 to +3.64 | resolved |
| per_op_rdtsc_outside | control_flat | whole-block minus control | +12.4 +11.5 +4.0 +12.0 +12.0 +11.6 +1.5 +10.9 +12.2 +11.1 | +11.56 | +1.47 to +12.44 | resolved |
| per_op_rdtsc_outside | control_flat | reported minus control | +0.5 -0.2 -7.7 +0.0 +0.3 -0.3 -10.0 -0.9 +0.2 -0.3 | -0.26 | -10.03 to +0.53 | not resolved at n=10 |
| per_op_rdtsc_outside | control_flat | whole-block minus reported | +11.9 +11.8 +11.7 +12.0 +11.7 +11.9 +11.5 +11.8 +11.9 +11.4 | +11.78 | +11.43 to +11.99 | resolved |
| batched_rdtsc@50 | control_batched | whole-block minus control | +0.3 -0.1 +0.1 -0.1 +1.8 -0.1 -0.3 -0.5 +0.1 +0.0 | -0.05 | -0.51 to +1.83 | not resolved at n=10 |
| batched_rdtsc@50 | control_batched | reported minus control | +0.2 -0.3 -0.0 -0.3 +1.7 -0.3 -0.5 -0.6 -0.0 -0.1 | -0.19 | -0.65 to +1.68 | not resolved at n=10 |
| batched_rdtsc@50 | control_batched | whole-block minus reported | +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 +0.1 | +0.14 | +0.14 to +0.14 | resolved |
| batched_chrono@100 | control_batched | whole-block minus control | +0.4 +0.2 +0.5 +0.5 +0.8 +0.5 +0.0 +0.3 +0.6 +0.5 | +0.48 | +0.00 to +0.79 | resolved |
| batched_chrono@100 | control_batched | reported minus control | +0.2 +0.0 +0.3 +0.3 +0.6 +0.3 -0.2 +0.1 +0.4 +0.3 | +0.30 | -0.17 to +0.61 | not resolved at n=10 |
| batched_chrono@100 | control_batched | whole-block minus reported | +0.2 +0.2 +0.2 +0.2 +0.2 +0.2 +0.2 +0.2 +0.2 +0.2 | +0.18 | +0.17 to +0.18 | resolved |
| batched_chrono@1 | control_batched | whole-block minus control | +62.0 +64.3 +64.6 +64.6 +63.7 +63.9 +63.4 +63.9 +61.5 +51.3 | +63.80 | +51.27 to +64.61 | resolved |
| batched_chrono@1 | control_batched | reported minus control | +44.7 +47.0 +47.3 +47.3 +46.4 +46.6 +46.2 +46.6 +44.2 +34.1 | +46.48 | +34.11 to +47.35 | resolved |
| batched_chrono@1 | control_batched | whole-block minus reported | +17.2 +17.2 +17.3 +17.2 +17.4 +17.3 +17.2 +17.3 +17.2 +17.2 | +17.24 | +17.15 to +17.35 | resolved |
| per_op_rdtsc_inside | control_flat | whole-block minus control | +15.9 +11.6 +11.8 +12.5 +12.7 +11.9 +11.8 +11.8 +11.8 +12.6 | +11.89 | +11.58 to +15.94 | resolved |
| per_op_rdtsc_inside | control_flat | reported minus control | +2.1 +0.2 +0.3 +0.6 +1.3 +0.2 +0.3 +0.3 -0.5 +1.0 | +0.31 | -0.50 to +2.12 | not resolved at n=10 |
| per_op_rdtsc_inside | control_flat | whole-block minus reported | +13.8 +11.3 +11.5 +11.8 +11.4 +11.7 +11.6 +11.5 +12.3 +11.7 | +11.61 | +11.34 to +13.82 | resolved |

## Pre-registered contrasts

| question | contrast | unit | per run | median | range | rule |
|---|---|---|---|---|---|---|
| Q1 reported | per_op_chrono_inside minus batched_chrono@1 | ns | -1.4 -0.6 +4.0 -0.6 +0.1 -0.2 +0.7 +0.1 -0.5 +18.2 | -0.07 | -1.36 to +18.24 | not resolved at n=10 |
| Q1 whole-block | per_op_chrono_inside minus batched_chrono@1 | ns | -1.2 -0.4 +4.1 -0.5 +0.2 -0.0 +0.8 +0.1 -0.3 +18.4 | +0.05 | -1.24 to +18.38 | not resolved at n=10 |
| Q1 reported | per_op_chrono_inside minus batched_chrono@25 | ns | +44.9 +44.9 +50.3 +44.9 +44.6 +45.4 +45.9 +45.4 +44.8 +63.2 | +45.17 | +44.57 to +63.20 | resolved |
| Q1 whole-block | per_op_chrono_inside minus batched_chrono@25 | ns | +61.5 +61.6 +67.0 +61.6 +61.4 +62.2 +62.7 +62.1 +61.5 +79.8 | +61.85 | +61.39 to +79.81 | resolved |
| Q1 reported | per_op_rdtsc_inside minus batched_rdtsc@1 | ns | -2.7 -5.2 -5.4 -4.9 -4.4 -5.0 -4.9 -8.6 -4.5 -16.5 | -4.94 | -16.52 to -2.72 | resolved |
| Q1 whole-block | per_op_rdtsc_inside minus batched_rdtsc@1 | ns | +4.0 -1.0 -1.0 -0.2 -0.1 -0.4 -0.5 -4.4 +0.7 -12.1 | -0.43 | -12.10 to +4.00 | not resolved at n=10 |
| Q1 reported | per_op_rdtsc_inside minus batched_rdtsc@25 | ns | +2.6 +0.2 +0.4 +1.7 +0.9 -0.1 +0.4 -2.8 -1.8 +1.7 | +0.41 | -2.81 to +2.59 | not resolved at n=10 |
| Q1 whole-block | per_op_rdtsc_inside minus batched_rdtsc@25 | ns | +16.1 +11.3 +11.7 +13.2 +12.1 +11.4 +11.7 +8.4 +10.2 +13.0 | +11.69 | +8.40 to +16.13 | resolved |
| Q2 reported | per_op_chrono_inside minus per_op_chrono_outside | ns | -0.2 +0.1 +5.3 +1.5 +1.3 -0.4 +1.1 +0.6 -0.8 +19.0 | +0.85 | -0.83 to +19.04 | not resolved at n=10 |
| Q2 whole-block | per_op_chrono_inside minus per_op_chrono_outside | ns | -0.1 -0.0 +5.4 +1.5 +1.3 -0.3 +1.2 +0.4 -1.0 +19.0 | +0.81 | -1.03 to +19.00 | not resolved at n=10 |
| Q2 reported | per_op_rdtsc_inside minus per_op_rdtsc_outside | ticks | +4.8 +0.6 +0.0 +3.8 +1.9 +0.8 +1.0 +0.2 +1.9 +3.6 | +1.44 | +0.00 to +4.78 | resolved |
| Q2 whole-block | per_op_rdtsc_inside minus per_op_rdtsc_outside | ns | +3.9 -0.2 -0.2 +1.4 +0.5 +0.2 +0.5 -0.2 +1.1 +1.7 | +0.51 | -0.19 to +3.91 | not resolved at n=10 |
| Q2 reported | per_op_rdtscp_lfence_inside minus per_op_rdtscp_lfence_outside | ticks | -0.6 +1.4 -1.4 -0.9 -0.4 -0.9 +0.4 -2.9 +0.2 -1.7 | -0.75 | -2.87 to +1.45 | not resolved at n=10 |
| Q2 whole-block | per_op_rdtscp_lfence_inside minus per_op_rdtscp_lfence_outside | ns | -0.1 +0.9 -0.4 -0.3 +0.1 -0.2 +0.5 -1.2 +0.2 -0.7 | -0.18 | -1.17 to +0.92 | not resolved at n=10 |
| Q2 loop shape (reported, ticks) | batched_rdtsc@1 minus per_op_rdtsc_inside | ticks | +6.5 +12.5 +13.0 +11.7 +10.6 +11.9 +11.8 +20.6 +10.7 +39.6 | +11.82 | +6.51 to +39.57 | resolved |
| Q3 reported | batched_chrono@1 minus batched_rdtsc@1 | ns | +41.9 +41.2 +41.6 +40.6 +40.3 +41.2 +41.0 +37.4 +41.2 +27.6 | +41.08 | +27.59 to +41.92 | resolved |
| Q3 reported | batched_chrono@5 minus batched_rdtsc@5 | ns | +5.7 +6.3 +5.9 +5.6 +6.0 +5.4 +6.0 +5.5 +5.8 +7.0 | +5.84 | +5.39 to +7.02 | resolved |
| Q3 reported | batched_chrono@10 minus batched_rdtsc@10 | ns | +3.0 +3.1 +3.3 +3.0 +2.9 +4.0 +2.4 +3.1 +2.4 +0.4 | +2.98 | +0.38 to +3.98 | resolved |
| Q3 reported | batched_chrono@25 minus batched_rdtsc@25 | ns | +1.0 +1.2 +1.2 +1.7 +1.1 +0.5 +1.1 -2.2 -1.4 +0.8 | +1.04 | -2.18 to +1.66 | not resolved at n=10 |
| Q3 reported | batched_chrono@50 minus batched_rdtsc@50 | ns | +0.4 +0.3 +0.6 +0.8 -0.9 +0.9 +1.1 +0.4 +0.7 +0.1 | +0.52 | -0.91 to +1.13 | not resolved at n=10 |
| Q3 reported | batched_chrono@100 minus batched_rdtsc@100 | ns | +0.2 -0.5 +0.2 +0.4 +1.0 -0.9 -0.8 +0.0 +0.3 +0.2 | +0.20 | -0.92 to +1.04 | not resolved at n=10 |

## Question 4: control blocks (whole-block ns/op)

### control_flat

| run | values by position | range | sd |
|---|---|---|---|
| 1 | 25.5@16 25.8@18 26.0@25 26.2@27 26.1@28 25.5@30 25.5@34 25.6@36 25.6@41 25.7@43 26.2@53 26.0@55 | 25.5 to 26.2 | 0.26 |
| 2 | 36.3@1 25.6@3 25.5@7 25.7@9 25.7@10 26.0@12 25.6@25 25.7@27 25.9@28 25.7@30 25.6@38 25.5@40 | 25.5 to 36.3 | 2.95 |
| 3 | 41.8@1 25.8@3 25.6@8 25.8@10 26.0@11 25.9@13 26.1@29 25.8@31 25.6@35 25.5@37 25.8@38 26.2@40 | 25.5 to 41.8 | 4.40 |
| 4 | 27.2@7 27.2@9 26.2@13 26.3@15 26.2@16 26.2@18 26.0@19 26.5@21 25.7@25 26.8@27 26.2@41 26.6@43 | 25.7 to 27.2 | 0.44 |
| 5 | 26.1@10 26.2@12 26.2@22 26.5@24 26.0@28 26.6@30 26.6@31 26.6@33 25.8@47 26.9@49 26.9@50 27.0@52 | 25.8 to 27.0 | 0.36 |
| 6 | 26.2@10 25.8@12 26.0@13 26.0@15 25.5@22 26.3@24 25.7@34 25.7@36 25.7@37 26.0@39 25.5@49 28.0@51 | 25.5 to 28.0 | 0.64 |
| 7 | 45.5@1 25.5@3 25.4@10 25.8@12 25.6@16 30.6@18 25.7@19 25.9@21 25.3@41 26.0@43 26.1@44 25.9@46 | 25.3 to 45.5 | 5.50 |
| 8 | 45.9@1 26.8@3 25.7@7 26.3@9 26.2@29 26.3@31 26.4@32 27.8@34 27.1@35 26.0@37 25.8@53 26.2@55 | 25.7 to 45.9 | 5.40 |
| 9 | 28.5@19 26.4@21 26.2@22 26.1@24 25.8@28 26.7@30 25.9@35 26.0@37 26.1@44 25.9@46 25.7@50 26.1@52 | 25.7 to 28.5 | 0.71 |
| 10 | 25.8@4 26.9@6 26.2@7 26.0@9 25.8@28 26.2@30 26.1@34 26.3@36 27.7@37 26.9@39 26.1@43 26.9@45 | 25.8 to 27.7 | 0.55 |

across-run median of within-run sd: 0.68 ns; between-run sd of per-run means: 0.70 ns

The within-run spread is a description of drift and is not a bound on any paired difference.

### control_batched

| run | values by position | range | sd |
|---|---|---|---|
| 1 | 35.7@1 25.6@3 25.2@4 25.3@6 25.4@7 25.4@9 25.3@10 25.5@12 25.3@13 25.3@15 25.5@19 25.2@21 25.5@22 25.5@24 25.5@31 25.2@33 25.4@38 25.3@40 25.6@44 25.2@46 25.2@47 25.3@49 25.2@50 31.0@52 | 25.2 to 35.7 | 2.30 |
| 2 | 25.4@4 25.3@6 25.4@13 25.4@15 25.3@16 25.4@18 25.2@19 25.5@21 25.4@22 25.2@24 25.1@32 25.4@34 25.2@35 25.2@37 25.2@41 25.2@43 25.5@44 25.3@46 25.3@47 25.2@49 25.5@50 25.7@52 25.5@53 25.4@55 | 25.1 to 25.7 | 0.14 |
| 3 | 25.5@5 25.4@7 25.8@14 25.3@16 25.4@17 25.4@19 25.5@20 25.5@22 25.5@23 25.5@25 25.4@26 25.4@28 25.9@32 25.7@34 25.7@41 25.4@43 25.3@44 25.5@46 25.8@47 25.7@49 25.4@50 25.7@52 25.6@53 25.5@55 | 25.3 to 25.9 | 0.16 |
| 4 | 36.1@1 26.4@3 26.6@4 26.9@6 26.7@10 26.6@12 27.0@22 26.1@24 26.6@28 26.2@30 25.5@32 26.5@34 26.3@35 26.2@37 26.6@38 26.5@40 26.7@44 26.2@46 26.4@47 26.1@49 26.1@50 26.3@52 26.2@53 26.2@55 | 25.5 to 36.1 | 1.96 |
| 5 | 35.2@1 25.9@3 25.7@4 26.2@6 26.0@7 26.1@9 26.1@13 26.0@15 26.3@16 26.4@18 26.1@19 26.4@21 25.5@25 26.1@27 26.3@34 27.4@36 25.6@37 25.9@39 27.3@40 25.9@42 26.7@43 26.7@45 25.7@53 25.5@55 | 25.5 to 35.2 | 1.87 |
| 6 | 43.1@1 25.4@3 25.6@4 26.7@6 26.4@7 26.3@9 26.1@16 25.4@18 25.5@19 25.4@21 25.9@25 25.3@27 25.5@28 25.9@30 25.3@31 25.3@33 25.6@40 25.3@42 25.3@43 25.4@45 25.4@46 25.4@48 25.7@53 25.6@55 | 25.3 to 43.1 | 3.51 |
| 7 | 26.1@4 25.2@6 25.3@7 25.6@9 25.8@13 25.2@15 25.8@22 25.3@24 25.2@25 26.1@27 25.2@28 25.6@30 25.1@31 25.1@33 25.1@35 25.2@37 25.5@38 25.2@40 25.6@47 25.0@49 25.3@50 25.4@52 25.4@53 25.9@55 | 25.0 to 26.1 | 0.31 |
| 8 | 25.8@4 25.5@6 25.7@11 25.5@13 25.6@14 25.9@16 25.3@17 25.3@19 25.4@20 25.8@22 25.8@23 25.7@25 25.7@26 25.4@28 26.7@38 25.7@40 25.5@41 25.7@43 25.8@44 25.6@46 25.5@47 26.3@49 25.7@50 25.5@52 | 25.3 to 26.7 | 0.30 |
| 9 | 49.1@1 25.9@3 25.5@4 25.6@6 25.5@7 25.7@9 25.5@10 26.3@12 25.6@13 25.7@15 25.6@16 25.6@18 26.3@25 25.4@27 30.8@32 26.0@34 25.8@38 25.4@40 25.7@41 25.5@43 26.0@47 26.2@49 26.6@53 25.7@55 | 25.4 to 49.1 | 4.73 |
| 10 | 48.9@1 26.1@3 26.0@10 25.5@12 25.6@13 25.9@15 25.8@16 25.6@18 26.1@19 27.4@21 27.3@22 25.5@24 25.6@25 25.7@27 25.8@31 25.7@33 26.1@40 26.1@42 27.1@46 48.1@48 31.5@49 27.3@51 26.8@52 27.6@54 | 25.5 to 48.9 | 6.21 |

across-run median of within-run sd: 1.92 ns; between-run sd of per-run means: 0.86 ns

The within-run spread is a description of drift and is not a bound on any paired difference.


## Descriptive percentiles (native unit; per-operation rows are percentiles of instrumented single intervals, batched rows of batch means)

| condition | unit | kind | median of run p50 | p50 range | median of run p95 | median of run p99 | p99 range |
|---|---|---|---|---|---|---|---|
| batched_chrono@10 | ns | batch mean | 29.0 | 28.1 to 29.1 | 35.1 | 41.5 | 37.1 to 46.1 |
| batched_rdtsc@10 | ticks | batch mean | 62.3 | 60.0 to 64.8 | 80.3 | 98.3 | 86.3 to 132.0 |
| batched_rdtsc@100 | ticks | batch mean | 60.2 | 59.8 to 60.7 | 66.0 | 95.4 | 66.7 to 98.2 |
| batched_chrono@50 | ns | batch mean | 25.6 | 25.3 to 25.9 | 28.3 | 38.4 | 28.9 to 44.1 |
| batched_rdtsc@25 | ticks | batch mean | 60.5 | 60.4 to 63.3 | 71.5 | 95.5 | 73.0 to 102.7 |
| per_op_rdtscp_lfence_inside | ticks | single-op | 192.0 | 168.0 to 192.0 | 240.0 | 300.0 | 264.0 to 360.0 |
| batched_chrono@25 | ns | batch mean | 26.4 | 26.0 to 26.8 | 29.9 | 35.7 | 31.6 to 42.9 |
| batched_rdtsc@1 | ticks | batch mean | 71.0 | 71.0 to 72.0 | 168.0 | 192.0 | 192.0 to 647.0 |
| per_op_rdtscp_lfence_outside | ticks | single-op | 192.0 | 192.0 to 192.0 | 240.0 | 300.0 | 264.0 to 384.0 |
| per_op_chrono_outside | ns | single-op | 70.0 | 70.0 to 70.0 | 90.0 | 125.5 | 110.0 to 151.0 |
| batched_rdtsc@5 | ticks | batch mean | 62.4 | 62.4 to 62.4 | 95.8 | 112.7 | 105.4 to 115.2 |
| per_op_chrono_inside | ns | single-op | 70.0 | 70.0 to 70.0 | 91.0 | 120.0 | 110.0 to 330.0 |
| batched_chrono@5 | ns | batch mean | 32.0 | 32.0 to 34.0 | 42.0 | 49.1 | 46.0 to 56.0 |
| per_op_rdtsc_outside | ticks | single-op | 47.0 | 47.0 to 47.0 | 168.0 | 204.0 | 192.0 to 216.0 |
| batched_rdtsc@50 | ticks | batch mean | 60.5 | 59.5 to 60.9 | 67.0 | 82.5 | 69.6 to 100.8 |
| batched_chrono@100 | ns | batch mean | 25.2 | 25.0 to 25.8 | 27.4 | 37.5 | 27.6 to 45.1 |
| batched_chrono@1 | ns | batch mean | 70.0 | 70.0 to 70.0 | 90.0 | 110.0 | 101.0 to 111.0 |
| per_op_rdtsc_inside | ticks | single-op | 47.0 | 47.0 to 47.0 | 168.0 | 216.0 | 192.0 to 335.0 |

## Frequency probe (adds per tick)

- run 1: 2.182@0 2.131@37 2.105@56
- run 2: 2.178@0 2.130@31 2.130@56
- run 3: 2.182@0 2.136@4 2.130@56
- run 4: 2.184@0 2.101@31 2.096@56
- run 5: 2.181@0 2.068@46 2.129@56
- run 6: 2.180@0 2.127@52 2.136@56
- run 7: 2.181@0 2.139@34 2.109@56
- run 8: 2.180@0 2.095@10 2.068@56
- run 9: 2.179@0 2.111@31 2.121@56
- run 10: 2.155@0 2.109@55 2.131@56
