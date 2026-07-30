`include "define.svh"

interface apb_if(input bit PCLK, PRESETn);

    logic [`ADDR_WIDTH-1:0] PADDR;
    logic [`DATA_WIDTH-1:0] PWDATA;
    logic [`DATA_WIDTH-1:0] PRDATA;

    logic                   PWRITE;
    logic                   PSEL;
    logic                   PENABLE;
    logic                   PREADY;
    logic                   PSLVERR;

    logic [`STRB_WIDTH-1:0] PSTRB;

    clocking drv_cb @(posedge PCLK);
        default input #1step output #1;
        output PADDR;
        output PWDATA;
        output PWRITE;
        output PSEL;
        output PENABLE;
        output PSTRB;

        input  PRDATA;
        input  PREADY;
        input  PSLVERR;
    endclocking

    clocking mon_cb @(posedge PCLK);
        default input #1step;
        input PADDR;
        input PWDATA;
        input PRDATA;
        input PWRITE;
        input PSEL;
        input PENABLE;
        input PREADY;
        input PSLVERR;
        input PSTRB;
    endclocking

    modport DRV (clocking drv_cb, input PRESETn);
    modport MON (clocking mon_cb, input PRESETn);

endinterface
