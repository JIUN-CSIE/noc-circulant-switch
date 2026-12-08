`include "circ_defines.vh"

module route_comp #(
    parameter NODE_ID  = 0,
    parameter N        = `CIRC_N,
    parameter IS_LOCAL = 0
)(
    input      [`FLIT_W-1:0] head_in,
    output reg [`PORT_W-1:0] out_port,
    output     [`FLIT_W-1:0] head_out
);
    wire signed [`RES_W-1:0] r1;
    wire signed [`RES_W-1:0] r2;

    generate
        if (IS_LOCAL != 0) begin : g_source
            wire [`ID_W-1:0] nid = NODE_ID[`ID_W-1:0];
            wire [`ID_W-1:0] nn  = N[`ID_W-1:0];
            wire [`ID_W-1:0] dst = head_in[`F_DST];
            /* verilator lint_off UNSIGNED */
            wire [`ID_W-1:0] rel = (dst >= nid) ? (dst - nid) : (dst + nn - nid);

            spv_rom u_spv (.rel(rel), .r1(r1), .r2(r2));
        end else begin : g_transit
            assign r1 = head_in[`F_R1];
            assign r2 = head_in[`F_R2];
        end
    endgenerate

    wire [`RES_W-1:0] a1 = r1[`RES_W-1] ? -r1 : r1;
    wire [`RES_W-1:0] a2 = r2[`RES_W-1] ? -r2 : r2;

    reg signed [`RES_W-1:0] n1;
    reg signed [`RES_W-1:0] n2;

    always @(*) begin
        n1       = r1;
        n2       = r2;
        out_port = `P_LOCAL;
        if (r1 == 4'sd0 && r2 == 4'sd0) begin
            out_port = `P_LOCAL;
        end else if (a1 >= a2) begin
            if (r1[`RES_W-1]) begin out_port = `P_MS1; n1 = r1 + 4'sd1; end
            else              begin out_port = `P_PS1; n1 = r1 - 4'sd1; end
        end else begin
            if (r2[`RES_W-1]) begin out_port = `P_MS2; n2 = r2 + 4'sd1; end
            else              begin out_port = `P_PS2; n2 = r2 - 4'sd1; end
        end
    end

    assign head_out = { head_in[`FLIT_W-1:50], n1, n2, head_in[`F_HPAY] };

endmodule
