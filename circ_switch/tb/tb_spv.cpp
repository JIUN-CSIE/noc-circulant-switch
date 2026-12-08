#include "Vspv_rom.h"
#include "tb_common.h"
#include <vector>
#include <queue>

static const int N = 12, S1 = 1, S2 = 5;

static std::vector<int> bfs_dist() {
    std::vector<int> d(N, -1);
    std::queue<int> q;
    d[0] = 0; q.push(0);
    int steps[4] = { S1, -S1, S2, -S2 };
    while (!q.empty()) {
        int v = q.front(); q.pop();
        for (int s : steps) {
            int w = ((v + s) % N + N) % N;
            if (d[w] < 0) { d[w] = d[v] + 1; q.push(w); }
        }
    }
    return d;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vspv_rom* dut = new Vspv_rom;
    std::vector<int> dist = bfs_dist();

    for (int rel = 0; rel < N; rel++) {
        dut->rel = rel;
        dut->eval();
        int r1 = sx4(dut->r1), r2 = sx4(dut->r2);
        int reach = ((r1 * S1 + r2 * S2) % N + N) % N;
        std::printf("rel=%2d -> (%+d, %+d) dist=%d\n", rel, r1, r2, std::abs(r1) + std::abs(r2));
        CHECK(reach == rel, "rel=%d: vector reaches %d", rel, reach);
        CHECK(std::abs(r1) + std::abs(r2) == dist[rel],
              "rel=%d: |r1|+|r2|=%d but BFS dist=%d", rel, std::abs(r1) + std::abs(r2), dist[rel]);
    }

    int same = 0;
    for (int rel = 1; rel < N; rel++) {
        dut->rel = rel;       dut->eval();
        int a1 = sx4(dut->r1), a2 = sx4(dut->r2);
        dut->rel = N - rel;   dut->eval();
        int b1 = sx4(dut->r1), b2 = sx4(dut->r2);
        int reach = ((-a1 * S1 - a2 * S2) % N + N) % N;
        CHECK(reach == N - rel, "half-table: -SPV(%d) reaches %d, not %d", rel, reach, N - rel);
        CHECK(std::abs(a1) + std::abs(a2) == dist[N - rel],
              "half-table: -SPV(%d) is not shortest for %d", rel, N - rel);
        if (b1 == -a1 && b2 == -a2) same++;
        else std::printf("half-table: SPV(%d)=(%+d,%+d) but -SPV(%d)=(%+d,%+d), both %d hops\n",
                         N - rel, b1, b2, rel, -a1, -a2, dist[N - rel]);
    }
    std::printf("half-table: %d/%d entries are exact negations\n", same, N - 1);

    for (int rel = N; rel < 64; rel++) {
        dut->rel = rel;
        dut->eval();
        CHECK(dut->r1 == 0 && dut->r2 == 0, "out-of-range rel=%d must give (0,0)", rel);
    }

    dut->final();
    delete dut;
    return report("spv_rom");
}
