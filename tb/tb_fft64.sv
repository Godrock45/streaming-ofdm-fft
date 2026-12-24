`timescale 1ns/1ps
module tb_fft64;
  logic clk,rst;
  logic in_valid,out_valid;
  logic signed [15:0] in_re,in_im,out_re,out_im;
  logic [5:0] out_bin;
  logic [31:0] stim [0:4095];
  logic [37:0] gold [0:4095];
  integer total,gap,sent,got,errors;

  fft64 dut(.clk(clk),.rst(rst),.in_valid(in_valid),.in_re(in_re),.in_im(in_im),.out_valid(out_valid),.out_re(out_re),.out_im(out_im),.out_bin(out_bin));

  initial clk=0;
  always #5 clk=~clk;

  initial begin
    if(!$value$plusargs("TOTAL=%d",total))begin
      total=2048;
    end
    if(!$value$plusargs("GAP=%d",gap))begin
      gap=30;
    end
    $readmemh("build/stim.hex",stim,0,total-1);
    $readmemh("build/gold.hex",gold,0,total-1);
    $dumpfile("build/wave.vcd");
    $dumpvars(0,tb_fft64);
    sent=0;
    in_valid=0;
    in_re='x;
    in_im='x;
    rst=1;
    repeat(4) @(negedge clk);
    rst=0;
    while(sent<total)begin
      if($urandom_range(99)<gap)begin
        in_valid=0;
        in_re='x;
        in_im='x;
      end
      else begin
        in_valid=1;
        in_re=stim[sent][31:16];
        in_im=stim[sent][15:0];
        sent=sent+1;
      end
      @(negedge clk);
    end
    in_valid=0;
    repeat(40) @(negedge clk);
    if(errors==0&&got==total-63)begin
      $display("PASS %0d outputs, gap %0d%%",got,gap);
    end
    else begin
      $display("FAIL %0d errors, %0d of %0d outputs, gap %0d%%",errors,got,total-63,gap);
    end
    $finish;
  end

  initial begin
    got=0;
    errors=0;
  end

  always @(negedge clk)begin
    if(!rst&&out_valid!==1'b0)begin
      if({out_bin,out_re,out_im}!==gold[got]||out_valid!==1'b1)begin
        errors=errors+1;
        if(errors<=5)begin
          $display("mismatch at %0d: bin %0d got %0d %0d",got,out_bin,out_re,out_im);
        end
      end
      got=got+1;
    end
  end
endmodule
