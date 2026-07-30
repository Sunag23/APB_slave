`include "define.svh"
class apb_test;
    apb_env env;
    virtual apb_if vif;

    function new(virtual apb_if vif);
        this.vif = vif;
        env = new(vif, vif);
    endfunction

    task run();
        apb_transaction tx;

        env.drv.wait_for_reset();

        $display("\n==============================================");
        $display("TEST-1 : WRITE / READ ALL MEMORY");
        $display("==============================================");
        env.gen.gen_write_read_all();

        $display("\n==============================================");
        $display("TEST-2 : RANDOM VALID WRITES");
        $display("==============================================");
        repeat(250) begin
            tx = new();
            tx.c_valid_addr.constraint_mode(1);
            tx.c_write_only.constraint_mode(1);
            tx.c_sparse.constraint_mode(1);
            assert(tx.randomize());
            env.drv.drive(tx);
        end

        $display("\n==============================================");
        $display("TEST-3 : RANDOM VALID READS");
        $display("==============================================");
        repeat(250) begin
            tx = new();
            tx.c_valid_addr.constraint_mode(1);
            tx.c_read_only.constraint_mode(1);
            tx.c_sparse.constraint_mode(1);
            assert(tx.randomize());
            env.drv.drive(tx);
        end

        $display("\n==============================================");
        $display("TEST-4 : INVALID ADDRESS");
        $display("==============================================");
        repeat(100) begin
            tx = new();
            tx.c_valid_addr.constraint_mode(0);
            tx.c_oob.constraint_mode(1);
            assert(tx.randomize());
            env.drv.drive(tx);
        end

        $display("\n==============================================");
        $display("TEST-5 : BOUNDARY ADDRESS");
        $display("==============================================");
        repeat(100) begin
            tx = new();
            tx.c_valid_addr.constraint_mode(0);
            tx.c_min_max.constraint_mode(1);
            assert(tx.randomize());
            env.drv.drive(tx);
        end
    endtask
endclass
