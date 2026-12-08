`include "circ_defines.vh"

module tb_route_top #(
    parameter NODE_ID = 3
)(
    input  [`FLIT_W-1:0] src_head,
    output [`PORT_W-1:0] src_port,
    output [`FLIT_W-1:0] src_out,
    input  [`FLIT_W-1:0] tr_head,
    output [`PORT_W-1:0] tr_port,
    output [`FLIT_W-1:0] tr_out
);
    route_comp #(.NODE_ID(NODE_ID), .IS_LOCAL(1)) u_src (
        .head_in(src_head), .out_port(src_port), .head_out(src_out));
    route_comp #(.NODE_ID(NODE_ID), .IS_LOCAL(0)) u_tr (
        .head_in(tr_head),  .out_port(tr_port),  .head_out(tr_out));
endmodule
