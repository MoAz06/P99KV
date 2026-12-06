cmake_minimum_required(VERSION 3.20)

project(P99KV LANGUAGES CXX)

# default to RelWithDebInfo (-O2 -g), same -O2 as the published numbers
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING "Build type" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
        Debug Release RelWithDebInfo MinSizeRel)
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_library(p99kv_store
    src/key_value_store.cpp
)

target_include_directories(p99kv_store PUBLIC include)

target_compile_options(p99kv_store PRIVATE
    -Wall
    -Wextra
    -Wpedantic
    -Wconversion
    -Wshadow
)

add_executable(p99kv
    src/main.cpp
)

target_link_libraries(p99kv PRIVATE p99kv_store)

enable_testing()

add_executable(p99kv_tests
    tests/key_value_store_test.cpp
)

target_link_libraries(p99kv_tests PRIVATE p99kv_store)

add_test(NAME key_value_store_tests COMMAND p99kv_tests)

add_executable(p99kv_bench
    benchmarks/kv_benchmark.cpp
)

target_link_libraries(p99kv_bench PRIVATE p99kv_store)

target_compile_options(p99kv_bench PRIVATE
    -Wall
    -Wextra
    -Wpedantic
    -Wconversion
    -Wshadow
)

add_executable(p99kv_perf
    benchmarks/perf_workload.cpp
)

target_link_libraries(p99kv_perf PRIVATE p99kv_store)

target_compile_options(p99kv_perf PRIVATE
    -Wall
    -Wextra
    -Wpedantic
    -Wconversion
    -Wshadow
)

# the experiment reads the TSC with rdtsc, so it only builds on x86
if(CMAKE_SYSTEM_PROCESSOR STREQUAL "x86_64")
    # section 6 experiment, -frecord-gcc-switches keeps the compiler flags in the binary
    add_executable(p99kv_experiment
        benchmarks/experiment/latency_experiment.cpp
    )

    target_link_libraries(p99kv_experiment PRIVATE p99kv_store)

    target_compile_options(p99kv_experiment PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wshadow
        -frecord-gcc-switches
    )

    # small probe for section 10, it only reads the TSC and does not use the store
    add_executable(p99kv_tsc_step
        benchmarks/tsc_step.cpp
    )

    target_compile_options(p99kv_tsc_step PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wshadow
    )
endif()
