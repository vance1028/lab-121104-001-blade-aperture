`timescale 1ns/1ps
module bench;
    reg clk=0;
    always #5 clk=~clk;
    reg cold, step, reverse, trigger, short_read, take, visible, warm, continuation;
    wire [1:0] ab;
    wire index, exposure, ready, valid, tail;
    wire [7:0] frame;
    wire [2:0] tail_offset;
    wire [7:0] tail_word;
    reg [1023:0] vectors, wave;
    reg [8:0] row;
    integer fd, status, cycle;
    bench_source source(clk,cold,step,reverse,trigger,short_read,take,ab,index,exposure,ready,valid,frame,tail,tail_offset,tail_word);
    initial begin
        if (!$value$plusargs("vectors=%s", vectors) || !$value$plusargs("wave=%s",wave)) $finish_and_return(2);
        fd=$fopen(vectors,"r");
        if (fd==0) $finish_and_return(2);
        $dumpfile(wave);
        $dumpvars(0,bench);
        cycle=0;
        status=$fscanf(fd,"%h",row);
        while(status==1) begin
            {continuation,cold,step,reverse,trigger,short_read,take,visible,warm}=row;
            @(posedge clk); #1;
            $display("t=%0d obs=%b ab=%b index=%b warm=%b exposure=%b ready=%b valid=%b frame=%0d tail=%b offset=%0d data=%02h continuation=%b",
                     cycle,visible,visible?ab:2'bxx,visible?index:1'bx,warm,exposure,ready,valid,frame,tail,tail_offset,tail_word,continuation);
            cycle=cycle+1;
            @(negedge clk);
            status=$fscanf(fd,"%h",row);
        end
        if (!$feof(fd) || cycle<5) $finish_and_return(3);
        $fclose(fd);
        $finish;
    end
endmodule
