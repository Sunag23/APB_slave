`include "define.svh"

class apb_scoreboard;

    mailbox #(apb_transaction) mon2scr_mbx;
    mailbox #(apb_transaction) ref2scr_mbx;

    int total_count;
    int pass_count;
    int fail_count;
    int sva_pass_count;
    int sva_fail_count;
    real coverage;
    integer fd;

    function new(mailbox #(apb_transaction) mon2scr_mbx, mailbox #(apb_transaction) ref2scr_mbx);
        this.mon2scr_mbx = mon2scr_mbx;
        this.ref2scr_mbx = ref2scr_mbx;
        total_count = 0;
        pass_count  = 0;
        fail_count  = 0;
        sva_pass_count = 0;
        sva_fail_count = 0;

        fd = $fopen("apb_verification_report.log", "w");
        if(fd == 0) $fatal("Cannot open report file");

        $fdisplay(fd,"====================================================================================================================================");
        $fdisplay(fd,"No   TYPE ADDR STRB      WDATA         EXP_RDATA    ACT_RDATA    EXP_ERR ACT_ERR RESULT  FAIL_REASON");
        $fdisplay(fd,"====================================================================================================================================");
    endfunction

    function void set_sva_counts(int pass, int fail);
        sva_pass_count = pass;
        sva_fail_count = fail;
    endfunction

    function void set_coverage(real cov);
        coverage = cov;
    endfunction

    task run();
        apb_transaction exp_tx, act_tx;
        bit match;
        string fail_reason;

        forever begin
            ref2scr_mbx.get(exp_tx);
            mon2scr_mbx.get(act_tx);
            total_count++;
            match = 1;
            fail_reason = "";

            if(exp_tx.PADDR !== act_tx.PADDR) begin
                match = 0;
                fail_reason = $sformatf("PADDR Mismatch (EXP=%0h ACT=%0h)", exp_tx.PADDR, act_tx.PADDR);
            end
            else if(exp_tx.PWRITE !== act_tx.PWRITE) begin
                match = 0;
                fail_reason = $sformatf("PWRITE Mismatch (EXP=%0b ACT=%0b)", exp_tx.PWRITE, act_tx.PWRITE);
            end
            else if(exp_tx.PSTRB !== act_tx.PSTRB) begin
                match = 0;
                fail_reason = $sformatf("PSTRB Mismatch (EXP=%0h ACT=%0h)", exp_tx.PSTRB, act_tx.PSTRB);
            end
            else if(exp_tx.PWDATA !== act_tx.PWDATA) begin
                match = 0;
                fail_reason = $sformatf("PWDATA Mismatch (EXP=%0h ACT=%0h)", exp_tx.PWDATA, act_tx.PWDATA);
            end
            else if(exp_tx.PSLVERR !== act_tx.PSLVERR) begin
                match = 0;
                fail_reason = $sformatf("PSLVERR Mismatch (EXP=%0b ACT=%0b)", exp_tx.PSLVERR, act_tx.PSLVERR);
            end
            else if(!exp_tx.PWRITE && !exp_tx.PSLVERR) begin
                if(exp_tx.PRDATA !== act_tx.PRDATA) begin
                    match = 0;
                    fail_reason = $sformatf("PRDATA Mismatch (EXP=%0h ACT=%0h)", exp_tx.PRDATA, act_tx.PRDATA);
                end
            end

            if(match) pass_count++;
            else      fail_count++;

            $display("%4d %-4s %03h  %1h  %08h %08h %08h    %0b      %0b    %-4s    %s",
                total_count, exp_tx.PWRITE ? "WR" : "RD", exp_tx.PADDR, exp_tx.PSTRB,
                exp_tx.PWDATA, exp_tx.PRDATA, act_tx.PRDATA, exp_tx.PSLVERR, act_tx.PSLVERR, match ? "PASS" : "FAIL", fail_reason);

            $fdisplay(fd,"%4d %-4s %03h  %1h  %08h %08h %08h    %0b      %0b    %-4s    %s",
                total_count, exp_tx.PWRITE ? "WR" : "RD", exp_tx.PADDR, exp_tx.PSTRB,
                exp_tx.PWDATA, exp_tx.PRDATA, act_tx.PRDATA, exp_tx.PSLVERR, act_tx.PSLVERR, match ? "PASS" : "FAIL", fail_reason);

            if(!match) begin
                $display("\n================ SCOREBOARD ERROR ================");
                $display("EXPECTED : ADDR=%03h WRITE=%0b STRB=%h WDATA=%08h RDATA=%08h ERR=%0b",
                    exp_tx.PADDR, exp_tx.PWRITE, exp_tx.PSTRB, exp_tx.PWDATA, exp_tx.PRDATA, exp_tx.PSLVERR);
                $display("ACTUAL   : ADDR=%03h WRITE=%0b STRB=%h WDATA=%08h RDATA=%08h ERR=%0b",
                    act_tx.PADDR, act_tx.PWRITE, act_tx.PSTRB, act_tx.PWDATA, act_tx.PRDATA, act_tx.PSLVERR);
                $display("=================================================\n");
            end
        end
    endtask

    task report();
        $display("\n===============================================");
        $display("         APB SLAVE FINAL REPORT");
        $display("===============================================");
        $display("Total Transactions : %0d", total_count);
        $display("PASS               : %0d", pass_count);
        $display("FAIL               : %0d", fail_count);
        $display("Assertion PASS     : %0d", sva_pass_count);
        $display("Assertion FAIL     : %0d", sva_fail_count);
        $display("Coverage           : %0.2f %%", coverage);

        if(fail_count == 0 && sva_fail_count == 0) $display("Overall Result     : PASS");
        else                                       $display("Overall Result     : FAIL");

        $fdisplay(fd,"\n===============================================");
        $fdisplay(fd,"         APB SLAVE FINAL REPORT");
        $fdisplay(fd,"===============================================");
        $fdisplay(fd,"Total Transactions : %0d", total_count);
        $fdisplay(fd,"PASS               : %0d", pass_count);
        $fdisplay(fd,"FAIL               : %0d", fail_count);
        $fdisplay(fd,"Assertion PASS     : %0d", sva_pass_count);
        $fdisplay(fd,"Assertion FAIL     : %0d", sva_fail_count);
        $fdisplay(fd,"Coverage           : %0.2f %%", coverage);

        if(fail_count == 0 && sva_fail_count == 0) $fdisplay(fd,"Overall Result     : PASS");
        else                                       $fdisplay(fd,"Overall Result     : FAIL");

        $fclose(fd);
    endtask

endclass
