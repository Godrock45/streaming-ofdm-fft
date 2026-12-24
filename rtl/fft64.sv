module fft64(
  input  logic clk,
  input  logic rst,
  input  logic in_valid,
  input  logic signed [15:0] in_re,
  input  logic signed [15:0] in_im,
  output logic out_valid,
  output logic signed [15:0] out_re,
  output logic signed [15:0] out_im,
  output logic [5:0] out_bin
);
  logic v1,v2,v3,v4,v5;
  logic signed [15:0] re1,re2,re3,re4,re5;
  logic signed [15:0] im1,im2,im3,im4,im5;
  logic [5:0] out_cnt;

  stage32 s0(.clk(clk),.rst(rst),.in_valid(in_valid),.in_re(in_re),.in_im(in_im),.out_valid(v1),.out_re(re1),.out_im(im1));
  stage16 s1(.clk(clk),.rst(rst),.in_valid(v1),.in_re(re1),.in_im(im1),.out_valid(v2),.out_re(re2),.out_im(im2));
  stage8 s2(.clk(clk),.rst(rst),.in_valid(v2),.in_re(re2),.in_im(im2),.out_valid(v3),.out_re(re3),.out_im(im3));
  stage4 s3(.clk(clk),.rst(rst),.in_valid(v3),.in_re(re3),.in_im(im3),.out_valid(v4),.out_re(re4),.out_im(im4));
  stage2 s4(.clk(clk),.rst(rst),.in_valid(v4),.in_re(re4),.in_im(im4),.out_valid(v5),.out_re(re5),.out_im(im5));
  stage1 s5(.clk(clk),.rst(rst),.in_valid(v5),.in_re(re5),.in_im(im5),.out_valid(out_valid),.out_re(out_re),.out_im(out_im));

  always_ff @(posedge clk)begin
    if(rst)begin
      out_cnt<=0;
    end
    else if(out_valid)begin
      out_cnt<=out_cnt+1'b1;
    end
  end

  assign out_bin={out_cnt[0],out_cnt[1],out_cnt[2],out_cnt[3],out_cnt[4],out_cnt[5]};
endmodule
