`ifndef CIRC_DEFINES_VH
`define CIRC_DEFINES_VH

// ---------------- C(N; S1, S2) -----------------
`define CIRC_N    12
`define CIRC_S1   1
`define CIRC_S2   5

// ---------------- Flit (64 bit) ----------------
`define FLIT_W    64
`define F_HEAD    63
`define F_TAIL    62
`define F_DST     61:56
`define F_SRC     55:50
`define F_R1      49:46
`define F_R2      45:42
`define F_HPAY    41:0

// ---------------- bits 寬度 ---------------------
`define ID_W      6
`define RES_W     4
`define NPORT     5
`define PORT_W    3

// ---------------- Port  -------------------------
`define P_PS1     3'd0
`define P_MS1     3'd1
`define P_PS2     3'd2
`define P_MS2     3'd3
`define P_LOCAL   3'd4

`endif
