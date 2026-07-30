`include "define.svh"
class apb_monitor;
    virtual apb_if.MON apb_vif;
    mailbox #(apb_transaction) mon2scr_mbx;
    mailbox #(apb_transaction) mon2cov_mbx;

    function new(mailbox #(apb_transaction) mon2scr_mbx, mailbox #(apb_transaction) mon2cov_mbx, virtual apb_if.MON apb_vif);
        this.mon2scr_mbx = mon2scr_mbx;
        this.mon2cov_mbx = mon2cov_mbx;
        this.apb_vif     = apb_vif;
    endfunction

    task run();
        wait(apb_vif.PRESETn === 1'b1);
        forever begin
            @(apb_vif.mon_cb);
            if (apb_vif.PRESETn === 1'b1 &&
                apb_vif.mon_cb.PSEL    === 1'b1 &&
                apb_vif.mon_cb.PENABLE === 1'b1 &&
                apb_vif.mon_cb.PREADY  === 1'b1) begin

                apb_transaction pkt = new();
                pkt.PADDR   = apb_vif.mon_cb.PADDR;
                pkt.PWRITE  = apb_vif.mon_cb.PWRITE;
                pkt.PWDATA  = apb_vif.mon_cb.PWDATA;
                pkt.PSTRB   = apb_vif.mon_cb.PSTRB;
                pkt.PSLVERR = apb_vif.mon_cb.PSLVERR;

                if (!pkt.PWRITE) begin
                    
                    @(apb_vif.mon_cb);
                    pkt.PRDATA = apb_vif.mon_cb.PRDATA;
                end
                else begin
                    pkt.PRDATA = apb_vif.mon_cb.PRDATA;
                end

                mon2scr_mbx.put(pkt);
                mon2cov_mbx.put(pkt.clone());
            end
        end
    endtask
endclass
