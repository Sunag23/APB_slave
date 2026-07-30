`include "define.svh"

class apb_generator;
    apb_driver drv;

    function new(apb_driver drv);
        this.drv = drv;
    endfunction

    task gen_write_read_all();
        apb_transaction tx;

        for (int i = 0; i < `DEPTH; i++) begin
            tx = new();
            tx.PADDR  = i;
            tx.PWRITE = 1'b1;
            tx.PWDATA = $urandom();
            tx.PSTRB  = 4'b1111;
            drv.drive(tx);
        end
        
        tx = new();
        tx.PADDR  = 0;
        tx.PWRITE = 1'b1;
        tx.PWDATA = 32'hFFFF_FFFF;
        tx.PSTRB  = 4'b1111;
        drv.drive(tx);

        for (int i = 0; i < `DEPTH; i++) begin
            tx = new();
            tx.PADDR  = i;
            tx.PWRITE = 1'b0;
            tx.PWDATA = 32'h0;
            tx.PSTRB  = 4'b0000;
            drv.drive(tx);
        end
    endtask
endclass
