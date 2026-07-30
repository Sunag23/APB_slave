`include "define.svh"
`include "apb_if.sv"
`include "apb_sva.sv"
`include "apb_transaction.sv"
`include "Reference_model.sv"
`include "apb_driver.sv"
`include "generator.sv"
`include "apb_slave_monitor.sv"
`include "scoreboard.sv"
`include "ENV.sv"
`include "test.sv"
module top;
bit PCLK;
bit PRESETn;
initial
    PCLK = 0;
always #5
    PCLK = ~PCLK;
apb_if vif(PCLK,PRESETn);
apb_sva_checker u_apb_sva_checker (
    .PCLK    (PCLK),
    .PRESETn (PRESETn),
    .PSEL    (vif.PSEL),
    .PENABLE (vif.PENABLE),
    .PWRITE  (vif.PWRITE),
    .PREADY  (vif.PREADY),
    .PSLVERR (vif.PSLVERR),
    .PADDR   (vif.PADDR),
    .PWDATA  (vif.PWDATA),
    .PRDATA  (vif.PRDATA)
);
initial begin
    PRESETn = 0;
    vif.PSEL    = 0;
    vif.PENABLE = 0;
    vif.PWRITE  = 0;
    vif.PADDR   = '0;
    vif.PWDATA  = '0;
    vif.PSTRB   = '0;
    #20;
    PRESETn = 1;
    #10;
    PRESETn = 0;
    #10;
    PRESETn = 1;
end
apb_slave DUT(
    .PCLK(PCLK),
    .PRESETn(PRESETn),
    .PADDR(vif.PADDR),
    .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE),
    .PWRITE(vif.PWRITE),
    .PWDATA(vif.PWDATA),
    .PSTRB(vif.PSTRB),
    .PRDATA(vif.PRDATA),
    .PREADY(vif.PREADY),
    .PSLVERR(vif.PSLVERR)
);
apb_test t1;
initial begin
    $display("==============================================");
    $display("     APB SLAVE VERIFICATION STARTED");
    $display("==============================================");
    t1 = new(vif);
    t1.run();
    #100;
    begin
        int sva_p, sva_f;
        u_apb_sva_checker.get_counts(sva_p, sva_f);
        t1.env.scb.set_sva_counts(sva_p, sva_f);
    end
    u_apb_sva_checker.report();
    t1.env.scb.report();
    $display("==============================================");
    $display("    APB SLAVE VERIFICATION COMPLETED");
    $display("==============================================");
    $finish;
end
endmodule
