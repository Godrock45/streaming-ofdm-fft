module stage16(
  input  logic clk,
  input  logic rst,
  input  logic in_valid,
  input  logic signed [15:0] in_re,
  input  logic signed [15:0] in_im,
  output logic out_valid,
  output logic signed [15:0] out_re,
  output logic signed [15:0] out_im
);
  logic [4:0] cnt;
  logic mode,full,valid;
  logic signed [15:0] mem_re [0:15];
  logic signed [15:0] mem_im [0:15];
  logic signed [15:0] d_re,d_im;
  logic signed [15:0] sum_re,sum_im,dif_re,dif_im;
  logic signed [15:0] x_re,x_im;
  logic signed [15:0] tw_re,tw_im,w_re,w_im;

  assign mode=cnt[4];
  assign valid=in_valid&&(mode||full);
  assign d_re=mem_re[cnt[3:0]];
  assign d_im=mem_im[cnt[3:0]];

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
      mem_re[cnt[3:0]]<=mode?dif_re:in_re;
      mem_im[cnt[3:0]]<=mode?dif_im:in_im;
    end
  end

  twiddle rom(.addr({cnt[3:0],1'b0}),.w_re(tw_re),.w_im(tw_im));

  assign x_re=mode?sum_re:d_re;
  assign x_im=mode?sum_im:d_im;
  assign w_re=mode?16'sd16384:tw_re;
  assign w_im=mode?16'sd0:tw_im;

  cmult mul(.clk(clk),.rst(rst),.in_valid(valid),.x_re(x_re),.x_im(x_im),.w_re(w_re),.w_im(w_im),.out_valid(out_valid),.y_re(out_re),.y_im(out_im));
endmodule
