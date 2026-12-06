// usage: taskset -c 2 ./p99kv_tsc_step [step]  (does rdtsc move in steps of that many ticks?)
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <numeric>
#include <vector>

#include <x86intrin.h>

int main(int argc, char** argv) {
    const std::uint64_t step = argc > 1 ? std::strtoull(argv[1], nullptr, 10) : 24;
    if (step == 0) {
        std::fprintf(stderr, "step must be bigger than 0\n");
        return 1;
    }
    const std::size_t n = 2'000'000;
    const int works[] = {0, 4, 8, 10, 12, 14, 16, 24, 32, 64};

    std::vector<std::uint64_t> t(n);
    std::uint64_t x = 1;

    std::printf("step=%llu ticks, reads per row=%zu\n", (unsigned long long)step, n);
    std::printf("%4s %7s %8s %8s %8s %9s %6s %4s %9s %7s\n", "work", "gap", "on_step", "plus_one", "other",
                "not_prev1", "equal", "gcd", "plus_one%", "model%");

    for (int work : works) {
        for (std::size_t i = 0; i < n; ++i) {
            // some multiply-adds between two reads to make the gap bigger
            for (int j = 0; j < work; ++j) x = x * 6364136223846793005ULL + 1442695040888963407ULL;
            t[i] = __rdtsc();
        }

        std::size_t on_step = 0, plus_one = 0, other = 0, not_prev1 = 0, equal = 0;
        std::uint64_t g = 0;
        for (std::size_t i = 1; i < n; ++i) {
            const std::uint64_t rest = t[i] % step;
            if (rest == 0) {
                ++on_step;
            } else if (rest == 1) {
                ++plus_one;
                if (t[i] != t[i - 1] + 1) ++not_prev1;
            } else {
                ++other;
            }
            if (t[i] == t[i - 1]) ++equal;
            g = std::gcd(g, t[i] - t[i - 1]);
        }

        const double reads = double(n - 1);
        const double gap = double(t[n - 1] - t[0]) / reads;
        // if every read lands at a random spot in a step, this share lands in the same step as the read before
        double model = 100.0 * (1.0 - gap / double(step));
        if (model < 0.0) model = 0.0;

        std::printf("%4d %7.2f %8zu %8zu %8zu %9zu %6zu %4llu %9.3f %7.3f\n", work, gap, on_step, plus_one, other,
                    not_prev1, equal, (unsigned long long)g, 100.0 * double(plus_one) / reads, model);
    }

    // printing x keeps the multiply-adds from being optimized away
    std::printf("checksum=%llu\n", (unsigned long long)x);
    return 0;
}
