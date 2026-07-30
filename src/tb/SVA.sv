`include "define.svh"

module apb_sva_checker (
    input logic                    PCLK,
    input logic                    PRESETn,
    input logic                    PSEL,
    input logic                    PENABLE,
    input logic                    PWRITE,
    input logic                    PREADY,
    input logic                    PSLVERR,
    input logic [`ADDR_WIDTH-1:0]  PADDR,
    input logic [`DATA_WIDTH-1:0]  PWDATA,
    input logic [`DATA_WIDTH-1:0]  PRDATA
);

    int pass_count = 0;
    int fail_count = 0;

    int reset_clear_pass      = 0;
    int reset_clear_fail      = 0;
    int slave_ready_pass      = 0;
    int slave_ready_fail      = 0;
    int valid_error_pass      = 0;
    int valid_error_fail      = 0;
    int read_data_stable_pass = 0;
    int read_data_stable_fail = 0;

    property p_reset_clear;
        @(posedge PCLK)
        (!PRESETn) |=> (PSLVERR == 1'b0 && PRDATA == 0);
    endproperty

    property p_slave_ready;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && PENABLE) |-> (PREADY == 1'b1);
    endproperty

    property p_valid_error;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSLVERR == 1'b1) |-> (PSEL && PENABLE);
    endproperty

    property p_read_data_stable;
        @(posedge PCLK) disable iff (!PRESETn)
        (PSEL && PENABLE && !PWRITE && PREADY) |-> $stable(PRDATA);
    endproperty

    assert_reset: assert property (p_reset_clear)
    begin
        pass_count++;
        reset_clear_pass++;
    end
    else begin
        fail_count++;
        reset_clear_fail++;
        $display("[SVA FAIL] SVA_RESET_CLEAR : Reset did not clear slave outputs | time=%0t | PSLVERR=%0b PRDATA=%0h", $time, PSLVERR, PRDATA);
    end

    assert_slave_ready: assert property (p_slave_ready)
    begin
        pass_count++;
        slave_ready_pass++;
    end
    else begin
        fail_count++;
        slave_ready_fail++;
        $display("[SVA FAIL] SVA_SLAVE_READY : Slave failed to assert PREADY during ACCESS phase | time=%0t", $time);
    end

    assert_valid_error: assert property (p_valid_error)
    begin
        pass_count++;
        valid_error_pass++;
    end
    else begin
        fail_count++;
        valid_error_fail++;
        $display("[SVA FAIL] SVA_VALID_ERROR : PSLVERR asserted outside of an ACCESS phase | time=%0t | PSEL=%0b PENABLE=%0b", $time, PSEL, PENABLE);
    end

    assert_read_data_stable: assert property (p_read_data_stable)
    begin
        pass_count++;
        read_data_stable_pass++;
    end
    else begin
        fail_count++;
        read_data_stable_fail++;
        $display("[SVA FAIL] SVA_READ_DATA_STABLE : PRDATA changed while PREADY was asserted | time=%0t | PRDATA=%0h", $time, PRDATA);
    end

    function void get_counts(output int p, output int f);
        p = pass_count;
        f = fail_count;
    endfunction

    function void report();
        $display("\n---------------- SVA BREAKDOWN ----------------");
        $display("SVA_RESET_CLEAR     : PASS=%0d  FAIL=%0d", reset_clear_pass, reset_clear_fail);
        $display("SVA_SLAVE_READY     : PASS=%0d  FAIL=%0d", slave_ready_pass, slave_ready_fail);
        $display("SVA_VALID_ERROR     : PASS=%0d  FAIL=%0d", valid_error_pass, valid_error_fail);
        $display("SVA_READ_DATA_STABLE: PASS=%0d  FAIL=%0d", read_data_stable_pass, read_data_stable_fail);
        $display("-------------------------------------------------\n");
    endfunction

endmodule
