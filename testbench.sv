
`timescale 1ns/1ps
module test;
    reg clock = 0, reset = 1, mode = 0, next_voter = 0;
    reg button1 = 0, button2 = 0, button3 = 0, button4 = 0;
    wire ready;
    wire [7:0] led;
    integer errors = 0;

    votingMachine uut (
        .clock(clock), .reset(reset), .mode(mode),
        .button1(button1), .button2(button2), .button3(button3), .button4(button4),
        .next_voter(next_voter), .ready(ready), .led(led));

    always #5 clock = ~clock;

    task wait_clocks(input integer n);
        repeat (n) @(negedge clock);
    endtask

    task officer;                       // officer allows one voter
        begin next_voter = 1; wait_clocks(15); next_voter = 0; wait_clocks(15); end
    endtask

    task vote(input integer c);         // hold candidate c's button, then release
        begin
            button1 = (c == 1); button2 = (c == 2); button3 = (c == 3); button4 = (c == 4);
            wait_clocks(15);
            button1 = 0; button2 = 0; button3 = 0; button4 = 0;
            wait_clocks(15);
        end
    endtask

    task check(input integer got, input integer expected, input [8*40-1:0] name);
        if (got === expected) $display("ok    %0s = %0d", name, got);
        else begin
            errors = errors + 1;
            $display("ERROR %0s = %0d, expected %0d", name, got, expected);
        end
    endtask

    task result(input integer c, input integer expected);   // read LEDs while holding
        begin
            button1 = (c == 1); button2 = (c == 2); button3 = (c == 3); button4 = (c == 4);
            wait_clocks(3);
            case (c)
                1: check(led, expected, "candidate 1 votes");
                2: check(led, expected, "candidate 2 votes");
                3: check(led, expected, "candidate 3 votes");
                4: check(led, expected, "candidate 4 votes");
            endcase
            button1 = 0; button2 = 0; button3 = 0; button4 = 0;
            wait_clocks(3);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, test);
        wait_clocks(5); reset = 0; wait_clocks(5);

        vote(1);                            // officer has not allowed anyone: ignored
        check(ready, 0, "ready before officer");

        officer;
        check(ready, 1, "ready after officer");
        vote(1);                            // counted
        check(ready, 0, "ready after voting");
        vote(1);                            // same person again: ignored
        vote(2);                            // another candidate: ignored

        officer; vote(3);                   // counted

        officer;                            // buttons 2 and 4, one clock apart
        button2 = 1; wait_clocks(1); button4 = 1; wait_clocks(15);
        button2 = 0; button4 = 0; wait_clocks(15);   // only candidate 2 is counted

        mode = 1; wait_clocks(3);
        result(1, 1);
        result(2, 1);
        result(3, 1);
        result(4, 0);

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
