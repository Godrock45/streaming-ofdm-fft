module stage1(
  input  logic clk,
  input  logic rst,
  input  logic in_valid,
  input  logic signed [15:0] in_re,
  input  logic signed [15:0] in_im,
  output logic out_valid,
  output logic signed [15:0] out_re,
  output logic signed [15:0] out_im
);
  logic cnt;
  logic mode,full,valid;
  logic signed [15:0] mem_re,mem_im;
  logic signed [15:0] d_re,d_im;
  logic signed [15:0] sum_re,sum_im,dif_re,dif_im;

  assign mode=cnt;
  assign valid=in_valid&&(mode||full);
  assign d_re=mem_re;
  assign d_im=mem_im;

  butterfly bf(.a_re(d_re),.a_im(d_im),.b_re(in_re),.b_im(in_im),.sum_re(sum_re),.sum_im(sum_im),.dif_re(dif_re),.dif_im(dif_im));

  always_ff @(posedge clk)begin
    if(rst)begin
      cnt<=0;
      full<=0;
    end
    else if(in_valid)begin
      cnt<=cnt+1'b1;
      if(mode)begin
        full<=1;
      end
    end
  end

  always_ff @(posedge clk)begin
    if(in_valid)begin
      mem_re<=mode?dif_re:in_re;
      mem_im<=mode?dif_im:in_im;
    end
  end

  always_ff @(posedge clk)begin
    if(rst)begin
      out_valid<=0;
    end
    else begin
      out_valid<=valid;
    end
  end

  always_ff @(posedge clk)begin
    out_re<=mode?sum_re:d_re;
    out_im<=mode?sum_im:d_im;
  end
endmodule
