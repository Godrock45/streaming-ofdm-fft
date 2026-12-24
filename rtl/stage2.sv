module stage2(
  input  logic clk,
  input  logic rst,
  input  logic in_valid,
  input  logic signed [15:0] in_re,
  input  logic signed [15:0] in_im,
  output logic out_valid,
  output logic signed [15:0] out_re,
  output logic signed [15:0] out_im
);
  logic [1:0] cnt;
  logic mode,full,valid;
  logic signed [15:0] mem_re [0:1];
  logic signed [15:0] mem_im [0:1];
  logic signed [15:0] d_re,d_im;
  logic signed [15:0] sum_re,sum_im,dif_re,dif_im;
  logic signed [15:0] neg_re;

  assign mode=cnt[1];
  assign valid=in_valid&&(mode||full);
  assign d_re=mem_re[cnt[0]];
  assign d_im=mem_im[cnt[0]];
  assign neg_re=(d_re==16'sh8000)?16'sh7fff:-d_re;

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
      mem_re[cnt[0]]<=mode?dif_re:in_re;
      mem_im[cnt[0]]<=mode?dif_im:in_im;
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
    if(mode)begin
      out_re<=sum_re;
      out_im<=sum_im;
    end
    else if(cnt[0])begin
      out_re<=d_im;
      out_im<=neg_re;
    end
    else begin
      out_re<=d_re;
      out_im<=d_im;
    end
  end
endmodule
