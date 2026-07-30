`include "define.svh"

class apb_driver;

    virtual apb_if.DRV vif;
    mailbox #(apb_transaction) exp_mbx;
    apb_reference_model ref_model;

    bit       cov_psel;
    bit       cov_penable;
    bit       cov_pwrite;
    bit [3:0] cov_pstrb;

    covergroup cg_cycle @(vif.drv_cb);
        option.per_instance = 1;
        option.name = "cg_cycle";

        PSEL_cp: coverpoint cov_psel {
            bins sel0 = {0};
            bins sel1 = {1};
        }

        PENABLE_cp: coverpoint cov_penable {
            bins en0 = {0};
            bins en1 = {1};
        }

        PWRITE_cp: coverpoint cov_pwrite {
            bins wr0 = {0};
            bins wr1 = {1};
        }

        PSTRB_cp: coverpoint cov_pstrb {
            bins none      = {4'b0000};
            bins single[]  = {4'b0001, 4'b0010, 4'b0100, 4'b1000};
            bins half[]    = {4'b0011, 4'b0110, 4'b1100, 4'b1001, 4'b0101, 4'b1010};
            bins all       = {4'b1111};
            bins sparse    = default;
        }

        PSELxPENABLE: cross PSEL_cp, PENABLE_cp {
            ignore_bins illegal = binsof(PSEL_cp) intersect {0} &&
                                   binsof(PENABLE_cp) intersect {1};
        }

        PWRITExPSTRB: cross PWRITE_cp, PSTRB_cp;
    endgroup

    covergroup cg_txn with function sample(apb_transaction tx, int wait_states);
        option.per_instance = 1;
        option.name = "cg_txn";

        PADDR_cp: coverpoint tx.PADDR {
            bins low_boundary  = {32'h0000_0000};
            bins high_boundary = {32'hFFFF_FFFF};
            bins valid         = default;
        }

        PWDATA_cp: coverpoint tx.PWDATA {
            bins all_zero = {32'h0000_0000};
            bins all_one  = {32'hFFFF_FFFF};
            bins random   = default;
        }

        PREADY_cp: coverpoint wait_states {
            bins one_cycle  = {0};
            bins two_cycle  = {1};
            //bins short_wait = {[2:4]};
            //bins long_wait  = {[5:15]};
        }
    endgroup

    covergroup cg_reset with function sample(bit presetn_val);
        option.per_instance = 1;
        option.name = "cg_reset";

        PRESETn_cp: coverpoint presetn_val {
            bins low  = {0};
            bins high = {1};
        }
    endgroup

    function new(virtual apb_if.DRV vif, mailbox #(apb_transaction) exp_mbx, apb_reference_model ref_model);
        this.vif       = vif;
        this.exp_mbx   = exp_mbx;
        this.ref_model = ref_model;

        cov_psel    = 0;
        cov_penable = 0;
        cov_pwrite  = 0;
        cov_pstrb   = '0;

        cg_cycle = new();
        cg_txn   = new();
        cg_reset = new();
    endfunction

    task drive_idle();
        cov_psel    = 0;
        cov_penable = 0;
        cov_pwrite  = 0;
        cov_pstrb   = '0;

        vif.drv_cb.PSEL    <= 0;
        vif.drv_cb.PENABLE <= 0;
        vif.drv_cb.PWRITE  <= 0;
        vif.drv_cb.PADDR   <= '0;
        vif.drv_cb.PWDATA  <= '0;
        vif.drv_cb.PSTRB   <= '0;
    endtask

    task wait_for_reset();
        drive_idle();
        if (vif.PRESETn === 1'b1) begin
            cg_reset.sample(1'b1);
            @(negedge vif.PRESETn);
        end
        cg_reset.sample(1'b0);
        @(posedge vif.PRESETn);
        cg_reset.sample(1'b1);
        @(vif.drv_cb);
        drive_idle();
    endtask

    task drive(apb_transaction tx);
        int timeout_cycles = 0;
        int wait_states;

        tx.PRESETn = vif.PRESETn;

        cov_pwrite  = tx.PWRITE;
        cov_pstrb   = tx.PSTRB;
        cov_psel    = 1'b1;
        cov_penable = 1'b0;

        vif.drv_cb.PADDR   <= tx.PADDR;
        vif.drv_cb.PWDATA  <= tx.PWDATA;
        vif.drv_cb.PWRITE  <= tx.PWRITE;
        vif.drv_cb.PSTRB   <= tx.PSTRB;
        vif.drv_cb.PSEL    <= 1'b1;
        vif.drv_cb.PENABLE <= 1'b0;
        @(vif.drv_cb);

        cov_penable = 1'b1;
        vif.drv_cb.PENABLE <= 1'b1;

        do begin
            @(vif.drv_cb);
            timeout_cycles++;
            if (timeout_cycles > 100) begin
                $fatal("[DRIVER ERROR] Watchdog Timeout at address 0x%0h", tx.PADDR);
            end
        end while (vif.drv_cb.PREADY !== 1'b1);

        wait_states = timeout_cycles - 1;
        cg_txn.sample(tx, wait_states);

        exp_mbx.put(tx.clone());
        drive_idle();
        @(vif.drv_cb);
    endtask

endclass
