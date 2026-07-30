`include "define.svh"

class apb_reference_model;

    mailbox #(apb_transaction) drv2ref_mbx;
    mailbox #(apb_transaction) ref2scr_mbx;

    logic [`DATA_WIDTH-1:0] mem [0:`DEPTH-1];
    logic [`DATA_WIDTH-1:0] exp_prdata;

    function new(mailbox #(apb_transaction) drv2ref_mbx,
                 mailbox #(apb_transaction) ref2scr_mbx);

        this.drv2ref_mbx = drv2ref_mbx;
        this.ref2scr_mbx = ref2scr_mbx;

        foreach(mem[i])
            mem[i] = '0;

        exp_prdata = '0;

    endfunction


    task run();

        apb_transaction tx;

        forever begin

            drv2ref_mbx.get(tx);

           
            if (!tx.PRESETn) begin

                foreach(mem[i])
                    mem[i] = '0;

                exp_prdata = '0;

                tx.PRDATA  = '0;
                tx.PSLVERR = 0;

            end

            
            else if (tx.PADDR >= `DEPTH) begin

                tx.PSLVERR = 1'b1;

                if (tx.PWRITE)
                    tx.PRDATA = '0;
                else
                    tx.PRDATA = {`DATA_WIDTH{1'b1}};

            end

            else begin

                tx.PSLVERR = 0;

                
                if (tx.PWRITE) begin

                    for (int b=0; b<`STRB_WIDTH; b++) begin
                        if (tx.PSTRB[b])
                            mem[tx.PADDR][8*b +: 8] = tx.PWDATA[8*b +: 8];
                    end

                    tx.PRDATA = '0;

                    $display("[REF] WRITE Addr=%0d Data=%h Mem=%h",
                              tx.PADDR,
                              tx.PWDATA,
                              mem[tx.PADDR]);

                end

                else begin

                    exp_prdata = mem[tx.PADDR];

                    tx.PRDATA = exp_prdata;

                    $display("[REF] READ Addr=%0d Expected=%h",
                              tx.PADDR,
                              tx.PRDATA);

                end

            end

            ref2scr_mbx.put(tx);

        end

    endtask

endclass
