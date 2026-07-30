`include "define.svh"

class apb_env;
    apb_driver          drv;
    apb_generator       gen;
    apb_monitor         mon;
    apb_scoreboard      scb;
    apb_reference_model refr;

    mailbox #(apb_transaction) drv2ref_mbx;
    mailbox #(apb_transaction) ref2scb_mbx;
    mailbox #(apb_transaction) act_mbx;
    mailbox #(apb_transaction) cov_mbx;

    function new(virtual apb_if.DRV drv_vif, virtual apb_if.MON mon_vif);
        drv2ref_mbx = new();
        ref2scb_mbx = new();
        act_mbx     = new();
        cov_mbx     = new();

        refr = new(drv2ref_mbx, ref2scb_mbx);
        drv  = new(drv_vif, drv2ref_mbx, refr);
        gen  = new(drv);
        mon  = new(act_mbx, cov_mbx, mon_vif);
        scb  = new(act_mbx, ref2scb_mbx);

        fork
            refr.run();
            mon.run();
            scb.run();
        join_none
    endfunction
endclass
