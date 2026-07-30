`include "define.svh"
class apb_transaction;

    rand bit [`ADDR_WIDTH-1:0] PADDR;
    rand bit                   PWRITE;
    rand bit [`DATA_WIDTH-1:0] PWDATA;
    rand bit [`STRB_WIDTH-1:0] PSTRB;

    bit PRESETn;   
    bit PSEL;
    bit PENABLE;
    bit PREADY;
    bit PSLVERR;
    bit [`DATA_WIDTH-1:0] PRDATA;

    constraint c_write_only { PWRITE == 1; }
    constraint c_read_only  { PWRITE == 0; }
    constraint c_valid_addr { PADDR < `DEPTH; }
    constraint c_oob        { PADDR >= `DEPTH; }
    constraint c_min_max    { PADDR inside {0, `DEPTH-1}; }

    constraint c_sparse {
        PSTRB dist {
            4'b1111            := 5,
            [4'b0001:4'b1110]  := 5
        };
    }

    constraint c_read_strb {
        if (PWRITE == 0) PSTRB == '0;
    }

    function new();
        PRESETn = 1'b1;  

        c_write_only.constraint_mode(0);
        c_read_only.constraint_mode(0);
        c_valid_addr.constraint_mode(1);
        c_oob.constraint_mode(0);
        c_min_max.constraint_mode(0);
        c_sparse.constraint_mode(0);
        c_read_strb.constraint_mode(0);
    endfunction

    function apb_transaction clone();
        apb_transaction t = new();
        t.PADDR   = PADDR;
        t.PWRITE  = PWRITE;
        t.PWDATA  = PWDATA;
        t.PSTRB   = PSTRB;
        t.PRESETn = PRESETn;
        t.PSEL    = PSEL;
        t.PENABLE = PENABLE;
        t.PREADY  = PREADY;
        t.PSLVERR = PSLVERR;
        t.PRDATA  = PRDATA;
        return t;
    endfunction

endclass
